import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/lab.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/regions.dart';
import 'package:tawjihi_exams/screens/secant_screen.dart';
import 'package:tawjihi_exams/secant.dart';
import 'package:tawjihi_exams/store.dart';

void main() {
  test('the textbook examples', () {
    // Literary book, page 6: س² + ٥ from ٣ to ٥.
    const lit = Secant(Graph([5, 0, 1]), 3, 5);
    expect((lit.y1, lit.y2, lit.rate), (14, 30, 8));
    // Science book, page 4: س³ − ٥س + ٣ from −١ to ٢.
    const sci = Secant(Graph([3, -5, 0, 1]), -1, 2);
    expect((sci.dx, sci.dy, sci.rate), (3, -6, -2));
  });

  test('numbers and rules read as in the book', () {
    expect([exact(3), exact(-1 / 3), exact(.25), exact(0), exact(100), exact(-0.0)], [
      '٣', r'−\frac{١}{٣}', r'\frac{١}{٤}', '٠', '١٠٠', '٠',
    ]);
    expect([decimal(2.01), decimal(-1.995), decimal(-.0001), decimal(10)], ['٢٫٠١', '−١٫٩٩٥', '٠', '١٠']);
    expect([equalsDecimal(2.5), equalsDecimal(1 / 3)], ['= ٢٫٥', '≈ ٠٫٣٣٣']);
    expect(const Graph([18, -8, 1]).formula, 'س^٢ − ٨س + ١٨');
    expect(const Graph([5, 0, -1]).formula, '٥ − س^٢');
    expect(const Graph([18, -8, 1]).derivative, '٢س − ٨');
    expect(const Graph([], over: 4, shift: 1).formula, r'\frac{٤}{س + ١}');
    expect(const Graph([], over: 4, shift: 1).derivative, r'−\frac{٤}{(س + ١)^٢}');
    expect(const Graph([], root: 2).formula, r'٢\sqrt{س}');
    expect(const Graph([], root: 2).derivative, r'\frac{١}{\sqrt{س}}');
    expect(const Graph([], root: 1).derivative, r'\frac{١}{٢\sqrt{س}}');
    // math-2024-s2-p1, question 11.
    expect(const Secant(Graph([-3, 0, 1]), 1, 2).rateInH, '٢ + هـ');
    expect(const Secant(Graph([3, 0, 1]), 1, 2).tangentLine, 'ص = ٢س + ٢');
  });

  test('the secant always tends to the tangent', () {
    for (final p in samples) {
      for (var x = p.min; x <= p.max; x += .5) {
        for (final h in [1e-6, -1e-6]) {
          expect(Secant(p.start.curve, x, x + h).rate, closeTo(p.start.curve.slope(x), 1e-4));
        }
      }
    }
  });

  test('a new question has four different options and the right one marked', () {
    final r = Random(7);
    for (final literary in [true, false]) {
      for (var turn = 0; turn < 1500; turn++) {
        final q = SecantChallenge.make(turn, r, literary: literary), s = q.setup;
        final right = literary
            ? [s.rate, s.rate, s.y2, s.tangent].map(exact).toList()[turn % 4]
            : [exact(s.rate), s.rateInH, exact(s.tangent), exact(-1 / (s.tangent == 0 ? 1 : s.tangent)), s.tangentLine][turn % 5];
        expect(q.options.toSet().length, 4);
        expect(q.options[q.answer], '\$$right\$');
        if (literary) expect(q.text + q.explanation, isNot(contains('معادلة')));
      }
    }
  });

  // What the solutions in the papers say: the average rate, the change in ص,
  // or the derivative.
  const solutions = {
    'mathlit-2009-selected#0': ('rate', 1),
    'mathlit-2010-selected#0': ('rate', 9),
    'mathlit-2010-selected#1': ('rate', 3),
    'mathlit-2011-selected#0': ('rate', 4),
    'mathlit-2013-selected#0': ('rate', 2),
    'mathlit-2014-selected#0': ('rate', 3),
    'mathlit-2015-selected#0': ('rate', 1 / 7),
    'mathlit-2016-selected#0': ('rate', 1 / 3),
    'mathlit-2017-selected#0': ('rate', 2),
    'mathlit-2018-selected#0': ('rate', 1),
    'mathlit-2019-selected#0': ('rate', -8),
    'mathlit-2019-selected#1': ('rate', -1),
    'mathlit-2020-selected#0': ('rate', 3),
    'mathlit-2020-selected#1': ('rate', 4),
    'mathlit-2020-selected#2': ('rate', 3),
    'mathlit-2021-selected#0': ('dy', -45),
    'mathlit-2021-selected#1': ('rate', 8),
    'mathlit-2021-selected#2': ('rate', 4),
    'mathlit-2022-s1#4': ('dy', -8),
    'mathlit-2022-s1#25': ('rate', 3),
    'mathlit-2022-s3#0': ('rate', 2),
    'mathlit-2024-s2#3': ('dy', -1),
    'mathlit-2024-s2#10': ('rate', -1),
    'mathlit-2024-s2#19': ('rate', -1),
    'mathlit-2024-s3#1': ('dy', -8),
    'mathlit-2024-s3#10': ('dy', 0),
    'mathlit-2025-s1#0': ('rate', 9),
    'mathlit-2025-s1#29': ('rate', -3),
    'mathlit-2025-s2#15': ('dy', -16),
    'mathlit-2025-s3#0': ('rate', 2),
    'mathlit-2007-selected#0': ('tangent', 0.25),
    'mathlit-2007-selected#1': ('tangent', 5),
    'mathlit-2007-selected#2': ('tangent', 12),
    'mathlit-2008-selected#0': ('tangent', 3),
    'mathlit-2018-selected#1': ('tangent', 0.5),
    'mathlit-2020-selected#5': ('tangent', 1),
    'mathlit-2020-selected#11': ('tangent', 1),
    'mathlit-2024-s3#0': ('tangent', 6),
    'mathlit-2025-s1#17': ('tangent', -2),
    'mathlit-2025-s2#8': ('tangent', -0.5),
    'mathlit-2025-s3#1': ('tangent', 3),
    'math-2022-s1-p1#0': ('rate', 1),
    'math-2022-s1-p1#13': ('tangent', -1),
    'math-2023-final-1#11': ('rate', -4),
    'math-2023-final-1#12': ('tangent', -1 / 6),
    'math-2024-s1-p1#3': ('tangent', 6),
    'math-2024-s2-p1#9': ('dy', 8),
    'math-2024-s2-p1#10': ('rate', 3),
    'math-2024-s2-p1#11': ('tangent', -4),
    'math-2025-s1-p1#11': ('rate', -1),
    'math-2025-s1-p1#18': ('rate', 0.5),
    'math-2025-s1-p1#23': ('tangent', -1),
    'math-2025-s2-p1#5': ('tangent', -1),
    'math-2025-s2-p1#22': ('tangent', -1 / 6),
    'math-2025-s2-p2#28': ('tangent', 2),
    'math-2025-s3#18': ('rate', 4.25),
    'math-2026-trial-1#6': ('tangent', 6),
  };

  test('past questions open the experiment on their own solution', () {
    final exemptions = Exemptions.fromJson(jsonDecode(File('data/regions.json').readAsStringSync()));
    final linked = <String>{};
    for (final f in Directory('data/exams').listSync().whereType<File>()) {
      final exam = Exam.fromJson(jsonDecode(f.readAsStringSync()));
      for (final (i, q) in exam.questions.indexed) {
        if (q.lab?['kind'] != 'secant') continue;
        final key = questionKey(exam.id, i);
        linked.add(key);
        final screen = labScreen(q.lab);
        expect(screen, isA<SecantScreen>(), reason: key);
        expect((screen as SecantScreen).literary, exam.subjectId == 'mathlit', reason: key);
        expect(exemptions.covers(key), isFalse, reason: key);
        final s = screen.preset!;
        final (what, value) = solutions[key]!;
        expect(switch (what) { 'rate' => s.rate, 'dy' => s.dy, _ => s.tangent }, closeTo(value, 1e-9), reason: key);
        expect(q.lab!.containsKey('to'), what != 'tangent', reason: key);
      }
    }
    expect(linked, solutions.keys.toSet());
  });

  test('numbers that are no secant leave no button', () {
    final curve = {'over': [1, 0]};
    expect(labScreen({'kind': 'secant', 'subject': 'math', 'curve': curve, 'from': -1, 'to': 1}), isNull);
    expect(labScreen({'kind': 'secant', 'subject': 'math', 'curve': curve, 'from': 1, 'to': 1}), isNull);
    expect(labScreen({'kind': 'secant', 'subject': 'math', 'curve': <String, dynamic>{}, 'from': 1}), isNull);
  });

  Future<void> open(WidgetTester tester, Widget screen, {Size size = const Size(400, 850)}) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: screen,
      builder: (_, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
    ));
  }

  Finder math(String text) => find.byWidgetPredicate((w) => w is Semantics && (w.properties.label ?? '').contains(text));

  Future<void> show(WidgetTester tester, Finder f) async {
    await tester.scrollUntilVisible(f, 120, scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
  }

  Future<void> tapOn(WidgetTester tester, Finder f) async {
    await show(tester, f);
    await tester.tap(f);
    await tester.pump();
  }

  /// س² from ١ to ٣: rate ٤, tangent ٢.
  const square = Secant(Graph([0, 0, 1]), 1, 3);

  Future<void> run(WidgetTester tester) async {
    for (final k in ['guess-0-2', 'guess-1-2', 'guess-2-2']) {
      await tapOn(tester, find.byKey(ValueKey(k)));
    }
    await tester.tap(find.text('ارسم القاطع وابدأ'));
    await tester.pumpAndSettle();
  }

  for (final literary in [false, true]) {
    testWidgets('guess, move the point, compare (literary: $literary)', (tester) async {
      await open(tester, SecantScreen(literary: literary, preset: square, random: Random(3)), size: const Size(400, 2600));
      await run(tester);
      expect(find.text('قرّب ب من أ حتى يظهر المماس'), findsOneWidget);
      expect(math('= ٤'), findsWidgets);
      for (var i = 0; i < 4; i++) {
        await tapOn(tester, find.text('أقرب'));
      }
      expect(math('= ٢٫٠١'), findsWidgets);
      expect(tester.widget<OutlinedButton>(find.ancestor(of: find.text('أقرب'), matching: find.byWidgetPredicate((w) => w is OutlinedButton))).onPressed, isNull);
      await tester.tap(find.text('قارن بتخمينك'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
      expect(find.text('خمّنت: يزيد'), findsOneWidget); // it falls from ٤ to ٢
      await show(tester, find.text('غيّر الاقتران أو النقطتين'));
      expect(math('معادلة المماس'), literary ? findsNothing : findsWidgets);
      await tester.tap(find.text('تحدَّ نفسك بسؤال جديد'));
      await tester.pumpAndSettle();
      expect(find.text('سؤال تدريبي من التطبيق، وليس سؤالاً وزارياً'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('dragging on the picture moves the point, and never onto the other', (tester) async {
    await open(tester, const SecantScreen(literary: false, preset: square));
    await run(tester);
    final plot = find.byKey(const ValueKey('rate'));
    expect(plot, findsOneWidget);
    // The picture shows س from −٠٫٦ to ٥ at least; أ is at ١.
    await tester.dragFrom(const Offset(230, 200), const Offset(-150, 0));
    await tester.pump();
    await tester.tap(find.text('قرّبها ببطء'));
    await tester.pumpAndSettle();
    expect(find.text('ظهر المماس'), findsOneWidget);
    expect(find.text('قارن بتخمينك'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('every past question opens, on a narrow phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final f in Directory('data/exams').listSync().whereType<File>()) {
      if (!f.path.contains('/math')) continue;
      final exam = Exam.fromJson(jsonDecode(f.readAsStringSync()));
      for (final (i, q) in exam.questions.indexed) {
        if (q.lab == null) continue;
        await open(tester, KeyedSubtree(key: ValueKey('${exam.id}$i'), child: labScreen(q.lab)!), size: const Size(320, 2600));
        await run(tester);
        while (find.text('ظهر المماس').evaluate().isEmpty) {
          await tapOn(tester, find.text('أقرب'));
        }
        await tester.pumpAndSettle();
        await tester.tap(find.text('قارن بتخمينك'));
        await tester.pumpAndSettle();
        await show(tester, find.text('غيّر الاقتران أو النقطتين'));
        expect(tester.takeException(), isNull, reason: '${exam.id}#$i');
      }
    }
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, const SecantScreen(literary: false, preset: square), size: const Size(320, 568));
    await run(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('changing a point starts again, and the question comes back', (tester) async {
    await open(tester, const SecantScreen(literary: true, preset: square), size: const Size(400, 2600));
    await tapOn(tester, find.byTooltip('حرّك ب يساراً'));
    await tapOn(tester, find.byTooltip('حرّك ب يساراً'));
    await tapOn(tester, find.byTooltip('حرّك ب يساراً'));
    await tapOn(tester, find.byTooltip('حرّك ب يساراً')); // jumps over أ
    expect(math('س_٢ = '), findsWidgets);
    await tapOn(tester, find.text('أعد أرقام السؤال'));
    expect(find.text('أعد أرقام السؤال'), findsNothing);
    expect(find.text('أكمل تخميناتك الثلاثة لتشغّل التجربة'), findsOneWidget);
  });

  for (final (literary, branch, title) in [
    (true, 'literary', 'متوسط التغير والمشتقة'),
    (false, 'science', 'متوسط التغير والمماس'),
  ]) {
    testWidgets('past questions of $branch open for practice', (tester) async {
      SharedPreferences.setMockInitialValues({'branch': branch, 'region': 'gaza'});
      await Store.instance.init();
      await open(tester, SecantScreen(literary: literary, random: Random(1)));
      await tester.tap(find.text('4. تحدَّ نفسك'));
      await tester.pump();
      await tester.runAsync(() async {
        await tester.tap(find.textContaining('في الامتحانات السابقة'));
        for (var i = 0; i < 100 && find.textContaining('$title · 1/').evaluate().isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          await tester.pump();
        }
      });
      await tester.pumpAndSettle();
      expect(find.text('$title · 1/15'), findsOneWidget);
    });
  }
}
