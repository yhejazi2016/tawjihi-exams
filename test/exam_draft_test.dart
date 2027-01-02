import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/screens/exam_draft_screen.dart';
import 'package:tawjihi_exams/shared_exam.dart';

void main() {
  testWidgets('a teacher swaps one question, drops one and adds one', (tester) async {
    tester.view.physicalSize = const Size(1200, 6000);
    addTearDown(tester.view.reset);
    final summary = ExamSummary(
      id: 'math-2025-s1', subjectId: 'math', title: 'ن', year: 2025, session: '', type: 'final', duration: 1, count: 5);
    final bank = [
      for (var i = 0; i < 5; i++)
        PracticeItem(summary, i, Question(id: i + 1, text: 'نص$i', unit: 'و', options: const ['أ', 'ب'], answer: 0)),
    ];
    final subject = Subject(id: 'math', name: 'الرياضيات', icon: '', color: 0, branches: const [], exams: [summary]);
    await tester.pumpWidget(MaterialApp(
      home: ExamDraftScreen(
        subject: subject, teacher: 't', title: 'اختبار', minutes: 10, picked: bank.take(3).toList(), bank: bank),
    ));
    List<String> shown() => [for (final c in tester.widgetList<QuestionCard>(find.byType(QuestionCard))) c.item.question.text];

    await tester.tap(find.text('استبدال').at(1));
    await tester.pumpAndSettle();
    expect(shown(), ['نص3', 'نص4']);
    await tester.tap(find.text('اختيار').last);
    await tester.pumpAndSettle();
    expect(shown(), ['نص0', 'نص4', 'نص2']);

    await tester.tap(find.text('حذف').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('أضف سؤالاً'));
    await tester.pumpAndSettle();
    expect(shown(), ['نص0', 'نص1', 'نص3']);
    await tester.tap(find.text('اختيار').at(1));
    await tester.pumpAndSettle();
    expect(shown(), ['نص4', 'نص2', 'نص1']);

    // Leaving would lose the changes, so it asks.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('ترك الأسئلة التي اخترتها؟'), findsOneWidget);
  });

  testWidgets('the answer sheet of circles is only for multiple choice', (tester) async {
    tester.view.physicalSize = const Size(1200, 6000);
    addTearDown(tester.view.reset);
    final summary = ExamSummary(
      id: 'math-2025-s1', subjectId: 'math', title: 'ن', year: 2025, session: '', type: 'final', duration: 1, count: 2);
    final bank = [
      PracticeItem(summary, 0, Question(id: 1, text: 'س', unit: 'و', options: const ['أ', 'ب', 'ج', 'د', 'هـ'], answer: 0)),
      PracticeItem(summary, 1, Question(id: 2, type: 'written', text: 'ك', unit: 'و', options: const [], answer: -1)),
    ];
    final subject = Subject(id: 'math', name: 'الرياضيات', icon: '', color: 0, branches: const [], exams: [summary]);
    await tester.pumpWidget(MaterialApp(
      home: ExamDraftScreen(subject: subject, teacher: 't', title: 'اختبار', minutes: 10, picked: bank, bank: bank)));
    SwitchListTile sheet() => tester.widget(find.byType(SwitchListTile));
    expect(sheet().onChanged, isNull);
    expect(find.textContaining('وحدها'), findsOneWidget);
    await tester.tap(find.text('حذف').last);
    await tester.pumpAndSettle();
    expect(sheet().value, isFalse);
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(sheet().value, isTrue);
    expect(find.textContaining('خمسة خيارات'), findsOneWidget);
  });

  test('the circles reach the exam the student opens', () {
    SharedExam exam(Map<String, dynamic> more) => SharedExam.fromJson({
      'code': 'K7M2QX', 'subject': 'math', 'title': 't', 'duration': 40, 'created': '2026-12-29T10:00:00.000Z',
      'questions': ['math-2025-s1#0'], ...more});
    expect(exam({'bubble': true}).toCustom().bubbleSheet, isTrue);
    expect(exam({}).toCustom().bubbleSheet, isFalse);
  });
}
