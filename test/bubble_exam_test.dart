import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/bubble_exam.dart';
import 'package:tawjihi_exams/custom_exam.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/regions.dart';
import 'package:tawjihi_exams/screens/bubble_sheet.dart';
import 'package:tawjihi_exams/screens/quiz_screen.dart';
import 'package:tawjihi_exams/screens/result_screen.dart';
import 'package:tawjihi_exams/store.dart';

final catalog = Catalog.fromJson(jsonDecode(File('data/index.json').readAsStringSync()));

List<PracticeItem> bankOf(String subject) => [
  for (final e in catalog.subject(subject)!.exams)
    for (final (i, q) in Exam.fromJson(jsonDecode(File('data/exams/${e.id}.json').readAsStringSync())).questions.indexed)
      PracticeItem(e, i, q),
];

Finder _bubble(int question, String letter) => find.bySemanticsLabel('سؤال $question، الدائرة $letter');

void main() {
  test('every subject with questions gives a full paper that fits the sheet', () {
    for (final s in catalog.subjects.where((s) => s.exams.isNotEmpty)) {
      final bank = bankOf(s.id);
      for (final branch in s.branches) {
        for (final session in bubbleSessions(s.id)) {
          final reason = '${s.id} $branch ${session.name}';
          final p = pickBubblePaper(bank, subjectId: s.id, branch: branch, units: session.units, stats: {});
          expect({for (final i in p) i.key}, hasLength(bubbleCount), reason: reason);
          if (session.units.isNotEmpty) expect(p.every((i) => session.units.contains(i.unit)), isTrue, reason: reason);
          for (final i in p) {
            final q = fitToSheet(i.question);
            expect(q.options.length, lessThanOrEqualTo(bubbleOptions), reason: reason);
            expect(q.options[q.answer], i.question.options[i.question.answer], reason: reason);
          }
        }
      }
    }
  });

  test('language papers follow the reported parts', () {
    int inUnits(List<PracticeItem> p, Set<String> u) => p.where((i) => u.contains(i.unit)).length;
    final en = pickBubblePaper(bankOf('english'), subjectId: 'english', stats: {});
    expect([inUnits(en, {'Reading'}), inUnits(en, {'Vocabulary'}), inUnits(en, {'Grammar', 'Language'})], [10, 10, 20]);
    for (final i in en.where((i) => i.unit == 'Grammar')) {
      expect(i.question.options, hasLength(bubbleOptions), reason: i.key);
      expect(i.exam.typeLabel, 'تدريبي');
    }
    final ar = pickBubblePaper(bankOf('arabic'), subjectId: 'arabic', branch: 'literary', stats: {});
    expect([inUnits(ar, {'الأدب'}), inUnits(ar, {'البلاغة'}), inUnits(ar, {'العروض'})], [10, 4, 0]);
  });

  test('Gaza papers leave out worksheet-only grammar and stay full', () async {
    SharedPreferences.setMockInitialValues({'branch': 'literary', 'region': 'gaza'});
    final store = Store.instance;
    await store.init();
    store.setExemptions(Exemptions.fromJson(jsonDecode(File('data/regions.json').readAsStringSync())));
    final bank = [for (final i in bankOf('english')) if (!store.isExempt(i.key)) i];
    Set<String> exams(List<PracticeItem> p) => {for (final i in p) i.exam.id};
    const sets = ['english-2026-practice-3', 'english-2026-practice-4'];
    for (var seed = 0; seed < 20; seed++) {
      final p = pickBubblePaper(bank, subjectId: 'english', stats: {}, isExtra: store.isExtra, random: Random(seed));
      expect({for (final i in p) i.key}, hasLength(bubbleCount));
      expect(p.where((i) => i.unit == 'Grammar'), hasLength(20));
      expect(exams(p).intersection(sets.toSet()), isEmpty);
    }
    await store.setRegion(Region.westbank);
    final west = {
      for (var seed = 0; seed < 20; seed++)
        ...exams(pickBubblePaper(bank, subjectId: 'english', stats: {}, isExtra: store.isExtra, random: Random(seed))),
    };
    expect(west, containsAll(sets));
    store.setExemptions(Exemptions.none);
  });

  group('the sheet', () {
    late Exam exam;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await Store.instance.init();
      Store.instance.stats = {};
      final paper = pickBubblePaper(bankOf('history'), subjectId: 'history', stats: {});
      final custom = CustomExam(
        id: 'custom-9', subjectId: 'history', title: 't', duration: 90, created: DateTime(2026),
        keys: [for (final i in paper) i.key], bubbleSheet: true);
      await Store.instance.addCustomExam(custom);
      await Store.instance.init();
      exam = Store.instance.customExam('custom-9')!.build(paper);
    });

    Future<void> open(WidgetTester t, Size size) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(
        builder: (_, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
        home: QuizScreen(exam: exam)));
    }

    Map answers() => Store.instance.progress(exam.id)!['answers'] as Map;

    testWidgets('shades, moves and erases, and is marked on submitting', (t) async {
      final semantics = t.ensureSemantics();
      await open(t, const Size(500, 900));
      final right = exam.questions[0].answer;
      final goal = Store.instance.dailyGoal.answered(DateTime.now());

      await t.tap(_bubble(1, bubbleLetters[(right + 1) % 4]));
      await t.pump(const Duration(milliseconds: 200));
      await t.tap(_bubble(1, bubbleLetters[right]));
      await t.pump(const Duration(milliseconds: 200));
      expect(answers(), {'0': right});
      await t.tap(_bubble(1, bubbleLetters[right]));
      await t.pump(const Duration(milliseconds: 200));
      expect(answers(), isEmpty);
      await t.tap(_bubble(1, bubbleLetters[right]));
      await t.pump(const Duration(milliseconds: 200));
      // Erasing and shading again is still one question of the daily goal.
      expect(Store.instance.dailyGoal.answered(DateTime.now()), goal + 1);

      await t.tap(find.text('ورقة الإجابة 1/40'));
      await t.pump(const Duration(milliseconds: 300));
      final wrong = (exam.questions[1].answer + 1) % 4;
      await t.tap(_bubble(2, bubbleLetters[wrong]));
      await t.pump(const Duration(milliseconds: 200));
      expect(answers(), {'0': right, '1': wrong});

      // A row's number opens its question.
      await t.tap(find.bySemanticsLabel('سؤال 3').hitTestable());
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('سؤال 3 من 40'), findsOneWidget);

      await t.tap(find.text('ورقة الإجابة 2/40'));
      await t.pump(const Duration(milliseconds: 300));
      await t.tap(find.text('تسليم').hitTestable());
      await t.pump(const Duration(milliseconds: 300));
      await t.tap(find.text('تسليم').last);
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 300));
      }
      expect(find.byType(ResultScreen), findsOneWidget);
      expect(find.text('1 من 40'), findsOneWidget);
      expect(Store.instance.notebook(), [exam.keyOf(1)]);
      semantics.dispose();
    });

    testWidgets('stands beside the questions on a wide screen', (t) async {
      final semantics = t.ensureSemantics();
      await open(t, const Size(1200, 800));
      await t.tap(_bubble(2, 'أ'));
      await t.pump(const Duration(milliseconds: 200));
      expect(answers(), {'1': 0});
      expect(find.text('سؤال 1 من 40'), findsOneWidget);
      // The sheet follows the open question.
      t.widget<PageView>(find.byType(PageView)).controller!.jumpToPage(39);
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(_bubble(40, 'أ').hitTestable(), findsOneWidget);
      semantics.dispose();
    });
  });

  testWidgets('a screen reader can shade a circle', (t) async {
    final semantics = t.ensureSemantics();
    int? shaded;
    await t.pumpWidget(MaterialApp(home: Scaffold(body: BubbleRow(
      index: 0, shaded: null, onShade: (o) => shaded = o,
      question: Question(id: 1, text: 'س', options: const ['أ', 'ب', 'ج', 'د'], answer: 0)))));
    t.semantics.tap(find.semantics.byLabel('سؤال 1، الدائرة ب'));
    expect(shaded, 1);
    semantics.dispose();
  });
}
