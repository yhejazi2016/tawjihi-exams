import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/genetics.dart';
import 'package:tawjihi_exams/lab.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/regions.dart';
import 'package:tawjihi_exams/screens/genetics_screen.dart';
import 'package:tawjihi_exams/store.dart';

Cross named(String title) => scenarios.firstWhere((s) => s.title == title).cross;
Map<String, String> ratios(Cross c) => {for (final e in c.phenotypes.entries) e.key: '${e.value}'};

void main() {
  test('the ratios of the textbook', () {
    expect(ratios(named('صفة مندلية')), {'أرجواني': '3/4', 'أبيض': '1/4'});
    expect(ratios(named('صفتان مستقلتان')), {
      'أصفر، أملس': '9/16', 'أصفر، مجعد': '3/16', 'أخضر، أملس': '3/16', 'أخضر، مجعد': '1/16', //
    });
    expect(ratios(named('سيادة غير تامة')), {'أحمر': '1/4', 'زهري': '1/2', 'أبيض': '1/4'});
    expect(ratios(named('سيادة مشتركة')), {'رزي': '1/2', 'أبيض': '1/2'});
    expect(ratios(named('فصائل الدم')).values, everyElement('1/4'));
    expect(ratios(named('فصائل الدم')).length, 4);
    expect(ratios(named('مرتبطة بالجنس')), {
      'أنثى، سليم': '1/2', 'ذكر، سليم': '1/4', 'ذكر، مصاب بعمى الألوان': '1/4', //
    });
    expect(ratios(named('متأثرة بالجنس')), {
      'ذكر، صلع': '3/8', 'ذكر، شعر طبيعي': '1/8', 'أنثى، صلع': '1/8', 'أنثى، شعر طبيعي': '3/8', //
    });
    expect(ratios(named('جينات قاتلة')), {'أصفر': '2/3', 'رمادي': '1/3'});
    // Morgan's flies in figure 13: 965 and 944 like the parents, 206 and 185 new.
    expect((206 + 185) / (965 + 944 + 206 + 185) * 100, closeTo(17, .01));
    expect(ratios(named('ارتباط وعبور')), {
      'رمادي، أجنحة طبيعية': '41.5%', 'أسود، أجنحة ضامرة': '41.5%', 'رمادي، أجنحة ضامرة': '8.5%', 'أسود، أجنحة طبيعية': '8.5%', //
    });
  });

  test('genotypes are written as the book writes them', () {
    expect(named('جينات قاتلة').fatherGenes, 'AAʸ');
    expect(named('متأثرة بالجنس').fatherGenes, 'b⁺b');
    expect(named('مرتبطة بالجنس').motherGenes, 'XᴬXᵃ');
    expect(named('مرتبطة بالجنس').fatherGenes, 'XᴬY');
    expect(named('مرتبطة بالجنس في الطيور').motherGenes, 'ZᴮW');
    expect(named('ارتباط وعبور').motherGenes, 'BG/bg');
    expect(named('صفتان مستقلتان').fatherGenes, 'YyRr');
  });

  // A second way to the same numbers: thousands of offspring drawn gene by gene
  // from the two parents, without the weights of the class.
  test('every example agrees with offspring drawn one by one', () {
    final r = Random(5);
    for (final s in scenarios) {
      final c = s.cross, seen = <String, int>{};
      var alive = 0;
      List<int?> draw(List<List<int>> p) {
        final first = r.nextInt(2);
        return [
          for (final (i, g) in p.indexed)
            () {
              var h = c.linked && i < 2 ? first : r.nextInt(2);
              if (c.linked && i == 1 && r.nextDouble() * 100 < c.crossing!) h = 1 - h;
              return h < g.length ? g[h] : null;
            }(),
        ];
      }

      for (var k = 0; k < 40000; k++) {
        final f = draw(c.father), m = draw(c.mother);
        final genes = [for (var i = 0; i < f.length; i++) [?f[i], ?m[i]]];
        final male = c.who == Who.plant ? null : !c.sexLinked ? r.nextBool() : c.zw ? m.contains(null) == false : f.contains(null);
        final child = Child(genes, male, 1);
        if (c.dies(child)) continue;
        alive++;
        seen.update(c.phenotype(child), (x) => x + 1, ifAbsent: () => 1);
      }
      expect(seen.keys.toSet(), c.phenotypes.keys.toSet(), reason: s.title);
      for (final e in seen.entries) {
        expect(e.value / alive, closeTo(c.phenotypes[e.key]!.value, .015), reason: '${s.title} ${e.key}');
      }
    }
  });

  test('the working ends at the same probability, for any parents', () {
    final r = Random(9);
    for (final s in scenarios) {
      for (var k = 0; k < 60; k++) {
        List<List<int>> any(bool male) => [
          for (var i = 0; i < s.cross.traits.length; i++)
            () {
              final from = s.cross.choices(i, male: male);
              return from[r.nextInt(from.length)];
            }(),
        ];
        final c = s.cross.copyWith(father: any(true), mother: any(false))..check();
        expect(c.factors.fold(Share(1, 1), (a, f) => a * f.$2), c.targetShare, reason: '${s.title} ${c.fatherGenes} ${c.motherGenes}');
        expect(c.phenotypes.values.fold(0.0, (a, x) => a + x.value), closeTo(1, 1e-9));
        expect(c.sample(40, r).values.fold(0, (a, x) => a + x), 40);
      }
    }
  });

  test('a new question has four different options and the right one marked', () {
    final r = Random(7);
    for (var turn = 0; turn < 1800; turn++) {
      final q = GeneticsChallenge.make(turn, r), right = q.options[q.answer], c = q.cross..check();
      expect(q.options.toSet().length, 4);
      expect(right, switch (turn % GeneticsChallenge.kinds) {
        0 => c.motherGenes,
        3 => anyOf('${c.crossing!.round()}', '${100 - c.crossing!.round()}%'),
        6 => '${1 << c.father.where((g) => g[0] != g[1]).length}',
        _ => '${c.targetShare}',
      }, reason: q.text);
      if (turn % GeneticsChallenge.kinds == 0) {
        // The numbers of the offspring are whole, and fit this parent only.
        final counts = [for (final m in RegExp(r'\((\d+)\)').allMatches(q.text)) int.parse(m[1]!)];
        final shares = c.phenotypes.values.toList(), total = counts.fold(0, (a, b) => a + b);
        for (final (i, n) in counts.indexed) {
          expect(n / total, closeTo(shares[i].value, 1e-9), reason: q.text);
        }
      }
    }
  });

  // What the solutions in the papers say about each target.
  const solutions = {
    'biology-2022-s1#4': '1/16',
    'biology-2022-s1#9': '1/2',
    'biology-2022-s1#18': '1/6',
    'biology-2022-s1#22': '12.5%',
    'biology-2022-s1#25': '1/16',
    'biology-2022-s2#1': '1/2',
    'biology-2022-s2#4': '1/8',
    'biology-2022-s2#8': '3.8%',
    'biology-2022-s2#12': 'صفر',
    'biology-2022-s2#18': '1/2',
    'biology-2022-s3#1': '2/3',
    'biology-2022-s3#4': '1/16',
    'biology-2022-s3#7': '1/2',
    'biology-2022-s3#10': '4.5%',
    'biology-2022-s3#16': '3/64',
    'biology-2022-s3#19': '1/4',
    'biology-2023-final-1#4': '1/32',
    'biology-2023-final-1#11': '1/16',
    'biology-2023-final-1#15': '1/2',
    'biology-2023-final-1#19': '1/12',
    'biology-2023-final-1#23': '1/8',
    'biology-2023-final-1#27': '1/4',
    'biology-2023-final-1#31': '5%',
    'biology-2024-s1#3': '1/4',
    'biology-2024-s1#10': '3/8',
    'biology-2024-s1#13': '1/8',
    'biology-2024-s1#20': 'صفر',
    'biology-2024-s1#23': '2/3',
    'biology-2024-s2#1': '1/4',
    'biology-2024-s2#4': 'صفر',
    'biology-2024-s2#10': '1/8',
    'biology-2024-s2#13': '1/16',
    'biology-2024-s2#18': '1/8',
    'biology-2024-s3#1': '1/4',
    'biology-2024-s3#14': '1/4',
    'biology-2024-s3#17': '1/2',
    'biology-2024-s3#20': '3/4',
    'biology-2025-s1#4': '1/4',
    'biology-2025-s1#14': '1/4',
    'biology-2025-s1#15': '1/4',
    'biology-2025-s1#21': '1/8',
    'biology-2025-s1#30': '1/6',
    'biology-2025-s2#4': '1',
    'biology-2025-s2#11': '1/2',
    'biology-2025-s2#19': 'صفر',
    'biology-2025-s2#24': '1/3',
    'biology-2025-s2#32': '1/8',
    'biology-2025-s2#35': '1/2',
    'biology-2025-s3#1': '1',
    'biology-2025-s3#3': '2/3',
    'biology-2025-s3#17': '1/32',
    'biology-2025-s3#23': '1/2',
    'biology-2025-s3#30': '1/2',
    'biology-2025-s3#32': '1/32',
  };

  test('past questions open the experiment on their own solution', () {
    final exemptions = Exemptions.fromJson(jsonDecode(File('data/regions.json').readAsStringSync()));
    final linked = <String>{};
    for (final f in Directory('data/exams').listSync().whereType<File>()) {
      final exam = Exam.fromJson(jsonDecode(f.readAsStringSync()));
      for (final (i, q) in exam.questions.indexed) {
        if (q.lab?['kind'] != 'genetics') continue;
        final key = questionKey(exam.id, i), c = Cross.fromJson(q.lab!);
        linked.add(key);
        expect(labScreen(q.lab), isA<GeneticsScreen>(), reason: key);
        expect(q.lab!['note'], isNotEmpty, reason: key);
        expect(exemptions.covers(key), isFalse, reason: key);
        expect(c.show(c.targetShare), solutions[key], reason: key);
        expect(c.factors.fold(Share(1, 1), (a, f) => a * f.$2), c.targetShare, reason: key);
      }
    }
    expect(linked, solutions.keys.toSet());
  });

  test('a cross that cannot be made leaves no button', () {
    expect(labScreen({'kind': 'genetics', 'who': 'plant'}), isNull);
    final trait = {'name': 'x', 'rule': 'complete', 'alleles': ['A', 'a'], 'looks': ['م', 'ن'], 'on': 'X'};
    Map<String, dynamic> lab(String f, String m) =>
        {'kind': 'genetics', 'who': 'human', 'traits': [trait], 'father': [f], 'mother': [m]};
    expect(labScreen(lab('A', 'Aa')), isNotNull);
    expect(labScreen(lab('Aa', 'Aa')), isNull); // a man has one X
    expect(labScreen(lab('Q', 'Aa')), isNull);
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
    await tester.scrollUntilVisible(f, 120, scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first);
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  const kinds = 'كم نوعاً من الغاميتات ينتج', looks = 'كم طرازاً شكلياً يظهر في النسل، دون النظر إلى الجنس؟';

  testWidgets('guess, fill the table, compare, then a new question', (tester) async {
    await open(tester, GeneticsScreen(random: Random(3)));
    expect(find.text('أكمل تخميناتك الثلاثة لتشغّل التجربة'), findsOneWidget);
    await tapOn(tester, find.byKey(const ValueKey('$kinds النبات الأول؟: 2')));
    await tapOn(tester, find.byKey(const ValueKey('$looks: 2')));
    await tapOn(tester, find.byKey(const ValueKey('ما احتمال ظهور: أبيض؟: 1/2'))); // wrong
    await tester.tap(find.text('املأ جدول التزاوج'));
    await tester.pumpAndSettle();
    expect(find.text('pp'), findsWidgets);
    await tapOn(tester, find.text('400 فرد'));
    expect(find.text('ما ظهر من 400'), findsOneWidget);
    await tester.tap(find.text('قارن بتخمينك'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
    expect(find.byIcon(Icons.cancel), findsOneWidget);
    await tester.tap(find.text('تحدَّ نفسك بسؤال جديد'));
    await tester.pumpAndSettle();
    expect(find.text('سؤال تدريبي من التطبيق، وليس سؤالاً وزارياً'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('every pattern and every linked question fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final labs = [
      for (final s in scenarios) s.cross,
      for (final f in Directory('data/exams').listSync().whereType<File>().where((f) => f.path.contains('biology')))
        for (final q in Exam.fromJson(jsonDecode(f.readAsStringSync())).questions)
          if (q.lab?['kind'] == 'genetics') Cross.fromJson(q.lab!),
    ];
    for (final (i, c) in labs.indexed) {
      await open(tester, GeneticsScreen(key: ValueKey(i), preset: c, note: 'ملاحظة'), size: const Size(320, 640));
      final state = [
        ('$kinds ${c.who.father}؟', '${c.fromFather.length}'),
        (looks, '${c.kindsOfLooks}'),
        ('ما احتمال ظهور: ${c.target.label}؟', c.show(c.targetShare)),
      ];
      for (final (q, a) in state) {
        await tapOn(tester, find.byKey(ValueKey('$q: $a')));
      }
      await tester.tap(find.text('املأ جدول التزاوج'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$i ${c.fatherGenes}');
      await tester.tap(find.text('قارن بتخمينك'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle), findsWidgets, reason: '$i ${c.fatherGenes}');
      expect(find.byIcon(Icons.cancel), findsNothing, reason: '$i ${c.fatherGenes}');
      await tester.scrollUntilVisible(
        find.text('غيّر الأبوين وجرّب من جديد'), 200,
        scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first,
      );
      expect(tester.takeException(), isNull, reason: '$i ${c.fatherGenes}');
    }
  });

  testWidgets('past questions of the experiment open for practice', (tester) async {
    SharedPreferences.setMockInitialValues({'branch': 'science', 'region': 'gaza'});
    await Store.instance.init();
    await open(tester, GeneticsScreen(random: Random(1)));
    await tester.tap(find.text('4. تحدَّ نفسك'));
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(find.text('حلّ أسئلة الوراثة السابقة'));
      for (var i = 0; i < 100 && find.textContaining('الوراثة · 1/').evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
    expect(find.text('الوراثة · 1/15'), findsOneWidget);
  });
}
