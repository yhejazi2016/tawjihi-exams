import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/lab.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/screens/timeline_screen.dart';
import 'package:tawjihi_exams/store.dart';
import 'package:tawjihi_exams/timeline.dart';

void main() {
  test('the events are consistent, and oldest first', () {
    expect({for (final l in timelines) l.id}.length, timelines.length);
    for (final l in timelines) {
      expect({for (final e in l.events) e.id}.length, l.events.length);
      expect({for (final e in l.events) e.label}.length, l.events.length);
      expect({for (final e in l.events) e.year}.length, greaterThanOrEqualTo(4));
      for (final (i, e) in l.events.indexed) {
        final reason = '${l.id} ${e.id}';
        if (i > 0) expect(e.year, greaterThanOrEqualTo(l.events[i - 1].year), reason: reason);
        expect(e.label, isNot(matches(r'\d{4}')), reason: reason);
        expect(e.because == null, e.why == null, reason: reason);
        if (e.because != null) expect(l.events.indexOf(l.causeOf(e)!), lessThan(i), reason: reason);
      }
    }
  });

  test('every year is on its page of the book', () {
    final pages = <int, StringBuffer>{};
    final row = RegExp(r"VALUES \('history-12', (-?\d+), '(.*?)'\);", dotAll: true);
    for (final m in row.allMatches(File('worker/books/history-12.sql').readAsStringSync())) {
      final text = m[2]!.replaceAllMapped(RegExp('[٠-٩]'), (d) => '${d[0]!.codeUnitAt(0) - 0x660}');
      pages.putIfAbsent(int.parse(m[1]!), StringBuffer.new).write(text);
    }
    // Dated only in the figure of page 36, a picture whose words are not in the text.
    const inFigure = {'alamein', 'italy', 'normandy'};
    for (final l in timelines) {
      for (final e in l.events) {
        if (l.id == 'ww2' && inFigure.contains(e.id)) continue;
        expect('${pages[e.page]}', contains('${e.year}'), reason: '${l.id} ${e.id} p${e.page}');
        if (e.hijri != null) expect('${pages[e.page]}', contains('${e.hijri}'), reason: '${l.id} ${e.id}');
      }
    }
  });

  test('a round has five events whose order the book settles', () {
    final r = Random(3);
    for (final l in timelines) {
      for (final about in [null, ...l.events]) {
        for (var n = 0; n < 60; n++) {
          final x = Round.make(l, r, about: about), reason = '${l.id} ${about?.id}';
          expect(x.events.length, 5, reason: reason);
          expect(x.shown.toSet(), x.events.toSet(), reason: reason);
          expect(x.right(x.events), 5);
          expect(x.right(x.shown), lessThan(5), reason: reason);
          for (final a in x.events) {
            for (final b in x.events) {
              if (a != b) expect(settled(a, b), isTrue, reason: '$reason ${a.id} ${b.id}');
            }
          }
          if (about == null) expect(x.events.any((e) => x.events.contains(l.causeOf(e))), isTrue, reason: reason);
          if (about != null) expect(x.dated, about);
          expect(x.years.toSet().length, 4, reason: reason);
          expect(x.years, contains(x.dated.when), reason: reason);
        }
      }
    }
  });

  test('a new question has four different options and one right answer', () {
    final r = Random(5);
    for (final l in timelines) {
      Event named(String label) => l.events.firstWhere((e) => e.label == label);
      for (var turn = 0; turn < 1000; turn++) {
        final q = TimelineChallenge.make(l, turn, r), right = q.options[q.answer];
        final reason = '${l.id}: ${q.prompt} ${q.options}';
        expect(q.options.toSet().length, 4, reason: reason);
        final wrong = [...q.options]..removeAt(q.answer);
        if (q.prompt.endsWith('وقع أولاً؟') || q.prompt.startsWith('أي حدث مهّد')) {
          expect(wrong.every((w) => named(w).year > named(right).year), isTrue, reason: reason);
        } else if (q.prompt.endsWith('وقع أخيراً؟')) {
          expect(wrong.every((w) => named(w).year < named(right).year), isTrue, reason: reason);
        } else if (q.prompt.startsWith('متى')) {
          expect(right, q.events.single.when, reason: reason);
        } else {
          final years = [for (final part in right.split('، ثم ')) named(part).year];
          expect(years, [...years]..sort(), reason: reason);
          expect(years.toSet().length, 3, reason: reason);
        }
      }
    }
  });

  Question question(String exam, int i) =>
      Exam.fromJson(jsonDecode(File('data/exams/$exam.json').readAsStringSync())).questions[i];

  test('past questions open the lab on an event they ask about', () {
    var count = 0;
    for (final f in Directory('data/exams').listSync().whereType<File>().where((f) => f.path.contains('/history-'))) {
      final exam = Exam.fromJson(jsonDecode(f.readAsStringSync()));
      for (final (i, q) in exam.questions.indexed) {
        if (q.lab == null) continue;
        count++;
        final screen = labScreen(q.lab);
        expect(screen, isA<TimelineScreen>(), reason: '${exam.id}#$i');
        // The year the key gives for a date is the one the lab shows.
        if (q.text.startsWith('متى')) {
          expect(q.options[q.answer], '${(screen as TimelineScreen).about!.year}م', reason: '${exam.id}#$i');
        }
      }
    }
    expect(count, 74);
    expect(labScreen({'kind': 'timeline', 'line': 'crusades', 'event': 'x'}), isNull);
    expect(labScreen({'kind': 'timeline', 'line': 'x', 'event': 'second'}), isNull);
  });

  Future<void> open(WidgetTester tester, Widget screen, {Size size = const Size(400, 800)}) async {
    SharedPreferences.setMockInitialValues({'branch': 'literary', 'region': 'gaza'});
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

  Future<void> press(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(FilledButton, label));
    await tester.pumpAndSettle();
  }

  testWidgets('from the guess to a new question', (tester) async {
    final line = lineOf('crusades');
    await open(tester, TimelineScreen(line: line, about: line.event('second'), random: Random(1)), size: const Size(400, 1400));
    final five = [for (final e in line.events) if (find.byKey(ValueKey('event-${e.id}')).evaluate().isNotEmpty) e];
    expect(five.length, 5);
    expect(five, containsAll([line.event('edessa'), line.event('second')]));
    // No dates before the guess, except the years to choose from.
    expect(find.textContaining('1147م'), findsOneWidget);
    // Wrong on purpose: the last two change places. A touch too many is taken back.
    await tap(tester, find.byKey(ValueKey('event-${five[4].id}')));
    await tap(tester, find.byKey(ValueKey('event-${five[4].id}')));
    for (final e in [five[0], five[1], five[2], five[4], five[3]]) {
      await tap(tester, find.byKey(ValueKey('event-${e.id}')));
    }
    expect(find.text('اختر السنة لتشغّل الخط الزمني'), findsOneWidget);
    await tap(tester, find.byKey(const ValueKey('year-1147م')));
    await press(tester, 'شغّل الخط الزمني');
    expect(tester.widget<Text>(find.byKey(const ValueKey('year'))).data, five.first.when);
    expect(find.text('قارن بتخمينك'), findsNothing);
    for (var i = 1; i < 5; i++) {
      await press(tester, 'الحدث التالي');
      expect(tester.widget<Text>(find.byKey(const ValueKey('year'))).data, five[i].when);
    }
    await press(tester, 'قارن بتخمينك');
    expect(find.text('أصبت في 3 من 5 مواضع'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNWidgets(4));
    expect(find.byIcon(Icons.cancel), findsNWidgets(2));
    await press(tester, 'تحدَّ نفسك بسؤال جديد');
    await tap(tester, find.byKey(const ValueKey('option-0')));
    expect(find.textContaining('الحل:'), findsOneWidget);
    expect(find.text('حلّ أسئلة «الحروب الفرنجية» في الامتحانات السابقة'), findsOneWidget);
  });

  testWidgets('a cause is opened from its result', (tester) async {
    final line = lineOf('crusades');
    await open(tester, TimelineScreen(line: line, about: line.event('second'), random: Random(1)), size: const Size(400, 1400));
    for (final e in line.events) {
      final f = find.byKey(ValueKey('event-${e.id}'));
      if (f.evaluate().isNotEmpty) await tap(tester, f);
    }
    await tap(tester, find.byKey(const ValueKey('year-1147م')));
    await press(tester, 'شغّل الخط الزمني');
    String year() => tester.widget<Text>(find.byKey(const ValueKey('year'))).data!;
    while (year() != '1147م') {
      await press(tester, 'الحدث التالي');
    }
    await tap(tester, find.byKey(const ValueKey('to-edessa')));
    expect(year(), '1144م');
    await tester.tap(find.byKey(const ValueKey('forward')));
    await tester.pumpAndSettle();
    expect(year(), '1147م');
    await tester.tap(find.byKey(const ValueKey('back')));
    await tester.pumpAndSettle();
    expect(year(), '1144م');
  });

  testWidgets('another lesson, and back to the event of the question', (tester) async {
    await open(tester, labScreen(question('history-2025-s2', 12).lab)!);
    expect(find.textContaining('بين هذه الأحداث: اتفاقية سايكس بيكو'), findsOneWidget);
    await tap(tester, find.byKey(const ValueKey('line-algeria')));
    await tester.drag(find.byType(ListView), const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أعد حدث السؤال'));
    await tester.pumpAndSettle();
    expect(find.textContaining('بين هذه الأحداث: اتفاقية سايكس بيكو'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final (i, line) in timelines.indexed) {
      await open(tester, TimelineScreen(key: ValueKey(i), line: line, random: Random(i)), size: const Size(320, 4000));
      for (final e in line.events) {
        final f = find.byKey(ValueKey('event-${e.id}'));
        if (f.evaluate().isNotEmpty) await tap(tester, f);
      }
      await tap(tester, find.byType(ChoiceChip).first);
      await press(tester, 'شغّل الخط الزمني');
      for (var n = 0; n < 4; n++) {
        await press(tester, 'الحدث التالي');
      }
      await press(tester, 'قارن بتخمينك');
      expect(find.text('ترتيبك صحيح كله'), findsOneWidget);
      await tap(tester, find.textContaining('كل أحداث'));
      await press(tester, 'تحدَّ نفسك بسؤال جديد');
      expect(tester.takeException(), isNull);
    }
  });
}
