import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/extract_service.dart';
import 'package:tawjihi_exams/review_service.dart';
import 'package:tawjihi_exams/screens/drafts_screen.dart';
import 'package:tawjihi_exams/store.dart';

Map<String, dynamic> _mcq({Object? answer = 1, String unit = 'التكامل', bool figure = false, String text = 'كم؟'}) => {
  'type': 'mcq',
  'text': text,
  'options': ['5', '6'],
  'answer': answer,
  'model_answer': '',
  'explanation': 'شرح',
  'unit': unit,
  'figure': figure,
  'from_file': false,
  'unsure': true,
};

DraftQuestion _draft(Map<String, dynamic> j) => DraftQuestion.fromJson('math', j);

void main() {
  test('a draft says what the teacher has to add', () {
    expect(_draft(_mcq()).missing(hasUnits: true), isNull);
    expect(_draft(_mcq(answer: null)).missing(hasUnits: true), contains('الإجابة'));
    expect(_draft(_mcq(unit: '')).missing(hasUnits: true), contains('وحدة'));
    expect(_draft(_mcq(unit: '')).missing(hasUnits: false), isNull);
    expect(_draft(_mcq(figure: true)).missing(hasUnits: true), contains('رسم'));
  });

  test('drafts survive a restart, for the same teacher only', () async {
    SharedPreferences.setMockInitialValues({});
    final drafts = [_draft(_mcq()), _draft(_mcq(answer: null))];
    await DraftStore.save('A', drafts);
    final loaded = await DraftStore.load('A');
    expect(jsonEncode(loaded), jsonEncode(drafts));
    expect(await DraftStore.load('B'), isEmpty);
    await DraftStore.save('A', []);
    expect(await DraftStore.load('A'), isEmpty);
  });

  test('the file goes with the subject, units and pages', () async {
    late http.Request sent;
    final client = MockClient((r) async {
      sent = r;
      return http.Response.bytes(utf8.encode(jsonEncode({'questions': [_mcq()], 'more': true})), 200);
    });
    Future<Extracted> read(http.Client c, List<Uint8List> files) => extractQuestions(
      'X',
      subject: 'math',
      subjectName: 'M',
      units: const ['U'],
      files: files,
      from: 2,
      to: 4,
      client: c,
      base: 'https://x.dev/',
    );
    final r = await read(client, [Uint8List(3)]);
    expect((r.questions.single.subject, r.more), ('math', true));
    expect(sent.headers['Authorization'], 'Bearer X');
    final body = latin1.decode(sent.bodyBytes);
    for (final part in ['name="subject"\r\n\r\nmath', 'name="units"\r\n\r\n["U"]', 'name="from"\r\n\r\n2', 'name="file"']) {
      expect(body, contains(part));
    }
    await expectLater(read(client, [Uint8List(maxExtractBytes + 1)]), throwsA(isA<ReviewError>()));
    final refused = MockClient((_) async => http.Response.bytes(utf8.encode('{"error":"انتهى"}'), 429));
    await expectLater(
      read(refused, [Uint8List(3)]),
      throwsA(isA<ReviewError>().having((e) => e.message, 'message', 'انتهى')),
    );
  });

  testWidgets('each question is checked, completed or deleted on its own', (tester) async {
    SharedPreferences.setMockInitialValues({'teacherTerms': true});
    await Store.instance.init();
    await DraftStore.save('X', [_draft(_mcq()), _draft(_mcq(figure: true, text: 'ما مساحة الشكل؟'))]);
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final session = ReviewerSession.fromJson({
      'reviewer': {'name': 'أحمد', 'subjects': ['math'], 'consent': false},
      'reviews': [],
      'reports': [],
      'questions': [],
    }, (k) => k);
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: DraftsScreen(session: session, code: 'X', units: const {'math': ['التكامل']}, more: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('أسئلة أخرى لم تُقرأ'), findsOneWidget);
    expect(find.text('صحيح، أرسله للنشر'), findsOneWidget);

    // Tests have no server, so a question that was not sent stays.
    await tester.tap(find.text('صحيح، أرسله للنشر'));
    await tester.pumpAndSettle();
    expect((await DraftStore.load('X')).length, 2);

    // One with a drawing opens the form, which asks for the picture.
    await tester.tap(find.text('أكمل السؤال'));
    await tester.pumpAndSettle();
    expect(find.text('سؤال من ملفك'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'الخيار 2'), findsOneWidget);
    await tester.tap(find.text('إرسال للنشر'));
    await tester.pump();
    expect(find.textContaining('أرفق صورة الرسم'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('حذف').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'حذف').last);
    await tester.pumpAndSettle();
    expect((await DraftStore.load('X')).single.figure, isTrue);
  });
}
