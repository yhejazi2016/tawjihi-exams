import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/store.dart';

Exam exam(List<String> units) => Exam.fromJson({
  'id': 'e',
  'subject': 'math',
  'title': '',
  'year': 2022,
  'questions': [
    for (final (i, u) in units.indexed)
      {
        'id': i + 1,
        'unit': u,
        'text': 'q',
        'options': ['a', 'b'],
        'answer': 0,
      },
  ],
});

void main() {
  test('answers saved under an old unit name move to the new one', () async {
    SharedPreferences.setMockInitialValues({});
    final store = Store.instance;
    await store.init();
    store.stats = {};
    await store.recordExam(exam(['المحددات', 'التكامل', 'التفاضل']), {0: 1, 1: 0});

    var notified = 0;
    void listener() => notified++;
    store.addListener(listener);
    addTearDown(() => store.removeListener(listener));

    final renamed = exam(['المصفوفات والمحددات', 'التكامل المحدود وتطبيقاته', 'حساب التفاضل']);
    await store.syncUnits(renamed);
    expect(store.stats.map((k, s) => MapEntry(k, s.unit)), {
      'e#0': 'المصفوفات والمحددات',
      'e#1': 'التكامل المحدود وتطبيقاته',
    });
    expect(store.stats['e#0']!.wrong, 1);
    expect(store.stats['e#1']!.correct, 1);
    expect(notified, 1);

    final saved = jsonDecode((await SharedPreferences.getInstance()).getString('stats')!) as Map;
    expect(saved['e#0']['u'], 'المصفوفات والمحددات');

    await store.syncUnits(renamed);
    expect(notified, 1); // nothing left to change
  });

  test('mistakes from an exam taken down leave the notebook', () async {
    SharedPreferences.setMockInitialValues({});
    final store = Store.instance;
    await store.init();
    store.stats = {};
    await store.recordExam(exam(['التكامل']), {0: 1});
    expect(store.notebook(), ['e#0']);
    store.setPublished({'other'});
    expect(store.notebook(), isEmpty);
    expect(store.stats, contains('e#0')); // back if the exam returns
    store.setPublished({'e'});
    expect(store.notebook(), ['e#0']);
  });
}
