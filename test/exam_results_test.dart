import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/custom_exam.dart';
import 'package:tawjihi_exams/exam_results.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/screens/exam_detail_screen.dart';
import 'package:tawjihi_exams/screens/exam_results_screen.dart';
import 'package:tawjihi_exams/screens/section_picker.dart';
import 'package:tawjihi_exams/screens/student_name_dialog.dart';
import 'package:tawjihi_exams/shared_exam.dart';
import 'package:tawjihi_exams/store.dart';

const id = 'custom-t-K7M2QX';
final store = Store.instance;

/// Two multiple-choice questions and two written ones.
final exam = Exam.fromJson({
  'id': id, 'subject': 's', 'title': 't', 'year': 2026,
  'questions': [
    for (var i = 1; i <= 2; i++) {'id': i, 'unit': 'و', 'text': 'س$i', 'options': ['أ', 'ب'], 'answer': 0},
    for (var i = 3; i <= 4; i++) {'id': i, 'type': 'written', 'unit': 'و', 'text': 'س$i', 'model_answer': 'ح'},
  ],
});

Attempt attempt(int ms) => Attempt(
  examId: id, finishedAt: DateTime.fromMillisecondsSinceEpoch(ms), seconds: 60,
  answers: {0: 0, 1: 1}, written: {2: 'سر', 3: ''}, correct: 1, total: 4);

