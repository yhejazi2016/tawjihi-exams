import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'models.dart';
import 'store.dart';
import 'tutor_service.dart';

/// A teacher who agreed to appear in «المعلمون المراجعون».
class Reviewer {
  final String name, school;
  final List<String> subjects;
  final int reviewed;
  Reviewer.fromJson(Map<String, dynamic> j)
    : name = j['name'],
      school = j['school'] ?? '',
      subjects = List<String>.from(j['subjects']),
      reviewed = j['reviewed'] ?? 0;
}

/// The signed-in teacher, their earlier reviews, and what students reported
/// in their subjects.
class ReviewerSession {
  final String name, school;
  final List<String> subjects;
  bool consent;
  final Map<String, MyReview> reviews;

  /// Report notes by [reviewKey].
  final Map<String, List<String>> reports;

  ReviewerSession.fromJson(Map<String, dynamic> j, String Function(String kind) kindLabel)
    : name = j['reviewer']['name'],
      school = j['reviewer']['school'] ?? '',
      subjects = List<String>.from(j['reviewer']['subjects']),
      consent = j['reviewer']['consent'] == true,
      reviews = {
        for (final r in j['reviews'] as List)
          reviewKey(r['exam'], r['question']): MyReview(r['version'], r['verdict'] == 'ok', r['note'] ?? ''),
      },
      reports = {} {
    for (final r in j['reports'] as List) {
      final note = (r['note'] as String? ?? '').trim();
      final label = kindLabel(r['kind']);
      reports.putIfAbsent(reviewKey(r['exam'], r['question']), () => []).add(note.isEmpty ? label : '$label: $note');
    }
  }
}

class MyReview {
  final String version;
  final bool ok;
  final String note;
  MyReview(this.version, this.ok, this.note);
}

/// Unlike [questionKey], uses the question's id, as the server does.
String reviewKey(String examId, int questionId) => '$examId/$questionId';

/// Fingerprint of what a teacher reviews. When the question or its solution
/// is edited it changes, so an old review no longer counts for the new text.
/// admin/src/reviewers.js computes the same value. The "ar" copy of a math
/// question is only another way to write it, so it does not count.
String questionVersion(Question question) {
  final q = question.original ?? question;
  final parts = [q.text, q.image ?? '', ...q.options, '${q.answer}', q.modelAnswer ?? '', q.explanation ?? ''];
  return sha256.convert(utf8.encode(parts.join('\u0001'))).toString().substring(0, 16);
}

/// A phone number as wa.me needs it: digits only, with the country code.
/// A local number such as 0599123456 gets [country]. Null when it is not one.
String? whatsAppNumber(String input, String country) {
  var s = input.replaceAllMapped(RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 0x660}');
  final international = s.trim().startsWith('+') || s.trim().startsWith('00');
  s = s.replaceAll(RegExp(r'\D'), '');
  if (international) {
    s = s.replaceFirst(RegExp('^00'), '');
  } else if (!s.startsWith(RegExp('97[02]'))) {
    s = '$country${s.replaceFirst(RegExp('^0'), '')}';
  }
  // A mobile number here has nine digits after the code, starting with 5.
  final ok = s.startsWith(RegExp('97[02]')) ? RegExp(r'^97[02]5\d{8}$') : RegExp(r'^[1-9]\d{8,14}$');
  return ok.hasMatch(s) ? s : null;
}

class ReviewError implements Exception {
  final String message;

  /// The code was refused, so the teacher has to sign in again.
  final bool signedOut;
  ReviewError(this.message, {this.signedOut = false});
}

/// Talks to worker/src/reviewers.ts.
class ReviewService {
  static const _offline = 'تعذّر الاتصال بالخادم. تأكد من الإنترنت وحاول مجدداً';

  static Future<Map<String, dynamic>> _call(String path, {String? code, Object? body}) async {
    if (TutorService.base.isEmpty) throw ReviewError('خدمة المراجعة غير مفعّلة بعد');
    final uri = Uri.parse('${TutorService.base}$path');
    final headers = {
      if (code != null) 'Authorization': 'Bearer $code',
      if (body != null) 'Content-Type': 'application/json',
    };
    final http.Response res;
    final Map<String, dynamic> json;
    try {
      res =
          await (body == null
                  ? http.get(uri, headers: headers)
                  : http.post(uri, headers: headers, body: jsonEncode(body)))
              .timeout(const Duration(seconds: 20));
      json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw ReviewError(_offline);
    }
    if (res.statusCode == 200) return json;
    throw ReviewError(json['error'] as String? ?? _offline, signedOut: res.statusCode == 401);
  }

  static Future<List<Reviewer>> reviewers() async => [
    for (final r in (await _call('reviewers'))['reviewers'] as List) Reviewer.fromJson(r),
  ];

  /// Asks to become a reviewer. The admin accepts it in the admin panel.
  static Future<void> join({
    required String name,
    required String school,
    required List<String> subjects,
    required String phone,
  }) => _call(
    'reviewers/requests',
    body: {'device': Store.instance.deviceId, 'name': name, 'school': school, 'subjects': subjects, 'phone': phone},
  );

  static final _byExam = <String, Future<Map<int, List<(String version, String name)>>>>{};

  /// Names of the teachers who approved this version of the question. Empty
  /// when nobody did or the server cannot be reached.
  static Future<List<String>> approvedBy(String examId, Question q) async {
    if (TutorService.base.isEmpty) return const [];
    try {
      final reviews = await (_byExam[examId] ??= _load(examId));
      final version = questionVersion(q);
      return [
        for (final (v, name) in reviews[q.id] ?? const <(String, String)>[])
          if (v == version) name,
      ];
    } catch (_) {
      _byExam.remove(examId); // try again next time
      return const [];
    }
  }

  static Future<Map<int, List<(String, String)>>> _load(String examId) async {
    final byQuestion = <int, List<(String, String)>>{};
    for (final r in (await _call('reviews?exam=$examId'))['reviews'] as List) {
      byQuestion.putIfAbsent(r['question'], () => []).add((r['version'], r['name']));
    }
    return byQuestion;
  }

  static Future<ReviewerSession> signIn(String code, String Function(String kind) kindLabel) async =>
      ReviewerSession.fromJson(await _call('reviewer/me', code: code), kindLabel);

  static Future<void> setConsent(String code, bool consent) =>
      _call('reviewer/consent', code: code, body: {'consent': consent});

  static Future<MyReview> submit(String code, String examId, Question q, {required bool ok, String note = ''}) async {
    final version = questionVersion(q);
    await _call(
      'reviewer/reviews',
      code: code,
      body: {'exam': examId, 'question': q.id, 'version': version, 'verdict': ok ? 'ok' : 'change', 'note': note},
    );
    _byExam.remove(examId);
    return MyReview(version, ok, note);
  }
}
