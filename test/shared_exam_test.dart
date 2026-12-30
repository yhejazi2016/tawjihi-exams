import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/custom_exam.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/shared_exam.dart';
import 'package:tawjihi_exams/store.dart';

SharedExam _exam(List<String> keys) => SharedExam.fromJson({
  'code': 'K7M2QX',
  'subject': 'math',
  'title': 'اختبار الشهر الأول',
  'duration': 40,
  'created': '2026-12-29T10:00:00.000Z',
  'questions': keys,
});

void main() {
  final catalog = Catalog.fromJson(jsonDecode(File('data/index.json').readAsStringSync()));
  final bank = [
    for (final e in catalog.subject('math')!.exams)
      for (final (i, q) in Exam.fromJson(jsonDecode(File('data/exams/${e.id}.json').readAsStringSync())).questions.indexed)
        PracticeItem(e, i, q),
  ];

  test('the code is found in what a student types or pastes', () {
    final exam = _exam(['math-2025-s1#0']);
    for (final s in ['K7M2QX', ' k7m2qx ', 'K7M-2QX', 'k٧m٢qx', '\u200FK7M2QX', exam.link, exam.message('الرياضيات'), '${exam.link}#/']) {
      expect(examCode(s), 'K7M2QX', reason: s);
    }
    for (final s in ['', 'K7M2Q', 'K7M2QXA', 'K7M2Q0', 'https://x.y/?exam=K7M2QXAB', 'ABCDE-FGHJK', 'مرحبا']) {
      expect(examCode(s), isNull, reason: s);
    }
  });

  test('every student gets the order the teacher chose, also with a question missing', () {
    final picked = [bank[40], bank[3], bank[17]];
    final exam = _exam([for (final i in picked) i.key]).toCustom();
    expect(exam.summary.label, 'من معلمك');
    expect([for (final q in exam.build(bank).questions) q.text], [for (final i in picked) i.question.text]);
    final less = exam.build([bank[17], bank[40]]);
    expect(less.origins, [isNotNull, isNull, isNotNull]);
    expect(less.questions[2].text, bank[17].question.text);
  });

  test('opening an exam again keeps the attempts', () async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.init();
    final exam = _exam([bank[3].key]).toCustom();
    await Store.instance.addCustomExam(exam);
    await Store.instance.addCustomExam(_exam([bank[3].key]).toCustom());
    expect(Store.instance.customExams, hasLength(1));
    await Store.instance.init();
    expect(Store.instance.customExam('custom-t-K7M2QX')!.keys, [bank[3].key]);
  });

  test('a question already in the exam is not offered again from another year', () {
    final all = matchingQuestions(bank, kind: QuestionKind.all);
    String text(PracticeItem i) => i.question.text.replaceAll(RegExp(r'\s+'), ' ').trim();
    final repeated = bank.firstWhere(
      (i) => bank.any((o) => o.key != i.key && text(o) == text(i) && o.question.image == i.question.image),
    );
    final left = questionsToAdd(bank, [repeated]);
    expect(left, hasLength(all.length - 1));
    expect(left.where((i) => text(i) == text(repeated) && i.question.image == repeated.question.image), isEmpty);
  });
}
