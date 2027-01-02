import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'answer_stats.dart';
import 'backup.dart';
import 'custom_exam.dart';
import 'daily_goal.dart';
import 'exam_results.dart';
import 'mindmap.dart';
import 'models.dart';
import 'regions.dart';

/// Everything the app keeps on the device: the student's branch,
/// favourite exams, finished attempts, and an attempt in progress. What a
/// student would miss on a new phone also belongs in [Backup].
class Store extends ChangeNotifier {
  Store._();
  static final Store instance = Store._();

  late SharedPreferences _p;
  String? branch;

  /// Null until the student says where they study.
  Region? region;

  /// Loaded with the catalog; empty until then, and while none is confirmed.
  Exemptions exemptions = Exemptions.none;

  void setExemptions(Exemptions e) {
    exemptions = e;
    notifyListeners();
  }

  /// The region only matters once some topic is exempt.
  bool get usesRegions => !exemptions.isEmpty;

  /// The subjects of the student's branch, without those hidden in Gaza.
  List<Subject> subjectsOf(Catalog catalog) => [
    for (final s in catalog.subjects)
      if (s.branches.contains(branch) && !(region == Region.gaza && exemptions.hiddenSubjects.contains(s.id))) s,
  ];

  /// Whether this student is not examined in the question.
  bool isExempt(String key) => region == Region.gaza && exemptions.covers(key, branch: branch);

  /// Whether the student is exempt from a whole topic of `data/regions.json`.
  bool isExemptTopic(String? id) {
    final t = exemptions.topics[id];
    return region == Region.gaza && t != null && !t.exceptBranches.contains(branch);
  }

  /// Titles of the topics of a subject this student is exempt from.
  List<String> exemptTopics(String subjectId) => [
    if (region == Region.gaza)
      for (final t in exemptions.of(subjectId, branch: branch)) t.title,
  ];

  /// Whether the question is extra for this student: its grammar has no lesson
  /// in the Gaza packet, only worksheet exercises.
  bool isExtra(String key) =>
      region == Region.gaza && exemptions.extraTopics.containsKey(exemptions.extraQuestions[key]);

  /// Whether every question of an exam is extra.
  bool isExtraExam(ExamSummary e) =>
      e.count > 0 && [for (var i = 0; i < e.count; i++) questionKey(e.id, i)].every(isExtra);

  /// Titles of the extra topics of a subject.
  List<String> extraTopics(String subjectId) => [
    if (region == Region.gaza)
      for (final t in exemptions.extraTopics.values)
        if (t.subjectId == subjectId) t.title,
  ];

  /// Advice for this student in a subject.
  List<String> regionNotes(String subjectId) => [
    if (region == Region.gaza)
      for (final n in exemptions.notes)
        if (n.subjectId == subjectId && n.branches.contains(branch)) n.text,
  ];

  Future<void> setRegion(Region r) async {
    region = r;
    await _p.setString('region', r.name);
    notifyListeners();
  }

  List<String> favorites = [];
  List<Attempt> attempts = [];

  /// Exams the student put together, newest first.
  List<CustomExam> customExams = [];

  /// Per-question record keyed by [questionKey]; feeds the mistakes
  /// notebook and the mastery map.
  Map<String, QuestionStat> stats = {};

  /// Ids of the exams in the catalog, once it has loaded. Answers to an exam
  /// that was taken down stay on the device, but no longer ask for revision.
  Set<String>? _published;

  void setPublished(Set<String> examIds) {
    if (setEquals(_published, examIds)) return;
    _published = examIds;
    notifyListeners();
  }

  bool _isPublished(String key) => _published?.contains(key.split('#').first) ?? true;

  /// Questions to answer each day, and the days-in-a-row counter.
  DailyGoal dailyGoal = DailyGoal();

  /// True until attempts made before [stats] existed have been replayed.
  bool needsBackfill = false;

  /// First answers waiting to be counted, with no name or id, in the totals
  /// of most-missed questions.
  late AnswerQueue answerQueue;

  /// Results in teachers' exams, on their way to the teacher.
  late ExamReports examReports;

  /// Random id that lets the tutor server count daily questions per device.
  late String deviceId;

  /// Private code of a reviewing teacher, or empty.
  String reviewerCode = '';

  /// The teacher agreed to the terms for sending questions.
  bool teacherTerms = false;

