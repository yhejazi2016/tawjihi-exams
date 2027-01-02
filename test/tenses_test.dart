import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/lab.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/screens/tenses_screen.dart';
import 'package:tawjihi_exams/store.dart';
import 'package:tawjihi_exams/tenses.dart';

void main() {
  String say(String verb, Tense t, [Who w = Who.she, Shape s = Shape.statement]) =>
      Sentence(verbOf(verb), t, who: w, shape: s).text();

  test('every tense, subject and shape', () {
    expect([for (final t in Tense.values) Sentence(verbOf('write'), t).answer], [
      'writes', 'is writing', 'has written', 'has been writing', 'wrote', 'was writing', 'had written',
    ]);
    expect([for (final w in Who.values) Sentence(verbOf('cook'), Tense.presentContinuous, who: w).answer], [
      'am cooking', 'is cooking', 'are cooking',
    ]);
    expect(say('write', Tense.perfectSimple, Who.she, Shape.negative), "She hasn't written any emails yet.");
    expect(say('cook', Tense.pastSimple, Who.they, Shape.question), 'Did they cook dinner last night?');
    expect(say('cook', Tense.pastContinuous, Who.i, Shape.question), 'Were you cooking dinner when the doorbell rang?');
    expect(say('cook', Tense.presentContinuous, Who.i, Shape.negative), 'I am not cooking dinner now.');
    expect(say('know', Tense.presentSimple, Who.she, Shape.question), 'Does she always know what to do?');
    expect(Sentence(verbOf('sleep'), Tense.presentSimple).exercise, 'She usually ______ for eight hours. (sleep)');
    expect(say('have-lunch', Tense.pastPerfect), 'She had had lunch by the time the bus came.');
  });

  test('a state verb refuses the continuous tenses', () {
    final s = Sentence(verbOf('know'), Tense.presentContinuous);
    expect(s.refused, isTrue);
    expect(s.text(), 'She knows the answer now.');
    expect(Sentence(verbOf('know'), Tense.perfectContinuous).answer, 'has known');
    for (final v in verbs.where((v) => v.state)) {
      for (final t in v.tenses) {
        expect(Sentence(v, t).answer, isNot(contains(v.ing)), reason: v.id);
      }
    }
  });

  test('the sentences are consistent', () {
    expect({for (final v in verbs) v.id}.length, verbs.length);
    for (final v in verbs) {
      for (final t in v.tenses) {
        for (final w in v.people) {
          for (final x in Shape.values) {
            final text = Sentence(v, t, who: w, shape: x).text();
            expect(text, isNot(matches(r'  |[\[\]]| [.?]')), reason: text);
            expect(text, endsWith(x == Shape.question ? '?' : '.'));
          }
          final s = Sentence(v, t, who: w);
          expect(s.cue, isNotEmpty);
          expect(s.text(), contains(s.cue));
          expect(s.choices.toSet().length, 4, reason: '${v.id} ${t.id}: ${s.choices}');
          expect(s.choices, contains(s.answer));
          expect(s.meanings.toSet().length, 4, reason: '${v.id} ${t.id}');
          expect(s.meanings, contains(s.meaning));
          // Good English in this sentence, so never called wrong.
          final allowed = switch (s.tense) {
            Tense.pastPerfect => [Tense.pastSimple, if (!v.state) Tense.pastContinuous],
            Tense.perfectContinuous => [Tense.perfectSimple],
            Tense.pastContinuous => [Tense.pastSimple, Tense.pastPerfect],
            Tense.pastSimple => [if (!v.state) Tense.pastContinuous, Tense.pastPerfect],
            Tense.perfectSimple || Tense.presentSimple => [Tense.pastSimple],
            _ => <Tense>[],
          };
          for (final a in allowed) {
            expect(s.wrongForms, isNot(contains(s.form(a))), reason: '${v.id} ${t.id}');
          }
        }
      }
    }
  });

  test('a new question has four different options and one right answer', () {
    final r = Random(5);
    for (var turn = 0; turn < 6000; turn++) {
      final q = TenseChallenge.make(turn, r), right = q.options[q.answer], s = q.setup;
      final reason = '${q.prompt} ${q.line} ${q.options}';
      expect(q.options.toSet().length, 4, reason: reason);
      switch (turn % 6) {
        case 0 || 2 || 4:
          expect(right, s.answer, reason: reason);
          expect(q.line!.replaceFirst(RegExp(r' \(\w+\)$'), ''), isNot(s.text()), reason: reason);
        case 1:
          expect(right, s.text(), reason: reason);
        case 3:
          expect(q.line!.replaceFirst(Sentence.blank, right), s.text(), reason: reason);
        case 5:
          expect(right, s.text(), reason: reason);
          expect(s.shape, isNot(Shape.statement));
      }
    }
  });

  Question question(String exam, int i) =>
      Exam.fromJson(jsonDecode(File('data/exams/$exam.json').readAsStringSync())).questions[i];

  test('past questions open the lab on their own sentence', () {
    var count = 0;
    for (final f in Directory('data/exams').listSync().whereType<File>().where((f) => f.path.contains('/english-'))) {
      final exam = Exam.fromJson(jsonDecode(f.readAsStringSync()));
      for (final (i, q) in exam.questions.indexed) {
        final key = '${exam.id}#$i', lab = q.lab;
        if (q.topic == 'english-tenses') expect(lab, isNotNull, reason: key);
        if (lab == null) continue;
        count++;
        expect(labScreen(lab), isA<TensesScreen>(), reason: key);
        expect(q.text, contains(lab['from'] as String), reason: key);
        expect(lab['note'], isNotEmpty, reason: key);
        expect(Sentence.fromJson(lab).who.name, lab['who'], reason: key);
      }
    }
    expect(count, 48);
    expect(labScreen({'kind': 'tense', 'verb': 'fly', 'tense': 'past-simple'}), isNull);
    expect(labScreen({'kind': 'tense', 'verb': 'sleep', 'tense': 'perfect-simple'}), isNull);
  });

  Future<void> open(WidgetTester tester, Widget screen, {Size size = const Size(400, 800)}) async {
    SharedPreferences.setMockInitialValues({'branch': 'science', 'region': 'gaza'});
    await Store.instance.init();
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: Directionality(textDirection: TextDirection.rtl, child: screen)));
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.scrollUntilVisible(f, 100, scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first);
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  String shown(WidgetTester tester) => tester
      .widget<Text>(find.descendant(of: find.byKey(const ValueKey('sentence')), matching: find.byType(Text)))
      .textSpan!
      .toPlainText();

  testWidgets('from the guess to a new question', (tester) async {
    await open(tester, TensesScreen(random: Random(1)));
    // The verb is not given away before the guess.
    expect(shown(tester), "She ______ emails since eight o'clock. (write)");
    await tap(tester, find.widgetWithText(ChoiceChip, Tense.perfectContinuous.meaning));
    await tap(tester, find.byKey(const ValueKey('form-is writing')));
    await tester.tap(find.text('أظهر الجملة'));
    await tester.pumpAndSettle();
    expect(shown(tester), "She has been writing emails since eight o'clock.");
    expect(find.text('قارن بتخمينك'), findsNothing);
    await tap(tester, find.byKey(const ValueKey('swap')));
    expect(shown(tester), 'She has written three emails so far today.');
    await tap(tester, find.byKey(const ValueKey('shape-question')));
    expect(shown(tester), 'Has she written any emails yet?');
    await tester.tap(find.text('قارن بتخمينك'));
    await tester.pumpAndSettle();
    expect(shown(tester), "She has been writing emails since eight o'clock.");
    expect(find.textContaining('خمّنت:'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    await tester.tap(find.text('تحدَّ نفسك بسؤال جديد'));
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const ValueKey('option-0')));
    expect(find.textContaining('الحل:'), findsOneWidget);
    expect(find.text('حلّ أسئلة الأزمنة في الامتحانات السابقة'), findsOneWidget);
  });

  testWidgets('opens on the sentence of the question', (tester) async {
    final q = question('english-2025-s3', 52);
    await open(tester, labScreen(q.lab)!);
    expect(shown(tester), 'She ______ the car since the morning. (repair)');
    expect(find.textContaining('The mechanic ______ my car'), findsOneWidget);
    await tap(tester, find.byKey(const ValueKey('who-they')));
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أعد جملة السؤال'));
    await tester.pumpAndSettle();
    expect(shown(tester), 'She ______ the car since the morning. (repair)');
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final (i, verb) in ['write', 'know', 'look-out'].indexed) {
      final s = Sentence(verbOf(verb), Tense.pastContinuous);
      await open(tester, TensesScreen(key: ValueKey(i), preset: s, random: Random(i)), size: const Size(320, 4000));
      await tap(tester, find.byKey(const ValueKey('meaning-0')));
      await tap(tester, find.byKey(ValueKey('form-${s.answer}')));
      await tester.tap(find.text('أظهر الجملة'));
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const ValueKey('swap')));
      await tester.tap(find.text('قارن بتخمينك'));
      await tester.pumpAndSettle();
      await tap(tester, find.text('كلمات تدلك على الزمن'));
      await tap(tester, find.text('أفعال الحالة في كتابك'));
      await tester.tap(find.text('تحدَّ نفسك بسؤال جديد'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
