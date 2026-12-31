import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/circuit.dart';
import 'package:tawjihi_exams/lab.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/regions.dart';
import 'package:tawjihi_exams/screens/circuit_screen.dart';
import 'package:tawjihi_exams/store.dart';

typedef B = CircuitBranch;
Matcher near(double x) => closeTo(x, max(x.abs() * .01, 1e-9));

/// Checks both laws and the energy balance without using the formula for V_ab.
void obeysKirchhoff(Circuit c, {String? reason}) {
  final i = c.currents;
  expect(i.reduce((a, b) => a + b), closeTo(0, 1e-9), reason: reason);
  for (final (x, y) in c.loops) {
    final up = c.branches[x], down = c.branches[y];
    expect(up.e - i[x] * up.total - down.e + i[y] * down.total, closeTo(0, 1e-9), reason: reason);
    final walk = c.walk((x, y));
    expect(walk.last.$2, 0, reason: reason);
    expect(walk[walk.length - 2].$2, 0, reason: reason);
    // The two climbs meet at a.
    expect(walk[7].$2, closeTo(walk[8].$2, 1e-9), reason: reason);
    expect(walk[7].$2, closeTo(c.vab, 1e-9), reason: reason);
    expect([for (final (k, p) in walk.indexed) if (k > 0 && p.$1 < walk[k - 1].$1) p], isEmpty);
  }
  expect(c.powerIn, closeTo(c.powerOut, 1e-9), reason: reason);
}

/// Puts the signed currents in a written equation and returns left − right.
double balance(String equation, Circuit c) {
  final s = c.assumed;
  double side(String text) {
    var sum = 0.0;
    for (final m in RegExp(r'([−+]?)\s*([\d.]+)?\s*(I[₁₂₃])?').allMatches(text)) {
      if (m[2] == null && m[3] == null) continue;
      final k = m[3] == null ? null : '₁₂₃'.indexOf(m[3]![1]);
      sum += (m[1] == '−' ? -1 : 1) * double.parse(m[2] ?? '1') * (k == null ? 1 : c.current(k) * s[k]);
    }
    return sum;
  }

  final [left, right] = equation.split(' = ');
  return side(left) - side(right);
}

