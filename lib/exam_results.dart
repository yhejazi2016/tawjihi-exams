import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'custom_exam.dart';
import 'models.dart';
import 'review_service.dart';
import 'tutor_service.dart';

/// How far a student's result has got on its way to their teacher.
enum ReportState {
  /// Named, but the exam is not handed in yet.
  solving,

  /// On the device until the server takes it.
  waiting,
  sent,

  /// The teacher already has an earlier attempt from this device.
  earlier,

  /// The teacher stopped the exam, or the server cannot accept the result.
  refused,
}

/// The student's name as their teacher will see it, tidied, or null when it
/// cannot be one. worker/src/exam_results.ts applies the same rule.
String? studentName(String input) {
  final name = input.replaceAll(RegExp(r'[\p{Cc}\p{Cf}]', unicode: true), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  return name.length <= 60 && RegExp(r'\p{L}', unicode: true).allMatches(name).length >= 2 ? name : null;
}

/// Sends a student's first result in a teacher's exam to that teacher: the
/// name they typed, their section and the score, never the answers. An exam whose name was
/// not asked for, such as one solved before this existed, is never sent.
/// Kept on the device while offline. Not part of the backup file, which may
/// pass through other apps.
class ExamReports extends ChangeNotifier {
  ExamReports(this._p, this._device, {this.base = TutorService.base, http.Client? client}) : _client = client ?? http.Client() {
    final saved = _p.getString(_key);
    if (saved != null) {
      (jsonDecode(saved) as Map<String, dynamic>).forEach((id, v) => _reports[id] = Map<String, dynamic>.from(v));
    }
  }

  final SharedPreferences _p;
  final String _device;
  final String base;
  final http.Client _client;
  bool _sending = false;

  static const _key = 'examReports', _nameKey = 'studentName', _sectionKey = 'studentSection';

  /// By exam id: {name, section?, state, result?}.
  final _reports = <String, Map<String, dynamic>>{};

  /// The name typed last, to offer again.
  String get lastName => _p.getString(_nameKey) ?? '';

  /// The section chosen last, to offer again where the exam has it.
  String get lastSection => _p.getString(_sectionKey) ?? '';

  ReportState? stateOf(String examId) {
    final state = _reports[examId]?['state'];
    return state == null ? null : ReportState.values.byName(state);
  }

  String? nameFor(String examId) => _reports[examId]?['name'];

  /// Whether [a] is the attempt that goes to the teacher.
  bool isReported(Attempt a) => _reports[a.examId]?['result']?['attempt'] == a.finishedAt.millisecondsSinceEpoch;

  /// [section] is null when the exam has none, and empty when the student's
  /// own is not among them.
  Future<void> setName(String examId, String name, {String? section}) async {
    _reports[examId] = {'name': name, 'section': ?section, 'state': ReportState.solving.name};
    await _p.setString(_nameKey, name);
    if (section != null && section.isNotEmpty) await _p.setString(_sectionKey, section);
    await _save();
  }

  /// Called when an attempt is handed in, and again after each written answer
  /// the student marks. Later attempts change nothing.
  Future<void> report(Exam exam, Attempt a) async {
    final r = _reports[exam.id];
    if (r == null || (r['result'] != null && !isReported(a))) return;
    final score = {false: [0, 0], true: [0, 0]};
    for (final (i, q) in exam.questions.indexed) {
      final s = score[q.isWritten]!;
      s[1]++;
      if (a.answers[i] == q.answer) s[0]++;
    }
    r['result'] = {
      'attempt': a.finishedAt.millisecondsSinceEpoch,
      'mcq_correct': score[false]![0],
      'mcq_total': score[false]![1],
      'written_correct': score[true]![0],
      'written_total': score[true]![1],
      'pending': a.pending,
    };
    r['state'] = ReportState.waiting.name;
    await _save();
    // Not awaited: the student should never wait for this.
    send().ignore();
  }

  Future<void> send() async {
    if (base.isEmpty || _sending) return;
    _sending = true;
    try {
      final tried = <String>{};
      while (true) {
        final id = _reports.keys
            .where((k) => _reports[k]!['state'] == ReportState.waiting.name && !tried.contains(k))
            .firstOrNull;
        if (id == null) return;
        final r = _reports[id]!;
        final result = r['result'];
        final res = await _client
            .post(
              Uri.parse('${base}exams/results'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'device': _device,
                'code': id.substring(CustomExam.teacherPrefix.length),
                'name': r['name'],
                'section': ?r['section'],
                ...result,
              }),
            )
            .timeout(const Duration(seconds: 20));
        // Marked again meanwhile: the new score goes next.
        if (!identical(result, r['result'])) continue;
        switch (res.statusCode) {
          case 200:
            r['state'] = (jsonDecode(res.body)['recorded'] == true ? ReportState.sent : ReportState.earlier).name;
          case 400 || 410:
            r['state'] = ReportState.refused.name;
          default:
            tried.add(id); // the server is busy, or older than this app
        }
        await _save();
      }
    } catch (_) {
      // Offline: they stay for next time.
    } finally {
      _sending = false;
    }
  }

  /// The student removed the exam. A result not sent yet still goes out.
  Future<void> forget(String examId) async {
    if (stateOf(examId) == ReportState.waiting || _reports.remove(examId) == null) return;
    await _save();
  }

  Future<void> _save() async {
    await _p.setString(_key, jsonEncode(_reports));
    notifyListeners();
  }
}

/// One student's result as the teacher sees it.
class ExamResult {
  final int id;
  final String name;

  /// Empty when the exam has no sections, or the student did not find theirs.
  final String section;
  final int mcqCorrect, mcqTotal, writtenCorrect, writtenTotal;

  /// Written answers the student has not marked yet; left out of the score.
  final int pending;
  final DateTime created;

  ExamResult.fromJson(Map<String, dynamic> j)
    : id = j['id'],
      name = j['name'],
      section = j['section'] ?? '',
      mcqCorrect = j['mcq_correct'],
      mcqTotal = j['mcq_total'],
      writtenCorrect = j['written_correct'],
      writtenTotal = j['written_total'],
      pending = j['pending'],
      created = DateTime.parse(j['created']).toLocal();

  int get correct => mcqCorrect + writtenCorrect;
  int get graded => mcqTotal + writtenTotal - pending;
  double? get percent => graded == 0 ? null : correct * 100 / graded;

  static Future<List<ExamResult>> of(String teacher, String code) async => [
    for (final r in (await ReviewService.call('reviewer/exams/results?code=$code', code: teacher))['results'] as List)
      ExamResult.fromJson(r),
  ];

  static Future<void> move(String teacher, int id, String section) =>
      ReviewService.call('reviewer/exams/results/move', code: teacher, body: {'id': id, 'section': section});

  static Future<void> delete(String teacher, int id) =>
      ReviewService.call('reviewer/exams/results/delete', code: teacher, body: {'id': id});
}
