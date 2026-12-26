import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/screens/review_screen.dart';
import 'package:tawjihi_exams/screens/shell.dart';
import 'package:tawjihi_exams/store.dart';
import 'package:tawjihi_exams/tutor_service.dart';

http.Client server(String body, [int status = 200]) => MockClient((_) async => http.Response(body, status));

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'branch': 'science'});
    await Store.instance.init();
    await TutorService.loadAvailable();
  });

  test('the switch is remembered, and kept when the server does not answer', () async {
    expect(TutorService.available.value, isTrue);
    await TutorService.refreshAvailable(client: server('{"tutor":false}'));
    expect(TutorService.available.value, isFalse);
    TutorService.available.value = true;
    await TutorService.loadAvailable();
    expect(TutorService.available.value, isFalse);
    for (final c in [server('oops'), server('{"error":"x"}', 502), MockClient((_) => throw Exception('offline'))]) {
      await TutorService.refreshAvailable(client: c);
      expect(TutorService.available.value, isFalse);
    }
    await TutorService.refreshAvailable(client: server('{"tutor":true}'));
    expect(TutorService.available.value, isTrue);
  });

  testWidgets('hiding the tutor removes its tab and keeps the open one', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Directionality(textDirection: TextDirection.rtl, child: Shell())));
    await tester.pump();
    expect(find.text('المعلم'), findsOneWidget);

    await tester.tap(find.text('المفضلة'));
    await tester.pump();
    TutorService.available.value = false;
    await tester.pump();
    expect(find.text('المعلم'), findsNothing);
    expect(find.widgetWithText(AppBar, 'المفضلة'), findsOneWidget);

    TutorService.available.value = true;
    await tester.pump();
    await tester.tap(find.text('المعلم'));
    await tester.pump();
    expect(find.widgetWithText(AppBar, 'المعلم الذكي'), findsOneWidget);
    TutorService.checkHidden({'error': 'x', 'hidden': true});
    await tester.pump();
    expect(find.widgetWithText(AppBar, 'مُرشِد'), findsOneWidget);
  });

  testWidgets('«اشرح لي» follows the switch', (tester) async {
    final exam = Exam.fromJson({
      'id': 'e', 'title': 't', 'subject': 'physics', 'year': 2025,
      'questions': [{'id': 1, 'text': 'q', 'options': ['a', 'b'], 'answer': 0}],
    });
    final attempt = Attempt(examId: 'e', answers: const {0: 1}, correct: 0, total: 1, seconds: 1, finishedAt: DateTime(2026));
    await tester.pumpWidget(MaterialApp(home: ReviewScreen(exam: exam, attempt: attempt)));
    expect(find.text('اشرح لي'), findsOneWidget);
    TutorService.available.value = false;
    await tester.pump();
    expect(find.text('اشرح لي'), findsNothing);
  });
}
