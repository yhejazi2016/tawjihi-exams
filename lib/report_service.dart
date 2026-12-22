import 'dart:convert';

import 'package:http/http.dart' as http;

import 'store.dart';
import 'tutor_service.dart';

/// What a student can report about a question. The names are the `kind`
/// values the server accepts (see worker/src/reports.ts).
enum ReportKind {
  answer('الإجابة المعتمدة خاطئة'),
  solution('خطأ في الحل أو الشرح'),
  text('خطأ في نص السؤال أو الخيارات'),
  image('الصورة ناقصة أو غير واضحة'),
  other('خطأ آخر');

  const ReportKind(this.label);
  final String label;
}

/// Sends a report to the worker, where the admin panel lists it.
/// Returns null on success, or a message to show the student.
Future<String?> sendReport({
  required String examId,
  required int questionId,
  required ReportKind kind,
  required String note,
}) async {
  const failed = 'تعذّر إرسال البلاغ. تأكد من الإنترنت وحاول مجدداً، أو أرسله عبر واتساب.';
  if (TutorService.base.isEmpty) return failed;
  try {
    final res = await http
        .post(
          Uri.parse('${TutorService.base}reports'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'device': Store.instance.deviceId,
            'exam': examId,
            'question': questionId,
            'kind': kind.name,
            'note': note,
          }),
        )
        .timeout(const Duration(seconds: 20));
    if (res.statusCode == 200) return null;
    if (res.statusCode == 429) {
      return (jsonDecode(utf8.decode(res.bodyBytes)) as Map)['error'] as String;
    }
  } catch (_) {}
  return failed;
}
