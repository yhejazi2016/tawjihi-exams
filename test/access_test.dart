import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/access.dart';
import 'package:tawjihi_exams/lab.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/regions.dart';
import 'package:tawjihi_exams/screens/access_query_screen.dart';
import 'package:tawjihi_exams/screens/access_screen.dart';
import 'package:tawjihi_exams/store.dart';

Exam paper(String id) => Exam.fromJson(jsonDecode(File('data/exams/$id.json').readAsStringSync()));

void main() {
  /// The numbers of the records a criterion on a field picks.
  List<Object?> picks(AccessTable t, Map<String, String> criteria, [Map<String, String> or = const {}]) {
    final r = GridQuery(t, criteria: criteria, or: or).run();
    return [for (final i in r.records) t.rows[i].first];
  }

  String? fault(Map<String, String> criteria, {AccessTable table = studentTable}) => GridQuery(table, criteria: criteria).error;

  test('criteria pick records as Access does', () {
    expect(picks(studentTable, {'average': '>=90'}), [1, 4, 5]);
    expect(picks(studentTable, {'average': '>90'}), [4]);
    expect(picks(studentTable, {'average': '50'}), [3, 7]);
    expect(picks(studentTable, {'average': '<> 50'}), [1, 2, 4, 5, 6, 8]);
    expect(picks(studentTable, {'average': '>=50 and <90'}), [2, 3, 7]);
    expect(picks(studentTable, {'average': '<40 Or >90'}), [4, 8]);
    expect(picks(studentTable, {'city': 'رفح'}), [2, 5, 8]);
    expect(picks(studentTable, {'city': '“رفح”'}), [2, 5, 8]);
    expect(picks(studentTable, {'average': '>=٩٠'}), [1, 4, 5]);
    // One row holds together; the other row is enough alone.
    expect(picks(studentTable, {'city': '"غزة"', 'average': '>=50'}), [1, 3]);
    expect(picks(studentTable, {'city': '"غزة"'}, {'average': '>=95'}), [1, 3, 4, 6]);
    expect(picks(studentTable, {}), hasLength(8));
  });

  test('an empty value meets no comparison', () {
    const t = AccessTable('t', ['no', 'result'], [[1, 'Pass'], [2, null]]);
    expect(picks(t, {'result': '<>"Pass"'}), isEmpty);
  });

  test('typing slips are explained', () {
    expect(fault({'average': '=>50'}), contains('>='));
    expect(fault({'average': '>'}), contains('ناقص'));
    expect(fault({'average': '>50 <90'}), contains('And'));
    expect(fault({'average': '"50"'}), contains('دون علامتي تنصيص'));
    expect(fault({'average': 'غزة'}), contains('رقمي'));
    expect(fault({'average': 'average>50'}), contains('لا تكتب اسم الحقل'));
    expect(fault({'average': '>50 And'}), contains('ناقص'));
    expect(fault({'city': '"غزة'}), contains('التنصيص'));
    expect(fault({'city': '[أدخل المدينة]'}), contains('غير متاح'));
    expect(fault({'city': 'Like "غ*"'}), isNotNull);
    expect(GridQuery(studentTable, show: []).error, contains('الإظهار'));
    expect(GridQuery(studentTable, criteria: {'city': 'غزه'}).unknownValue, contains('غزه'));
    // Nothing typed may crash the screen.
    final r = Random(5);
    const parts = ['>', '<', '=', '"', "'", '[', ']', 'price', '1', '.', ' ', 'And', 'Or', '*', '/', '(', ')', '-', '+', '%', 'غ', '0'];
    for (var n = 0; n < 20000; n++) {
      String any() => [for (var i = r.nextInt(6); i >= 0; i--) parts[r.nextInt(parts.length)]].join();
      final q = GridQuery(itemTable, update: true, criteria: {'price': any(), 'item_name': any()}, to: {'price': any(), 'item_name': any()});
      if (q.error != null) continue;
      try {
        itemTable.rows.map(q.run().updated).toList();
      } on AccessError {
        fail('division by zero must be found before the run: ${q.to}');
      }
    }
  });

  test('updates compute from the old values', () {
    List<Object?> prices(String to, [String criteria = '']) {
      final r = GridQuery(itemTable, update: true, to: {'price': to}, criteria: {'price': criteria}).run();
      return [for (final row in itemTable.rows) r.updated(row)[2]];
    }

    expect(prices('[price]*1.1'), [5.5, 2.2, 66, 3.3, 49.5, 1.1, 11, 22]);
    expect(prices('price+price*0.1'), prices('[price]*1.1'));
    expect(prices('2*([price]+1)-1', '>=45'), [5, 2, 121, 3, 91, 1, 10, 20]);
    expect(prices('7', '=5'), [7, 2, 60, 3, 45, 1, 10, 20]);
    String? bad(String to) => GridQuery(itemTable, update: true, to: {'price': to}).error;
    expect(bad(''), contains('تحديث إلى'));
    expect(bad('[price]*10%'), contains('1.1'));
    expect(bad('[cost]*2'), contains('cost'));
    expect(bad('price*'), contains('ناقصة'));
    expect(bad('[item_name]*2'), contains('نصي'));
    expect(bad('5/0'), contains('صفر'));
  });

  test('the SQL of a query', () {
    expect(
      GridQuery(studentTable, show: ['st_name'], sort: {'average': SortOrder.descending},
          criteria: {'city': '"غزة"', 'average': '>=50'}, or: {'city': 'رفح'}).run().sql,
      'SELECT st_name\nFROM Student_tbl\nWHERE (city = "غزة" AND average >= 50) OR city = "رفح"\nORDER BY average DESC;',
    );
    expect(
      GridQuery(itemTable, update: true, to: {'price': 'price*1.1'}, criteria: {'price': '<=10'}).run().sql,
      'UPDATE Item_tbl\nSET price = [price]*1.1\nWHERE price <= 10;',
    );
  });

  test('tasks accept their solution and other right answers, and explain wrong ones', () {
    for (final t in [...selectTasks, ...updateTasks]) {
      expect(t.check(t.solution), isNull, reason: t.text);
      expect(t.check(GridQuery(t.solution.table, update: t.solution.update)), isNotNull, reason: t.text);
    }
    final both = selectTasks[1];
    expect(both.check(GridQuery(studentTable, show: ['st_name'], criteria: {'city': 'غزة Or رفح'})), isNull);
    expect(both.check(GridQuery(studentTable, criteria: {'city': 'غزة Or رفح'})), contains('إظهارها'));
    expect(both.check(GridQuery(studentTable, show: ['st_name'], criteria: {'city': 'غزه'})), contains('غزه'));
    // Right on this table only: no average lies between 72 and 90.
    expect(selectTasks[0].check(GridQuery(studentTable, show: ['st_name', 'average'], criteria: {'average': '>72'})), contains('سجلات أخرى'));
    expect(selectTasks[3].check(GridQuery(workerTable, show: ['w_name', 'salary'])), contains('الترتيب'));
    expect(updateTasks[0].check(GridQuery(itemTable, update: true, to: {'price': '[price]*110/100'})), isNull);
    expect(updateTasks[0].check(GridQuery(itemTable, update: true, to: {'price': '[price]*0.1'})), contains('القيمة الجديدة'));
  });

  test('table designs have one best answer, and say why the others are not', () {
    // As the 2024 paper's answer on the average (المعدل الفصلي).
    expect(tableDesigns.expand((d) => d.fields).where((f) => f.type == DataType.single), isEmpty);
    for (final d in tableDesigns) {
      expect(d.key, isNotEmpty);
      expect(d.key.length > 1, d.halfKey != null, reason: d.id);
      for (final (i, f) in d.fields.indexed) {
        expect(DataType.values.where((t) => f.wrong(t) == null), [f.type], reason: f.name);
        if (f.type.isWhole) {
          final fits = DataType.values.where((t) => t.isWhole && t.top! >= f.size);
          expect(fits.first, f.type, reason: '${f.name}: the smallest that fits');
        }
        if (f.type == DataType.text) expect(f.size, inInclusiveRange(1, 255));
        if (f.type == DataType.memo) expect(f.size, greaterThan(255));
        expect(d.wrongKey(i, {i}) == null, d.key.length == 1 && d.key.contains(i), reason: f.name);
        expect(d.wrongKey(i, d.key) == null, d.key.contains(i));
      }
    }
  });

  // The SQL in the papers' own solutions, or what the figure shows.
  const solutions = {
    'it-2022-s1#5': 'SELECT Name FROM Customer_tbl WHERE Discount <= 40;',
    'it-2022-s1#8': 'UPDATE department SET [COUNT] = 25 WHERE dep_no = 50;',
    'it-2022-s1#14': 'SELECT t_name, salary FROM teacher WHERE salary >= 3500;',
    'it-2022-s2#18': 'SELECT * FROM emp_tbl WHERE salary <= 2000 ORDER BY name ASC;',
    'it-2022-s2#25': 'UPDATE employee SET emp_salary = 5000 WHERE emp_salary > 3000;',
    'it-2022-s2#28': 'SELECT * FROM employee WHERE emp_salary < 2000 ORDER BY emp_name ASC;',
    'it-2022-s3#2': 'UPDATE DEPT SET DEP_COUNT = [DEP_COUNT]+5 WHERE DEP_NO = 2;',
    'it-2022-s3#14': 'UPDATE department SET [COUNT] = 25 WHERE dep_name = "التقنيات";',
    'it-2023-final-1#14': 'SELECT pname, Totalcost FROM Project WHERE City <> "غزة";',
    'it-2023-final-1#20': 'UPDATE Stud SET marks = [marks]*1.1 WHERE marks < 50;',
    'it-2024-s1#19': 'UPDATE dawra SET dawra_cost = [dawra_cost]*1.2 WHERE dawra_cost < 200;',
    'it-2024-s2#16': 'SELECT * FROM dawra WHERE dawra_cost < 200;',
    'it-2024-s2#18': 'UPDATE Elements SET Cost = [Cost]*1.1 WHERE Cost < 10;',
    'it-2024-s3#11': 'SELECT driver_salary FROM driver WHERE driver_salary >= 2000 OR car_id = 3 ORDER BY driver_salary ASC;',
    'it-2024-s3#22': 'UPDATE driver SET driver_salary = [driver_salary]*1.1 WHERE driver_salary <= 2000;',
    'it-2025-s1#21': 'UPDATE Sales_tbl SET Sal_Pay = 9 WHERE Sal_name = "Orange";',
    'it-2025-s1#24': 'UPDATE [Medicine-tbl] SET price = [price]*1.1;',
    'it-2025-s1#31': 'SELECT [St-name] FROM Student WHERE City = "القدس" OR City = "جنين";',
    'it-2025-s2#20': 'UPDATE Student_tbl SET Average = 80 WHERE Average < 80;',
    'it-2025-s2#29': 'SELECT * FROM [worker-tbl] WHERE Salary >= 500 ORDER BY name ASC;',
    'it-2025-s3#8': 'UPDATE Employee SET Emp_pay = [Emp_pay]+100;',
    'it-2025-s3#26': 'SELECT Stu_name FROM Student_tbl WHERE Av > 90;',
  };

  test('past questions open the lab on their own query', () {
    final exemptions = Exemptions.fromJson(jsonDecode(File('data/regions.json').readAsStringSync()));
    final linked = <String>{};
    for (final f in Directory('data/exams').listSync().whereType<File>()) {
      if (!f.uri.pathSegments.last.startsWith('it-')) continue;
      final exam = Exam.fromJson(jsonDecode(f.readAsStringSync()));
      for (final (i, q) in exam.questions.indexed) {
        final lab = q.lab;
        if (lab == null) continue;
        final key = questionKey(exam.id, i);
        linked.add(key);
        expect(labScreen(lab), isNotNull, reason: key);
        expect(lab['note'], isNotEmpty, reason: key);
        expect(exemptions.covers(key), isFalse, reason: '$key is exempt');
        if (lab['kind'] == 'access-table') continue;
        final query = GridQuery.fromJson(lab), r = query.run();
        if (solutions[key] case final sql?) expect(r.sql.replaceAll('\n', ' '), sql, reason: key);
        expect(query.unknownValue, isNull, reason: key);
        expect(r.records, isNotEmpty, reason: '$key shows nothing');
        if (key == 'it-2022-s1#16') expect(r.records, hasLength(1), reason: 'the message is about one record');
      }
    }
    expect(linked, hasLength(41));
    expect(linked.containsAll(solutions.keys), isTrue);
  });

  test('a query this version cannot run leaves no button', () {
    final lab = paper('it-2022-s1').questions[5].lab!;
    expect(labScreen(lab), isA<AccessQueryScreen>());
    expect(labScreen({...lab, 'criteria': {'Discount': 'Like 4'}}), isNull);
    expect(labScreen({...lab, 'criteria': {'Price': '4'}}), isNull);
    expect(labScreen({'kind': 'access-table', 'design': 'bank'}), isNull);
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
    final list = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
    if (f.evaluate().isEmpty) {
      await tester.drag(list, const Offset(0, 5000));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(f, 100, scrollable: list);
    }
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  testWidgets('select: guess, run, compare, then write a query', (tester) async {
    final q = paper('it-2024-s3').questions[11];
    await open(tester, AccessQueryScreen(update: false, preset: GridQuery.fromJson(q.lab!), note: q.lab!['note'], random: Random(3)));
    expect(find.text('حدّد السجلات التي تتوقعها أولاً'), findsOneWidget);
    await tapOn(tester, find.text('2400'));
    await tapOn(tester, find.text('1500'));
    await tester.tap(find.text('شغّل الاستعلام'));
    await tester.pumpAndSettle();
    expect(find.text('نتيجة الاستعلام: 3 سجلات'), findsOneWidget);
    expect(find.text('car_id'), findsNothing, reason: 'its box is not ticked');
    expect(tester.getTopLeft(find.text('1500')).dy, lessThan(tester.getTopLeft(find.text('2000')).dy));
    await tester.tap(find.text('قارن بتخمينك'));
    await tester.pumpAndSettle();
    expect(find.text('أصبت في 4 من 5 سجلات'), findsOneWidget);
    await tester.tap(find.text('تحدَّ نفسك: اكتب استعلاماً'));
    await tester.pumpAndSettle();
    expect(find.text('سؤال تدريبي من التطبيق، وليس سؤالاً وزارياً'), findsOneWidget);
    expect(find.text('حلّ أسئلة الاستعلامات في الامتحانات السابقة'), findsOneWidget);
    await tapOn(tester, find.text('شغّل وتحقّق'));
    await tapOn(tester, find.text('أظهر الحل'));
    await tapOn(tester, find.text('سؤال تدريبي آخر'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('update: typing with the signs row, the message, before and after', (tester) async {
    await open(tester, const AccessQueryScreen(update: true));
    final to = find.byKey(const ValueKey('تحديث إلى-price')), criteria = find.byKey(const ValueKey('المعايير-price'));
    await tester.ensureVisible(criteria);
    await tester.enterText(criteria, '');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, '>='));
    await tester.pumpAndSettle();
    expect(find.text('صحّح الاستعلام أولاً'), findsOneWidget);
    await tester.enterText(criteria, '>=45');
    await tester.enterText(to, '[price]*0.8');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ActionChip, '[price]'), findsOneWidget);
    await tapOn(tester, find.text('حقيبة'));
    await tester.tap(find.text('شغّل الاستعلام'));
    await tester.pumpAndSettle();
    expect(find.byType(ActionChip), findsNothing);
    expect(find.textContaining('سيُحدَّث سجلان'), findsOneWidget);
    await tester.tap(find.text('لا'));
    await tester.pumpAndSettle();
    expect(find.text('48'), findsNothing);
    await tester.tap(find.text('نعم'));
    await tester.pumpAndSettle();
    expect(find.text('48'), findsOneWidget);
    expect(find.text('36'), findsOneWidget);
    await tester.tap(find.text('قارن بتخمينك'));
    await tester.pumpAndSettle();
    expect(find.text('أصبت في 7 من 8 سجلات'), findsOneWidget);
    // Changing the query starts again.
    await tester.tap(find.text('1. خمّن'));
    await tester.pumpAndSettle();
    await tester.enterText(criteria, '>=60');
    await tester.pumpAndSettle();
    expect(find.text('حدّد السجلات التي تتوقعها أولاً'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('design a table: reasons at once, then done', (tester) async {
    await open(tester, AccessTableScreen(design: tableDesigns[2]));
    final d = tableDesigns[2];
    Future<void> choose(DesignField f, DataType t) async {
      await tapOn(tester, find.byKey(ValueKey('type-${f.name}')));
      await tester.tap(find.textContaining(t.english).last);
      await tester.pumpAndSettle();
    }

    await choose(d.fields[1], DataType.integer);
    expect(find.textContaining('يصلح، لكنه يأخذ'), findsOneWidget);
    await tapOn(tester, find.byTooltip('اجعل st_id مفتاحاً أساسياً'));
    expect(find.textContaining('أضف إليه حقلاً آخر'), findsOneWidget);
    await tapOn(tester, find.byTooltip('اجعل course_no مفتاحاً أساسياً'));
    expect(find.textContaining('أضف إليه حقلاً آخر'), findsNothing);
    for (final f in d.fields) {
      await choose(f, f.type);
    }
    await tester.scrollUntilVisible(find.textContaining('صمّم جدولاً آخر'), 100, scrollable: find.byType(Scrollable).first);
    expect(find.text('أحسنت، اكتمل الجدول'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final s in const [AccessScreen(), AccessTableScreen(), AccessQueryScreen(update: false), AccessQueryScreen(update: true)]) {
      await open(tester, s, size: const Size(320, 568));
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$s');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('past questions open for practice, those tied to the exercise first', (tester) async {
    SharedPreferences.setMockInitialValues({'branch': 'science', 'region': 'gaza'});
    await Store.instance.init();
    await open(tester, AccessQueryScreen(update: true, random: Random(1)));
    await tester.tap(find.text('4. تحدَّ نفسك'));
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(find.text('حلّ أسئلة الاستعلامات في الامتحانات السابقة'));
      for (var i = 0; i < 100 && find.textContaining('استعلام التحديث · 1/').evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
    expect(find.text('استعلام التحديث · 1/15'), findsOneWidget);
  });
}
