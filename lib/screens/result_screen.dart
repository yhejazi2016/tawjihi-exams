import 'package:material_ui/material_ui.dart';

import '../celebrate.dart';
import '../exam_results.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'bubble_sheet.dart';
import 'review_screen.dart';
import 'weak_units.dart';

class ResultScreen extends StatefulWidget {
  final Exam exam;
  final Attempt attempt;

  /// True right after submitting; false when reopened from the history.
  final bool fresh;
  const ResultScreen({super.key, required this.exam, required this.attempt, this.fresh = false});
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  Exam get exam => widget.exam;
  Attempt get attempt => widget.attempt;

  /// Turns true once the score is final and on screen: a new result with
  /// written answers is celebrated only after the student marks them.
  bool _cheer = false;

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: Store.instance, builder: (context, _) => _result(context));

  void _open(Widget screen) => Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  Widget _result(BuildContext context) {
    final pending = attempt.pending;
    _cheer |= widget.fresh && pending == 0 && (ModalRoute.of(context)?.isCurrent ?? true);
    final theme = Theme.of(context);
    final pct = attempt.percent;
    final color = attempt.graded == 0 ? Colors.grey : gradeColor(pct);
    final wrong = attempt.answers.length - attempt.correct;
    final skipped = attempt.graded - attempt.answers.length;
    // The student's result in what they are examined in, when some is not.
    final required = [
      for (var i = 0; i < exam.questions.length; i++)
        if (!Store.instance.isExempt(exam.keyOf(i))) i,
    ];
    final requiredCorrect = required.where((i) => attempt.answers[i] == exam.questions[i].answer).length;
    return Scaffold(
      appBar: AppBar(title: const Text('النتيجة')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: SizedBox(
              width: 170,
              height: 170,
              child: Stack(fit: StackFit.expand, children: [
                CountUp(value: pct, builder: (v) => CircularProgressIndicator(
                  value: v / 100,
                  strokeWidth: 12,
                  color: color,
                  backgroundColor: color.withValues(alpha: .15),
                )),
                Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(attempt.graded == 0 ? '—' : '${pct.round()}%',
                        style: theme.textTheme.displaySmall?.copyWith(color: color, fontWeight: FontWeight.bold)),
                    Text('${attempt.correct} من ${attempt.graded}'),
                  ]),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            pending > 0 ? 'نتيجة أولية دون الأسئلة الكتابية' : pct >= 80 ? 'ممتاز! أداء رائع' : pct >= 50 ? 'جيد، راجع الأخطاء لتتحسن' : 'تحتاج مراجعة أكثر، لا تستسلم',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          if (_cheer) ResultCheer(attempt: attempt),
          if (pending > 0) ...[
            const SizedBox(height: 16),
            Card(
              color: Colors.amber.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text('بقي أن تقيّم ${questionsCount(pending)} من الأسئلة الكتابية', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  const Text('قارن إجابتك بالحل النموذجي، لتُحسب نتيجتك النهائية.'),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => _open(ReviewScreen(exam: exam, attempt: attempt, marking: true)),
                    icon: const Icon(Icons.rate_review_outlined),
                    label: const Text('عرض الحلول وتقييم إجاباتي'),
                  ),
                ]),
              ),
            ),
          ],
          if (Store.instance.examReports.isReported(attempt)) _ReportStatus(attempt.examId),
          const SizedBox(height: 24),
          Card(
            child: Column(children: [
              ListTile(leading: const Icon(Icons.check_circle, color: Colors.green), title: const Text('إجابات صحيحة'), trailing: Text('${attempt.correct}')),
              ListTile(leading: const Icon(Icons.cancel, color: Colors.red), title: const Text('إجابات خاطئة'), trailing: Text('$wrong')),
              ListTile(leading: const Icon(Icons.remove_circle_outline), title: const Text('بدون إجابة'), trailing: Text('$skipped')),
              if (pending > 0)
                ListTile(leading: const Icon(Icons.hourglass_top, color: Colors.orange), title: const Text('بانتظار تقييمك'), trailing: Text('$pending')),
              ListTile(leading: const Icon(Icons.timer_outlined), title: const Text('الوقت المستغرق'), trailing: Text(formatDuration(attempt.seconds))),
            ]),
          ),
          if (pending == 0 && required.length < exam.questions.length) ...[
            const SizedBox(height: 16),
            Card(
              color: Colors.amber.shade50,
              child: ListTile(
                leading: Icon(Icons.event_busy, color: Colors.brown.shade700),
                title: Text('في المطلوب من طلاب غزة: $requiredCorrect من ${required.length}'),
                subtitle: Text('دون ${questionsCount(exam.questions.length - required.length)} من موضوعات أنت معفى منها.'),
              ),
            ),
          ],
          const SizedBox(height: 16),
          WeakUnitsCard(exam: exam, attempt: attempt),
          const SizedBox(height: 24),
          if (exam.bubbleSheet) ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
              onPressed: () => _open(MarkedSheetScreen(exam: exam, attempt: attempt)),
              icon: const Icon(Icons.checklist_rtl),
              label: const Text('ورقة إجابتك بعد التصحيح'),
            ),
            const SizedBox(height: 8),
          ],
          FilledButton.icon(
            style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
            onPressed: () => _open(ReviewScreen(exam: exam, attempt: attempt)),
            icon: const Icon(Icons.fact_check_outlined),
            label: const Text('مراجعة الإجابات'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
            child: const Text('العودة للرئيسية'),
          ),
        ],
      ),
    );
  }
}

/// Whether the teacher who sent the exam has this result yet.
class _ReportStatus extends StatelessWidget {
  final String examId;
  const _ReportStatus(this.examId);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Store.instance.examReports,
    builder: (context, _) {
      final (icon, text) = switch (Store.instance.examReports.stateOf(examId)) {
        ReportState.sent => (Icons.mark_email_read_outlined, 'وصلت نتيجتك إلى معلمك'),
        ReportState.earlier => (Icons.info_outline, 'لدى معلمك نتيجة محاولة سابقة لك، ولا تتغيّر بهذه المحاولة'),
        ReportState.refused => (Icons.info_outline, 'لم تصل نتيجتك: أوقف المعلم هذا الاختبار أو تعذّر قبولها. أخبره بها بنفسك'),
        _ => (Icons.schedule_send, 'لم تصل نتيجتك إلى معلمك بعد. تُرسل عند فتح التطبيق مع وجود الإنترنت'),
      };
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Flexible(child: Text(text)),
        ]),
      );
    },
  );
}
