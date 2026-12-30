import 'dart:convert';
import 'dart:typed_data';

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

/// A question a teacher wrote for their own subject, or their correction of
/// one in the app. Students see it only after the admin publishes it.
class MyQuestion {
  /// Null until the server has it.
  final int? id;
  final String subject, unit;

  /// In the format of the exam files. Its image is not here: see [hasImage].
  final Question question;
  final bool hasImage;

  /// open | published | returned
  final String status;

  /// Why the admin returned it.
  final String note;

  /// Where it was published.
  final String? exam;
  final int? number;

  /// [reviewKey] of the question this corrects, or null for a new question.
  final String? corrects;

  MyQuestion.fromJson(Map<String, dynamic> j)
    : id = j['id'],
      subject = j['subject'],
      unit = j['unit'] ?? '',
      question = Question(
        id: j['question'] ?? 0,
        type: j['type'],
        text: j['text'],
        options: List<String>.from(j['options']),
        answer: j['answer'],
        modelAnswer: j['type'] == 'written' ? j['model_answer'] : null,
        explanation: (j['explanation'] ?? '') == '' ? null : j['explanation'],
      ),
      hasImage = j['has_image'] == true,
      status = j['status'],
      note = j['note'] ?? '',
      exam = j['exam'],
      number = j['question'],
      corrects = j['edit_exam'] == null ? null : reviewKey(j['edit_exam'], j['edit_question']);

  bool get isPublished => status == 'published';
  bool get isReturned => status == 'returned';
}

/// The signed-in teacher, their earlier reviews and own questions, and what
/// students reported in their subjects.
class ReviewerSession {
  final String name, school;
  final List<String> subjects;
  bool consent;
  final Map<String, MyReview> reviews;

  /// Report notes by [reviewKey].
  final Map<String, List<String>> reports;

  /// Questions the teacher wrote, newest first.
  List<MyQuestion> questions;

  ReviewerSession.fromJson(Map<String, dynamic> j, String Function(String kind) kindLabel)
    : name = j['reviewer']['name'],
      school = j['reviewer']['school'] ?? '',
      subjects = List<String>.from(j['reviewer']['subjects']),
      consent = j['reviewer']['consent'] == true,
      reviews = {
        for (final r in j['reviews'] as List)
          reviewKey(r['exam'], r['question']): MyReview(r['version'], r['verdict'] == 'ok', r['note'] ?? ''),
      },
      reports = {},
      questions = _questions(j) {
    for (final r in j['reports'] as List) {
      final note = (r['note'] as String? ?? '').trim();
      final label = kindLabel(r['kind']);
      reports.putIfAbsent(reviewKey(r['exam'], r['question']), () => []).add(note.isEmpty ? label : '$label: $note');
    }
  }

  static List<MyQuestion> _questions(Map<String, dynamic> j) => [
    for (final q in j['questions'] as List? ?? const []) MyQuestion.fromJson(q),
  ];

  /// Keys of the questions whose correction by this teacher waits to be
  /// published. One that was returned goes back to the list to review.
  Set<String> get correcting => {
    for (final q in questions)
      if (!q.isPublished && !q.isReturned) ?q.corrects,
  };

  /// Keys of the published questions this teacher wrote.
  Set<String> get written => {
    for (final q in questions)
      if (q.corrects == null && q.exam != null && q.number != null) reviewKey(q.exam!, q.number!),
  };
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

/// Teachers' names to show under the questions of one exam, by question id.
typedef ExamCredits = ({Map<int, List<(String version, String name)>> approvals, Map<int, String> authors});

/// Talks to worker/src/reviewers.ts.
class ReviewService {
  static const _offline = 'تعذّر الاتصال بالخادم. تأكد من الإنترنت وحاول مجدداً';

  static Future<Map<String, dynamic>> call(
    String path, {
    String? code,
    Object? body,
    Duration timeout = const Duration(seconds: 20),
  }) async {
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
              .timeout(timeout);
      json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw ReviewError(_offline);
    }
    if (res.statusCode == 200) return json;
    throw ReviewError(json['error'] as String? ?? _offline, signedOut: res.statusCode == 401);
  }

