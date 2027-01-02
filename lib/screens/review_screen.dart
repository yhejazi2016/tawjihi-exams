import 'package:material_ui/material_ui.dart';

import '../celebrate.dart';
import '../lab.dart';
import '../math_text.dart';
import '../models.dart';
import '../store.dart';
import '../tutor_service.dart';
import '../ui.dart';
import 'report_sheet.dart';
import 'reviewers_screen.dart';
import 'tutor_screen.dart';

/// Every question with the student's answer and the correct one. Written
/// questions open their model answer here, and the student marks themselves.
class ReviewScreen extends StatefulWidget {
  final Exam exam;
  final Attempt attempt;

  /// Shows this question alone.
  final int? only;

  /// Shows only the written questions the student answered, to be marked.
  final bool marking;
  const ReviewScreen({super.key, required this.exam, required this.attempt, this.only, this.marking = false});
  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  bool _onlyWrong = false;

  /// Questions marked on this screen, which may still change their mark.
  final _undo = <int, QuestionStat?>{};

  void _mark(int i, bool right) {
    if (right && widget.attempt.answers[i] != widget.exam.questions[i].answer) celebrate(context);
    Store.instance.markWritten(widget.exam, widget.attempt, i, right, _undo);
    setState(() {});
  }

  bool _shows(int i) {
    if (widget.only != null) return i == widget.only;
    final a = widget.attempt;
    if (widget.marking) return a.written.containsKey(i);
    if (!_onlyWrong || _undo.containsKey(i)) return true;
    final waiting = a.written.containsKey(i) && !a.answers.containsKey(i);
    return !waiting && a.answers[i] != widget.exam.questions[i].answer;
  }

  @override
  Widget build(BuildContext context) {
    final qs = widget.exam.questions;
    final answers = widget.attempt.answers;
    final indices = [
      for (var i = 0; i < qs.length; i++)
        if (_shows(i)) i,
    ];
    final pending = widget.attempt.pending;
    final all = widget.only == null && !widget.marking;
    return Scaffold(
      appBar: AppBar(title: Text(widget.marking ? 'تقييم الأسئلة الكتابية' : 'مراجعة الإجابات')),
      body: Column(children: [
        if (widget.marking)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(pending > 0
                ? 'قارن إجابتك بالحل النموذجي وقيّم نفسك بصدق. بقي ${questionsCount(pending)}.'
                : 'قيّمت كل إجاباتك الكتابية.'),
          ),
        if (all) SwitchListTile(
          title: const Text('الأخطاء فقط'),
          value: _onlyWrong,
          onChanged: (v) => setState(() => _onlyWrong = v),
        ),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(16, widget.only == null ? 0 : 16, 16, 16),
            itemCount: indices.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, k) => _ReviewCard(key: ValueKey(indices[k]), exam: widget.exam, index: indices[k], q: qs[indices[k]], chosen: answers[indices[k]],
                written: widget.attempt.written[indices[k]],
                onMark: !answers.containsKey(indices[k]) || _undo.containsKey(indices[k])
                    ? (right) => _mark(indices[k], right)
                    : null),
          ),
        ),
        if (widget.marking && pending == 0)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: () => Navigator.pop(context), child: const Text('عرض النتيجة')),
              ),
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

  /// What the student wrote, empty when on paper, null when skipped.
  final String? written;

  /// Null once a mark given earlier can no longer change.
  final ValueChanged<bool>? onMark;
  const _ReviewCard({super.key, required this.exam, required this.index, required this.q, required this.chosen, this.written, this.onMark});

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
    final waiting = chosen == null && written != null;
    final model = q.modelAnswer ?? q.explanation ?? '';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(waiting ? Icons.hourglass_top : chosen == null ? Icons.remove_circle_outline : right ? Icons.check_circle : Icons.cancel,
                color: waiting ? Colors.orange : chosen == null ? Colors.grey : right ? Colors.green : Colors.red),
            const SizedBox(width: 8),
            Text('سؤال ${index + 1}', style: theme.textTheme.titleMedium),
            const Spacer(),
            if (waiting)
              Text('بانتظار تقييمك', style: TextStyle(color: Colors.orange.shade800))
            else if (chosen == null)
              const Text('بدون إجابة', style: TextStyle(color: Colors.grey)),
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
            if (written != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: written!.isEmpty
                    ? const Text('حللته على ورقة')
                    : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text('إجابتك', style: theme.textTheme.titleSmall),
                        const SizedBox(height: 4),
                        Text(written!, textDirection: textDirectionOf(written!)),
                      ]),
              ),
              const SizedBox(height: 8),
            ],
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: MathText('الحل النموذجي:\n$model', plain: bidiProse, style: const TextStyle(height: 1.6)),
            ),
            if (onMark case final mark?) ...[
              const SizedBox(height: 10),
              Text(written == null ? 'إن كنت قد حللته، فقارن إجابتك بالحل:' : 'قارن إجابتك بالحل:', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: _MarkButton(
                    label: 'أصبت',
                    icon: Icons.check_circle_outline,
                    color: Colors.green.shade800,
                    selected: chosen != null && right,
                    onTap: () => mark(true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MarkButton(
                    label: 'لم أُصب',
                    icon: Icons.highlight_off,
                    color: Colors.red.shade800,
                    selected: chosen != null && !right,
                    onTap: () => mark(false),
                  ),
                ),
              ]),
            ] else if (chosen != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(right ? 'تقييمك: أصبت' : 'تقييمك: لم تُصب',
                    style: TextStyle(color: right ? Colors.green : Colors.red)),
              ),
          ],
          if (q.explanation != null && !(q.isWritten && q.explanation == model)) ...[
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

class _MarkButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  const _MarkButton({required this.label, required this.icon, required this.color, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => selected
      ? FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: color),
          onPressed: onTap,
          icon: Icon(icon),
          label: Text(label),
        )
      : OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: color),
          onPressed: onTap,
          icon: Icon(icon),
          label: Text(label),
        );
}
