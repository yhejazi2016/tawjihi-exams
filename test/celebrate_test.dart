import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/celebrate.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/screens/practice_screen.dart';
import 'package:tawjihi_exams/screens/quiz_screen.dart';
import 'package:tawjihi_exams/screens/result_screen.dart';
import 'package:tawjihi_exams/store.dart';
import 'package:tawjihi_exams/ui.dart';

final _confetti = find.byWidgetPredicate(
    (w) => w is CustomPaint && w.painter.runtimeType.toString() == '_ConfettiPainter');

Map<String, dynamic> _mcq(int n) => {'id': n, 'text': 'سؤال $n', 'options': ['صواب', 'خطأ'], 'answer': 0};
const _written = {'id': 9, 'type': 'written', 'text': 'علّل', 'model_answer': 'لأن'};

Exam _exam(List<Map<String, dynamic>> questions) => Exam.fromJson(
    {'id': 'e', 'subject': 's', 'title': 't', 'year': 2025, 'questions': questions});

List<PracticeItem> _items(Exam e) {
  final summary = ExamSummary.fromJson({
    'id': 'e', 'title': 't', 'year': 2025, 'session': '', 'type': 'final', 'duration': 30, 'count': e.questions.length,
  }, 's');
  return [for (var i = 0; i < e.questions.length; i++) PracticeItem(summary, i, e.questions[i])];
}

Widget _app(Widget home, {bool reduced = false}) => MaterialApp(
      home: home,
      builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(disableAnimations: reduced),
          child: Directionality(textDirection: TextDirection.rtl, child: child!)),
    );

Attempt _attempt(int correct) => Attempt(
    examId: 'e', finishedAt: DateTime(2026), seconds: 60, answers: const {}, correct: correct, total: 10);

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    Store.instance.stats = {};
  });

  testWidgets('practice: right answers cheer and build a streak, a wrong one resets it', (t) async {
    await t.pumpWidget(_app(PracticeScreen(title: 'تدريب', items: _items(_exam([for (var i = 0; i < 5; i++) _mcq(i)])))));
    for (var i = 1; i <= 3; i++) {
      await t.tap(find.text('صواب'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(_confetti, findsOneWidget);
      expect(find.widgetWithText(StreakBadge, streakLabel(i)), i < 2 ? findsNothing : findsOneWidget);
      await t.pumpAndSettle();
      expect(_confetti, findsNothing);
      await t.tap(find.text('السؤال التالي'));
      await t.pumpAndSettle();
    }
    await t.tap(find.text('خطأ'));
    await t.pump();
    expect(_confetti, findsNothing);
    expect(find.text(comfort(3)), findsOneWidget);
    await t.tap(find.text('السؤال التالي'));
    await t.pumpAndSettle();
    await t.tap(find.text('صواب'));
    await t.pumpAndSettle();
    expect(find.byType(StreakBadge), findsNothing);
    await t.tap(find.text('إنهاء التدريب'));
    await t.pumpAndSettle();
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('أطول سلسلة: ${streakLabel(3)}'), findsOneWidget);
  });

  testWidgets('practice: a written question cheers on أصبت, and next works mid-animation', (t) async {
    await t.pumpWidget(_app(PracticeScreen(title: 'تدريب', items: _items(_exam([_written, _mcq(1)])))));
    await t.tap(find.text('عرض الحل النموذجي'));
    await t.pump();
    await t.tap(find.text('أصبت'));
    await t.pump();
    expect(_confetti, findsOneWidget);
    await t.tap(find.text('السؤال التالي'));
    await t.pumpAndSettle();
    expect(find.text(bidi('سؤال 1')), findsOneWidget);
  });

  testWidgets('reduced motion: praise without confetti', (t) async {
    await t.pumpWidget(_app(PracticeScreen(title: 'تدريب', items: _items(_exam([_mcq(1)]))), reduced: true));
    await t.tap(find.text('صواب'));
    await t.pump();
    expect(_confetti, findsNothing);
    expect(find.text(praise(0)), findsOneWidget);
  });

  testWidgets('exam: choosing an option never hints at the right answer', (t) async {
    await t.pumpWidget(_app(QuizScreen(exam: _exam([_mcq(1), _written]))));
    await t.tap(find.text('صواب'));
    await t.pump();
    expect(_confetti, findsNothing);
    await t.tap(find.byTooltip('التالي'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('عرض الحل النموذجي'));
    await t.pump();
    await t.tap(find.text('أصبت'));
    await t.pump();
    expect(_confetti, findsOneWidget);
    await t.pump(const Duration(seconds: 2));
    await t.pump();
    expect(_confetti, findsNothing);
  });

  testWidgets('result: a new personal best is celebrated, a lower score is not', (t) async {
    // The last case is an old result reopened from the history list.
    for (final (score, fresh, cheers) in [(5, true, true), (3, true, false), (10, false, false)]) {
      final now = _attempt(score);
      Store.instance.attempts = [now, _attempt(4)];
      await t.pumpWidget(_app(ResultScreen(key: UniqueKey(), exam: _exam([_mcq(1)]), attempt: now, fresh: fresh)));
      await t.pump();
      expect(_confetti, cheers ? findsOneWidget : findsNothing);
      expect(find.textContaining('أفضل نتيجة لك'), cheers ? findsOneWidget : findsNothing);
      await t.pumpAndSettle();
    }
  });
}
