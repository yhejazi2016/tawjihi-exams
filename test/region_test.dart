import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/regions.dart';
import 'package:tawjihi_exams/screens/branch_screen.dart';
import 'package:tawjihi_exams/screens/quiz_screen.dart';
import 'package:tawjihi_exams/screens/result_screen.dart';
import 'package:tawjihi_exams/store.dart';
import 'package:tawjihi_exams/ui.dart';

Exemptions sample({bool confirmed = true}) => Exemptions.fromJson({
  'topics': [
    {'id': 'spin', 'subject': 'physics', 'title': 'الحركة الدورانية', 'basis': 'packet', 'confirmed': confirmed},
    {'id': 'oaths', 'subject': 'islamic', 'title': 'الأيمان والنذور', 'basis': 'circular', 'except_branches': ['sharia'], 'confirmed': true},
    {'id': 'draft', 'subject': 'physics', 'title': 'السيكلترون', 'basis': 'packet', 'confirmed': false},
  ],
  'questions': {'e#0': 'spin', 'i#0': 'oaths', 'e#1': 'draft'},
});

Exam exam() => Exam.fromJson({
  'id': 'e', 'subject': 'physics', 'title': 'نموذج', 'year': 2025, 'type': 'trial', 'duration': 10,
  'questions': [
    for (var i = 0; i < 3; i++) {'id': i + 1, 'unit': 'وحدة', 'text': 'سؤال رقم $i', 'options': ['1', '2'], 'answer': 0},
  ],
});