  Future<void> init() async {
    _p = await SharedPreferences.getInstance();
    answerQueue = AnswerQueue(_p);
    branch = _p.getString('branch');
    region = Region.of(_p.getString('region'));
    favorites = _p.getStringList('favorites') ?? [];
    reviewerCode = _p.getString('reviewerCode') ?? '';
    teacherTerms = _p.getBool('teacherTerms') ?? false;
    deviceId = _p.getString('deviceId') ?? '';
    if (deviceId.isEmpty) {
      final r = Random.secure();
      deviceId = List.generate(24, (_) => 'abcdefghijklmnopqrstuvwxyz0123456789'[r.nextInt(36)]).join();
      await _p.setString('deviceId', deviceId);
    }
    examReports = ExamReports(_p, deviceId);
    final goal = _p.getString('dailyGoal');
    dailyGoal = goal == null ? DailyGoal() : DailyGoal.fromJson(jsonDecode(goal));
    attempts = [
      for (final s in _p.getStringList('attempts') ?? const <String>[])
        Attempt.fromJson(jsonDecode(s)),
    ];
    customExams = [
      for (final s in _p.getStringList('customExams') ?? const <String>[])
        CustomExam.fromJson(jsonDecode(s)),
    ];
    final raw = _p.getString('stats');
    needsBackfill = raw == null && attempts.isNotEmpty;
    if (raw != null) {
      stats = (jsonDecode(raw) as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, QuestionStat.fromJson(v as Map<String, dynamic>)));
    }
  }

  void _record(String key, String subjectId, String? unit, bool correct) {
    final s = stats.putIfAbsent(key, () => QuestionStat(subjectId: subjectId, unit: unit, last: DateTime.now()));
    if (correct) {
      s.correct++;
      s.streak++;
    } else {
      s.wrong++;
      s.streak = 0;
    }
    s.lastCorrect = correct;
    s.last = DateTime.now();
  }

  Future<void> _saveStats() =>
      _p.setString('stats', jsonEncode(stats.map((k, v) => MapEntry(k, v.toJson()))));

  Future<void> _saveDailyGoal() => _p.setString('dailyGoal', jsonEncode(dailyGoal.toJson()));

  Future<void> setDailyTarget(int questions) async {
    dailyGoal.setTarget(questions, DateTime.now());
    await _saveDailyGoal();
    notifyListeners();
  }

  /// Records one answer given in practice mode.
  Future<void> recordAnswer(PracticeItem item, bool correct) async {
    if (!stats.containsKey(item.key)) await answerQueue.add([(item.exam.id, item.question.id, correct)]);
    _record(item.key, item.exam.subjectId, item.question.unit, correct);
    dailyGoal.add(1, DateTime.now());
    await _saveDailyGoal();
    await _saveStats();
    notifyListeners();
  }

  /// Records every answered question of a submitted exam. Skipped questions
  /// are left out: the student may simply have run out of time.
  Future<void> recordExam(Exam exam, Map<int, int> answers) async {
    answers.forEach((i, chosen) {
      if (i >= exam.questions.length) return;
      final q = exam.questions[i];
      _record(exam.keyOf(i), exam.subjectId, q.unit, chosen == q.answer);
    });
    await _saveStats();
    notifyListeners();
  }

  /// Renames the units kept with the student's answers when the exam file
  /// has since moved its questions to other units.
  Future<void> syncUnits(Exam exam) async {
    var changed = false;
    for (var i = 0; i < exam.questions.length; i++) {
      final s = stats[questionKey(exam.id, i)];
      if (s == null || s.unit == exam.questions[i].unit) continue;
      s.unit = exam.questions[i].unit;
      changed = true;
    }
    if (!changed) return;
    await _saveStats();
    notifyListeners();
  }

  /// Keys of the questions still in the mistakes notebook, newest mistake first.
  /// Those the student is exempt from wait outside it.
  List<String> notebook({String? subjectId}) {
    final keys = [
      for (final e in stats.entries)
        if (e.value.inNotebook && _isPublished(e.key) && !isExempt(e.key) && (subjectId == null || e.value.subjectId == subjectId)) e.key,
    ];
    keys.sort((a, b) => stats[b]!.last.compareTo(stats[a]!.last));
    return keys;
  }

  /// Removes a question from the notebook by hand ("I've got it now").
  Future<void> dismissMistake(String key) async {
    final s = stats[key];
    if (s == null) return;
    s.streak = QuestionStat.masteredStreak;
    await _saveStats();
    notifyListeners();
  }

  Future<void> setBranch(String id) async {
    branch = id;
    await _p.setString('branch', id);
    notifyListeners();
  }

  Future<void> setReviewerCode(String code) async {
    // Another teacher on this device agrees for themselves.
    if (code != reviewerCode) await setTeacherTerms(false);
    reviewerCode = code;
    await _p.setString('reviewerCode', code);
  }

  Future<void> setTeacherTerms(bool agreed) async {
    teacherTerms = agreed;
    await _p.setBool('teacherTerms', agreed);
  }

  bool isFavorite(String examId) => favorites.contains(examId);

  Future<void> toggleFavorite(String examId) async {
    isFavorite(examId) ? favorites.remove(examId) : favorites.insert(0, examId);
    await _p.setStringList('favorites', favorites);
    notifyListeners();
  }

  Future<void> addAttempt(Attempt a, {Exam? exam}) async {
    attempts.insert(0, a);
    if (exam != null) {
      final first = [
        for (final MapEntry(key: i, value: chosen) in a.answers.entries)
          if (i < exam.questions.length && !stats.containsKey(exam.keyOf(i)))
            (exam.examIdOf(i), exam.questions[i].id, chosen == exam.questions[i].answer),
      ];
      await answerQueue.add(first, sendNow: true);
      await recordExam(exam, a.answers);
    }
    await _p.setStringList('attempts', [for (final x in attempts) jsonEncode(x.toJson())]);
    if (exam != null) await examReports.report(exam, a);
    notifyListeners();
  }

  /// Records the student's own mark for a written question of a finished exam.
  /// [undo] holds the question's record from before its first mark, so that a
  /// student who changes the mark on the same screen is not counted twice.
  Future<void> markWritten(Exam exam, Attempt a, int i, bool right, Map<int, QuestionStat?> undo) async {
    final q = exam.questions[i];
    final mark = right ? q.answer : 1 - q.answer;
    final previous = a.answers[i];
    if (previous == mark) return;
    final key = exam.keyOf(i);
    final first = !stats.containsKey(key);
    if (undo.containsKey(i)) {
      final before = undo[i];
      before == null ? stats.remove(key) : stats[key] = QuestionStat.fromJson(before.toJson());
    } else {
      final before = stats[key];
      undo[i] = before == null ? null : QuestionStat.fromJson(before.toJson());
    }
    if (previous == q.answer) a.correct--;
    if (right) a.correct++;
    a.answers[i] = mark;
    _record(key, exam.subjectId, q.unit, right);
    // Everything above is done at once; only saving is waited for.
    if (first) await answerQueue.add([(exam.examIdOf(i), q.id, right)]);
    await _p.setStringList('attempts', [for (final x in attempts) jsonEncode(x.toJson())]);
    await _saveStats();
    await examReports.report(exam, a);
    notifyListeners();
  }

  /// Exams solved most recently, newest first, without repeats.
  List<String> get recentExamIds {
    final seen = <String>{};
    return [for (final a in attempts) if (seen.add(a.examId)) a.examId];
  }

  /// Leaves out attempts whose written answers are not all marked yet.
  Attempt? bestFor(String examId) {
    Attempt? best;
    for (final a in attempts) {
      if (a.examId == examId && a.pending == 0 && (best == null || a.correct > best.correct)) best = a;
    }
    return best;
  }

  CustomExam? customExam(String id) {
    for (final c in customExams) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Whether the student got this exam from their teacher and has not handed
  /// it in yet. Until then practice mode, which shows the solutions, is closed.
  bool awaitsFirstAttempt(String examId) =>
      examId.startsWith(CustomExam.teacherPrefix) && !attempts.any((a) => a.examId == examId);

  /// Whether to ask for the student's name: the teacher gets the first
  /// attempt only, and nothing solved before the student was told of it.
  bool needsStudentName(String examId) =>
      awaitsFirstAttempt(examId) && examReports.nameFor(examId) == null;

  /// A teacher's exam opened again keeps its place and its attempts.
  Future<void> addCustomExam(CustomExam exam) async {
    if (customExam(exam.id) != null) return;
    customExams.insert(0, exam);
    await _saveCustomExams();
  }

  /// Its attempts leave the history with it; what was learnt about each
  /// question stays.
  Future<void> removeCustomExam(String id) async {
    customExams.removeWhere((c) => c.id == id);
    attempts.removeWhere((a) => a.examId == id);
    favorites.remove(id);
    await clearProgress(id);
    await examReports.forget(id);
    await _p.setStringList('attempts', [for (final x in attempts) jsonEncode(x.toJson())]);
    await _p.setStringList('favorites', favorites);
    await _saveCustomExams();
  }

  Future<void> _saveCustomExams() async {
    await _p.setStringList('customExams', [for (final c in customExams) jsonEncode(c.toJson())]);
    notifyListeners();
  }

  // ---- attempt in progress (survives closing the app) ----

  Map<String, dynamic>? progress(String examId) {
    final s = _p.getString('$_progressPrefix$examId');
    return s == null ? null : jsonDecode(s) as Map<String, dynamic>;
  }

  /// Exam answers count towards the daily goal here, as they are given, so
  /// that a long exam solved over several days counts on each of them.
  /// Changing an answer, or erasing it and answering again, does not count
  /// again.
  Future<void> saveProgress(String examId, Map<int, int> answers, Set<int> flagged, int remaining,
      {Map<int, String> written = const {}}) async {
    final before = progress(examId);
    final counted = {
      ...?(before?['counted'] as List?)?.cast<int>(),
      for (final k in (before?['answers'] as Map? ?? const {}).keys) int.parse(k),
    };
    final added = [...answers.keys, ...written.keys].where(counted.add).length;
    final saved = _p.setString(
      '$_progressPrefix$examId',
      jsonEncode({
        'answers': answers.map((k, v) => MapEntry('$k', v)),
        if (written.isNotEmpty) 'written': written.map((k, v) => MapEntry('$k', v)),
        'flagged': flagged.toList(),
        'remaining': remaining,
        'counted': counted.toList(),
      }),
    );
    if (added > 0) {
      dailyGoal.add(added, DateTime.now());
      await _saveDailyGoal();
      notifyListeners();
    }
    await saved;
  }

  Future<void> clearProgress(String examId) => _p.remove('$_progressPrefix$examId');

  // ---- backup file ----

  static const _progressPrefix = 'progress:';

  Backup backup({required List<MindMap> mindMaps}) => Backup(
    created: DateTime.now(),
    branch: branch,
    region: region?.name,
    favorites: favorites,
    attempts: attempts,
    customExams: customExams,
    stats: stats,
    dailyGoal: dailyGoal,
    mindMaps: mindMaps,
    progress: {
      for (final k in _p.getKeys())
        if (k.startsWith(_progressPrefix)) k.substring(_progressPrefix.length): ?progress(k.substring(_progressPrefix.length)),
    },
  );

  /// Adds a backup to the record here. Restoring the same file twice, or one
  /// made on this device, changes nothing. Restored answers were counted in
  /// the most-missed totals when they were given, so they are not queued.
  Future<void> restore(Backup b) async {
    branch ??= b.branch;
    region ??= Region.of(b.region);
    favorites = {...favorites, ...b.favorites}.toList();

    // An unfinished exam stays closed if it was handed in here since.
    final unfinished = {
      for (final MapEntry(key: id, :value) in b.progress.entries)
        if (progress(id) == null && !attempts.any((a) => a.examId == id && a.finishedAt.isAfter(b.created))) id: value,
    };

    String sitting(Attempt a) => '${a.examId} ${a.finishedAt.toIso8601String()}';
    final sittings = {for (final a in attempts) sitting(a): a};
    for (final a in b.attempts) {
      final ours = sittings[sitting(a)];
      // Of the same attempt, keep the one with more written answers marked.
      if (ours == null || a.pending < ours.pending) sittings[sitting(a)] = a;
    }
    attempts = [...sittings.values]
      ..sort((x, y) => y.finishedAt.compareTo(x.finishedAt));

    final ids = {for (final c in customExams) c.id};
    customExams = [...customExams, for (final c in b.customExams) if (ids.add(c.id)) c]
      ..sort((x, y) => y.created.compareTo(x.created));

    // Both sides may hold the same answers, so counts cannot be added up:
    // the record of a question that was used last wins.
    b.stats.forEach((k, theirs) {
      final ours = stats[k];
      if (ours == null || theirs.last.isAfter(ours.last)) stats[k] = theirs;
    });
    needsBackfill = stats.isEmpty && attempts.isNotEmpty;
    dailyGoal.merge(b.dailyGoal, DateTime.now());

    if (branch != null) await _p.setString('branch', branch!);
    if (region != null) await _p.setString('region', region!.name);
    await _p.setStringList('favorites', favorites);
    await _p.setStringList('attempts', [for (final a in attempts) jsonEncode(a.toJson())]);
    for (final MapEntry(key: id, :value) in unfinished.entries) {
      await _p.setString('$_progressPrefix$id', jsonEncode(value));
    }
    if (!needsBackfill) await _saveStats();
    await _saveDailyGoal();
    await _saveCustomExams();
  }
}
