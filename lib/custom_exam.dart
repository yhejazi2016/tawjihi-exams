import 'dart:math';

import 'bubble_exam.dart';
import 'models.dart';

/// Which kinds of question go into a custom exam.
enum QuestionKind {
  mcq('اختيار من متعدد'),
  written('كتابية'),
  all('الاثنان معاً');

  final String label;
  const QuestionKind(this.label);

  bool accepts(Question q) => switch (this) {
    all => true,
    written => q.isWritten,
    mcq => !q.isWritten,
  };
}

/// An exam put together from the bank by the student, or by their teacher. Only the questions' keys
/// are kept, so corrections made to the bank reach it too.
class CustomExam {
  final String id;
  final String subjectId;
  final String title;
  final int duration;
  final DateTime created;
  final List<String> keys;

  /// Answered by shading circles on an answer sheet (see bubble_exam.dart).
  final bool bubbleSheet;

  /// Sections the student chooses theirs from, in an exam from their teacher.
  final List<String> sections;

  CustomExam({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.duration,
    required this.created,
    required this.keys,
    this.bubbleSheet = false,
    this.sections = const [],
  });

  static const type = 'custom';

  /// Starts the id of an exam that came from a teacher; its code follows.
  static const teacherPrefix = 'custom-t-';

  /// The same for an exam published to all students.
  static const publicPrefix = 'custom-p-';

  ExamSummary get summary => ExamSummary(
    id: id,
    subjectId: subjectId,
    title: title,
    year: created.year,
    session: '',
    type: type,
    duration: duration,
    count: keys.length,
  );

  /// Puts the exam together from the questions found in the bank. One that
  /// has since left it keeps its place, so saved answers stay on their own
  /// questions.
  Exam build(List<PracticeItem> bank) {
    final byKey = {for (final i in bank) i.key: i};
    return Exam(
      id: id,
      subjectId: subjectId,
      title: title,
      year: created.year,
      type: type,
      duration: duration,
      source:
          'أسئلة مختارة من نماذج هذه المادة في التطبيق. الإجابات والحلول من إعداد الذكاء الاصطناعي وليست مفتاح الإجابات '
          'الرسمي، ولا تتحمل وزارة التربية والتعليم أي مسؤولية عنها.',
      questions: [
        for (final (i, k) in keys.indexed)
          switch (byKey[k]?.question) {
            null => Question(id: i + 1, text: 'هذا السؤال غير متاح في التطبيق الآن.', options: const [], answer: -1),
            final q => bubbleSheet ? fitToSheet(q) : q,
          },
      ],
      bubbleSheet: bubbleSheet,
      origins: [for (final k in keys) byKey[k]],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    's': subjectId,
    't': title,
    'd': duration,
    'c': created.millisecondsSinceEpoch,
    'q': keys,
    if (bubbleSheet) 'b': true,
    if (sections.isNotEmpty) 'g': sections,
  };

  factory CustomExam.fromJson(Map<String, dynamic> j) => CustomExam(
    id: j['id'],
    subjectId: j['s'],
    title: j['t'],
    duration: j['d'],
    created: DateTime.fromMillisecondsSinceEpoch(j['c']),
    keys: List<String>.from(j['q']),
    bubbleSheet: j['b'] ?? false,
    sections: List<String>.from(j['g'] ?? const []),
  );
}

/// The bank's questions that fit, leaving out those repeated across years.
/// An empty [units] means the whole subject.
List<PracticeItem> matchingQuestions(List<PracticeItem> bank, {Set<String> units = const {}, required QuestionKind kind}) {
  final seen = <(String, String?)>{};
  return [
    for (final i in bank)
      if (kind.accepts(i.question) &&
          (units.isEmpty || units.contains(i.unit)) &&
          seen.add((i.question.text.replaceAll(RegExp(r'\s+'), ' ').trim(), i.question.image)))
        i,
  ];
}

/// Picks [count] questions. Those the student has never answered come first,
/// then the ones answered longest ago, so each new exam differs from the last.
/// Chosen units share the exam evenly; over a whole subject each unit gets
/// the weight it has in past papers. Written questions go last.
List<PracticeItem> pickQuestions(
  List<PracticeItem> bank, {
  Set<String> units = const {},
  required QuestionKind kind,
  required int count,
  required Map<String, QuestionStat> stats,
  Random? random,
}) {
  final rnd = random ?? Random();
  final byUnit = <String, List<PracticeItem>>{};
  for (final i in matchingQuestions([...bank]..shuffle(rnd), units: units, kind: kind)) {
    byUnit.putIfAbsent(i.unit, () => []).add(i);
  }
  int last(PracticeItem i) => stats[i.key]?.last.millisecondsSinceEpoch ?? 0;
  for (final MapEntry(key: unit, value: items) in byUnit.entries) {
    // List.sort is not stable, so the shuffled position breaks ties.
    final order = items.indexed.toList()
      ..sort((a, b) => last(a.$2) != last(b.$2) ? last(a.$2).compareTo(last(b.$2)) : a.$1.compareTo(b.$1));
    byUnit[unit] = [for (final (_, i) in order) i];
  }

  final weight = {for (final e in byUnit.entries) e.key: units.isEmpty ? e.value.length : 1};
  final taken = {for (final u in byUnit.keys) u: 0};
  final names = byUnit.keys.toList()..shuffle(rnd);
  final picked = <PracticeItem>[];
  while (picked.length < count) {
    // The unit furthest below its share gives the next question.
    String? next;
    for (final u in names) {
      if (taken[u]! >= byUnit[u]!.length) continue;
      if (next == null || taken[u]! * weight[next]! < taken[next]! * weight[u]!) next = u;
    }
    if (next == null) break;
    picked.add(byUnit[next]![taken[next]!]);
    taken[next] = taken[next]! + 1;
  }
  picked.shuffle(rnd);
  return [
    for (final written in [false, true])
      for (final i in picked)
        if (i.question.isWritten == written) i,
  ];
}

const _mcqMinutes = 2;

/// Minutes a written question takes in this subject, from the time its real
/// papers allow once multiple choice has had its share.
int writtenMinutes(List<PracticeItem> bank) {
  final papers = {for (final i in bank) i.exam.id: i.exam};
  final written = bank.where((i) => i.question.isWritten).length;
  if (written == 0) return 5;
  final total = papers.values.fold(0, (sum, e) => sum + e.duration);
  return ((total - _mcqMinutes * (bank.length - written)) / written).round().clamp(3, 10);
}

/// A fair time for these questions, to the nearest five minutes.
int suggestedMinutes({required int mcq, required int written, required int perWritten}) =>
    max(5, ((mcq * _mcqMinutes + written * perWritten) / 5).round() * 5);

/// What a student typed to the tutor when they want an exam to solve.
class ExamRequest {
  final int? count;
  final QuestionKind? kind;
  final String text;
  const ExamRequest(this.text, {this.count, this.kind});