  static Future<List<Reviewer>> reviewers() async => [
    for (final r in (await call('reviewers'))['reviewers'] as List) Reviewer.fromJson(r),
  ];

  /// Asks to become a reviewer. The admin accepts it in the admin panel.
  static Future<void> join({
    required String name,
    required String school,
    required List<String> subjects,
    required String phone,
  }) => call(
    'reviewers/requests',
    body: {'device': Store.instance.deviceId, 'name': name, 'school': school, 'subjects': subjects, 'phone': phone},
  );

  static final _byExam = <String, Future<ExamCredits>>{};

  /// Names of the teachers who approved this version of the question. Empty
  /// when nobody did or the server cannot be reached.
  static Future<List<String>> approvedBy(String examId, Question q) async {
    if (TutorService.base.isEmpty) return const [];
    try {
      final credits = await (_byExam[examId] ??= _load(examId));
      final version = questionVersion(q);
      return [
        for (final (v, name) in credits.approvals[q.id] ?? const <(String, String)>[])
          if (v == version) name,
      ];
    } catch (_) {
      _byExam.remove(examId); // try again next time
      return const [];
    }
  }

  /// The teacher who wrote the question, when they agreed to show their name.
  static Future<String?> authorOf(String examId, Question q) async {
    if (TutorService.base.isEmpty) return null;
    try {
      return (await (_byExam[examId] ??= _load(examId))).authors[q.id];
    } catch (_) {
      _byExam.remove(examId);
      return null;
    }
  }

  static Future<ExamCredits> _load(String examId) async {
    final json = await call('reviews?exam=$examId');
    final approvals = <int, List<(String, String)>>{};
    for (final r in json['reviews'] as List) {
      approvals.putIfAbsent(r['question'], () => []).add((r['version'], r['name']));
    }
    return (
      approvals: approvals,
      authors: {for (final a in json['authors'] as List? ?? const []) a['question'] as int: a['name'] as String},
    );
  }

  /// Sends a question the teacher wrote, or the new text of [id]. [image] is
  /// a new picture; [removeImage] drops the earlier one. [corrects] is the
  /// question in the app that this one replaces. [fromFile] marks one of many
  /// read out of the teacher's file, which do not alert the admin one by one.
  static Future<void> sendQuestion(
    String code, {
    int? id,
    PracticeItem? corrects,
    required String subject,
    required String unit,
    required Question question,
    Uint8List? image,
    bool removeImage = false,
    bool fromFile = false,
  }) => call(
    'reviewer/questions',
    code: code,
    // A picture over a slow connection takes a while.
    timeout: const Duration(seconds: 90),
    body: {
      'id': ?id,
      if (corrects != null)
        'edit': {
          'exam': corrects.exam.id,
          'question': corrects.question.id,
          'version': questionVersion(corrects.question),
        },
      'subject': subject,
      'unit': unit,
      'type': question.type,
      'text': question.text,
      if (question.isWritten) 'model_answer': question.modelAnswer else ...{
        'options': question.options,
        'answer': question.answer,
      },
      'explanation': question.explanation ?? '',
      if (fromFile) 'from_file': true,
      if (image != null) 'image': base64Encode(image) else if (removeImage) 'image': null,
    },
  );

  static Future<void> deleteQuestion(String code, int id) =>
      call('reviewer/questions/delete', code: code, body: {'id': id});

  static Future<List<MyQuestion>> myQuestions(String code) async =>
      ReviewerSession._questions(await call('reviewer/me', code: code));

  static Future<ReviewerSession> signIn(String code, String Function(String kind) kindLabel) async =>
      ReviewerSession.fromJson(await call('reviewer/me', code: code), kindLabel);

  static Future<void> setConsent(String code, bool consent) =>
      call('reviewer/consent', code: code, body: {'consent': consent});

  static Future<MyReview> submit(String code, String examId, Question q, {required bool ok, String note = ''}) async {
    final version = questionVersion(q);
    await call(
      'reviewer/reviews',
      code: code,
      body: {'exam': examId, 'question': q.id, 'version': version, 'verdict': ok ? 'ok' : 'change', 'note': note},
    );
    _byExam.remove(examId);
    return MyReview(version, ok, note);
  }
}
