import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/lab.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/screens/lab_screen.dart';
import 'package:tawjihi_exams/store.dart';

void main() {
  final catalog = Catalog.fromJson(jsonDecode(File('data/index.json').readAsStringSync()));
  final topics = {
    for (final t in jsonDecode(File('data/topics.json').readAsStringSync())['topics'] as List) t['id']: t['subject'],
  };
  List<Subject> of(String branch) => [for (final s in catalog.subjects) if (s.branches.contains(branch)) s];

  Future<void> open(WidgetTester tester, Widget screen, {Size size = const Size(400, 3000)}) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Directionality(textDirection: TextDirection.rtl, child: screen),
    ));
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({'branch': 'science', 'region': 'gaza'});
    await Store.instance.init();
  });

  test('every experiment belongs to a subject, and its topics to that subject', () {
    for (final e in experiments) {
      expect(catalog.subject(e.subjectId), isNotNull, reason: e.kind);
      for (final t in e.topics) {
        expect(topics[t], e.subjectId, reason: t);
      }
    }
  });

  testWidgets('each branch sees all its subjects, and those without experiments say so', (tester) async {
    for (final b in catalog.branches) {
      final subjects = of(b.id);
      await open(tester, LabScreen(key: ValueKey(b.id), subjects: subjects));
      for (final s in subjects) {
        expect(find.text(s.name), findsOneWidget, reason: '${b.id} ${s.id}');
      }
      expect(find.text('قريباً'), findsNWidgets(subjects.where((s) => experimentsOf(s.id).isEmpty).length));
    }
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final b in ['science', 'sharia']) {
      await open(tester, LabScreen(key: ValueKey(b), subjects: of(b)), size: const Size(320, 3000));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('physics opens its experiments and counts their past questions', (tester) async {
    await open(tester, LabScreen(subjects: of('science')));
    await tester.runAsync(() async {
      await tester.tap(find.text('الفيزياء'));
      for (var i = 0; i < 100 && find.textContaining('أتقنت 0 من').evaluate().length < 2; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
    expect(find.textContaining('أتقنت 0 من'), findsNWidgets(experimentsOf('physics').length));
    await tester.tap(find.text('ابدأ التجربة').last);
    await tester.pumpAndSettle();
    expect(find.text('المختبر: التصادمات'), findsOneWidget);
  });
}
