class Branch {
  final String id;
  final String name;
  Branch(this.id, this.name);
  factory Branch.fromJson(Map<String, dynamic> j) => Branch(j['id'], j['name']);
}

class ExamSummary {
  final String id;
  final String subjectId;
  final String title;
  final int year;
  final String session;
  final String type; // trial | final | custom (see custom_exam.dart)
  final int duration; // minutes
  final int count;

  ExamSummary({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.year,
    required this.session,
    required this.type,
    required this.duration,
    required this.count,
  });

  bool get isFinal => type == 'final';

  /// Questions written by the app's teachers (see admin/src/teacher_sets.js).
  bool get isByTeachers => id.contains('-teachers-');

  /// Put together by a teacher for all students (see shared_exam.dart).
  bool get isForAll => id.startsWith('custom-p-');

  /// The section of a subject's exams it is listed in.
  String get section => isPractice
      ? 'practice'
      : isByTeachers || isForAll
      ? 'teachers'
      : type;

  /// Written for the app to fill gaps in the past papers.
  bool get isPractice => id.contains('-practice-');

  /// A ministry paper this app's branches sat: neither the illustrative one
  /// nor the paper of the vocational and sharia streams, nor a year of which we
  /// only have some questions.
  bool get isPastPaper => isFinal && !id.endsWith('-demo') && !id.endsWith('-voc') && !id.endsWith('-selected');
  String get typeLabel => isFinal
      ? 'وزاري'
      : isPractice
      ? 'تدريبي'
      : isByTeachers
      ? 'من المعلمين'
      : 'تجريبي';

  factory ExamSummary.fromJson(Map<String, dynamic> j, String subjectId) => ExamSummary(
        id: j['id'],
        subjectId: subjectId,
        title: j['title'],
        year: j['year'],
        session: j['session'] ?? '',
        type: j['type'] ?? 'trial',
        duration: j['duration'] ?? 30,
        count: j['count'] ?? 0,
      );

  /// Put together by the student, or by their teacher for them.
  bool get isCustom => type == 'custom';

  /// Opened with a code from the student's own teacher (see shared_exam.dart).
  bool get isFromTeacher => id.startsWith('custom-t-');
  String get label => isFromTeacher ? 'من معلمك' : isForAll ? 'من المعلمين' : isCustom ? 'مخصّص' : typeLabel;
}

class Subject {
  final String id;
  final String name;
  final String icon;
  final int color;
  final List<String> branches;
  final List<ExamSummary> exams;

  Subject({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.branches,
    required this.exams,
  });

  factory Subject.fromJson(Map<String, dynamic> j) {
    final hex = (j['color'] as String? ?? '#1565C0').replaceFirst('#', '');
    return Subject(
      id: j['id'],
      name: j['name'],
      icon: j['icon'] ?? 'book',
      color: int.parse('FF$hex', radix: 16),
      branches: List<String>.from(j['branches'] ?? const []),
      exams: [for (final e in (j['exams'] as List? ?? const [])) ExamSummary.fromJson(e, j['id'])],
    );
  }
}

class Catalog {
  final List<Branch> branches;
  final List<Subject> subjects;
  Catalog(this.branches, this.subjects);

  factory Catalog.fromJson(Map<String, dynamic> j) => Catalog(
        [for (final b in j['branches']) Branch.fromJson(b)],
        [for (final s in j['subjects']) Subject.fromJson(s)],
      );

  Subject? subject(String id) {
    for (final s in subjects) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// Subjects such as math exist twice, so the streams tell them apart.
  String subjectLabel(String id) {
    final s = subject(id);
    if (s == null) return id;
    if (subjects.where((x) => x.name == s.name).length == 1) return s.name;
    final streams = [
      for (final b in branches)
        if (s.branches.contains(b.id)) b.name,
    ];
    return '${s.name} (${streams.join('، ')})';
  }

  ExamSummary? exam(String id) {
    for (final s in subjects) {
      for (final e in s.exams) {
        if (e.id == id) return e;
      }
    }
    return null;
  }
}

/// A question is multiple choice by default. A "written" question has no
/// options: the student solves it on paper, opens the model answer and marks
/// it right (1) or wrong (0) themselves, so [answer] is 1 for it.
class Question {
  final int id;
  final String type;
  final String? modelAnswer;
  final String text;
  final String? image;
  final String? unit;

  /// The idea the question is about, finer than its unit; an id of
  /// `data/topics.json` (see most_repeated.dart).
  final String? topic;

  /// The lesson the question is studied in, for subjects whose units are
  /// skills; an id of `data/book_units.json` (see book_units.dart).
  final String? lesson;

  /// The experiment that shows this question, with its numbers (see lab.dart).
  final Map<String, dynamic>? lab;
  final List<String> options;
  final int answer;
  final String? explanation;

  /// The question as written in the file, when the texts above are its "ar"
  /// copy. Teachers' approvals are tied to it (see questionVersion).
  final Question? original;

  Question({
    required this.id,
    this.type = 'mcq',
    this.modelAnswer,
    required this.text,
    this.image,
    this.unit,
    this.topic,
    this.lesson,
    this.lab,
    required this.options,
    required this.answer,
    this.explanation,
    this.original,
  });

  bool get isWritten => type == 'written';

