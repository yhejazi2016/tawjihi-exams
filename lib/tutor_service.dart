import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';
import 'store.dart';

/// Talks to the tutor worker on Cloudflare (see worker/). The Claude API key
/// lives only there; the app sends the conversation and gets a reply.
/// CI passes the worker's address with --dart-define=TUTOR_URL=...
class TutorService {
  static const base = String.fromEnvironment('TUTOR_URL');
  static const _notReady = 'المعلم الذكي غير مفعّل بعد. سيكون متاحاً قريباً إن شاء الله';

  static Future<TutorReply> ask({
    required List<ChatMessage> messages,
    Subject? subject,
    TutorQuestion? question,
  }) async {
    if (base.isEmpty) throw TutorError(_notReady);
    final http.Response res;
    try {
      res = await http
          .post(
            Uri.parse('${base}chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'device': Store.instance.deviceId,
              if (subject != null) 'subject': {'id': subject.id, 'name': subject.name},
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
