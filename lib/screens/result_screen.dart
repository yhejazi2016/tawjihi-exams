import 'package:material_ui/material_ui.dart';

import '../celebrate.dart';
import '../models.dart';
import '../ui.dart';
import 'bubble_sheet.dart';
import 'review_screen.dart';
import 'weak_units.dart';

class ResultScreen extends StatelessWidget {
  final Exam exam;
  final Attempt attempt;

  /// True right after submitting; false when reopened from the history.
  final bool fresh;
  const ResultScreen({super.key, required this.exam, required this.attempt, this.fresh = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = attempt.percent;
    final color = gradeColor(pct);
    final wrong = attempt.answers.length - attempt.correct;
    final skipped = attempt.total - attempt.answers.length;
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
                    Text('${pct.round()}%',
                        style: theme.textTheme.displaySmall?.copyWith(color: color, fontWeight: FontWeight.bold)),
                    Text('${attempt.correct} من ${attempt.total}'),
                  ]),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            pct >= 80 ? 'ممتاز! أداء رائع' : pct >= 50 ? 'جيد، راجع الأخطاء لتتحسن' : 'تحتاج مراجعة أكثر، لا تستسلم',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          if (fresh) ResultCheer(attempt: attempt),
          const SizedBox(height: 24),
          Card(
            child: Column(children: [
              ListTile(leading: const Icon(Icons.check_circle, color: Colors.green), title: const Text('إجابات صحيحة'), trailing: Text('${attempt.correct}')),
              ListTile(leading: const Icon(Icons.cancel, color: Colors.red), title: const Text('إجابات خاطئة'), trailing: Text('$wrong')),
              ListTile(leading: const Icon(Icons.remove_circle_outline), title: const Text('بدون إجابة'), trailing: Text('$skipped')),
              ListTile(leading: const Icon(Icons.timer_outlined), title: const Text('الوقت المستغرق'), trailing: Text(formatDuration(attempt.seconds))),
            ]),
          ),
          const SizedBox(height: 16),
          WeakUnitsCard(exam: exam, attempt: attempt),
          const SizedBox(height: 24),
          if (exam.bubbleSheet) ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => MarkedSheetScreen(exam: exam, attempt: attempt))),
              icon: const Icon(Icons.checklist_rtl),
              label: const Text('ورقة إجابتك بعد التصحيح'),
            ),
            const SizedBox(height: 8),
          ],
          FilledButton.icon(
            style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => ReviewScreen(exam: exam, attempt: attempt))),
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