  static const minCount = 5, maxCount = 50;

  /// Recognised on the device, so asking for an exam costs nothing. Returns
  /// null for anything else, such as a question about how to prepare.
  static ExamRequest? parse(String text) {
    final words = _words(text);
    bool any(Set<String> set) => words.any(set.contains);
    final asks = any(_quizMe) || (any(_make) && any(_exam));
    if (!asks || any(_other)) return null;
    return ExamRequest(text, count: _count(words), kind: _kind(words));
  }

  static const _quizMe = {'اختبرني', 'امتحني', 'امتحنني'};
  static const _exam = {'اختبار', 'اختبارا', 'امتحان', 'امتحانا', 'كويز', 'نموذج', 'نموذجا'};
  static const _make = {
    'اعطني', 'اعطيني', 'عطيني', 'هات', 'اعمل', 'اعملي', 'اعمللي', 'كون', 'انشئ', 'انشئي', 'انشي', 'جهز', 'حضر', 'صمم', //
    'ولد', 'سوي', 'سويلي', 'اريد', 'بدي', 'ابغي', 'ابي', 'احتاج', 'ضع', 'اكتب', 'ممكن',
  };

  /// Words that show the student wants an explanation, not an exam.
  static const _other = {
    'كيف', 'متي', 'لماذا', 'ليش', 'اشرح', 'شرح', 'لخص', 'تلخيص', 'ملخص', 'حل', 'حلول', 'اجابات', 'اجابه', 'نصائح', //
    'جدول', 'خطه', 'موعد', 'علامه', 'علامات',
  };