void main() {
  final store = Store.instance;

  Future<void> start([Map<String, Object> saved = const {'branch': 'science'}]) async {
    SharedPreferences.setMockInitialValues(saved);
    store
      ..stats = {}
      ..attempts = [];
    await store.init();
    store.setExemptions(sample());
  }

  test('only Gaza students are exempt, only from confirmed topics, and the choice is kept', () async {
    await start();
    expect(store.isExempt('e#0'), isFalse);
    await store.setRegion(Region.westbank);
    expect(store.isExempt('e#0'), isFalse);
    expect(store.exemptTopics('physics'), isEmpty);
    await store.setRegion(Region.gaza);
    expect([for (var i = 0; i < 3; i++) store.isExempt('e#$i')], [true, false, false]);
    expect(store.exemptTopics('physics'), ['الحركة الدورانية']);
    await store.init();
    expect(store.region, Region.gaza);
  });

  test('Christian education shows in every branch list for the West Bank only', () async {
    final catalog = Catalog.fromJson(jsonDecode(File('data/index.json').readAsStringSync()));
    await start();
    store.setExemptions(Exemptions.fromJson(jsonDecode(File('data/regions.json').readAsStringSync())));
    for (final b in catalog.branches) {
      await store.setBranch(b.id);
      final all = [for (final s in catalog.subjects) if (s.branches.contains(b.id)) s.id];
      await store.setRegion(Region.westbank);
      expect([for (final s in store.subjectsOf(catalog)) s.id], all, reason: b.id);
      await store.setRegion(Region.gaza);
      expect([for (final s in store.subjectsOf(catalog)) s.id], [...all]..remove('christian'), reason: b.id);
    }
  });

  test('a topic can leave out a branch', () async {
    await start({'branch': 'sharia', 'region': 'gaza'});
    expect(store.isExempt('i#0'), isFalse);
    await store.setBranch('science');
    expect(store.isExempt('i#0'), isTrue);
  });

  test('an exempt mistake leaves the notebook, and is back for the West Bank', () async {
    await start({'branch': 'science', 'region': 'gaza'});
    await store.recordExam(exam(), {0: 1, 2: 1});
    expect(store.notebook(), ['e#2']);
    await store.setRegion(Region.westbank);
    expect(store.notebook(), unorderedEquals(['e#0', 'e#2']));
  });

  testWidgets('subject items leave exempt questions out, except for reviewers', (tester) async {
    await tester.runAsync(() async {
      final j = jsonDecode(File('data/index.json').readAsStringSync());
      final physics = Catalog.fromJson(j).subject('physics')!;
      final id = physics.exams.first.id;
      await start({'branch': 'science', 'region': 'gaza'});
      store.setExemptions(Exemptions(sample().topics, {'$id#0': 'spin'}));
      final own = await loadSubjectItems(physics);
      final all = await loadSubjectItems(physics, withExempt: true);
      expect(all.length - own.length, 1);
      expect(own.map((i) => i.key), isNot(contains('$id#0')));
    });
  });

  testWidgets('the question is marked in the exam for Gaza only', (tester) async {
    await start({'branch': 'science', 'region': 'gaza'});
    await tester.pumpWidget(MaterialApp(home: QuizScreen(exam: exam())));
    expect(find.text(ExemptMark.label), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await store.setRegion(Region.westbank);
    await tester.pumpWidget(MaterialApp(home: QuizScreen(exam: exam())));
    expect(find.text(ExemptMark.label), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the result also counts only what is required', (tester) async {
    await start({'branch': 'science', 'region': 'gaza'});
    final a = Attempt(examId: 'e', finishedAt: DateTime(2026), seconds: 5, answers: {0: 1, 1: 0}, correct: 1, total: 3);
    await tester.pumpWidget(MaterialApp(home: ResultScreen(exam: exam(), attempt: a)));
    expect(find.text('في المطلوب من طلاب غزة: 1 من 2'), findsOneWidget);
  });

  testWidgets('choosing a region saves it', (tester) async {
    await start();
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: RegionChoice()),
        ),
      ),
    );
    await tester.tap(find.text('غزة'));
    await tester.pump();
    expect(store.region, Region.gaza);
    expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
  });

  Exemptions withExtra() => Exemptions.fromJson({
    'topics': [], 'questions': <String, dynamic>{},
    'extra_topics': [{'id': 'future', 'subject': 'physics', 'title': 'المستقبل'}],
    'extra_questions': {'e#0': 'future'},
    'notes': [{'subject': 'physics', 'branches': ['literary'], 'text': 'ابدأ بالكتاب الأول'}],
  });

  testWidgets('an extra question is marked for Gaza only, and stays in practice', (tester) async {
    await start({'branch': 'science', 'region': 'gaza'});
    store.setExemptions(withExtra());
    expect(store.isExempt('e#0'), isFalse);
    await tester.pumpWidget(MaterialApp(home: QuizScreen(exam: exam())));
    expect(find.text(ExemptMark.extraLabel), findsOneWidget);
    expect(find.text(ExemptMark.label), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await store.setRegion(Region.westbank);
    expect(store.extraTopics('physics'), isEmpty);
    await tester.pumpWidget(MaterialApp(home: QuizScreen(exam: exam())));
    expect(find.text(ExemptMark.extraLabel), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  test('a note reaches only its branches in Gaza', () async {
    await start({'branch': 'literary', 'region': 'gaza'});
    store.setExemptions(withExtra());
    expect(store.regionNotes('physics'), ['ابدأ بالكتاب الأول']);
    await store.setBranch('science');
    expect(store.regionNotes('physics'), isEmpty);
    await store.setBranch('literary');
    await store.setRegion(Region.westbank);
    expect(store.regionNotes('physics'), isEmpty);
  });

  test('both worksheet-only practice sets are extra as a whole, the others not at all', () async {
    await start({'branch': 'science', 'region': 'gaza'});
    store.setExemptions(Exemptions.fromJson(jsonDecode(File('data/regions.json').readAsStringSync())));
    final english = Catalog.fromJson(jsonDecode(File('data/index.json').readAsStringSync())).subject('english')!;
    expect([for (final e in english.exams) if (store.isExtraExam(e)) e.id],
        unorderedEquals(['english-2026-practice-3', 'english-2026-practice-4']));
  });

  test('only confirmed topics of the published file are used', () {
    final j = jsonDecode(File('data/regions.json').readAsStringSync()) as Map<String, dynamic>;
    final confirmed = {for (final t in j['topics']) if (t['confirmed'] == true) t['id']};
    final e = Exemptions.fromJson(j);
    expect(e.topics.keys, unorderedEquals(confirmed));
    expect(e.questions.values.toSet().difference(confirmed.cast<String>()), isEmpty);
  });
}