void main() {
  late List<Map<String, dynamic>> sent;
  late int status;
  late bool recorded;

  Future<ExamReports> reports() async => ExamReports(
    await SharedPreferences.getInstance(), 'device-one', base: 'https://x/',
    client: MockClient((req) async {
      if (status == 0) throw http.ClientException('offline');
      sent.add(jsonDecode(req.body));
      return http.Response(jsonEncode({'recorded': recorded}), status);
    }),
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    sent = [];
    status = 200;
    recorded = true;
    store.stats = {};
    await store.init();
    store.examReports = await reports();
  });

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

  test('a name needs letters', () {
    expect(studentName('  ليلى   أحمد '), 'ليلى أحمد');
    for (final bad in ['', '  ', '1234', 'ل', 'ا' * 61]) {
      expect(studentName(bad), isNull, reason: bad);
    }
  });

  test('the first attempt is sent, then again when written answers are marked', () async {
    expect(store.needsStudentName(id), isTrue);
    expect(store.needsStudentName('math-2025-s1'), isFalse);
    await store.examReports.setName(id, 'ليلى');
    expect(store.needsStudentName(id), isFalse);
    final a = attempt(1000);
    await store.addAttempt(a, exam: exam);
    await settle();
    expect(sent.single, {
      'device': 'device-one', 'code': 'K7M2QX', 'name': 'ليلى', 'attempt': 1000,
      'mcq_correct': 1, 'mcq_total': 2, 'written_correct': 0, 'written_total': 2, 'pending': 2,
    });
    expect(store.examReports.stateOf(id), ReportState.sent);
    await store.markWritten(exam, a, 2, true, {});
    await settle();
    expect([sent.last['written_correct'], sent.last['pending'], sent.last['attempt']], [1, 1, 1000]);

    await store.addAttempt(attempt(2000), exam: exam);
    await settle();
    expect(sent, hasLength(2));
  });

  test('a result waits for the internet, also after the app is closed', () async {
    status = 0;
    await store.examReports.setName(id, 'ليلى');
    await store.addAttempt(attempt(1000), exam: exam);
    await settle();
    expect(store.examReports.stateOf(id), ReportState.waiting);
    status = 404; // a server that does not know the route yet
    var again = await reports();
    await again.send();
    expect(again.stateOf(id), ReportState.waiting);
    status = 200;
    again = await reports();
    await again.send();
    expect(again.stateOf(id), ReportState.sent);
  });

  test('a stopped exam and an earlier result end the sending', () async {
    status = 410;
    await store.examReports.setName(id, 'ليلى');
    await store.addAttempt(attempt(1000), exam: exam);
    await settle();
    expect(store.examReports.stateOf(id), ReportState.refused);
    await store.examReports.forget(id);
    status = 200;
    recorded = false;
    await store.examReports.setName(id, 'ليلى');
    await store.examReports.report(exam, attempt(3000));
    await settle();
    expect(store.examReports.stateOf(id), ReportState.earlier);
  });

  test('nothing is sent without a name, such as for an exam solved before', () async {
    await store.addAttempt(attempt(1000), exam: exam);
    await settle();
    expect(sent, isEmpty);
    expect(store.needsStudentName(id), isFalse);
  });

  testWidgets('practice opens once the first attempt is handed in', (t) async {
    t.view
      ..physicalSize = const Size(1000, 3000)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final custom = CustomExam(
      id: id, subjectId: 'math', title: 't', duration: 10, created: DateTime(2026), keys: ['math-2025-s1-p1#0'],
      sections: ['علمي أ', 'علمي ب']);
    await t.runAsync(() => store.addCustomExam(custom));
    Future<bool> practiceIsOpen() async {
      await t.pumpWidget(MaterialApp(home: ExamDetailScreen(key: UniqueKey(), summary: custom.summary)));
      for (var i = 0; i < 50 && find.textContaining('وضع التدريب:').evaluate().isEmpty; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await t.pump();
      }
      final button = find.ancestor(of: find.textContaining('وضع التدريب:'), matching: find.bySubtype<OutlinedButton>());
      return t.widget<OutlinedButton>(button).enabled;
    }

    expect(await practiceIsOpen(), isFalse);
    expect(find.textContaining('بعد أن تسلّم محاولتك الأولى'), findsOneWidget);
    expect(find.text('عند البدء تكتب اسمك وتختار شعبتك'), findsOneWidget);
    expect(find.text('الشعب: علمي أ، علمي ب'), findsOneWidget);
    await t.runAsync(() => store.addAttempt(attempt(1000)));
    expect(await practiceIsOpen(), isTrue);
  });

  testWidgets('the student is told who sees the name, and must write one', (t) async {
    StudentEntry? entry;
    await t.pumpWidget(MaterialApp(
      home: Builder(builder: (c) => TextButton(onPressed: () async => entry = await askStudentName(c, initial: ''), child: const Text('x'))),
    ));
    await t.tap(find.text('x'));
    await t.pumpAndSettle();
    expect(find.textContaining('إلى المعلم الذي أرسل الاختبار'), findsOneWidget);
    await t.tap(find.text('ابدأ الامتحان'));
    await t.pump();
    expect(find.text('اكتب اسمك'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'ليلى');
    await t.tap(find.text('ابدأ الامتحان'));
    await t.pumpAndSettle();
    expect(entry, (name: 'ليلى', section: null));
  });

  testWidgets('the student chooses a section, or says it is not listed', (t) async {
    StudentEntry? entry;
    await t.pumpWidget(MaterialApp(
      home: Builder(builder: (c) => TextButton(
        onPressed: () async => entry = await askStudentName(c, initial: 'ليلى', sections: ['أ', 'ب'], lastSection: 'قديمة'),
        child: const Text('x'))),
    ));
    await t.tap(find.text('x'));
    await t.pumpAndSettle();
    await t.tap(find.text('ابدأ الامتحان'));
    await t.pump();
    expect(find.text('اختر شعبتك'), findsOneWidget);
    await t.tap(find.text('ب'));
    await t.tap(find.text('ابدأ الامتحان'));
    await t.pumpAndSettle();
    expect(entry, (name: 'ليلى', section: 'ب'));
    await t.tap(find.text('x'));
    await t.pumpAndSettle();
    await t.tap(find.text('شعبتي ليست هنا'));
    await t.tap(find.text('ابدأ الامتحان'));
    await t.pumpAndSettle();
    expect(entry, (name: 'ليلى', section: ''));
  });

  test('the section goes with the result and is offered again', () async {
    await store.examReports.setName(id, 'ليلى', section: 'علمي أ');
    await store.addAttempt(attempt(1000), exam: exam);
    await settle();
    expect(sent.single['section'], 'علمي أ');
    expect((await reports()).lastSection, 'علمي أ');
  });

  test('an exam keeps its sections on the device', () {
    final custom = CustomExam(id: id, subjectId: 's', title: 't', duration: 5, created: DateTime(2027), keys: const ['a#0'], sections: const ['أ']);
    expect(CustomExam.fromJson(jsonDecode(jsonEncode(custom.toJson()))).sections, ['أ']);
  });

  testWidgets('results are grouped by section, each with its average', (t) async {
    final shared = SharedExam.fromJson({
      'code': 'K7M2QX', 'subject': 'math', 'title': 'اختبار', 'duration': 40, 'created': '2026-12-29T10:00:00.000Z',
      'questions': ['math-2025-s1#0'], 'sections': ['علمي أ', 'علمي ب', 'علمي ج'],
    });
    ExamResult row(int id, String section, int correct) => ExamResult.fromJson({
      'id': id, 'name': 'طالب $id', 'section': section, 'mcq_correct': correct, 'mcq_total': 10, 'written_correct': 0,
      'written_total': 0, 'pending': 0, 'created': '2027-01-02T10:00:00.000Z'});
    t.view
      ..physicalSize = const Size(900, 2400)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      home: ExamResultsScreen(exam: shared, code: 'c', load: (_, _) async => [
        row(1, 'علمي ب', 4), row(2, 'علمي أ', 9), row(3, '', 1), row(4, 'علمي ب', 6)]),
    ));
    await t.pumpAndSettle();
    expect([for (final l in t.widgetList<ListTile>(find.byType(ListTile))) (l.title as Text).data], ['طالب 2', 'طالب 1', 'طالب 4', 'طالب 3']);
    expect(find.text('عدد الطلاب: 4 · المتوسط: 50%'), findsOneWidget);
    expect(find.text('عدد الطلاب: 2 · المتوسط: 50%'), findsOneWidget);
    expect(find.text('عدد الطلاب: 1 · المتوسط: 90%'), findsOneWidget);
    expect(find.text('لم تصل نتيجة بعد'), findsOneWidget);
    expect(find.text('دون شعبة'), findsOneWidget);
    await t.tap(find.byTooltip('نقل أو حذف').first);
    await t.pumpAndSettle();
    expect(find.text('نقل إلى علمي ب'), findsOneWidget);
    expect(find.text('نقل إلى علمي أ'), findsNothing);
  });

  testWidgets('a teacher adds a section, picks it and removes it', (t) async {
    var all = ['علمي أ'];
    var value = <String>[];
    await t.pumpWidget(MaterialApp(home: Scaffold(body: StatefulBuilder(
      builder: (_, set) => SectionPicker(
        teacher: 'c', value: value, onChanged: (v) => set(() => value = v),
        load: (_) async => all, save: (_, next) async => all = next)))));
    await t.pumpAndSettle();
    await t.tap(find.text('إضافة شعبة'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'علمي أ');
    await t.tap(find.text('إضافة'));
    await t.pump();
    expect(find.text('هذه الشعبة موجودة'), findsOneWidget);
    await t.enterText(find.byType(TextField), ' تقوية ');
    await t.tap(find.text('إضافة'));
    await t.pumpAndSettle();
    expect((all.join('|'), value.join('|')), ('علمي أ|تقوية', 'تقوية'));
    await t.tap(find.text('علمي أ'));
    await t.pumpAndSettle();
    expect(value, ['علمي أ', 'تقوية']);
    await t.tap(find.byTooltip('حذف الشعبة').last);
    await t.pumpAndSettle();
    await t.tap(find.text('حذف'));
    await t.pumpAndSettle();
    expect((all.join('|'), value.join('|')), ('علمي أ', 'علمي أ'));
  });

  testWidgets('the teacher sees each score, with written marks apart', (t) async {
    final shared = SharedExam.fromJson({
      'code': 'K7M2QX', 'subject': 'math', 'title': 'اختبار', 'duration': 40, 'created': '2026-12-29T10:00:00.000Z', 'questions': ['math-2025-s1#0'],
    });
    await t.pumpWidget(MaterialApp(
      home: ExamResultsScreen(exam: shared, code: 'c', load: (_, _) async => [
        ExamResult.fromJson({'id': 1, 'name': 'ليلى', 'mcq_correct': 8, 'mcq_total': 10, 'written_correct': 1, 'written_total': 4, 'pending': 2, 'created': '2027-01-02T10:00:00.000Z'}),
        ExamResult.fromJson({'id': 2, 'name': 'عمر', 'mcq_correct': 0, 'mcq_total': 0, 'written_correct': 0, 'written_total': 3, 'pending': 3, 'created': '2027-01-02T10:00:00.000Z'}),
      ]),
    ));
    await t.pumpAndSettle();
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('9 من 12'), findsOneWidget);
    expect(find.textContaining('كتابية بتقييم الطالب: 1 من 2'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.textContaining('المتوسط: 75%'), findsOneWidget);
  });
}