  /// Math questions may carry an "ar" copy of their texts in the notation of
  /// the Arabic textbooks (see math_text.dart). It is shown instead of the
  /// Latin one, which stays in the file for versions that cannot draw it.
  factory Question.fromJson(Map<String, dynamic> j) {
    final ar = j['ar'] as Map<String, dynamic>?;
    final t = {...j, ...?ar};
    return Question(
      id: j['id'],
      type: j['type'] ?? 'mcq',
      modelAnswer: t['model_answer'],
      text: t['text'],
      image: j['image'],
      unit: j['unit'],
      topic: j['topic'],
      lesson: j['lesson'],
      lab: j['lab'],
      options: List<String>.from(t['options'] ?? const []),
      answer: j['answer'] ?? 1,
      explanation: t['explanation'],
      original: ar == null ? null : Question.fromJson({...j}..remove('ar')),
    );
  }
}

class Exam {
  final String id;
  final String subjectId;
  final String title;
  final int year;
  final String type;
  final int duration;
  final String? source;
  final List<Question> questions;

  /// Where each question comes from, in an exam the student put together;
  /// null for a question that has left the bank.
  final List<PracticeItem?>? origins;

  /// Answered by shading circles on an answer sheet (see bubble_exam.dart).
  final bool bubbleSheet;

  Exam({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.year,
    required this.type,
    required this.duration,
    this.source,
    required this.questions,
    this.origins,
    this.bubbleSheet = false,
  });

  /// The exam a question is published in: answers, reports and teachers'
  /// approvals belong to it.
  String examIdOf(int index) => origins?[index]?.exam.id ?? id;
  String examTitleOf(int index) => origins?[index]?.exam.title ?? title;
  String keyOf(int index) => origins?[index]?.key ?? questionKey(id, index);

  factory Exam.fromJson(Map<String, dynamic> j) => Exam(
        id: j['id'],
        subjectId: j['subject'],
        title: j['title'],
        year: j['year'],
        type: j['type'] ?? 'trial',
        duration: j['duration'] ?? 30,
        source: j['source'],
        questions: [for (final q in j['questions']) Question.fromJson(q)],
      );
}

/// A finished attempt, kept on the device.
class Attempt {
  final String examId;
  final DateTime finishedAt;
  final int seconds;

  /// Question index -> chosen option; for a written question, the student's
  /// own mark (1 right, 0 wrong), given after the exam.
  final Map<int, int> answers;

  /// Written questions the student answered -> what they typed, empty when
  /// they solved it on paper.
  final Map<int, String> written;
  int correct;
  final int total;

  Attempt({
    required this.examId,
    required this.finishedAt,
    required this.seconds,
    required this.answers,
    this.written = const {},
    required this.correct,
    required this.total,
  });

  /// Written answers the student has not compared with the model answer yet.
  int get pending => written.keys.where((i) => !answers.containsKey(i)).length;

  /// Questions the score is out of: all but the [pending] ones.
  int get graded => total - pending;

  double get percent => graded == 0 ? 0 : correct * 100 / graded;

  Map<String, dynamic> toJson() => {
        'examId': examId,
        'finishedAt': finishedAt.toIso8601String(),
        'seconds': seconds,
        'answers': answers.map((k, v) => MapEntry('$k', v)),
        if (written.isNotEmpty) 'written': written.map((k, v) => MapEntry('$k', v)),
        'correct': correct,
        'total': total,
      };

  factory Attempt.fromJson(Map<String, dynamic> j) => Attempt(
        examId: j['examId'],
        finishedAt: DateTime.parse(j['finishedAt']),
        seconds: j['seconds'],
        answers: (j['answers'] as Map).map((k, v) => MapEntry(int.parse(k), v as int)),
        written: (j['written'] as Map? ?? const {}).map((k, v) => MapEntry(int.parse(k), v as String)),
        correct: j['correct'],
        total: j['total'],
      );
}

/// One question as it appears in practice: where it came from and its index
/// in that exam, so answers can be remembered across exams.
class PracticeItem {
  final ExamSummary exam;
  final int index;
  final Question question;

  /// The unit of the book the question is listed under, when the student
  /// chooses by the book's units and not by skill.
  final String? bookUnit;
  PracticeItem(this.exam, this.index, this.question, {this.bookUnit});

  String get key => questionKey(exam.id, index);
  String get unit => bookUnit ?? question.unit ?? 'أخرى';
}

String questionKey(String examId, int index) => '$examId#$index';

/// What the student has done with one question, from exams and practice.
class QuestionStat {
  final String subjectId;

  /// The question's unit when last seen; see [Store.syncUnits].
  String? unit;
  int correct;
  int wrong;

  /// Correct answers in a row since the last mistake.
  int streak;
  bool lastCorrect;
  DateTime last;

  QuestionStat({
    required this.subjectId,
    this.unit,
    this.correct = 0,
    this.wrong = 0,
    this.streak = 0,
    this.lastCorrect = false,
    required this.last,
  });

  /// A mistake stays in the notebook until answered right twice in a row.
  static const masteredStreak = 2;
  bool get inNotebook => wrong > 0 && streak < masteredStreak;

  Map<String, dynamic> toJson() => {
        's': subjectId,
        if (unit != null) 'u': unit,
        'c': correct,
        'w': wrong,
        'k': streak,
        'l': lastCorrect,
        't': last.millisecondsSinceEpoch,
      };

  factory QuestionStat.fromJson(Map<String, dynamic> j) => QuestionStat(
        subjectId: j['s'],
        unit: j['u'],
        correct: j['c'] ?? 0,
        wrong: j['w'] ?? 0,
        streak: j['k'] ?? 0,
        lastCorrect: j['l'] ?? false,
        last: DateTime.fromMillisecondsSinceEpoch(j['t'] ?? 0),
      );
}

/// "3 أسئلة", "15 سؤالاً": Arabic counts take a different noun form.
String questionsCount(int n) => switch (n) {
  1 => 'سؤال واحد',
  2 => 'سؤالان',
  >= 3 && <= 10 => '$n أسئلة',
  _ => '$n سؤالاً',
};
