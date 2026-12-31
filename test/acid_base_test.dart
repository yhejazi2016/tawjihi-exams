import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/acid_base.dart';
import 'package:tawjihi_exams/lab.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/regions.dart';
import 'package:tawjihi_exams/screens/acid_base_screen.dart';
import 'package:tawjihi_exams/store.dart';

void main() {
  Mix titration(double addMl) =>
      Mix(solution: Substance.hcl, c: .1, ml: 25, added: Substance.naoh, addC: .1, addMl: addMl);

  test('follows the titration table of the textbook, page 81', () {
    expect(titration(5).before.pH, closeTo(1, 1e-9));
    for (final (ml, pH) in [(5.0, 1.18), (10.0, 1.37), (25.0, 7.0), (30.0, 11.96)]) {
      expect(titration(ml).after.pH, closeTo(pH, .01), reason: '$ml mL');
    }
    expect(titration(5).neutralMl, closeTo(25, 1e-9));
  });

  test("agrees with the textbook's worked examples", () {
    const hf = Substance(Nature.weakAcid, 'HF', k: 6.8e-4, ion: 'F⁻');
    const pyridine = Substance(Nature.weakBase, 'C₅H₅N', k: 1.4e-9, ion: 'C₅H₅NH⁺');
    const formic = Substance(Nature.weakAcid, 'HCOOH', k: 1.8e-4, ion: 'HCOO⁻');
    // Example 11: HF 0.4 M, then 0.2 mol of KF in a litre.
    final common = Mix(solution: hf, c: .4, ml: 1000, added: hf.saltNamed('KF'), addMol: .2);
    expect(common.before.pH, closeTo(1.78, .01));
    expect(common.after.pH, closeTo(2.87, .01));
    // Example 10: pyridine 0.01 M.
    expect(
      Mix(solution: pyridine, c: .01, ml: 1000, added: Substance.hcl, addMol: .001).before.pH,
      closeTo(8.57, .01),
    );
    // Example 13: the formic acid buffer resists both.
    Mix buffer(Substance s) =>
        Mix(solution: formic, c: .1, ml: 1000, salt: formic.saltNamed('HCOONa'), saltC: .1, added: s, addMol: .01);
    expect(buffer(Substance.hcl).before.pH, closeTo(3.74, .01));
    expect(buffer(Substance.hcl).after.pH, closeTo(3.65, .01));
    expect(buffer(Substance.naoh).after.pH, closeTo(3.83, .01));
    // Example 15: HCl 300 mL with Ba(OH)₂ 200 mL, both 0.1 M.
    const barium = Substance(Nature.strongBase, 'Ba(OH)₂', each: 2);
    expect(
      const Mix(solution: barium, c: .1, ml: 200, added: Substance.hcl, addC: .1, addMl: 300).after.pH,
      closeTo(12.3, .01),
    );
  });

  test('salts in water act as the textbook says', () {
    Mix salt(Substance s) => Mix(solution: Substance.water, ml: 50, added: s, addMol: .005);
    expect(salt(Substance.ammonium).after.side, -1);
    expect(salt(Substance.nacl).after.pH, 7);
    expect(salt(Substance.acetate).after.side, 1);
  });

  test('the curve rises without breaks for every beaker and base', () {
    final weak = Mix(solution: Substance.acetic, c: .1, ml: 50, added: Substance.naoh, addC: .1, addMl: 100);
    for (final mix in [titration(50), weak]) {
      var last = mix.before.pH;
      for (var i = 1; i <= 1000; i++) {
        final pH = mix.at(i / 1000).pH;
        // Only the ends may be off by what the textbook's formula neglects.
        expect(pH, greaterThanOrEqualTo(last - (i == 1 || i == 1000 ? .05 : 1e-9)), reason: '${mix.solution.formula} $i');
        last = pH;
      }
    }
    // Half the acid used up: pH = pKa. All of it: a basic salt, not 7.
    expect(weak.at(.25).pH, closeTo(-log(1.8e-5) / ln10, .01));
    expect(weak.at(.5).method, Method.basicSalt);
    expect(weak.at(.5).pH, closeTo(8.72, .02));
  });

  test('writes numbers as the papers do', () {
    expect([sci(1.8e-5), sci(1e-7), sci(.0667), sci(.25), sci(9.996e-5), sci(100), sci(.001)], [
      '1.8 × 10⁻⁵', '1 × 10⁻⁷', '0.0667', '0.25', '1 × 10⁻⁴', '100', '0.001',
    ]);
  });

  /// pH after the addition (or before it), from our worked solutions.
  const solutions = {
    '2022-s1#18': 1.0, '2022-s1#22': 3.74, '2022-s2#7': 3.17, '2022-s2#17': 7.0, '2022-s3#7': 4.66,
    '2023-final-1#15': 10.0, '2023-final-1#23': 7.0, '2024-s1#5': 7.0, '2024-s1#12': 5.0, '2024-s2#11': 10.0,
    '2024-s2#21': 7.0, '2024-s3#6': 7.0, '2024-s3#22': 11.0, '2025-s1#16': 3.3, '2025-s1#25': 13.3,
    '2025-s1#26': 4.87, '2025-s2#12': 9.26, '2025-s2#28': 9.0, '2025-s3#28': 7.0,
  };
  const starts = {
    '2022-s2#7': 2.83, '2023-final-1#23': 12.0, '2024-s3#22': 12.0, '2025-s1#26': 2.87, '2025-s2#28': 9.26,
    '2025-s3#9': 10.0,
  };

  test('past questions open the experiment on their own solution', () {
    final exemptions = Exemptions.fromJson(jsonDecode(File('data/regions.json').readAsStringSync()));
    final linked = <String>{};
    for (final f in Directory('data/exams').listSync().whereType<File>()) {
      final exam = Exam.fromJson(jsonDecode(f.readAsStringSync()));
      for (final (i, q) in exam.questions.indexed) {
        if (q.lab?['kind'] != 'acid-base') continue;
        final key = questionKey(exam.id, i), short = key.replaceFirst('chemistry-', '');
        linked.add(short);
        expect(labScreen(q.lab), isA<AcidBaseScreen>(), reason: key);
        expect(q.lab!['note'], isNotEmpty, reason: key);
        expect(acidBaseTopics.union({'chemistry-acid-concepts'}), contains(q.topic), reason: key);
        if (exemptions.covers(key)) expect(q.lab!['gaza'], isFalse, reason: key);
        final mix = Mix.fromJson(q.lab!);
        // Working beyond the packet is declared, so it comes last in Gaza.
        if (q.lab!['gaza'] == false) expect(mix.beyondGaza, isTrue, reason: key);
        if (solutions[short] case final pH?) expect(mix.after.pH, closeTo(pH, .011), reason: key);
        if (starts[short] case final pH?) expect(mix.before.pH, closeTo(pH, .011), reason: key);
        for (final l in [...mix.linesBefore, ...mix.linesAfter]) {
          expect(l.text, isNot(contains('null')), reason: key);
          expect(l.text, isNot(contains('NaN')), reason: key);
        }
      }
    }
    expect(linked.length, 31);
    expect(linked.containsAll({...solutions.keys, ...starts.keys}), isTrue);
  });

  test('bad set-ups leave no button', () {
    expect(labScreen({'kind': 'acid-base'}), isNull);
    expect(
      labScreen({
        'kind': 'acid-base',
        'solution': {'type': 'strong-acid', 'formula': 'HCl', 'c': 0, 'ml': 5},
        'add': {'type': 'strong-base', 'formula': 'NaOH', 'c': 1, 'ml': 5},
      }),
      isNull,
    );
  });

  test('challenges have four options, and the experiment agrees with the answer', () {
    final random = Random(7);
    for (var turn = 0; turn < 800; turn++) {
      final q = AcidBaseChallenge.make(turn, random, full: true), right = q.options[q.answer];
      expect(q.options.toSet().length, 4, reason: q.text);
      switch (turn % 8) {
        case 0:
          expect(q.mix.isNeutralised, isTrue, reason: q.text);
          expect(right, '${q.mix.addMl.round()} مل');
        case 1:
          expect(right, q.mix.after.pH > q.mix.before.pH ? 'تزداد قيمة pH' : 'تقل قيمة pH');
        case 2 || 4:
          expect(q.mix.before.pH, closeTo(double.parse(right), .02), reason: q.text);
        case 3:
          expect(q.text, contains(q.mix.after.side == 1 ? 'قاعدياً' : 'حمضياً'));
        case 5:
          expect((q.mix.after.pH - q.mix.before.pH).abs(), lessThan(.1), reason: q.text);
        default:
          expect(q.mix.after.pH, closeTo(double.parse(right), .02), reason: q.text);
      }
    }
    // Gaza students get only what their packet asks for.
    for (var turn = 0; turn < 60; turn++) {
      expect(AcidBaseChallenge.make(turn, random, full: false).text, isNot(contains('أهمل التغير')));
    }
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
    // Twice: the list learns its full length only on reaching its end.
    for (var i = 0; i < 2; i++) {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
    }
    await tester.tap(f);
    await tester.pump();
  }

  Future<void> region(String name) async {
    SharedPreferences.setMockInitialValues({'branch': 'science', 'region': name});
    await Store.instance.init();
  }

  testWidgets('guess, run, compare, then a new question', (tester) async {
    await region('gaza');
    await open(tester, AcidBaseScreen(random: Random(3)));
    expect(find.text('أكمل تخميناتك الثلاثة لتشغّل التجربة'), findsOneWidget);
    await tapOn(tester, find.text('يقل')); // wrong: a base raises it
    await tapOn(tester, find.text('1 أو أكثر'));
    await tapOn(tester, find.text('قاعدي'));
    await tester.tap(find.text('ابدأ الإضافة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('قارن بتخمينك'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
    expect(find.text('خمّنت: يقل'), findsOneWidget);
    for (final f in [find.text('V = 25 mL'), find.textContaining('رزمة غزة تكتفي')]) {
      await tester.scrollUntilVisible(f, 120, scrollable: find.byType(Scrollable).last);
      expect(f, findsOneWidget);
    }
    await tester.tap(find.text('تحدَّ نفسك بسؤال جديد'));
    await tester.pumpAndSettle();
    expect(find.text('سؤال تدريبي من التطبيق، وليس سؤالاً وزارياً'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('West Bank students see no Gaza note', (tester) async {
    await region('westbank');
    await open(tester, const AcidBaseScreen(), size: const Size(400, 3000));
    for (final t in ['يزيد', '1 أو أكثر', 'قاعدي']) {
      await tester.tap(find.text(t));
      await tester.pump();
    }
    await tester.tap(find.text('ابدأ الإضافة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('قارن بتخمينك'));
    await tester.pumpAndSettle();
    expect(find.textContaining('رزمة غزة'), findsNothing);
  });

  testWidgets('every beaker and addition fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, const AcidBaseScreen(), size: const Size(320, 568));
    expect(tester.takeException(), isNull);
    await open(tester, const AcidBaseScreen(key: ValueKey(2)), size: const Size(320, 3000));
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.byType(ChoiceChip).at(i));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('past questions open for practice, those beyond the packet last', (tester) async {
    await region('gaza');
    await open(tester, AcidBaseScreen(random: Random(1)));
    await tester.tap(find.text('4. تحدَّ نفسك'));
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(find.text('حلّ أسئلة الحموض والقواعد السابقة'));
      for (var i = 0; i < 100 && find.textContaining('الحموض والقواعد · 1/').evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
    expect(find.text('الحموض والقواعد · 1/15'), findsOneWidget);
  });
}
