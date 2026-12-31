import 'dart:math';

import 'custom_exam.dart';
import 'models.dart';

/// The 2027 exam as reported for Gaza: 40 multiple choice questions with four
/// options, answered by shading circles on a separate sheet. Reported by a
/// news site quoting a ministry circular, so the app calls it unofficial:
/// https://www.motqdmon.com/2026/12/493.html
const bubbleCount = 40, bubbleOptions = 4;

const _twoHours = {'arabic', 'english', 'math', 'mathlit', 'physics', 'chemistry', 'biology'};

int bubbleMinutes(String subjectId) => _twoHours.contains(subjectId) ? 120 : 90;

/// One sitting of a subject: its name when there are several, and the units
/// it covers (empty for all of them).
typedef BubbleSession = ({String name, Set<String> units});

/// Science math is the only subject held in two sittings.
List<BubbleSession> bubbleSessions(String subjectId) => subjectId == 'math'
    ? const [
        (name: 'الجلسة الأولى: التفاضل', units: {'حساب التفاضل', 'تطبيقات التفاضل'}),
        (
          name: 'الجلسة الثانية: المصفوفات والتكامل',
          units: {'المصفوفات والمحددات', 'التكامل غير المحدود وتطبيقاته', 'التكامل المحدود وتطبيقاته'},
        ),
      ]
    : const [(name: '', units: {})];

/// A part of the paper with a fixed number of questions.
typedef _Part = ({Set<String> units, int count, Set<int> options});

const _reading = {'المطالعة', 'القرآن الكريم', 'الحديث الشريف', 'المسرحية', 'القصة والرواية'};

List<_Part> _parts(String subjectId, String? branch) => switch ((subjectId, branch)) {
  // Past papers have grammar with two options only, so it comes from the
  // practice sets written for the app. Their vocabulary has five options, cut
  // to four by [fitToSheet].
  ('english', _) => const [
    (units: {'Reading'}, count: 10, options: {4}),
    (units: {'Vocabulary'}, count: 10, options: {4, 5}),
    (units: {'Grammar'}, count: 20, options: {4}),
  ],
  ('arabic', 'literary' || 'sharia') => const [
    (units: _reading, count: 10, options: {4}),
    (units: {'النصوص الشعرية'}, count: 8, options: {4}),
    (units: {'النحو والصرف'}, count: 8, options: {4}),
    (units: {'الأدب'}, count: 10, options: {4}),
    (units: {'البلاغة'}, count: 4, options: {4}),
  ],
  ('arabic', 'industrial' || 'agricultural') => const [
    (units: _reading, count: 18, options: {4}),
    (units: {'النصوص الشعرية'}, count: 12, options: {4}),
    (units: {'النحو والصرف'}, count: 10, options: {4}),
  ],
  ('arabic', _) => const [
    (units: _reading, count: 16, options: {4}),
    (units: {'النصوص الشعرية', 'العروض'}, count: 12, options: {4}),
    (units: {'النحو والصرف'}, count: 12, options: {4}),
  ],
  _ => const [],
};

/// Picks a paper from the bank, part by part where the format fixes the parts.
/// Shorter than [bubbleCount] only when the bank has too few questions.
/// Questions [isExtra] accepts are left out.
List<PracticeItem> pickBubblePaper(
  List<PracticeItem> bank, {
  required String subjectId,
  String? branch,
  Set<String> units = const {},
  required Map<String, QuestionStat> stats,
  Random? random,
  bool Function(String key)? isExtra,
}) {
  if (isExtra != null) bank = [for (final i in bank) if (!isExtra(i.key)) i];
  List<PracticeItem> pick(Iterable<PracticeItem> from, int count) =>
      pickQuestions(from.toList(), kind: QuestionKind.mcq, count: count, stats: stats, random: random);

  final parts = _parts(subjectId, branch);
  if (parts.isNotEmpty) {
    return [
      for (final p in parts)
        ...pick(bank.where((i) => p.units.contains(i.unit) && p.options.contains(i.question.options.length)), p.count),
    ];
  }
  return pick(
    bank.where((i) => i.question.options.length == bubbleOptions && (units.isEmpty || units.contains(i.unit))),
    bubbleCount,
  );
}

/// The question with no more options than the sheet has circles: wrong ones
/// are dropped from the end.
Question fitToSheet(Question q) {
  if (q.options.length <= bubbleOptions) return q;
  final keep = [for (var o = 0; o < q.options.length; o++) o];
  while (keep.length > bubbleOptions) {
    keep.removeAt(keep.lastIndexWhere((o) => o != q.answer));
  }
  return Question(
    id: q.id,
    type: q.type,
    text: q.text,
    image: q.image,
    unit: q.unit,
    options: [for (final o in keep) q.options[o]],
    answer: keep.indexOf(q.answer),
    explanation: q.explanation,
    // Reports and teachers' approvals are about the question as published.
    original: q.original ?? q,
  );
}
