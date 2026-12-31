import 'package:material_ui/material_ui.dart';

import '../lab.dart';
import '../math_text.dart';
import '../models.dart';
import '../tutor_service.dart';
import '../ui.dart';
import 'report_sheet.dart';
import 'reviewers_screen.dart';
import 'tutor_screen.dart';

/// Every question with the student's answer and the correct one.
class ReviewScreen extends StatefulWidget {
  final Exam exam;
  final Attempt attempt;

  /// Shows this question alone.
  final int? only;
  const ReviewScreen({super.key, required this.exam, required this.attempt, this.only});
  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  bool _onlyWrong = false;

  @override
  Widget build(BuildContext context) {
    final qs = widget.exam.questions;
    final answers = widget.attempt.answers;
    final indices = [
      for (var i = 0; i < qs.length; i++)
        if (widget.only == null ? !_onlyWrong || answers[i] != qs[i].answer : i == widget.only) i,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('مراجعة الإجابات')),
      body: Column(children: [
        if (widget.only == null) SwitchListTile(
          title: const Text('الأخطاء فقط'),
          value: _onlyWrong,
          onChanged: (v) => setState(() => _onlyWrong = v),
        ),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(16, widget.only == null ? 0 : 16, 16, 16),
            itemCount: indices.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, k) => _ReviewCard(key: ValueKey(indices[k]), exam: widget.exam, index: indices[k], q: qs[indices[k]], chosen: answers[indices[k]]),
          ),
        ),
      ]),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Exam exam;
  final int index;
  final Question q;
  final int? chosen;
  const _ReviewCard({super.key, required this.exam, required this.index, required this.q, required this.chosen});

  Future<void> _explain(BuildContext context) async {
    final catalog = await loadCatalog();
    if (!context.mounted) return;
    final subject = catalog.subject(exam.subjectId);
    final label = [?subject?.name, exam.title, 'سؤال ${index + 1}'].join(' · ');
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TutorScreen(subject: subject, question: TutorQuestion(q, chosen, label))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final right = chosen == q.answer;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(chosen == null ? Icons.remove_circle_outline : right ? Icons.check_circle : Icons.cancel,
                color: chosen == null ? Colors.grey : right ? Colors.green : Colors.red),
            const SizedBox(width: 8),
            Text('سؤال ${index + 1}', style: theme.textTheme.titleMedium),
            const Spacer(),
            if (chosen == null) const Text('بدون إجابة', style: TextStyle(color: Colors.grey)),
          ]),
          ExemptMark(exam.keyOf(index)),
          const SizedBox(height: 8),
          if (exam.origins?[index] case final from?) ...[
            Text('من ${from.exam.title}', style: theme.textTheme.bodySmall),
            const SizedBox(height: 4),
          ],
          MathText(q.text, style: theme.textTheme.bodyLarge?.copyWith(height: 1.6)),
          if (q.image != null) ...[
            const SizedBox(height: 10),
            Center(child: QuestionImage(q.image!)),
          ],
          const SizedBox(height: 10),
          for (var o = 0; o < q.options.length; o++)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: o == q.answer
                    ? Colors.green.withValues(alpha: .12)
                    : o == chosen
                        ? Colors.red.withValues(alpha: .12)
                        : null,
                border: Border.all(
                  color: o == q.answer ? Colors.green : o == chosen ? Colors.red : theme.colorScheme.outlineVariant,
                ),
              ),
              child: Row(children: [
                Expanded(child: MathText(q.options[o], plain: (s) => s, plainDirection: textDirectionOf(q.options[o]), textAlign: TextAlign.right)),
                if (o == q.answer) const Text('الصحيحة', style: TextStyle(color: Colors.green)),
                if (o == chosen && o != q.answer) const Text('إجابتك', style: TextStyle(color: Colors.red)),
              ]),
            ),
          if (q.isWritten) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: MathText('الحل النموذجي:\n${q.modelAnswer ?? ''}', plain: bidiProse, style: const TextStyle(height: 1.6)),
            ),
            if (chosen != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(right ? 'تقييمك: أصبت' : 'تقييمك: لم تُصب',
                    style: TextStyle(color: right ? Colors.green : Colors.red)),
              ),
          ],
          if (q.explanation != null) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: MathText('الحل: ${q.explanation!}'),
            ),
          ],
          LabButton(q),
          ReviewedBy(examId: exam.examIdOf(index), question: q),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            ReportButton(examId: exam.examIdOf(index), examTitle: exam.examTitleOf(index), question: q),
            ValueListenableBuilder(
              valueListenable: TutorService.available,
              builder: (context, on, _) => on
                  ? TextButton.icon(
                      icon: const Icon(Icons.school_outlined),
                      label: const Text('اشرح لي'),
                      onPressed: () => _explain(context),
                    )
                  : const SizedBox.shrink(),
            ),
          ]),
        ]),
      ),
    );
  }
}
