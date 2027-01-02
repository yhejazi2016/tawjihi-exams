import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/backup.dart';
import 'package:tawjihi_exams/celebrate.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/screens/quiz_screen.dart';
import 'package:tawjihi_exams/store.dart';

final store = Store.instance;

Map<String, dynamic> _written(int id) =>
    {'id': id, 'type': 'written', 'unit': 'و', 'text': 'جد الناتج $id', 'model_answer': 'الحل رقم $id', 'explanation': 'الحل رقم $id'};

/// A multiple-choice question, then three written ones.
final exam = Exam.fromJson({
  'id': 'e', 'subject': 's', 'title': 't', 'year': 2025,
  'questions': [
    {'id': 1, 'unit': 'و', 'text': 'اختر', 'options': ['صواب', 'خطأ'], 'answer': 0},
    for (var i = 2; i <= 4; i++) _written(i),
  ],
});

Widget _app(Widget home) => MaterialApp(
  home: home,
  builder: (c, child) => MediaQuery(
    data: MediaQuery.of(c).copyWith(disableAnimations: true),
    child: Directionality(textDirection: TextDirection.rtl, child: child!),
  ),
);

Future<void> _next(WidgetTester t) async {
  await t.tap(find.byTooltip('التالي'));
  await t.pump();
  await t.pump(const Duration(milliseconds: 400));
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store.stats = {};
    await store.init();
  });

  testWidgets('the model answer waits for the end, then the student marks and the score follows', (t) async {
    t.view
      ..physicalSize = const Size(1000, 3000)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(QuizScreen(exam: exam)));
    await t.tap(find.text('صواب'));
    await _next(t);
    await t.enterText(find.byType(TextField), 'س = 5');
    await t.pump();
    expect(find.textContaining('الحل رقم'), findsNothing);
    expect(find.text('أصبت'), findsNothing);
    expect(find.text('2/4 مُجاب'), findsOneWidget);
    await _next(t);
    await t.tap(find.text('حللته على ورقة'));
    await t.pump();
    await t.tap(find.byTooltip('السابق'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('س = 5'), findsOneWidget, reason: 'the text survives changing questions');
    expect(store.dailyGoal.answered(DateTime.now()), 3);
    await _next(t);
    await _next(t);
    await t.tap(find.text('تسليم'));
    await t.pumpAndSettle();
    expect(find.text('لم تجب عن 1 من الأسئلة.'), findsOneWidget);
    await t.tap(find.text('تسليم').last);
    await t.pumpAndSettle();

    // Two answers wait; the skipped question counts as unanswered.
    final a = store.attempts.single;
    expect((a.correct, a.graded, a.pending), (1, 2, 2));
    expect(find.text('نتيجة أولية دون الأسئلة الكتابية'), findsOneWidget);
    expect(find.byType(ResultCheer), findsNothing);
    expect(store.bestFor('e'), isNull);
    expect(store.stats.keys, ['e#0']);

    await t.tap(find.text('عرض الحلول وتقييم إجاباتي'));
    await t.pumpAndSettle();
    expect(find.textContaining('الحل رقم'), findsNWidgets(2));
    expect(find.text('س = 5'), findsOneWidget);
    await t.tap(find.text('أصبت').first);
    await t.pumpAndSettle();
    await t.tap(find.text('أصبت').last);
    await t.pumpAndSettle();
    await t.tap(find.text('لم أُصب').last);
    await t.pumpAndSettle();
    await t.tap(find.text('عرض النتيجة'));
    await t.pumpAndSettle();

    expect(find.text('2 من 4'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.byType(ResultCheer), findsOneWidget);
    expect(store.stats['e#1']!.correct, 1);
    // The changed mark is counted once.
    expect((store.stats['e#2']!.correct, store.stats['e#2']!.wrong), (0, 1));
    expect(store.notebook(), ['e#2']);

    // All of it is still there after a restart.
    await store.init();
    final saved = store.attempts.single;
    expect((saved.correct, saved.pending), (2, 0));
    expect(saved.written, {1: 'س = 5', 2: ''});
  });

  testWidgets('an exam left half way keeps written answers, and old in-exam marks are asked again', (t) async {
    await store.saveProgress('e', {0: 0, 1: 1}, {}, 300, written: {2: 'نص'});
    await t.pumpWidget(_app(QuizScreen(exam: exam)));
    expect(find.text('3/4 مُجاب'), findsOneWidget);
    await _next(t);
    expect(t.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value, isTrue);
    expect(find.textContaining('الحل رقم'), findsNothing);
    await _next(t);
    expect(find.text('نص'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  test('a backup carries written answers, and the marked copy of an attempt wins', () async {
    Attempt sat() => Attempt(
      examId: 'e', finishedAt: DateTime(2026, 12, 1), seconds: 1, answers: {0: 0}, written: {1: 'نص'}, correct: 1, total: 4);
    await store.saveProgress('half', {}, {}, 300, written: {1: 'نص'});
    await store.addAttempt(sat(), exam: exam);
    await store.markWritten(exam, store.attempts.single, 1, true, {});
    final file = (await Backup.create()).toBytes();

    SharedPreferences.setMockInitialValues({});
    store.stats = {};
    await store.init();
    await store.addAttempt(sat(), exam: exam);
    await Backup.parse(file).restore();
    expect(store.progress('half')!['written'], {'1': 'نص'});
    expect((store.attempts.single.correct, store.attempts.single.pending), (2, 0));
  });
}
