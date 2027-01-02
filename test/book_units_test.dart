import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/book_units.dart';
import 'package:tawjihi_exams/custom_exam.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/regions.dart';
import 'package:tawjihi_exams/screens/custom_exam_screen.dart';
import 'package:tawjihi_exams/screens/units_screen.dart';
import 'package:tawjihi_exams/store.dart';
import 'package:tawjihi_exams/ui.dart';

dynamic read(String path) => jsonDecode(File('data/$path').readAsStringSync());

final catalog = Catalog.fromJson(read('index.json'));
final books = BookUnits.fromJson(read('book_units.json'));

List<PracticeItem> bankOf(String subject) => [
  for (final e in catalog.subject(subject)!.exams)
    for (final (i, q) in Exam.fromJson(read('exams/${e.id}.json')).questions.indexed) PracticeItem(e, i, q),
];

void main() {
  final store = Store.instance;

  List<String> labels(String subject, Region? region, int section) => [
    for (final u in books.of(subject, region)[section].units) u.label,
  ];

  test('the units follow the packet in Gaza and the book elsewhere', () {
    expect(labels('english', Region.gaza, 0), [
      'Unit 1: A new start',
      'Unit 2: Making changes',
      'Unit 3: A funny thing happened',
      'Unit 4: The world of work',
      'Unit 5: In business',
      'Unit 6: Only a game?',
      'Unit 7: Past history?',
    ]);
    expect(labels('english', Region.westbank, 0), hasLength(8));
    expect(labels('english', null, 0), labels('english', Region.westbank, 0));
    expect(labels('arabic', Region.gaza, 0)[2], 'الوحدة 3: القدس بوصلة ومجد');
    expect(labels('arabic', Region.westbank, 0)[3], 'الوحدة 4: القدس بوصلة ومجد');
    expect(books.of('math', Region.gaza), isEmpty);
  });

  test('every question is listed once, and one without a lesson is not lost', () {
    for (final subject in ['arabic', 'english']) {
      final bank = bankOf(subject);
      for (final region in Region.values) {
        final sorted = sortByBook(books.of(subject, region), bank);
        final keys = [for (final s in sorted) for (final u in s.units.values) for (final i in u) i.key];
        expect(keys, hasLength(bank.length));
        expect(keys.toSet(), {for (final i in bank) i.key});
        expect(sorted.last.section.title, 'أسئلة عامة');
      }
    }
    final item = PracticeItem(
      catalog.subject('arabic')!.exams.first,
      0,
      Question(id: 1, text: '', options: const ['a'], answer: 0, unit: 'البلاغة'),
    );
    final rest = sortByBook(books.of('arabic', null), [item]).single;
    expect(rest.units, {unsortedUnit: [item]});
  });

  test('the unit of the book leaves the skill saved with the answers alone', () {
    final i = bankOf('english').first;
    final listed = PracticeItem(i.exam, i.index, i.question, bookUnit: 'Unit 1: A new start');
    expect(listed.unit, 'Unit 1: A new start');
    expect((listed.key, listed.question.unit), (i.key, i.unit));
  });

  test('a unit of the book is found by a lesson in it', () {
    Set<String> of(String text) => ExamRequest.parse(text)!.unitsNamed({
      for (final s in books.of('arabic', Region.gaza))
        for (final u in s.units) u.label: '${u.title} ${u.contents ?? ''}',
    });
    expect(of('اختبرني في سورة يوسف'), {'الوحدة 1: اشتدّي أزمة تنفرجي'});
    expect(of('اختبرني في القدس بوصلة ومجد'), {'الوحدة 3: القدس بوصلة ومجد'});
    expect(of('أعطني اختباراً من 20 سؤالاً في اللغة العربية'), isEmpty);
  });

  // The app reads the bundled files here, as the network is not available to tests.
  Future<void> open(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(900, 9000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(home: Directionality(textDirection: TextDirection.rtl, child: screen)),
      );
      for (var i = 0; i < 100 && find.byType(SegmentedButton<bool>).evaluate().isEmpty; i++) {
        await Future.delayed(const Duration(milliseconds: 100));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
  }

  Future<void> start(Region region) async {
    SharedPreferences.setMockInitialValues({'branch': 'literary', 'region': region.name});
    await store.init();
    store
      ..setExemptions(Exemptions.fromJson(read('regions.json')))
      ..bookUnits = books;
    addTearDown(() => store.setExemptions(Exemptions.none));
  }

  testWidgets('the units tab shows the packet, and skills on request', (tester) async {
    await start(Region.gaza);
    await open(tester, Scaffold(body: UnitsView(subject: catalog.subject('english')!)));
    expect(find.text(unitText('Unit 4: The world of work')), findsOneWidget);
    expect(find.text('وحدات من الكتاب ليست في رزمتك'), findsOneWidget);
    expect(find.text(unitText('Grammar')), findsNothing);
    await tester.tap(find.text('حسب المهارة'));
    await tester.pumpAndSettle();
    expect(find.text(unitText('Grammar')), findsWidgets);
    expect(find.text(unitText('Unit 4: The world of work')), findsNothing);
  });

  testWidgets('a custom exam is made from units of the book, or of a skill asked for', (tester) async {
    await start(Region.westbank);
    final arabic = catalog.subject('arabic')!;
    bool chosen(String start) => tester
        .widgetList<FilterChip>(find.byType(FilterChip))
        .any((c) => c.selected && (c.label as Text).data!.startsWith(start));

    await open(tester, CustomExamScreen(subject: arabic, request: ExamRequest.parse('اختبرني في سورة يوسف')));
    expect(chosen('الوحدة 1: اشتدّي أزمة تنفرجي'), isTrue);
    await tester.pumpWidget(const SizedBox());
    await open(tester, CustomExamScreen(subject: arabic, request: ExamRequest.parse('اختبرني في البلاغة')));
    expect(chosen('البلاغة ('), isTrue);
  });
}
