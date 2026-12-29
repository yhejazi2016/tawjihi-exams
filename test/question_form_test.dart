import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/review_service.dart';
import 'package:tawjihi_exams/screens/question_form_screen.dart';
import 'package:tawjihi_exams/store.dart';

ReviewerSession _session() => ReviewerSession.fromJson({
  'reviewer': {
    'name': 'أحمد',
    'subjects': ['math'],
    'consent': false,
  },
  'reviews': [],
  'reports': [],
  'questions': [],
}, (k) => k);

void main() {
  testWidgets('the form says what is missing before it sends', (tester) async {
    SharedPreferences.setMockInitialValues({'reviewerCode': 'X'});
    await Store.instance.init();
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: QuestionFormScreen(
            session: _session(),
            code: 'X',
            units: const {
              'math': ['التكامل'],
            },
          ),
        ),
      ),
    );
    Future<void> send(String expected) async {
      await tester.tap(find.text('إرسال للنشر'));
      await tester.pump();
      expect(find.text(expected), findsOneWidget);
    }

    Finder field(String label) => find.widgetWithText(TextField, label);

    await send('اختر الوحدة');
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التكامل').last);
    await tester.pumpAndSettle();
    await send('اكتب نص السؤال');
    await tester.enterText(field('نص السؤال'), 'كم؟');
    await tester.pump();
    expect(find.text('هكذا سيظهر للطلاب'), findsOneWidget);
    await send('اكتب كل الخيارات، أو احذف الفارغ منها');

    // Two of the four options go; the marked one keeps its mark.
    for (final (i, o) in ['5', '6', '7', '8'].indexed) {
      await tester.enterText(field('الخيار ${i + 1}'), o);
    }
    await send('حدد الإجابة الصحيحة بالضغط على الدائرة بجانبها');
    await tester.tap(find.byTooltip('الإجابة الصحيحة: الخيار 3'));
    await tester.pump();
    await tester.tap(find.byTooltip('حذف الخيار 1'));
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.check_circle)).tooltip, contains('الخيار 2'));

    await send('وافق على شروط الإرسال أولاً');
    expect(Store.instance.teacherTerms, isFalse);
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();

    // Complete now, so it goes to the server, which tests do not have.
    await send('خدمة المراجعة غير مفعّلة بعد');

    // Asked once per teacher.
    expect(Store.instance.teacherTerms, isTrue);
    await Store.instance.setReviewerCode('X');
    expect(Store.instance.teacherTerms, isTrue);
    await Store.instance.setReviewerCode('Y');
    expect(Store.instance.teacherTerms, isFalse);
  });
}
