import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/answer_stats.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/store.dart';

void main() {
  late List<List<dynamic>> sent;
  late int status;
  late AnswerQueue queue;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    sent = [];
    status = 200;
    final client = MockClient((req) async {
      expect(req.url.toString(), 'https://x/answers');
      final body = jsonDecode(req.body) as Map;
      expect(body.keys, ['answers']); // no device id
      if (status == 200) sent.add(body['answers'] as List);
      return http.Response('{}', status);
    });
    await Store.instance.init();
    queue = AnswerQueue(await SharedPreferences.getInstance(), base: 'https://x/', client: client);
    Store.instance
      ..answerQueue = queue
      ..stats = {};
  });

  test('practice answers wait for a full batch', () async {
    await queue.add([for (var i = 1; i < AnswerQueue.minBatch; i++) ('e', i, true)]);
    await pumpEventQueue();
    expect(sent, isEmpty);
    await queue.add([('e', 99, false)]);
    await pumpEventQueue();
    expect(sent.single.length, AnswerQueue.minBatch);
    expect(sent.single.last, ['e', 99, 0]);
    expect(queue.pending, isEmpty);
  });

  test('answers stay on the device until the server takes them', () async {
    status = 502;
    await queue.add([('e', 1, true)], sendNow: true);
    await pumpEventQueue();
    expect(queue.pending.length, 1);
    status = 200;
    await queue.send();
    expect(queue.pending, isEmpty);
    expect(sent.length, 1);
  });

  test('a long queue goes out in batches the server accepts', () async {
    await queue.add([for (var i = 0; i < 700; i++) ('e$i', 1, true)]);
    await pumpEventQueue();
    expect(sent.map((b) => b.length), [300, 300, 100]);
  });

  test('only the first answer to a question counts', () async {
    Question q(int id) => Question(id: id, text: 'س', options: ['1', '2'], answer: 0);
    final exam =
        Exam(id: 'e', subjectId: 's', title: '', year: 2025, type: 'final', duration: 1, questions: [q(5), q(6)]);
    final summary = ExamSummary(
        id: 'e', subjectId: 's', title: '', year: 2025, session: '', type: 'final', duration: 1, count: 2);
    Attempt attempt(Map<int, int> answers) =>
        Attempt(examId: 'e', finishedAt: DateTime.now(), seconds: 1, answers: answers, correct: 0, total: 2);

    final store = Store.instance;
    await store.recordAnswer(PracticeItem(summary, 0, exam.questions[0]), false);
    await store.recordAnswer(PracticeItem(summary, 0, exam.questions[0]), true);
    await store.addAttempt(attempt({0: 0, 1: 0}), exam: exam);
    await store.addAttempt(attempt({0: 1, 1: 1}), exam: exam);
    await pumpEventQueue();
    expect(sent, [
      [
        ['e', 5, 0],
        ['e', 6, 1],
      ],
    ]);
  });
}
