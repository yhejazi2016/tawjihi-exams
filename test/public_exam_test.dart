import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/regions.dart';
import 'package:tawjihi_exams/screens/audience_picker.dart';
import 'package:tawjihi_exams/screens/exams_screen.dart';
import 'package:tawjihi_exams/shared_exam.dart';
import 'package:tawjihi_exams/store.dart';
import 'package:tawjihi_exams/ui.dart';

SharedExam _exam(String code, String title, {List<String> branches = const ['science'], String region = '', int day = 1}) =>
    SharedExam.fromJson({
      'code': code,
      'subject': 'math',
      'title': title,
      'duration': 40,
      'created': '2027-01-0${day}T10:00:00.000Z',
      'questions': ['math-2025-s1#0'],
      'audience': 'all',
      'branches': branches,
      'region': region,
    });

ExamSummary _paper(String id, String title, String type) =>
    ExamSummary(id: id, subjectId: 'math', title: title, year: 2026, session: '', type: type, duration: 10, count: 1);

void main() {
  final store = Store.instance;
  final subject = Subject(
    id: 'math',
    name: 'الرياضيات',
    icon: '',
    color: 0,
    branches: const ['science', 'technology'],
    exams: [_paper('math-2026-teachers-1', 'أسئلة المعلمين', 'trial'), _paper('math-2026-t1', 'تجريبي أ', 'trial'), _paper('math-2026-s1', 'وزاري أ', 'final')],
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({'branch': 'science', 'region': 'gaza'});
    await store.init();
    store.exemptions = Exemptions.none;
  });

  Future<void> pump(WidgetTester tester, Widget child) async {
    tester.view
      ..physicalSize = const Size(900, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: Directionality(textDirection: TextDirection.rtl, child: child)));
    await tester.pumpAndSettle();
  }

  List<String> shown(WidgetTester tester) => [for (final t in tester.widgetList<ExamTile>(find.byType(ExamTile))) t.exam.title];
  Future<void> filter(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, label));
    await tester.tap(find.widgetWithText(ChoiceChip, label));
    await tester.pumpAndSettle();
  }

  test('an exam reaches only the branches and region the teacher chose', () {
    const gaza = Audience.everyone({'science'}, region: Region.gaza);
    expect(gaza.includes(branch: 'science', region: Region.gaza), isTrue);
    expect(gaza.includes(branch: 'science', region: null), isTrue);
    expect(gaza.includes(branch: 'science', region: Region.westbank), isFalse);
    expect(gaza.includes(branch: 'technology', region: Region.gaza), isFalse);
    expect(const Audience.everyone({'science'}).includes(branch: 'science', region: Region.westbank), isTrue);
    expect(const Audience.myClass().includes(branch: 'science', region: Region.gaza), isFalse);
    expect(Audience.fromJson(gaza.toJson()).toJson(), gaza.toJson());
    // What a server or an app from before this choice sends.
    expect(Audience.fromJson({}).all, isFalse);
  });

  test('an exam for all students is not taken for one opened by code', () {
    final s = _exam('K7M2QX', 'اختبار').toCustom().summary;
    expect((s.label, s.section, s.isFromTeacher, s.isForAll), ('من المعلمين', 'teachers', false, true));
  });

  testWidgets('teachers have a section of their own', (tester) async {
    await pump(tester, ExamsScreen(subject: subject, offered: (_) async => [
      _exam('AAAAAA', 'قديم'),
      _exam('BBBBBB', 'جديد', region: 'gaza', day: 2),
      _exam('CCCCCC', 'للضفة', region: 'westbank'),
      _exam('DDDDDD', 'لفرع آخر', branches: ['technology']),
    ]));
    expect(shown(tester), ['تجريبي أ', 'وزاري أ', 'جديد', 'قديم', 'أسئلة المعلمين']);
    await filter(tester, 'من المعلمين');
    expect(shown(tester), ['جديد', 'قديم', 'أسئلة المعلمين']);
    await filter(tester, 'تجريبي');
    expect(shown(tester), ['تجريبي أ']);
  });

  testWidgets('without the server, those opened before remain', (tester) async {
    await store.addCustomExam(_exam('AAAAAA', 'فتحته').toCustom());
    var calls = 0;
    await pump(tester, ExamsScreen(subject: subject, offered: (_) async => ++calls == 1 ? throw Exception('offline') : []));
    // It is not one the student built.
    expect(find.text('اختباراتي'), findsNothing);
    await filter(tester, 'من المعلمين');
    expect(shown(tester), ['فتحته', 'أسئلة المعلمين']);
    await tester.tap(find.text('إعادة'));
    await tester.pumpAndSettle();
    // The server answered: the teacher has taken it back.
    expect(shown(tester), ['أسئلة المعلمين']);
    expect(store.customExams, hasLength(1));
  });

  testWidgets('the teacher chooses the branches and the region', (tester) async {
    // The names of the branches are read from the bundled catalog, which also
    // brings the real exemptions.
    await tester.runAsync(loadCatalog);
    store.exemptions = const Exemptions({'t': ExemptTopic('t', 'math', 'ن', {})}, {'math-2026-s1#0': 't'});
    final item = PracticeItem(subject.exams.last, 0, Question(id: 1, text: 'س', options: const ['أ', 'ب'], answer: 0));
    final catalog = Catalog.fromJson(jsonDecode(File('data/index.json').readAsStringSync()));
    var value = const Audience.myClass();
    await pump(tester, Scaffold(body: StatefulBuilder(
      builder: (_, set) => AudiencePicker(
        subject: subject, value: value, items: [item], region: Region.westbank, onChanged: (a) => set(() => value = a)),
    )));
    expect(find.byType(ChoiceChip), findsNothing);
    await tester.tap(find.text('كل الطلاب'));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pumpAndSettle();
    expect(value.branches, {'science', 'technology'});
    expect(value.region, Region.westbank);
    expect(value.label(catalog), 'العلمي، التكنولوجي · الضفة الغربية');
    expect(find.textContaining('معفى منها طلاب غزة'), findsNothing);
    await tester.tap(find.text('غزة والضفة'));
    await tester.pumpAndSettle();
    expect(value.region, isNull);
    expect(find.textContaining('معفى منها طلاب غزة'), findsOneWidget);
    await tester.tap(find.text('التكنولوجي'));
    await tester.pumpAndSettle();
    expect(value.toJson(), {'audience': 'all', 'branches': ['science'], 'region': ''});
    await tester.tap(find.text('طلابي فقط'));
    await tester.pumpAndSettle();
    expect(value.toJson(), {'audience': 'class'});
  });
}
