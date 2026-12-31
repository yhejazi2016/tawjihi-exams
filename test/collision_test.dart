import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/collision.dart';
import 'package:tawjihi_exams/lab.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/regions.dart';
import 'package:tawjihi_exams/screens/collision_screen.dart';
import 'package:tawjihi_exams/store.dart';

Exam paper(String id) => Exam.fromJson(jsonDecode(File('data/exams/$id.json').readAsStringSync()));

void main() {
  test('the textbook examples', () {
    // Chapter 2, example 1.
    const e = Collision(m1: 4, v1: 2, m2: 2, v2: -2, kind: CollisionKind.elastic);
    expect(e.v1f, closeTo(-2 / 3, 1e-9));
    expect(e.v2f, closeTo(10 / 3, 1e-9));
    // Example 2, mirrored so that the first body is on the left.
    final i = Collision.fromJson({'m1': 3, 'v1': 4, 'm2': 2, 'v2': -6, 'type': 'inelastic', 'v1f': -3});
    expect(i.v2f, closeTo(4.5, 1e-9));
    expect(i.lost, closeTo(26.25, 1e-9));
    // The question on two bodies that stick.
    const s = Collision(m1: 16, v1: 3, m2: 4, v2: -5, kind: CollisionKind.sticky);
    expect((s.v1f, s.v2f), (1.4, 1.4));
  });

  test('momentum is always kept, and kinetic energy only when elastic', () {
    final r = Random(1);
    for (var n = 0; n < 2000; n++) {
      final v2 = r.nextDouble() * 20 - 10;
      final c = Collision(
        m1: .5 + r.nextDouble() * 4.5, v1: v2 + .5 + r.nextDouble() * 10,
        m2: .5 + r.nextDouble() * 4.5, v2: v2,
        kind: CollisionKind.values[n % 3],
      );
      expect(c.pAfter, closeTo(c.pBefore, 1e-6));
      expect(c.v2f, greaterThanOrEqualTo(c.v1f - 1e-9), reason: 'they do not pass through each other');
      expect(c.lost, c.kind == CollisionKind.elastic ? closeTo(0, 1e-6) : greaterThan(0));
    }
  });

  test('numbers read well', () {
    expect([number(3), number(-1.5), number(10 / 3), number(-0.001), number(100)], ['3', '−1.5', '3.33', '0', '100']);
    expect([approx(2.5), approx(10 / 3)], ['= 2.5', '≈ 3.33']);
  });

  test('a new question has four different options and the right one marked', () {
    final r = Random(7);
    for (var turn = 0; turn < 2000; turn++) {
      final q = CollisionChallenge.make(turn, r), c = q.collision;
      expect(q.options.toSet().length, 4);
      expect(c.happens, isTrue);
      expect(q.options[q.answer], switch (turn % 4) {
        0 || 2 => CollisionChallenge.velocity(c.v1f),
        1 => c.kind.label,
        _ => '${number(c.kBefore - c.kAfter)} J',
      });
    }
  });

  // What the solutions in the papers say, by question.
  const solutions = {
    'physics-2022-s1#2': (-3.0, null), // relative velocity, checked below
    'physics-2022-s1#13': (1.0, 1.0),
    'physics-2022-s1#22': (5.0, 5.0),
    'physics-2022-s3#8': (3.0, 3.0),
    'physics-2023-final-1#20': (7.2, 7.2),
    'physics-2023-final-1#21': (-1.0, 2.0),
    'physics-2024-s1#10': (-1.5, 1.5),
    'physics-2024-s2#17': (1.0, 3.0),
    'physics-2024-s3#8': (-20 / 3, 40 / 3),
    'physics-2024-s3#16': (2.0, 4.0),
    'physics-2025-s1#16': (1.0, 1.0),
    'physics-2025-s1#22': (1.0, 1.0),
    'physics-2025-s1#26': (-1.0, 2.0),
    'physics-2025-s2#14': (-1.0, 2.0),
    'physics-2025-s3#3': (1.0, 1.0),
    'physics-2025-s3#6': (0.0, 4.0),
    'physics-2025-s3#18': (1.0, 5.0),
    'physics-2025-s3#26': (1.0, 1.0),
  };

  test('past questions open the experiment on their own solution', () {
    final exemptions = Exemptions.fromJson(jsonDecode(File('data/regions.json').readAsStringSync()));
    final linked = <String>{};
    for (final f in Directory('data/exams').listSync().whereType<File>()) {
      final exam = Exam.fromJson(jsonDecode(f.readAsStringSync()));
      for (final (i, q) in exam.questions.indexed) {
        if (q.lab?['kind'] != 'collision') continue;
        final key = questionKey(exam.id, i);
        linked.add(key);
        expect(labScreen(q.lab), isA<CollisionScreen>(), reason: key);
        expect(q.lab!['note'], isNotEmpty, reason: key);
        expect(exemptions.covers(key), isFalse, reason: '$key is about two dimensions');
        final c = Collision.fromJson(q.lab!), expected = solutions[key];
        if (key == 'physics-2022-s1#2') {
          expect(c.v1f - c.v2f, closeTo(-3, 1e-9));
        } else if (expected != null) {
          expect(c.v1f, closeTo(expected.$1, 1e-9), reason: key);
          expect(c.v2f, closeTo(expected.$2!, 1e-9), reason: key);
        }
      }
    }
    expect(linked.length, 24);
    expect(linked.containsAll(solutions.keys), isTrue);
  });

  test('an experiment this version does not know leaves no button', () {
    expect(labScreen({'kind': 'circuit'}), isNull);
    expect(labScreen({'kind': 'collision', 'm1': 1}), isNull);
    expect(labScreen(null), isNull);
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

  testWidgets('guess, run, compare, then a new question', (tester) async {
    final q = paper('physics-2024-s3').questions[16];
    await open(tester, CollisionScreen(preset: Collision.fromJson(q.lab!), note: q.lab!['note'], random: Random(3)));
    expect(find.text('أكمل تخميناتك الثلاثة لتشغّل التجربة'), findsOneWidget);
    await tapOn(tester, find.text('تتحرك يساراً')); // wrong: it goes on to the right
    await tapOn(tester, find.text('يبقى كما هو'));
    await tapOn(tester, find.text('تقل'));
    await tester.tap(find.text('شغّل التصادم'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('قارن بتخمينك'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
    expect(find.text('خمّنت: تتحرك يساراً'), findsOneWidget);
    expect(find.text('2 × 5 + 1 × (−2) = 8 kg.m/s'), findsOneWidget);
    expect(find.text('2 × 2 + 1 × 4 = 8 kg.m/s'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('12 J'), 120, scrollable: find.byType(Scrollable).last);
    expect(find.text('27 J'), findsOneWidget);
    expect(find.text('12 J'), findsOneWidget);
    await tester.tap(find.text('تحدَّ نفسك بسؤال جديد'));
    await tester.pumpAndSettle();
    expect(find.text('سؤال تدريبي من التطبيق، وليس سؤالاً وزارياً'), findsOneWidget);
    expect(find.text('حلّ أسئلة التصادمات في الامتحانات السابقة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('changing a number starts again, and bodies that never meet do not run', (tester) async {
    await open(tester, const CollisionScreen(preset: Collision(m1: 1, v1: .5, m2: 1, v2: 0, kind: CollisionKind.elastic)));
    await tester.tap(find.byTooltip('أنقص السرعة').first);
    await tester.pump();
    expect(find.text('لا يحدث تصادم بهذه السرعات'), findsOneWidget);
    await tapOn(tester, find.text('أعد أرقام السؤال'));
    expect(find.text('أكمل تخميناتك الثلاثة لتشغّل التجربة'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, const CollisionScreen(), size: const Size(320, 568));
    expect(tester.takeException(), isNull);
  });

  testWidgets('past questions of the experiment open for practice', (tester) async {
    SharedPreferences.setMockInitialValues({'branch': 'science', 'region': 'gaza'});
    await Store.instance.init();
    await open(tester, CollisionScreen(random: Random(1)));
    await tester.tap(find.text('4. تحدَّ نفسك'));
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(find.text('حلّ أسئلة التصادمات في الامتحانات السابقة'));
      for (var i = 0; i < 100 && find.textContaining('التصادمات · 1/').evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
    expect(find.text('التصادمات · 1/15'), findsOneWidget);
  });
}
