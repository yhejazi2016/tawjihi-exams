import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'units_screen.dart';

/// After an exam: the units the student lost marks in, worst first, each
/// one a tap away from practising it, plus a session on this exam's mistakes.
class WeakUnitsCard extends StatelessWidget {
  final Exam exam;
  final Attempt attempt;
  const WeakUnitsCard({super.key, required this.exam, required this.attempt});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = <String, int>{};
    final missed = <String, List<int>>{};
    for (var i = 0; i < exam.questions.length; i++) {
      if (Store.instance.isExempt(exam.keyOf(i))) continue;
      // Not marked by the student yet, so neither right nor wrong.
      if (attempt.written.containsKey(i) && !attempt.answers.containsKey(i)) continue;
      final unit = exam.questions[i].unit ?? 'أخرى';
      total[unit] = (total[unit] ?? 0) + 1;
      if (attempt.answers[i] != exam.questions[i].answer) missed.putIfAbsent(unit, () => []).add(i);
    }
    if (total.isEmpty || (missed.isEmpty && attempt.pending > 0)) return const SizedBox.shrink();
    if (total.length == 1 && total.containsKey('أخرى')) return const SizedBox.shrink();

    final units = missed.keys.toList()
      ..sort((a, b) => (missed[b]!.length / total[b]!).compareTo(missed[a]!.length / total[a]!));
    final allMissed = [for (final u in units) ...missed[u]!]..sort();

    final store = Store.instance;
    final notebook = [for (final k in store.notebook(subjectId: exam.subjectId)) store.stats[k]!.unit ?? 'أخرى'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.track_changes, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text('وحدات تحتاج مراجعة', style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 4),
            if (units.isEmpty)
              const Text('لم تخسر أي علامة في وحدات هذا الامتحان. أحسنت!')
            else ...[
              Text(
                'مرتبة من الأضعف، حسب الأسئلة التي أخطأت فيها أو تركتها. اضغط على وحدة لتتدرّب عليها من كل السنوات.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              for (final u in units)
                _UnitRow(
                  unit: u,
                  missed: missed[u]!.length,
                  total: total[u]!,
                  inNotebook: notebook.where((x) => x == u).length,
                  onTap: () => _practiseUnit(context, u),
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _practiseMistakes(context, allMissed),
                icon: const Icon(Icons.replay),
                label: Text('تدرّب على أخطاء هذا الامتحان (${allMissed.length})'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _practiseUnit(BuildContext context, String unit) async {
    final catalog = await loadCatalog();
    final subject = catalog.subject(exam.subjectId);
    if (subject == null) return;
    final items = (await loadSubjectItems(subject)).where((i) => i.unit == unit).toList();
    if (!context.mounted) return;
    startPractice(context, unit, practiceOrder(items));
  }

  PracticeItem? _item(ExamSummary summary, int i) {
    final origins = exam.origins;
    return origins == null ? PracticeItem(summary, i, exam.questions[i]) : origins[i];
  }

  Future<void> _practiseMistakes(BuildContext context, List<int> indices) async {
    final summary = findExam(await loadCatalog(), exam.id);
    if (summary == null || !context.mounted) return;
    startPractice(context, 'أخطاء ${exam.title}', [
      for (final i in indices) ?_item(summary, i),
    ]);
  }
}

class _UnitRow extends StatelessWidget {
  final String unit;
  final int missed, total, inNotebook;
  final VoidCallback onTap;
  const _UnitRow({
    required this.unit,
    required this.missed,
    required this.total,
    required this.inNotebook,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = missed / total;
    final color = ratio >= .5 ? Colors.red.shade700 : Colors.orange.shade800;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(unit, style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          ratio >= .5 ? 'أولوية عالية' : 'راجعها',
                          style: TextStyle(color: color, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: 1 - ratio,
                    minHeight: 6,
                    color: color,
                    backgroundColor: color.withValues(alpha: .15),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'فاتتك $missed من $total في هذا الامتحان'
                    '${inNotebook > 0 ? ' · ${questionsCount(inNotebook)} من الوحدة في دفتر أخطائك' : ''}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_left),
          ],
        ),
      ),
    );
  }
}