void main() {
  test('the textbook examples', () {
    // Example 11: 0.5, 3 and 3.5 A, and 115.5 W in and out.
    const c = Circuit([B(e: 11, load: 2), B(load: 4), B(e: 33, load: 6)]);
    expect(c.currents, [closeTo(-.5, 1e-9), closeTo(-3, 1e-9), closeTo(3.5, 1e-9)]);
    expect(c.powerIn, near(115.5));
    expect(c.charged(0), isTrue);
    // Example 10: 2/3 A, 2/3 A and none in the 20 V battery.
    const d = Circuit([B(e: 20, load: 10), B(load: 30), B(e: 40, load: 30)]);
    expect(d.current(0), 0);
    expect(d.current(2), near(2 / 3));
    // Example 7: 25 V with 0.2 Ω gives 23.4 V at 8 A, and 26.6 V when charged.
    const give = Circuit([B(e: 25, r: .2), B(load: 23.4 / 8), B(open: true)]);
    expect(give.terminal(0), near(23.4));
    const take = Circuit([B(e: 25, r: .2), B(load: 1, open: true), B(e: 33, load: .8)]);
    expect(take.terminal(0), near(26.6));
  });

  test('any circuit obeys both laws, and so does the written working', () {
    final r = Random(5);
    var ran = 0;
    for (var n = 0; n < 4000; n++) {
      final c = Circuit([
        for (var k = 0; k < 3; k++)
          B(
            e: [0.0, 0.0, 6.0, 12.0, 20.0, -9.0, -15.0][r.nextInt(7)], r: [0.0, 1.0, .5][r.nextInt(3)],
            load: [0.0, 1.0, 4.0, 10.0][r.nextInt(4)], open: r.nextInt(5) == 0,
          ),
      ]);
      if (c.problem != null) continue;
      ran++;
      obeysKirchhoff(c);
      if (c.loops.isEmpty) continue;
      expect(balance(c.junction, c), closeTo(0, 1e-9), reason: c.junction);
      for (final loop in c.loops) {
        expect(balance(c.equation(loop), c), closeTo(0, 1e-9), reason: c.equation(loop));
      }
    }
    expect(ran, greaterThan(2000));
  });

  test('the working reads as in the book', () {
    const c = Circuit([B(e: 10, r: 1, load: 7), B(load: 8), B(e: 14, load: 1)]);
    expect(c.junction, 'I₁ + I₃ = I₂');
    expect(c.equation((0, 1)), '10 − 8 I₁ − 8 I₂ = 0');
    expect(c.equation((1, 2)), '8 I₂ − 14 + I₃ = 0');
  });

  test('a new question has four different options and the right one marked', () {
    final r = Random(7);
    for (var turn = 0; turn < 3000; turn++) {
      final q = CircuitChallenge.make(turn, r), c = q.circuit, right = q.options[q.answer];
      expect(q.options.toSet().length, 4);
      expect(c.problem, isNull);
      obeysKirchhoff(c);
      final value = double.parse(right.split(' ').first);
      switch (turn % 5) {
        case 0:
          expect(value, near(c.current(1).abs()));
        case 1:
          expect(value, near(c.current(0)));
        case 2:
          expect(value, near(c.terminal(2)));
        case 3:
          expect(value, near(q.solved.vab));
          expect(q.solved.branches[2].open, isTrue);
        default:
          expect(value, near(c.current(1).abs()));
          expect(right, endsWith(toward(c.current(1))));
      }
    }
  });

  // What the solutions in the papers say: V_ab, and the currents towards a.
  const solutions = <String, (double, List<double?>)>{
    'physics-2022-s1#19': (-.75, [3.19, .375, -3.56]),
    'physics-2022-s1#26': (8, [4, null, null]),
    'physics-2022-s2#2': (8, [.25, .75, -1]),
    'physics-2022-s3#5': (6, [3, -1, -2]),
    'physics-2023-final-1#12': (-10.4, [-2.4, 2.6, -.2]),
    'physics-2023-final-1#23': (8, [2, null, -2 / 3]),
    'physics-2024-s1#6': (0, [5, -5, 0]),
    'physics-2024-s2#10': (4, [2, -6, 4]),
    'physics-2024-s2#20': (6, [3, null, null]),
    'physics-2024-s3#9': (2, [-.3, -.5, .8]),
    'physics-2025-s1#8': (24, [null, null, null]),
    'physics-2025-s1#23': (11, [-.6, 1.8, -1.2]),
    'physics-2025-s2#7': (20, [2, null, null]),
    'physics-2025-s2#8': (8, [2, -2, 0]),
    'physics-2025-s2#21': (12, [1, -4, 3]),
    'physics-2025-s3#22': (12, [-.5, -3, 3.5]),
  };

  test('past questions open the experiment on their own solution', () {
    final exemptions = Exemptions.fromJson(jsonDecode(File('data/regions.json').readAsStringSync()));
    final linked = <String, Circuit>{};
    for (final f in Directory('data/exams').listSync().whereType<File>()) {
      final exam = Exam.fromJson(jsonDecode(f.readAsStringSync()));
      for (final (i, q) in exam.questions.indexed) {
        if (q.lab?['kind'] != 'circuit') continue;
        final key = questionKey(exam.id, i), c = Circuit.fromJson(q.lab!);
        linked[key] = c;
        expect(labScreen(q.lab), isA<CircuitScreen>(), reason: key);
        expect(q.topic, 'physics-circuits', reason: key);
        expect(q.lab!['note'], isNotEmpty, reason: key);
        expect(exemptions.covers(key), isFalse, reason: key);
        obeysKirchhoff(c, reason: key);
        if (solutions[key] case (final vab, final currents)) {
          expect(c.vab, near(vab), reason: key);
          for (final (k, want) in currents.indexed) {
            if (want != null) expect(c.current(k), near(want), reason: '$key ${symbol(k)}');
          }
        }
      }
    }
    expect(linked.length, 20);
    expect(linked.keys, containsAll(solutions.keys));
    Circuit opened(String key, int i) => linked[key]!.change(i, linked[key]!.branches[i].copyWith(open: true));
    // The answers that need the switch or the battery's own reading.
    expect(opened('physics-2025-s1#8', 2).vab, near(30));
    expect(opened('physics-2022-s3#5', 2).current(0), near(1));
    expect(linked['physics-2024-s3#3']!.terminal(0), near(26.6));
    expect(linked['physics-2022-s1#7']!.terminal(0), greaterThan(12));
    expect(opened('physics-2022-s3#9', 1).terminal(0), 12);
    expect(linked['physics-2022-s2#2']!.terminal(1), near(13.25));
    // The three lamp circuits: 1 has twice the current of 2, and 3 of 1.
    final three = linked['physics-2023-final-1#6']!, one = opened('physics-2023-final-1#6', 2);
    final two = one.change(1, one.branches[1].copyWith(load: 12));
    expect(three.current(0) / one.current(0), near(2));
    expect(one.current(0) / two.current(0), near(2));
  });

  test('what is not a circuit leaves no button', () {
    for (final branches in [
      [{'e': 1, 'R': 1}],
      [{'R': 1}, {'R': 1}, {'R': 1}],
      [{'e': 1}, {'e': 2}, {'R': 1}],
      [{'e': 1, 'R': -1}, {'R': 1}, {'R': 1}],
    ]) {
      expect(labScreen({'kind': 'circuit', 'branches': branches}), isNull);
    }
    expect(labScreen({'kind': 'circuit'}), isNull);
  });

  Future<void> open(WidgetTester tester, Widget screen, {Size size = const Size(360, 740)}) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: screen,
      builder: (_, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
    ));
  }

  Future<void> tapOn(WidgetTester tester, Finder f) async {
    await tester.scrollUntilVisible(f, 120, scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pump();
  }

  Future<void> watch(WidgetTester tester, List<String> guesses) async {
    for (final g in guesses) {
      await tapOn(tester, find.byKey(ValueKey(g)));
    }
    await tester.tap(find.text('شغّل الدارة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('قارن بتخمينك'));
    await tester.pumpAndSettle();
  }

  testWidgets('guess, run, compare, open a switch, then a new question', (tester) async {
    await open(tester, CircuitScreen(random: Random(3)));
    expect(find.text('أكمل تخميناتك الثلاثة لتشغّل الدارة'), findsOneWidget);
    await watch(tester, [
      'اتجاه التيار في الفرع الأيمن: نحو a', 'الفرع الذي يمر فيه أكبر تيار: الأوسط',
      'فرق الجهد بين قطبي بطارية الفرع الأيمن: أكبر منها', // wrong: it supplies
    ]);
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
    expect(find.text('خمّنت: أكبر منها'), findsOneWidget);
    await tapOn(tester, find.text('افتح مفتاح الفرع الأيمن'));
    await tester.pumpAndSettle();
    await watch(tester, [
      'اتجاه التيار في الفرع الأوسط: نحو b', 'الفرع الذي يمر فيه أكبر تيار: أكثر من فرع بالتساوي',
      'فرق الجهد بين قطبي بطارية الفرع الأيسر: أقل من قوتها الدافعة',
    ]);
    expect(find.byIcon(Icons.check_circle), findsNWidgets(3));
    await tester.scrollUntilVisible(
      find.text('هذه الدارة والتي قبلها'), 120, scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('تحدَّ نفسك بسؤال جديد'));
    await tester.pumpAndSettle();
    expect(find.text('سؤال تدريبي من التطبيق، وليس سؤالاً وزارياً'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a circuit that cannot run says why', (tester) async {
    await open(tester, const CircuitScreen(preset: Circuit([B(e: 12), B(load: 4), B(load: 4)])));
    await tapOn(tester, find.byKey(const ValueKey('اختر فرعاً لتغيّره: الأيمن')));
    await tapOn(tester, find.byTooltip('أنقص مقاومة الفرع الأيمن'));
    for (var i = 0; i < 3; i++) {
      await tapOn(tester, find.byTooltip('أنقص مقاومة الفرع الأيمن'));
    }
    expect(find.text('عدّل الدارة لتشغّلها'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('دائرة قصر'), 120, scrollable: find.byType(Scrollable).last);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, const CircuitScreen(), size: const Size(320, 568));
    await watch(tester, [
      'اتجاه التيار في الفرع الأيمن: نحو a', 'الفرع الذي يمر فيه أكبر تيار: الأوسط',
      'فرق الجهد بين قطبي بطارية الفرع الأيمن: يساويها',
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('past questions of the experiment open for practice', (tester) async {
    SharedPreferences.setMockInitialValues({'branch': 'science', 'region': 'gaza'});
    await Store.instance.init();
    await open(tester, CircuitScreen(random: Random(1)));
    await tester.tap(find.text('4. تحدَّ نفسك'));
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(find.text('حلّ أسئلة الدارات السابقة'));
      for (var i = 0; i < 100 && find.textContaining('الدارات وكيرتشوف · 1/').evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
    expect(find.text('الدارات وكيرتشوف · 1/15'), findsOneWidget);
  });
}
