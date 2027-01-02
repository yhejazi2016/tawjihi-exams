import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/diptote.dart';
import 'package:tawjihi_exams/lab.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/screens/diptote_screen.dart';
import 'package:tawjihi_exams/store.dart';

void main() {
  String say(String word, Case c, [NounForm f = NounForm.bare]) => Phrase(nounOf(word), c, f).sentence();

  test('the examples of the book', () {
    // Lessons 1 and 2, pages 6 to 9 and 20 to 23 of the Gaza packet.
    expect(say('أبيض', Case.jarr), 'زُيِّنتِ القاعةُ بقماشٍ أبيَضَ');
    expect(Phrase(nounOf('رمضان'), Case.jarr).sentence(), 'في شهرِ رمضانَ تصفو القلوبُ');
    expect(Phrase(nounOf('مساجد'), Case.jarr, NounForm.idafa).word(), 'مساجِدِ');
    expect(Phrase(nounOf('مساجد'), Case.jarr, NounForm.al).word(), 'المساجِدِ');
    expect(Phrase(nounOf('مساجد'), Case.jarr).word(), 'مساجِدَ');
  });

  test('signs of every case, with and without tanween', () {
    expect([for (final c in Case.values) Phrase(nounOf('محمود'), c).word()], ['محمودٌ', 'محموداً', 'محمودٍ']);
    expect([for (final c in Case.values) Phrase(nounOf('يوسف'), c).word()], ['يوسُفُ', 'يوسُفَ', 'يوسُفَ']);
    // No added alif after اء or ة.
    expect(Phrase(nounOf('أعضاء'), Case.nasb).word(), 'أعضاءً');
    expect(Phrase(nounOf('أساتذة'), Case.nasb).word(), 'أساتِذةً');
    // A final ى shows no sign.
    expect([for (final c in Case.values) Phrase(nounOf('جرحى'), c).word()], everyElement('جرحى'));
  });

  test('parsing is worded as in the model answers', () {
    expect(
      Phrase(nounOf('يعقوب'), Case.jarr).parsing,
      'اسم مجرور وعلامة جره الفتحة عوضاً عن الكسرة، لأنه ممنوع من الصرف: علم أعجمي.',
    );
    expect(Phrase(nounOf('سلمى'), Case.jarr).parsing, contains('الفتحة المقدّرة على الألف منع من ظهورها التعذّر'));
    expect(Phrase(nounOf('علماء'), Case.jarr, NounForm.idafa).parsing, 'اسم مجرور وعلامة جره الكسرة، وقد صُرف لأنه مضاف.');
    expect(Phrase(nounOf('خالد'), Case.raf).parsing, 'فاعل مرفوع وعلامة رفعه تنوين الضم.');
  });

  test('the word list is consistent', () {
    expect({for (final n in nouns) n.plain}.length, nouns.length);
    for (final n in nouns) {
      final other = nounOf(n.pair);
      expect(n.text, isNot(matches('[\u064B-\u0650\u0652]\$')), reason: 'the last letter of ${n.text} is left bare');
      expect(other.diptote, !n.diptote, reason: n.text);
      expect(other.group, n.group, reason: n.text);
      expect(other.forms, n.forms, reason: n.text);
      // The pair fits the same sentence; a woman's name only changes the verb.
      if (n.text != 'فاطِمة' && !{'زينب', 'سلمى', 'آمنة'}.contains(n.plain)) expect(other.frame, same(n.frame), reason: n.text);
      for (final c in Case.values) {
        for (final f in n.forms) {
          final p = Phrase(n, c, f);
          expect(p.choices, contains(p.mark), reason: n.text);
          expect(p.reasons.toSet().length, 4, reason: n.text);
          expect(p.reasons, contains(p.reason), reason: n.text);
          expect(p.reasons.where((r) => n.also.any((a) => a.label == r)), isEmpty, reason: n.text);
          expect(p.sentence(), isNot(contains('  ')));
          if (c == Case.jarr) expect(p.mark == Mark.fatha, n.diptote && f == NounForm.bare, reason: n.text);
        }
      }
    }
  });

  test('a new question has four different options and one right answer', () {
    final r = Random(5);
    for (var turn = 0; turn < 3000; turn++) {
      final q = DiptoteChallenge.make(turn, r), p = q.setup, right = q.options[q.answer];
      expect(q.options.toSet().length, 4, reason: q.text);
      switch (turn % 6) {
        case 0 || 3:
          expect(right, p.word());
        case 1:
          final kind = nouns.firstWhere((n) => n.text == right).diptote;
          expect(kind, !q.text.contains('ليست'));
          expect(q.options.where((o) => nouns.firstWhere((n) => n.text == o).diptote == kind).length, 1);
        case 2:
          expect(right, p.noun.reason!.label);
          expect(q.options.where((o) => p.noun.also.any((a) => a.label == o)), isEmpty);
        case 4:
          int causes(String o) => nouns.firstWhere((n) => n.text == o).reason!.causes;
          expect(q.options.where((o) => causes(o) == causes(right)).length, 1);
        case 5:
          expect(p.form, isNot(NounForm.bare));
      }
    }
  });

  Question question(String exam, int i) =>
      Exam.fromJson(jsonDecode(File('data/exams/$exam.json').readAsStringSync())).questions[i];

  test('past questions open the lab on their own word', () {
    var count = 0;
    for (final f in Directory('data/exams').listSync().whereType<File>().where((f) => f.path.contains('/arabic-'))) {
      final exam = Exam.fromJson(jsonDecode(f.readAsStringSync()));
      for (final (i, q) in exam.questions.indexed) {
        final lab = q.lab;
        if (lab == null) continue;
        final key = '${exam.id}#$i';
        count++;
        expect(labScreen(lab), isA<DiptoteScreen>(), reason: key);
        expect(lab['note'], isNotEmpty, reason: key);
        // The word is in the question or its answer, unless the note says it is an example.
        final p = Phrase.fromJson(lab);
        String plain(String s) => s.replaceAll(RegExp('[\u064B-\u0652]'), '');
        final all = plain(jsonEncode({'q': q.text, 'o': q.options, 'a': q.modelAnswer, 'e': q.explanation}));
        if (!(lab['note'] as String).contains('فاخترنا')) expect(all, contains(p.noun.plain.replaceAll('ء', '')), reason: key);
      }
    }
    expect(count, 50);
    expect(labScreen({'kind': 'diptote', 'word': 'كلمة', 'case': 'jarr'}), isNull);
    expect(labScreen({'kind': 'diptote', 'word': 'يوسف', 'case': 'jarr', 'form': 'al'}), isNull);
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

  String shown(WidgetTester tester) => tester.widget<Text>(find.byKey(const ValueKey('sentence'))).textSpan!.toPlainText();

  testWidgets('from the guess to a new question', (tester) async {
    await open(tester, DiptoteScreen(random: Random(1)));
    // The sign is not given away before the guess.
    expect(shown(tester), 'سلّمتُ على يوسُف');
    await tap(tester, find.byKey(const ValueKey('mark-kasra')));
    await tap(tester, find.widgetWithText(ChoiceChip, 'علم أعجمي'));
    await tester.tap(find.text('أظهر العلامة'));
    await tester.pumpAndSettle();
    expect(shown(tester), 'سلّمتُ على يوسُفَ');
    expect(find.text('قارن بتخمينك'), findsNothing);
    await tap(tester, find.byKey(const ValueKey('swap')));
    expect(shown(tester), 'سلّمتُ على محمودٍ');
    await tester.tap(find.text('قارن بتخمينك'));
    await tester.pumpAndSettle();
    expect(shown(tester), 'سلّمتُ على يوسُفَ');
    expect(find.text('خمّنت: الكسرة'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    await tester.tap(find.text('تحدَّ نفسك بسؤال جديد'));
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const ValueKey('option-0')));
    expect(find.textContaining('الحل:'), findsOneWidget);
    expect(find.text('حلّ أسئلة الممنوع من الصرف في الامتحانات السابقة'), findsOneWidget);
  });

  testWidgets('opens on the word of the question', (tester) async {
    final q = question('arabic-2024-s1-p1', 44);
    await open(tester, labScreen(q.lab)!);
    expect(shown(tester), 'ابتعدتُ عن متاريس');
    expect(find.text('التجربة مضبوطة على سؤالك'), findsOneWidget);
    await tap(tester, find.byKey(const ValueKey('form-idafa')));
    expect(shown(tester), 'ابتعدتُ عن متاريس القريةِ');
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أعد كلمة السؤال'));
    await tester.pumpAndSettle();
    expect(shown(tester), 'ابتعدتُ عن متاريس');
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final (i, word) in ['حضرموت', 'أبيض', 'علماء'].indexed) {
      await open(tester, DiptoteScreen(key: ValueKey(i), preset: Phrase(nounOf(word), Case.jarr), random: Random(i)), size: const Size(320, 4000));
      await tap(tester, find.byKey(const ValueKey('mark-fatha')));
      await tap(tester, find.byKey(const ValueKey('reason-0')));
      await tester.tap(find.text('أظهر العلامة'));
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const ValueKey('swap')));
      await tester.tap(find.text('قارن بتخمينك'));
      await tester.pumpAndSettle();
      await tap(tester, find.text('أسباب المنع من الصرف في كتابك'));
      await tester.tap(find.text('تحدَّ نفسك بسؤال جديد'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
