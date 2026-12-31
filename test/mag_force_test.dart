import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/lab.dart';
import 'package:tawjihi_exams/mag_force.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/regions.dart';
import 'package:tawjihi_exams/screens/mag_force_screen.dart';
import 'package:tawjihi_exams/store.dart';

Matcher near(double x) => closeTo(x, x.abs() * .01);

void main() {
  test('the textbook examples', () {
    // Example 1 (b, c): 8.4 μC at 100 m/s in 0.3 T to the right.
    const p = Particle('', 8.4e-6, 1);
    const b = MagRun(particle: p, v: 100, b: .3, vDir: Dir.up, bDir: Dir.right);
    expect(b.force, near(2.52e-4));
    expect(b.forceDir, Dir.into);
    final c = b.copyWith(vDir: Dir.left);
    expect(c.force, 0);
    expect(c.circles, isFalse);
    // Example 3.
    const e = MagRun(particle: Particle('', 3.2e-19, 4e-28), v: 1e7, b: .1);
    expect(e.force, near(3.2e-13));
    expect(e.radius, near(.125));
    expect(e.period, near(7.87e-8));
    // Example 7: 0.1 N/C and 4 × 10⁻⁴ T let 250 m/s through.
    expect(const MagRun(particle: p, v: 250, b: 4e-4, e: .1).winner, 0);
    // Figure 7-6: a positive charge going up, field into the page, is pushed left.
    expect(const MagRun(particle: p, v: 1, b: 1, vDir: Dir.up).forceDir, Dir.left);
  });

  test('the path obeys the force: checked against a step-by-step simulation', () {
    for (final particle in [Particle.proton, Particle.electron]) {
      for (final vd in [Dir.right, Dir.left, Dir.up, Dir.down]) {
        for (final bd in Dir.all) {
          final run = MagRun(particle: particle, v: 2e6, b: .2, vDir: vd, bDir: bd);
          if (!run.circles) continue;
          var p = [0.0, 0.0, 0.0];
          var v = [vd.x * run.v, vd.y * run.v, vd.z * run.v];
          final f = [bd.x * run.b, bd.y * run.b, bd.z * run.b];
          const n = 4000;
          final dt = run.period * .3 / n, k = particle.q / particle.m;
          List<double> acc(List<double> v) => [
            k * (v[1] * f[2] - v[2] * f[1]), k * (v[2] * f[0] - v[0] * f[2]), k * (v[0] * f[1] - v[1] * f[0]),
          ];
          for (var i = 0; i < n; i++) {
            final a = acc(v);
            final mid = [for (var j = 0; j < 3; j++) v[j] + a[j] * dt / 2], a2 = acc(mid);
            p = [for (var j = 0; j < 3; j++) p[j] + mid[j] * dt];
            v = [for (var j = 0; j < 3; j++) v[j] + a2[j] * dt];
          }
          final (x, y, z) = run.at(.3);
          for (final (got, want) in [(x, p[0]), (y, p[1]), (z, p[2])]) {
            expect(got, closeTo(want, run.radius * .001));
          }
        }
      }
    }
  });

  test('between the plates: the exact path, for both signs and any speed', () {
    for (final particle in [Particle.proton, Particle.electron]) {
      for (final ratio in [.5, 1.0, 1.5]) {
        final run = MagRun(particle: particle, v: 2e6 * ratio, b: .2, e: 4e5);
        final k = particle.q / particle.m, unit = particle.m * run.e! / (particle.q.abs() * run.b * run.b);
        var (x, y, vx, vy) = (0.0, 0.0, run.v, 0.0);
        const n = 20000;
        final dt = 1.5 / run.omega / n;
        for (var i = 0; i < n; i++) {
          // v × B with B into the page, and E down.
          final ax = -k * vy * run.b, ay = k * (vx * run.b - run.e!);
          final mx = vx + ax * dt / 2, my = vy + ay * dt / 2;
          x += mx * dt;
          y += my * dt;
          vx += -k * my * run.b * dt;
          vy += k * (mx * run.b - run.e!) * dt;
        }
        final (gx, gy) = run.between(1.5);
        expect(gx * unit, closeTo(x, unit * .001));
        expect(gy * unit, closeTo(y, unit * .001));
        expect(gy.abs() < 1e-9 ? 0 : gy.sign, run.bend);
      }
    }
  });

  test('numbers read well', () {
    expect(
      [0.0, .125, 300.0, 3.2e-13, -1.6e-19, 2e6, .04, 1000.0, 9.999e5].map(sci),
      ['0', '0.125', '300', '3.2 × 10⁻¹³', '−1.6 × 10⁻¹⁹', '2 × 10⁶', '0.04', '1 × 10³', '1 × 10⁶'],
    );
    expect([sciEq(.125), sciEq(1 / 3)], ['= 0.125', '≈ 0.333']);
  });

  test('a new question has four different options and the right one marked', () {
    final r = Random(7);
    for (var turn = 0; turn < 3000; turn++) {
      final q = MagChallenge.make(turn, r), run = q.run, right = q.options[q.answer];
      expect(q.options.toSet().length, 4);
      switch (turn % 5) {
        case 0:
          expect(right, run.forceDir.toward);
        case 1:
          expect(right, '${sci(run.particle.m * run.v / (run.q * run.b))} m');
        case 2:
          expect(right, ['ينحرف نحو الأسفل', 'يكمل في خط مستقيم', 'ينحرف نحو الأعلى'][run.bend + 1]);
        case 3:
          final speed = q.text.contains('سرعته فقط'), period = q.text.contains('لزمنه الدوري');
          final after = speed ? run.copyWith(v: run.v * 2) : run.copyWith(b: run.b * 2);
          final ratio = period ? after.period / run.period : after.radius / run.radius;
          expect(right, {2.0: 'يتضاعف', .5: 'يقل إلى النصف', 1.0: 'يبقى كما هو'}[(ratio * 1000).round() / 1000]);
        default:
          expect(right, run.force == 0 ? 'صفر' : '${sci(run.force)} N');
      }
    }
  });

  // What the solutions in the papers say: force, its direction, radius, period.
  const solutions = <String, (double?, Dir?, double?, double?)>{
    'physics-2022-s1#21': (1.6e-5, Dir.up, null, null),
    'physics-2022-s2#11': (null, null, .114, 1.64e-6),
    'physics-2022-s3#13': (3.2e-13, null, .125, null),
    'physics-2023-final-1#14': (null, null, .125, 7.85e-8),
    'physics-2023-final-1#25': (6.4e-19, Dir.out, null, null), // −Y when +Z is up
    'physics-2023-final-1#26': (2.88e-18, Dir.right, null, null),
    'physics-2024-s2#13': (1.2e-2, Dir.out, null, null),
    'physics-2025-s1#24': (4.8e-12, null, null, 4.37e-8),
    'physics-2025-s3#23': (0, null, null, null),
  };
  // Velocity selectors: which force wins.
  const selectors = {
    'physics-2022-s1#11': 1, 'physics-2024-s1#21': 0, 'physics-2024-s2#7': 0, 'physics-2025-s2#9': 1,
    'physics-2025-s3#16': 0,
  };

  test('past questions open the experiment on their own solution', () {
    final exemptions = Exemptions.fromJson(jsonDecode(File('data/regions.json').readAsStringSync()));
    final linked = <String>{};
    for (final f in Directory('data/exams').listSync().whereType<File>()) {
      final exam = Exam.fromJson(jsonDecode(f.readAsStringSync()));
      for (final (i, q) in exam.questions.indexed) {
        if (q.lab?['kind'] != 'mag-force') continue;
        final key = questionKey(exam.id, i), run = MagRun.fromJson(q.lab!);
        linked.add(key);
        expect(labScreen(q.lab), isA<MagForceScreen>(), reason: key);
        expect(q.topic, 'physics-mag-force', reason: key);
        expect(q.lab!['note'], isNotEmpty, reason: key);
        expect(exemptions.covers(key), isFalse, reason: key);
        expect(run.selector, selectors.containsKey(key), reason: key);
        if (run.selector) expect(run.winner, selectors[key], reason: key);
        final (force, dir, radius, period) = solutions[key] ?? (null, null, null, null);
        if (force != null) expect(run.force, near(force), reason: key);
        if (dir != null) expect(run.forceDir, dir, reason: key);
        if (radius != null) expect(run.radius, near(radius), reason: key);
        if (period != null) expect(run.period, near(period), reason: key);
      }
    }
    expect(linked.length, 21);
    expect(linked.containsAll([...solutions.keys, ...selectors.keys]), isTrue);
  });

  test('numbers that are not a run leave no button', () {
    expect(labScreen({'kind': 'mag-force', 'q': 1}), isNull);
    expect(
      labScreen({'kind': 'mag-force', 'q': 1, 'm': 0, 'v': 1, 'B': 1, 'v_dir': 'up', 'B_dir': 'in'}), isNull,
    );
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
    await tester.tap(find.text('أطلق الجسيم'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('قارن بتخمينك'));
    await tester.pumpAndSettle();
  }

  testWidgets('guess, run, compare, double the speed, then a new question', (tester) async {
    await open(tester, MagForceScreen(random: Random(3)));
    expect(find.text('أكمل تخميناتك الثلاثة لتشغّل التجربة'), findsOneWidget);
    await watch(tester, ['اتجاه القوة المغناطيسية لحظة الدخول: نحو الأعلى', 'شكل المسار: دائرة', 'مقدار السرعة داخل المجال: يزيد']); // the last is wrong
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
    expect(find.text('خمّنت: يزيد'), findsOneWidget);
    await tapOn(tester, find.text('ضاعف السرعة'));
    await tester.pumpAndSettle();
    await watch(tester, ['اتجاه القوة المغناطيسية لحظة الدخول: نحو الأعلى', 'شكل المسار: دائرة', 'مقدار السرعة داخل المجال: يبقى كما هو']);
    expect(find.byIcon(Icons.check_circle), findsNWidgets(3));
    await tester.scrollUntilVisible(
      find.textContaining('تغيّرت السرعة وحدها'), 120, scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('تحدَّ نفسك بسؤال جديد'));
    await tester.pumpAndSettle();
    expect(find.text('سؤال تدريبي من التطبيق، وليس سؤالاً وزارياً'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the velocity selector lets E / B through', (tester) async {
    await open(tester, const MagForceScreen(preset: MagRun(particle: Particle.electron, v: 2e6, b: .2, e: 4e5)));
    await watch(tester, [
      'اتجاه القوة المغناطيسية عند الدخول: نحو الأسفل', 'أي القوتين أكبر؟: متساويتان',
      'مسار الجسيم بين اللوحين: يكمل مستقيماً',
    ]);
    expect(find.byIcon(Icons.check_circle), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, const MagForceScreen(), size: const Size(320, 568));
    await watch(tester, ['اتجاه القوة المغناطيسية لحظة الدخول: نحو الأعلى', 'شكل المسار: دائرة', 'مقدار السرعة داخل المجال: يزيد']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('past questions of the experiment open for practice', (tester) async {
    SharedPreferences.setMockInitialValues({'branch': 'science', 'region': 'gaza'});
    await Store.instance.init();
    await open(tester, MagForceScreen(random: Random(1)));
    await tester.tap(find.text('4. تحدَّ نفسك'));
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(find.text('حلّ أسئلة القوة المغناطيسية السابقة'));
      for (var i = 0; i < 100 && find.textContaining('القوة المغناطيسية · 1/').evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
    expect(find.text('القوة المغناطيسية · 1/15'), findsOneWidget);
  });
}
