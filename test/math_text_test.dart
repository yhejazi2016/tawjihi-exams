import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tawjihi_exams/math_text.dart';
import 'package:tawjihi_exams/models.dart';

Widget _app(String text) => MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Center(child: SizedBox(width: 340, child: SingleChildScrollView(child: MathText(text)))),
      ),
    );

void main() {
  testWidgets('every Arabic math text in the data draws inside a phone screen', (tester) async {
    var texts = 0;
    for (final f in Directory('data/exams').listSync().whereType<File>()) {
      final json = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      for (final q in json['questions'] as List) {
        final ar = q['ar'] as Map<String, dynamic>?;
        if (ar == null) continue;
        // The Arabic copy covers the same fields, with as many options.
        for (final k in ['text', 'options', 'explanation', 'model_answer']) {
          expect(ar.containsKey(k), q[k] != null, reason: '${f.path} ${q['id']} $k');
        }
        expect((ar['options'] as List?)?.length, (q['options'] as List?)?.length);
        for (final v in ar.values.expand((v) => v is List ? v : [v])) {
          await tester.pumpWidget(_app(v as String));
          expect(tester.takeException(), isNull, reason: '${f.path} ${q['id']}: $v');
          texts++;
        }
      }
    }
    expect(texts, greaterThan(0));
  });

  testWidgets('text without formulas is drawn as before', (tester) async {
    await tester.pumpWidget(_app('إذا كان f(x) = 3'));
    expect(find.textContaining('f(x) = 3'), findsOneWidget);
  });

  test('a question shows its Arabic copy and keeps its answer', () {
    final q = Question.fromJson({
      'id': 1, 'text': 'f(x)', 'options': ['1', '2'], 'answer': 1,
      'ar': {'text': r'$ق(س)$', 'options': [r'$١$', r'$٢$']},
    });
    expect(q.text, r'$ق(س)$');
    expect(q.options[q.answer], r'$٢$');
  });

  test('formulas are read out without layout commands', () {
    expect(spokenMath(r'قيمة $\frac{١}{٢}$').trim(), 'قيمة (١) على (٢)');
  });
}
