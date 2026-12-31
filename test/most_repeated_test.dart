import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/most_repeated.dart';
import 'package:tawjihi_exams/regions.dart';
import 'package:tawjihi_exams/screens/most_repeated_screen.dart';
import 'package:tawjihi_exams/store.dart';

ExamSummary paper(String id, int year, String session, {String type = 'final'}) => ExamSummary(
  id: id, subjectId: 's', title: id, year: year, session: session, type: type, duration: 1, count: 1,
);

PracticeItem item(ExamSummary e, int i, String topic, {String unit = 'و1', String? text}) => PracticeItem(
  e, i, Question(id: i, text: text ?? '${e.id}-$i', unit: unit, topic: topic, options: const ['أ', 'ب'], answer: 0),
);

Subject subject(List<ExamSummary> exams) =>
    Subject(id: 's', name: 'مادة', icon: '', color: 0, branches: const [], exams: exams);

const topics = [Topic('a', 's', 'فكرة أ'), Topic('b', 's', 'فكرة ب'), Topic('x', 's', 'معفاة', exempt: 'gone')];

void main() {
  test('sessions rank before questions, and two papers of a session count once', () {
    final p1 = paper('p1', 2024, 'الأولى'), p2 = paper('p2', 2024, 'الأولى'), p3 = paper('p3', 2025, 'الأولى');
    final r = MostRepeated.of(subject([p1, p2, p3]), [
      item(p1, 0, 'a'), item(p1, 1, 'a'), item(p2, 0, 'a'),
      item(p2, 1, 'b'), item(p3, 0, 'b'),
    ], topics);
    expect(r.sessions, 2);
    expect(r.years, [2024, 2025]);
    expect(r.topics.map((t) => t.title), ['فكرة ب', 'فكرة أ']);
    expect(r.topics.last.sessions.length, 1);
    expect(r.topics.last.items.length, 3);
    expect(r.topics.last.unit, 'و1');
  });

  test('only real past papers count', () {
    final real = paper('s-2025-s1', 2025, 'الأولى');
    final others = [
      paper('s-2025-final-demo', 2025, 'تجريبية'),
      paper('s-2025-s1-voc', 2025, 'الثانية'),
      paper('s-2019-selected', 2019, 'اختيار من متعدد'),
      paper('s-2026-practice-1', 2026, '', type: 'trial'),
      paper('s-2026-teachers-1', 2026, '', type: 'trial'),
    ];
    final r = MostRepeated.of(subject([real, ...others]), [for (final e in [real, ...others]) item(e, 0, 'a')], topics);
    expect((r.sessions, r.questions), (1, 1));
    expect(r.years, [2025]);
  });

  test('a question shared by two streams of one session counts once', () {
    final a = paper('s3', 2025, 'الاستكمالية'), b = paper('s3-sci', 2025, 'الاستكمالية'), c = paper('s1', 2025, 'الأولى');
    final r = MostRepeated.of(
      subject([a, b, c]),
      [for (final e in [a, b, c]) item(e, 0, 'a', text: 'سؤال واحد')],
      topics,
    );
    expect(r.questions, 2);
  });

  test('an exempt idea is hidden with its unit, and units without ideas are named', () {
    final p = paper('p', 2025, 'الأولى');
    final items = [item(p, 0, 'x', unit: 'محذوفة'), item(p, 1, 'a'), item(p, 2, 'nothing', unit: 'بلا أفكار')];
    final gaza = MostRepeated.of(subject([p]), items, topics, isExempt: (id) => id == 'gone');
    expect(gaza.topics.map((t) => t.title), ['فكرة أ']);
    expect(gaza.units.map((u) => u.title), isNot(contains('محذوفة')));
    expect(gaza.unsorted, ['بلا أفكار']);
    expect(MostRepeated.of(subject([p]), items, topics).topics.length, 2);
  });

  test('exempt topics follow the region and the branch', () async {
    SharedPreferences.setMockInitialValues({'branch': 'science', 'region': 'gaza'});
    final store = Store.instance;
    await store.init();
    store.setExemptions(const Exemptions({'t': ExemptTopic('t', 's', 'ع', {'sharia'})}, {}));
    expect(store.isExemptTopic('t'), isTrue);
    expect(store.isExemptTopic(null), isFalse);
    await store.setRegion(Region.westbank);
    expect(store.isExemptTopic('t'), isFalse);
  });

  // The published files, as a student of each region sees them.
  final index = Catalog.fromJson(jsonDecode(File('data/index.json').readAsStringSync()));
  final published = [
    for (final t in jsonDecode(File('data/topics.json').readAsStringSync())['topics']) Topic.fromJson(t),
  ];
  final exemptions = Exemptions.fromJson(jsonDecode(File('data/regions.json').readAsStringSync()));
  MostRepeated of(Subject s, {bool gaza = false}) {
    final items = <PracticeItem>[];
    for (final e in s.exams) {
      final exam = Exam.fromJson(jsonDecode(File('data/exams/${e.id}.json').readAsStringSync()));
      for (final (i, q) in exam.questions.indexed) {
        if (!gaza || !exemptions.covers(questionKey(e.id, i))) items.add(PracticeItem(e, i, q));
      }
    }
    return MostRepeated.of(s, items, published, isExempt: (id) => gaza && exemptions.topics.containsKey(id));
  }

  test('published papers: counts stay within the sessions, and Gaza sees no exempt idea', () {
    for (final s in index.subjects.where((s) => s.branches.contains('science') || s.branches.contains('literary'))) {
      final west = of(s), gaza = of(s, gaza: true);
      expect(west.years.every((y) => y >= 2022 && y <= 2025), isTrue, reason: s.id);
      expect(gaza.questions, lessThanOrEqualTo(west.questions));
      for (final t in [...west.topics, ...west.units]) {
        expect(t.sessions.length, lessThanOrEqualTo(west.sessions), reason: t.title);
      }
      final hidden = {for (final t in published) if (t.subjectId == s.id && t.exempt != null) t.title};
      expect(gaza.topics.map((t) => t.title).toSet().intersection(hidden), isEmpty);
    }
    final history = index.subject('history')!;
    expect(of(history).units.map((u) => u.title), contains('إمبراطوريات عابرة للقوميات'));
    expect(of(history, gaza: true).units.map((u) => u.title), isNot(contains('إمبراطوريات عابرة للقوميات')));
  });

  testWidgets('the screen says what the counts are from', (tester) async {
    tester.view
      ..physicalSize = const Size(800, 6000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'branch': 'science', 'region': 'westbank'});
    await Store.instance.init();
    await tester.runAsync(() async {
      await tester.pumpWidget(MaterialApp(home: MostRepeatedScreen(subject: index.subject('geography')!)));
      for (var i = 0; i < 100 && find.byType(CircularProgressIndicator).evaluate().isNotEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump();
      }
    });
    expect(find.text('هذا ما ورد سابقاً، وليس توقعاً لامتحان 2027'), findsOneWidget);
    expect(find.textContaining('6 دورات وزارية: 2024، 2025'), findsOneWidget);
    expect(find.text('عرض كل الأفكار (18)'), findsOneWidget);
    await tester.tap(find.text('عرض كل الأفكار (18)'));
    await tester.pump();
    expect(find.text('عرض كل الأفكار (18)'), findsNothing);
  });
}
