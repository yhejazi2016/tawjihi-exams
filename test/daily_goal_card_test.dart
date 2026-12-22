import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/screens/daily_goal_card.dart';
import 'package:tawjihi_exams/store.dart';

void main() {
  testWidgets('the card follows answers and lets the student change the goal', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    await tester.pumpWidget(const MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: DailyGoalCard()),
      ),
    ));
    expect(find.text('0 من 10'), findsOneWidget);
    expect(find.text('ابدأ اليوم'), findsOneWidget);

    await Store.instance.saveProgress('e', {for (var i = 0; i < 6; i++) i: 0}, {}, 60);
    await tester.pump();
    expect(find.text('6 من 10'), findsOneWidget);
    expect(find.text('بقي 4 أسئلة لتحقق هدف اليوم'), findsOneWidget);

    await tester.tap(find.byType(DailyGoalCard));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5 أسئلة'));
    await tester.pumpAndSettle();
    expect(find.text('أحسنت، أنجزت هدف اليوم'), findsOneWidget);
    expect(find.text('يوم واحد'), findsOneWidget);
  });
}
