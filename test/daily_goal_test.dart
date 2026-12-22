import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/daily_goal.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/store.dart';

void main() {
  DateTime day(int d, [int hour = 12]) => DateTime(2026, 3, d, hour);

  test('reaching the goal on consecutive days grows the streak', () {
    final g = DailyGoal();
    g.add(9, day(1));
    expect(g.isDone(day(1)), isFalse);
    expect(g.streak(day(1)), 0);
    g.add(1, day(1));
    expect(g.isDone(day(1)), isTrue);
    expect(g.streak(day(1)), 1);
    g.add(10, day(1)); // more on the same day counts once
    expect(g.streak(day(1)), 1);
    expect(g.answered(day(2)), 0);
    expect(g.streak(day(2)), 1); // not lost while today is still open
    g.add(10, day(2, 23));
    expect(g.streak(day(2, 23)), 2);
  });

  test('a missed day resets the streak and keeps the best', () {
    final g = DailyGoal()
      ..add(10, day(1))
      ..add(10, day(2));
    expect(g.streak(day(4)), 0);
    g.add(3, day(4));
    expect(g.streak(day(4)), 0);
    g.add(7, day(4));
    expect(g.streak(day(4)), 1);
    expect(g.best, 2);
  });

  test('every day counts across a daylight-saving month', () {
    final g = DailyGoal();
    for (var d = 1; d <= 61; d++) {
      g.add(10, DateTime(2026, 3, d, d.isEven ? 0 : 23));
    }
    expect(g.best, 61);
  });

  test('changing the target', () {
    final g = DailyGoal()..add(6, day(1));
    g.setTarget(5, day(1));
    expect(g.streak(day(1)), 1);
    g.setTarget(30, day(1));
    expect(g.isDone(day(1)), isTrue);
    g.add(10, day(2));
    expect(g.isDone(day(2)), isFalse);
  });

  test('Arabic day counts', () {
    expect([1, 2, 3, 10, 11, 99, 100, 103, 111].map(daysCount), [
      'يوم واحد', 'يومان', '3 أيام', '10 أيام', '11 يوماً', '99 يوماً', '100 يوم', '103 أيام', '111 يوماً',
    ]);
  });

  test('exam and practice answers count once and survive a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final store = Store.instance;
    await store.init();
    int answered() => store.dailyGoal.answered(DateTime.now());

    await store.saveProgress('e', {0: 1}, {}, 100);
    await store.saveProgress('e', {0: 2}, {0}, 90); // changed answer, flag, timer
    expect(answered(), 1);
    await store.saveProgress('e', {0: 2, 3: 1}, {}, 80);
    expect(answered(), 2);

    final q = Question(id: 1, text: 'س', options: ['1', '2'], answer: 0);
    final exam = Exam(id: 'e', subjectId: 's', title: '', year: 2025, type: 'final', duration: 1, questions: [q]);
    await store.addAttempt(
      Attempt(examId: 'e', finishedAt: DateTime.now(), seconds: 1, answers: {0: 0}, correct: 1, total: 1),
      exam: exam,
    );
    expect(answered(), 2); // submitting adds nothing

    final summary = ExamSummary(
        id: 'e', subjectId: 's', title: '', year: 2025, session: '', type: 'final', duration: 1, count: 1);
    await store.recordAnswer(PracticeItem(summary, 0, q), false);
    await store.setDailyTarget(20);
    await store.init();
    expect(answered(), 3);
    expect(store.dailyGoal.target, 20);
  });
}
