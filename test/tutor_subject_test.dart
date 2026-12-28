import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/screens/tutor_screen.dart';
import 'package:tawjihi_exams/store.dart';

void main() {
  const summarise = 'لخّص لي أهم أفكار الوحدة الأولى';
  final subjects = [
    for (final (id, name) in [('physics', 'الفيزياء'), ('chemistry', 'الكيمياء')])
      Subject.fromJson({'id': id, 'name': name, 'icon': 'science', 'color': '#1E88E5', 'branches': ['science']}),
  ];

  setUp(() async {
    SharedPreferences.setMockInitialValues({'branch': 'science'});
    await Store.instance.init();
  });

  Future<void> open(WidgetTester tester, {Subject? subject}) =>
      tester.pumpWidget(MaterialApp(home: TutorScreen(subject: subject, subjects: subjects)));

  testWidgets('a question about a unit asks for the subject first', (tester) async {
    await open(tester);
    await tester.tap(find.widgetWithText(ActionChip, summarise));
    await tester.pumpAndSettle();
    expect(find.text('عن أي مادة تسأل؟'), findsOneWidget);

    // Closing the list sends nothing.
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ActionChip, summarise), findsOneWidget);
    expect(find.text('المعلم الذكي'), findsOneWidget);

    await tester.tap(find.widgetWithText(ActionChip, summarise));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الكيمياء'));
    await tester.pumpAndSettle();
    expect(find.text('المعلم الذكي · الكيمياء'), findsOneWidget);
    expect(find.byType(ActionChip), findsNothing);
    expect(find.textContaining(summarise), findsOneWidget);
  });

  testWidgets('it does not ask when the subject is known', (tester) async {
    await open(tester, subject: subjects.first);
    await tester.tap(find.widgetWithText(ActionChip, summarise));
    await tester.pumpAndSettle();
    expect(find.text('عن أي مادة تسأل؟'), findsNothing);
    expect(find.textContaining(summarise), findsOneWidget);
  });
}