  static const _numbers = {
    'خمسه': 5, 'خمس': 5, 'سته': 6, 'سبعه': 7, 'ثمانيه': 8, 'تسعه': 9, 'عشره': 10, 'عشر': 10, 'عشرين': 20, //
    'عشرون': 20, 'ثلاثين': 30, 'ثلاثون': 30, 'اربعين': 40, 'اربعون': 40, 'خمسين': 50, 'خمسون': 50,
  };

  static int? _count(List<String> words) {
    for (var i = 1; i < words.length; i++) {
      if (!const {'سوال', 'سوالا', 'اسئله', 'questions'}.contains(words[i])) continue;
      var n = int.tryParse(words[i - 1]) ?? _numbers[words[i - 1]];
      if (n == 10 && i > 1 && words[i - 2] == 'خمسه') n = 15;
      if (n != null && n > 0) return n.clamp(minCount, maxCount);
    }
    return null;
  }

  static QuestionKind? _kind(List<String> words) {
    final mcq = words.any(const {'متعدد', 'دوائر', 'اختياري', 'خيارات'}.contains);
    final written = words.any(const {'كتابي', 'كتابيه', 'مقالي', 'مقاليه', 'انشائي', 'انشائيه'}.contains);
    return mcq == written ? null : (mcq ? QuestionKind.mcq : QuestionKind.written);
  }

  /// The unit names the request mentions: "التكامل" gives both integration
  /// units, "التكامل غير المحدود" only the one. Empty when it names none.
  Set<String> unitsAmong(Iterable<String> units) => _mentioned(text, {
    for (final u in units) u: [u, ?_arabicNames[u]].join(' '),
  });

  /// The subject the request names, if exactly one fits.
  Subject? subjectAmong(List<Subject> subjects) {
    final names = _mentioned(text, {for (final s in subjects) s.id: s.name});
    return names.length == 1 ? subjects.firstWhere((s) => s.id == names.single) : null;
  }
}

const _arabicNames = {
  'Grammar': 'القواعد جرامر',
  'Vocabulary': 'المفردات الكلمات',
  'Reading': 'القراءة القطعة',
  'Writing': 'الكتابة التعبير',
};

/// Keys of the names in [names] that [text] mentions. Each word of the text
/// counts for the names that share the most words with it.
Set<String> _mentioned(String text, Map<String, String> names) {
  final asked = [for (final w in _words(text)) if (w.length > 2) _forms(w)];
  final matches = <String, Set<int>>{};
  names.forEach((key, name) {
    final own = {for (final w in _words(name)) if (w.length > 2) ..._forms(w)};
    matches[key] = {
      for (final (i, forms) in asked.indexed)
        if (forms.any(own.contains)) i,
    };
  });
  final result = <String>{};
  for (var i = 0; i < asked.length; i++) {
    final having = matches.entries.where((e) => e.value.contains(i));
    final best = having.fold(0, (n, e) => max(n, e.value.length));
    result.addAll([for (final e in having) if (e.value.length == best) e.key]);
  }
  return result;
}

/// Words with spelling variants folded together. "غير المحدود" becomes one
/// word, so that it is never taken for "المحدود".
List<String> _words(String text) {
  var s = text.toLowerCase().replaceAll(RegExp('[\u064B-\u0652\u0670\u0640]'), '');
  for (final (from, to) in const [('[أإآ]', 'ا'), ('ة', 'ه'), ('ى', 'ي'), ('ؤ', 'و')]) {
    s = s.replaceAll(RegExp(from), to);
  }
  s = s.replaceAllMapped(RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 0x660}');
  final words = RegExp('[a-z]+|[0-9]+|[\u0621-\u064A]+').allMatches(s).map((m) => m[0]!).toList();
  return [
    for (var i = 0; i < words.length; i++)
      if (i > 0 && words[i - 1] == 'غير')
        'غير${words[i].replaceFirst(RegExp('^ال'), '')}'
      else if (words[i] != 'غير')
        words[i],
  ];
}

/// The word with and without the letters Arabic attaches in front of it.
Set<String> _forms(String word) {
  final bare = word.replaceFirst(RegExp('^[وف]?(بال|كال|لل|ال|ب|ل)'), '');
  final noAnd = word.replaceFirst(RegExp('^و'), '');
  return {word, if (bare.length > 2) bare, if (noAnd.length > 2) noAnd};
}
