import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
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

/// Pages of a PDF read in one go; the teacher picks others for the next.
const maxExtractPages = 20;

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

  /// What it asks the teacher to check, when it says.
  final String doubt;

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
      unsure = j['unsure'] == true,
      doubt = j['doubt'] ?? '';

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
    'doubt': doubt,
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

/// What came out of one part of the file.
typedef Extracted = ({List<DraftQuestion> questions, bool more, int pages, bool long});

class ExtractError extends ReviewError {
  /// The other parts would be refused too.
  final bool stops;
  ExtractError(super.message, {super.signedOut, this.stops = false});
}

/// Sends one PDF, or a few photos, to be read. [from] and [to] are pages of
/// the PDF, or null for photos.
Future<Extracted> extractPart(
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
  if (base.isEmpty) throw ExtractError('قراءة الملفات غير مفعّلة بعد', stops: true);
  if (files.fold(0, (n, f) => n + f.length) > maxExtractBytes) {
    throw ExtractError('الملف كبير. اختر ملفاً أصغر، أو صوّر الصفحات التي تريدها', stops: true);
  }
  final request = http.MultipartRequest('POST', Uri.parse('${base}reviewer/extract'))
    ..headers['Authorization'] = 'Bearer $code'
    ..fields.addAll({
      'subject': subject,
      'name': subjectName,
      'units': jsonEncode(units),
      'parts': '1',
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
    throw ExtractError('انقطع الاتصال قبل أن تكتمل القراءة. تأكد من الإنترنت وحاول مجدداً');
  } finally {
    if (client == null) c.close();
  }
  if (res.statusCode != 200) {
    throw ExtractError(
      json['error'] as String? ?? 'تعذّرت القراءة الآن. حاول بعد قليل',
      signedOut: res.statusCode == 401,
      stops: const {400, 401, 403, 413, 415, 429}.contains(res.statusCode),
    );
  }
  return (
    questions: [for (final q in json['questions'] as List) DraftQuestion.fromJson(subject, q)],
    more: json['more'] == true,
    pages: json['pages'] as int? ?? 0,
    long: json['long'] == true,
  );
}

/// Pages written plainly in the PDF. Many files pack them, and then it is 0.
int plainPageCount(Uint8List pdf) => RegExp(r'/Type\s*/Page(?![a-zA-Z])').allMatches(latin1.decode(pdf)).length;

/// Pages [from] to [to] of the PDF, or photos counted the same way.
typedef PageRange = ({int from, int to});
typedef ReadPart = Future<Extracted> Function(PageRange range);

/// Reads a whole file two pages at a time: solving many questions at once
/// uses up the room for one answer. [found] gets everything read so far, in
/// the order of the file, each time a part arrives; its `pages` is 0 until the
/// length is known. Returns what the teacher
/// should know about the rest, or null when all was read.
///
/// [last] is null for a PDF whose length only the first part tells.
Future<String?> readInParts(
  ReadPart read, {
  int first = 1,
  int? last,
  int knownPages = 0,
  required Future<void> Function(List<DraftQuestion> questions, int donePages, int pages) found,
}) async {
  final results = <int, List<DraftQuestion>>{}; // by first page
  final failed = <PageRange>[], crowded = <PageRange>[];
  ExtractError? error;
  var stopped = false, done = 0, total = 0;

  Future<int> part(PageRange r) async {
    if (stopped) {
      failed.add(r);
      return 0;
    }
    Extracted? e;
    for (var attempt = 0; e == null; attempt++) {
      try {
        e = await read(r);
      } on ExtractError catch (x) {
        if (!x.stops && attempt == 0) continue;
        error = x;
        stopped = stopped || x.stops;
        failed.add(r);
        return 0;
      }
    }
    if (e.long && r.to > r.from) {
      await part((from: r.from, to: r.from));
      await part((from: r.from + 1, to: r.to));
      return 0;
    }
    if (e.more) crowded.add(r);
    results[r.from] = e.questions;
    done += r.to - r.from + 1;
    final order = results.keys.toList()..sort();
    await found([for (final k in order) ...results[k]!], done, total);
    return e.pages;
  }

  final opening = (from: first, to: math.min(first + 1, last ?? first + 1));
  final counted = math.max(await part(opening), knownPages);
  // A page beyond the end only comes back empty.
  final end = counted == 0 ? last ?? opening.to : math.min(last ?? counted, counted);
  final stop = math.min(end, first + maxExtractPages - 1);
  total = stop - first + 1;
  final waiting = [for (var p = opening.to + 1; p <= stop; p += 2) (from: p, to: math.min(p + 1, stop))];
  // A few at a time: quick enough, and light on a slow connection.
  Future<void> worker() async {
    while (waiting.isNotEmpty) {
      await part(waiting.removeAt(0));
    }
  }

  await Future.wait([worker(), worker(), worker()]);

  if (results.values.every((q) => q.isEmpty)) {
    throw error ?? ExtractError('لم أجد أسئلة في هذه الصفحات. جرّب صفحات أخرى أو صوراً أوضح');
  }
  String names(List<PageRange> ranges) => (ranges..sort((a, b) => a.from.compareTo(b.from)))
      .map((r) => r.from == r.to ? '${r.from}' : '${r.from}-${r.to}')
      .join('، ');
  final notes = [
    if (failed.isNotEmpty) 'لم تُقرأ الصفحات ${names(failed)}: ${error!.message}.',
    if (crowded.isNotEmpty) 'في الصفحات ${names(crowded)} أسئلة أخرى لم تُقرأ.',
    if (end > stop) 'قُرئت الصفحات حتى $stop. اختر الملف مرة أخرى وابدأ من صفحة ${stop + 1}.',
  ];
  return notes.isEmpty ? null : notes.join('\n');
}
