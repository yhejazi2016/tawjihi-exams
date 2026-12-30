import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'review_service.dart';
import 'tutor_service.dart';

/// Limits of worker/src/extract.ts, checked here first so that nobody waits
/// for an upload that will be refused.
const maxExtractBytes = 6000000;
const maxExtractPhotos = 5;

/// A question read out of the teacher's file, until they check and send it.
class DraftQuestion {
  final String subject;

  /// Its answer is -1 when the teacher has to choose it.
  final Question question;

  /// It cannot be solved without a drawing, which the teacher attaches.
  final bool figure;

  /// The answer was in the file. Otherwise the AI worked it out.
  final bool fromFile;

  /// The AI was not certain of the text or the answer.
  final bool unsure;

  DraftQuestion.fromJson(this.subject, Map<String, dynamic> j)
    : question = Question(
        id: 0,
        type: j['type'],
        text: j['text'],
        options: List<String>.from(j['options']),
        answer: j['answer'] ?? -1,
        modelAnswer: j['type'] == 'written' ? j['model_answer'] : null,
        explanation: (j['explanation'] ?? '') == '' ? null : j['explanation'],
        unit: (j['unit'] ?? '') == '' ? null : j['unit'],
      ),
      figure = j['figure'] == true,
      fromFile = j['from_file'] == true,
      unsure = j['unsure'] == true;

  Map<String, dynamic> toJson() => {
    'subject': subject,
    'type': question.type,
    'text': question.text,
    'options': question.options,
    'answer': question.answer < 0 ? null : question.answer,
    'model_answer': question.modelAnswer ?? '',
    'explanation': question.explanation ?? '',
    'unit': question.unit ?? '',
    'figure': figure,
    'from_file': fromFile,
    'unsure': unsure,
  };

  /// What the teacher has to add before it can be sent, or null.
  String? missing({required bool hasUnits}) {
    final q = question;
    if (figure) return 'يعتمد السؤال على رسم في ملفك. أرفق صورته';
    if (hasUnits && q.unit == null) return 'اختر وحدة السؤال';
    if (q.isWritten) return (q.modelAnswer ?? '').isEmpty ? 'اكتب الحل النموذجي' : null;
    if (q.options.length < 2 || q.options.toSet().length < q.options.length) return 'أكمل خيارات السؤال';
    return q.answer < 0 ? 'حدد الإجابة الصحيحة' : null;
  }
}

/// Questions waiting for the teacher's check, kept on the device because
/// reading the file again would cost again. Each teacher's code has its own.
class DraftStore {
  static const _key = 'questionDrafts';

  /// The code itself stays only where the teacher signs in.
  static String _owner(String code) => sha256.convert(utf8.encode('drafts|$code')).toString().substring(0, 16);

  static Future<List<DraftQuestion>> load(String code) async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null) return [];
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      if (j['owner'] != _owner(code)) return [];
      return [for (final d in j['drafts'] as List) DraftQuestion.fromJson(d['subject'], d)];
    } catch (_) {
      return [];
    }
  }

  static Future<void> save(String code, List<DraftQuestion> drafts) async {
    final p = await SharedPreferences.getInstance();
    if (drafts.isEmpty) {
      await p.remove(_key);
    } else {
      await p.setString(_key, jsonEncode({'owner': _owner(code), 'drafts': drafts}));
    }
  }
}

typedef Extracted = ({List<DraftQuestion> questions, bool more});

/// Sends one PDF, or a few photos, to be read. [from] and [to] are pages of
/// the PDF, or null for all of it.
Future<Extracted> extractQuestions(
  String code, {
  required String subject,
  required String subjectName,
  required List<String> units,
  required List<Uint8List> files,
  int? from,
  int? to,
  http.Client? client,
  String base = TutorService.base,
}) async {
  if (base.isEmpty) throw ReviewError('قراءة الملفات غير مفعّلة بعد');
  if (files.fold(0, (n, f) => n + f.length) > maxExtractBytes) {
    throw ReviewError('الملف كبير. اختر ملفاً أصغر، أو صوّر الصفحات التي تريدها');
  }
  final request = http.MultipartRequest('POST', Uri.parse('${base}reviewer/extract'))
    ..headers['Authorization'] = 'Bearer $code'
    ..fields.addAll({
      'subject': subject,
      'name': subjectName,
      'units': jsonEncode(units),
      if (from != null && to != null) ...{'from': '$from', 'to': '$to'},
    });
  for (final f in files) {
    request.files.add(http.MultipartFile.fromBytes('file', f, filename: 'file'));
  }
  final c = client ?? http.Client();
  final http.Response res;
  final Map<String, dynamic> json;
  try {
    res = await http.Response.fromStream(await c.send(request)).timeout(const Duration(minutes: 6));
    json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  } catch (_) {
    throw ReviewError('انقطع الاتصال قبل أن تكتمل قراءة الملف. تأكد من الإنترنت وحاول مجدداً');
  } finally {
    if (client == null) c.close();
  }
  if (res.statusCode != 200) {
    throw ReviewError(json['error'] as String? ?? 'تعذّرت قراءة الملف الآن. حاول بعد قليل', signedOut: res.statusCode == 401);
  }
  return (
    questions: [for (final q in json['questions'] as List) DraftQuestion.fromJson(subject, q)],
    more: json['more'] == true,
  );
}
