import 'package:flutter_test/flutter_test.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/review_service.dart';
import 'package:tawjihi_exams/screens/reviewer_screen.dart';

Question _q(int id, {String text = 'سؤال', int answer = 1}) =>
    Question(id: id, text: text, options: ['أ', 'ب'], answer: answer);

PracticeItem _item(String exam, int year, String type, int id) => PracticeItem(
  ExamSummary(id: exam, subjectId: 'math', title: exam, year: year, session: '', type: type, duration: 1, count: 1),
  id - 1,
  _q(id),
);

void main() {
  test('editing a question or its answer gives it a new version', () {
    final v = questionVersion(_q(1));
    expect(v, matches(RegExp(r'^[0-9a-f]{16}$')));
    expect(questionVersion(_q(2)), v, reason: 'the number alone does not matter');
    expect(questionVersion(_q(1, answer: 0)), isNot(v));
    expect(questionVersion(_q(1, text: 'سؤال آخر')), isNot(v));
  });

  test('the Arabic copy of a math question keeps earlier approvals', () {
    final json = {'id': 1, 'text': 'f(x)', 'options': ['1', '2'], 'answer': 1};
    final v = questionVersion(Question.fromJson(json));
    final q = Question.fromJson({
      ...json,
      'ar': {'text': r'$ق(س)$', 'options': ['١', '٢']},
    });
    expect(q.text, r'$ق(س)$');
    expect(questionVersion(q), v);
  });

  test('reported questions come first, then ministry papers from the newest', () {
    final session = ReviewerSession.fromJson({
      'reviewer': {
        'name': 'م',
        'subjects': ['math'],
        'consent': false,
      },
      'reviews': [],
      'reports': [
        {'exam': 'math-2022-s1', 'question': 2, 'kind': 'answer', 'note': 'ج'},
      ],
    }, (k) => k);
    final order = reviewOrder([
      _item('math-2026-trial-1', 2026, 'trial', 1),
      _item('math-2022-s1', 2022, 'final', 1),
      _item('math-2022-s1', 2022, 'final', 2),
      _item('math-2025-s1', 2025, 'final', 1),
      _item('math-2025-s1', 2025, 'final', 2),
    ], session);
    expect(
      [for (final i in order) reviewKey(i.exam.id, i.question.id)],
      ['math-2022-s1/2', 'math-2025-s1/1', 'math-2025-s1/2', 'math-2022-s1/1', 'math-2026-trial-1/1'],
    );
    expect(session.reports['math-2022-s1/2'], ['answer: ج']);
  });

  test('teachers do not review their own questions unless a student reported one', () {
    Map<String, dynamic> mine(int id, String status, {String? exam, int? question}) => {
      'id': id,
      'subject': 'math',
      'unit': 'التكامل',
      'type': 'mcq',
      'text': 'كم؟',
      'options': ['1', '2'],
      'answer': 0,
      'model_answer': '',
      'explanation': '',
      'has_image': 0,
      'status': status,
      'note': '',
      'exam': exam,
      'question': question,
    };
    final session = ReviewerSession.fromJson({
      'reviewer': {
        'name': 'م',
        'subjects': ['math'],
        'consent': true,
      },
      'reviews': [],
      'reports': [
        {'exam': 'math-2026-teachers-1', 'question': 2, 'kind': 'answer', 'note': ''},
      ],
      'questions': [
        mine(1, 'open'),
        mine(2, 'published', exam: 'math-2026-teachers-1', question: 1),
        mine(3, 'published', exam: 'math-2026-teachers-1', question: 2),
      ],
    }, (k) => k);
    expect(session.written, {'math-2026-teachers-1/1', 'math-2026-teachers-1/2'});
    final order = reviewOrder([
      for (final n in [1, 2, 3]) _item('math-2026-teachers-1', 2026, 'trial', n),
    ], session);
    expect([for (final i in order) i.question.id], [2, 3]);
  });

  test('the server of an older version sends no questions', () {
    final session = ReviewerSession.fromJson({
      'reviewer': {
        'name': 'م',
        'subjects': ['math'],
        'consent': false,
      },
      'reviews': [],
      'reports': [],
    }, (k) => k);
    expect(session.questions, isEmpty);
  });

  test('WhatsApp numbers get their country code', () {
    expect(whatsAppNumber('0599 123-456', '970'), '970599123456');
    expect(whatsAppNumber('٠٥٩٩١٢٣٤٥٦', '972'), '972599123456');
    expect(whatsAppNumber('+972 59 912 3456', '970'), '972599123456');
    expect(whatsAppNumber('00970599123456', '972'), '970599123456');
    expect(whatsAppNumber('599123456', '970'), '970599123456');
    expect(whatsAppNumber('+962 7 9012 3456', '970'), '962790123456');
    for (final bad in ['', '12345', '022951234', '05991234567']) {
      expect(whatsAppNumber(bad, '970'), isNull, reason: bad);
    }
  });
}
