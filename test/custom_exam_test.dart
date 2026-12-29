import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/custom_exam.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/store.dart';

final catalog = Catalog.fromJson(jsonDecode(File('data/index.json').readAsStringSync()));

/// The subject's real questions, as loadSubjectItems gives them.
List<PracticeItem> bankOf(String subject) => [
  for (final e in catalog.subject(subject)!.exams)
    for (final (i, q) in Exam.fromJson(jsonDecode(File('data/exams/${e.id}.json').readAsStringSync())).questions.indexed)
      PracticeItem(e, i, q),
];

void main() {
  final math = bankOf('math');
  final units = {for (final i in math) i.unit};
  const indefinite = 'التكامل غير المحدود وتطبيقاته', definite = 'التكامل المحدود وتطبيقاته';

  group('picking', () {
    test('20 questions of one unit, without repeats', () {
      final p = pickQuestions(math, units: {definite}, kind: QuestionKind.mcq, count: 20, stats: {}, random: Random(1));
      expect(p, hasLength(20));
      expect({for (final i in p) i.key}, hasLength(20));
      expect(p.every((i) => i.unit == definite && !i.question.isWritten), isTrue);
    });

    test('chosen units share evenly, the whole subject by weight', () {
      int inUnit(List<PracticeItem> p, String u) => p.where((i) => i.unit == u).length;
      final two = pickQuestions(math, units: {definite, indefinite}, kind: QuestionKind.all, count: 20, stats: {});
      expect(inUnit(two, definite), 10);
      final all = pickQuestions(math, kind: QuestionKind.all, count: 40, stats: {});
      expect({for (final i in all) i.unit}, units);
      expect(inUnit(all, 'حساب التفاضل'), greaterThan(inUnit(all, indefinite)));
    });

    test('new questions first, then those answered longest ago', () {
      final bank = matchingQuestions(math, units: {definite}, kind: QuestionKind.mcq);
      QuestionStat at(int day) => QuestionStat(subjectId: 'math', last: DateTime(2026, 1, day));
      final stats = {for (final (n, i) in bank.skip(3).indexed) i.key: at(n + 1)};
      final p = pickQuestions(bank, units: {definite}, kind: QuestionKind.mcq, count: 5, stats: stats);
      expect({for (final i in p) i.key}, {for (final i in bank.take(5)) i.key});
    });

    test('a question repeated across years comes once, written ones last', () {
      final p = pickQuestions(bankOf('english'), kind: QuestionKind.all, count: 5000, stats: {});
      expect({for (final i in p) (i.question.text, i.question.image)}, hasLength(p.length));
      final firstWritten = p.indexWhere((i) => i.question.isWritten);
      expect(p.skip(firstWritten).every((i) => i.question.isWritten), isTrue);
    });
  });

  group('requests to the tutor', () {
    test('are recognised with their number and units', () {
      void check(String text, int? count, Set<String> expected, [QuestionKind? kind]) {
        final r = ExamRequest.parse(text);
        expect(r, isNotNull, reason: text);
        expect((r!.count, r.kind), (count, kind), reason: text);
        expect(r.unitsAmong(units), expected, reason: text);
      }

      check('اختبار 20 سؤالاً في وحدة التكامل، أريد ذلك', 20, {definite, indefinite});
      check('أعطني اختباراً من ٢٠ سؤالا في التكامل المحدود', 20, {definite});
      check('بدي امتحان بالتكامل غير المحدود', null, {indefinite});
      check('كوّن لي نموذجاً من خمسة عشر سؤالاً في المصفوفات والتكامل المحدود', 15, {'المصفوفات والمحددات', definite});
      check('اختبرني في الرياضيات', null, {});
      check('كوّن لي اختباراً من 20 سؤالاً', 20, {});
      check('اعمل لي اختبار 10 أسئلة اختيار من متعدد', 10, {}, QuestionKind.mcq);
    });

    test('other questions go to the tutor', () {
      for (final t in [
        'كيف أستعد لاختبار الرياضيات؟',
        'اشرح لي التكامل بالتعويض',
        'أريد حل امتحان 2024',
        'أعطني سؤالاً تدريبياً وصحّح إجابتي',
        'لخّص لي أهم أفكار الوحدة الأولى',
        'أريد أن أفهم الاختبارات الجينية',
        'متى موعد امتحان الفيزياء؟',
      ]) {
        expect(ExamRequest.parse(t), isNull, reason: t);
      }
    });

    test('name the subject', () {
      final science = [for (final s in catalog.subjects) if (s.branches.contains('science')) s];
      Subject? of(String t) => ExamRequest.parse(t)!.subjectAmong(science);
      expect(of('اختبرني في الفيزياء')?.id, 'physics');
      expect(of('أريد اختبار رياضيات')?.id, 'math');
      expect(of('أريد اختباراً'), isNull);
    });
  });

  test('suggested time follows the kind of question', () {
    expect(suggestedMinutes(mcq: 20, written: 0, perWritten: 9), 40);
    expect(suggestedMinutes(mcq: 1, written: 0, perWritten: 9), 5);
    expect(writtenMinutes(math), inInclusiveRange(3, 10));
  });

  test('answers count for the original questions, and the exam survives a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final store = Store.instance;
    await store.init();
    store.stats = {};
    final picked = [math[3], math[40]];
    final custom = CustomExam(
      id: 'custom-1', subjectId: 'math', title: 't', duration: 5, created: DateTime(2026), keys: [for (final i in picked) i.key]);
    await store.addCustomExam(custom);
    final exam = custom.build(math);
    expect(exam.examIdOf(1), math[40].exam.id);
    final attempt = Attempt(
      examId: exam.id, finishedAt: DateTime(2026), seconds: 1, answers: {0: exam.questions[0].answer, 1: 9}, correct: 1, total: 2);
    await store.addAttempt(attempt, exam: exam);
    expect(store.stats.keys, {math[3].key, math[40].key});
    expect(store.notebook(), [math[40].key]);

    await store.init();
    expect(store.customExam('custom-1')!.keys, custom.keys);

    // A question taken out of the bank leaves the others in their places.
    final less = custom.build([math[40]]);
    expect(less.questions, hasLength(2));
    expect(less.questions[1].text, math[40].question.text);

    await store.removeCustomExam('custom-1');
    await store.init();
    expect(store.customExams, isEmpty);
    expect(store.attempts, isEmpty);
    expect(store.stats, isNotEmpty);
  });
}
