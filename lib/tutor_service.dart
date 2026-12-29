import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'store.dart';

/// Talks to the tutor worker on Cloudflare (see worker/). The Claude API key
/// lives only there; the app sends the conversation and gets a reply.
/// CI passes the worker's address with --dart-define=TUTOR_URL=...
class TutorService {
  static const base = String.fromEnvironment('TUTOR_URL');
  static const _notReady = 'المعلم الذكي غير مفعّل بعد. سيكون متاحاً قريباً إن شاء الله';

  /// False while the admin hides the tutor from the panel. The last known
  /// value is kept on the device, so the tutor does not flash up at each start.
  static final available = ValueNotifier(true);
  static const _hiddenKey = 'tutorHidden';

  static Future<void> loadAvailable() async {
    available.value = !((await SharedPreferences.getInstance()).getBool(_hiddenKey) ?? false);
  }

  static Future<void> _setAvailable(bool on) async {
    available.value = on;
    await (await SharedPreferences.getInstance()).setBool(_hiddenKey, !on);
  }

  /// Asks the server whether the tutor is hidden. Keeps the last known value
  /// when there is no answer.
  static Future<void> refreshAvailable({http.Client? client}) async {
    if (base.isEmpty && client == null) return;
    try {
      final res = await (client?.get ?? http.get)(Uri.parse('${base}status')).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return;
      if (jsonDecode(res.body) case {'tutor': final bool on}) await _setAvailable(on);
    } catch (_) {}
  }

  /// Hides the tutor as soon as the server refuses a request because of it.
  static void checkHidden(Map<String, dynamic>? body) {
    if (body?['hidden'] == true) unawaited(_setAvailable(false));
  }

  static Future<TutorReply> ask({
    required List<ChatMessage> messages,
    Subject? subject,
    TutorQuestion? question,
  }) async {
    if (base.isEmpty) throw TutorError(_notReady);
    final region = Store.instance.usesRegions ? Store.instance.region : null;
    final http.Response res;
    try {
      res = await http
          .post(
            Uri.parse('${base}chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'device': Store.instance.deviceId,
              if (subject != null) 'subject': {'id': subject.id, 'name': subject.name},
              if (region case final r?) ...{
                'region': r.name,
                if (subject != null) 'exempt': Store.instance.exemptTopics(subject.id),
              },
              if (question != null) 'question': question.toJson(),
              'messages': [for (final m in messages) m.toJson()],
            }),
          )
          .timeout(const Duration(seconds: 120));
    } catch (_) {
      throw TutorError('تعذّر الاتصال بالمعلم. تأكد من الإنترنت وحاول مجدداً');
    }
    Map<String, dynamic>? body;
    try {
      body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {}
    if (res.statusCode != 200 || body == null || body['reply'] is! String) {
      checkHidden(body);
      throw TutorError(body?['error'] as String? ?? 'المعلم غير متاح حالياً. حاول لاحقاً');
    }
    return TutorReply(
      body['reply'] as String,
      [
        for (final s in (body['sources'] as List? ?? const []))
          if (s is Map) 'كتاب ${s['title']}، ص ${s['page']}',
      ],
    );
  }

  static Future<List<Book>> books({String? subject}) async {
    if (base.isEmpty) throw TutorError(_notReady);
    final uri = Uri.parse('${base}books').replace(queryParameters: subject == null ? null : {'subject': subject});
    final res = await http.get(uri).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) throw TutorError('تعذّر تحميل قائمة الكتب');
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    return [for (final b in body['books'] as List) Book.fromJson(b)];
  }
}

class TutorError implements Exception {
  final String message;
  TutorError(this.message);
  @override
  String toString() => message;
}

class ChatMessage {
  final bool fromStudent;
  final String text;
  final List<String> sources;
  const ChatMessage(this.fromStudent, this.text, [this.sources = const []]);

  Map<String, String> toJson() => {'role': fromStudent ? 'user' : 'assistant', 'content': text};
}

class TutorReply {
  final String text;
  final List<String> sources;
  TutorReply(this.text, this.sources);
}

/// An exam question the student wants explained.
class TutorQuestion {
  final Question question;
  final int? chosen;
  final String exam;
  const TutorQuestion(this.question, this.chosen, this.exam);

  Map<String, dynamic> toJson() => question.isWritten
      ? {
          'text': question.text,
          'options': const <String>[],
          'explanation': [?question.modelAnswer, ?question.explanation].join('\n'),
          'exam': exam,
        }
      : {
        'text': question.text,
        'options': question.options,
        'answer': question.answer,
        'chosen': chosen,
        'explanation': ?question.explanation,
        'exam': exam,
      };
}

class Book {
  final String id, subject, title;
  final String? part, pdfUrl;
  final int pages;
  final bool searchable;
  Book.fromJson(Map<String, dynamic> j)
      : id = j['id'],
        subject = j['subject'],
        title = j['title'],
        part = j['part'],
        pdfUrl = j['pdf_url'],
        pages = j['pages'] ?? 0,
        searchable = j['searchable'] == true;
}
