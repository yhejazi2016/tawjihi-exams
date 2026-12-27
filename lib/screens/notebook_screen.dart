import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'units_screen.dart';

/// The mistakes notebook: every question the student got wrong, in exams
/// or practice, until they answer it right twice in a row.
class NotebookView extends StatefulWidget {
  final Catalog catalog;
  const NotebookView(this.catalog, {super.key});
  @override
  State<NotebookView> createState() => _NotebookViewState();
}

class _NotebookViewState extends State<NotebookView> {
  Catalog get catalog => widget.catalog;

  @override
  void initState() {
    super.initState();
    // Loading the exams brings the unit names below up to date. Offline, the
    // names already on the device stay.
    loadItems(catalog, Store.instance.notebook()).ignore();
  }

  Future<void> _review(BuildContext context, String title, List<String> keys) async {
    final items = await loadItems(catalog, keys.take(sessionSize * 2).toList());
    if (!context.mounted) return;
    startPractice(context, title, items);
  }

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    final all = store.notebook();
    final theme = Theme.of(context);
    if (all.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 80),
          EmptyState(
            Icons.task_alt,
            'دفتر أخطائك فارغ.\nكل سؤال تخطئ فيه في امتحان أو تدريب يُحفظ هنا، ويخرج منه عندما تجيب عنه صحيحاً مرتين متتاليتين.',
          ),
        ],
      );
    }
    final bySubject = <String, List<String>>{};
    for (final k in all) {
      bySubject.putIfAbsent(store.stats[k]!.subjectId, () => []).add(k);
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('للمراجعة: ${questionsCount(all.length)}', style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                const Text('يخرج السؤال من الدفتر عندما تجيب عنه صحيحاً مرتين متتاليتين.'),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _review(context, 'دفتر الأخطاء', all),
                  icon: const Icon(Icons.replay),
                  label: const Text('راجع أخطائي'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (final e in bySubject.entries)
          if (catalog.subject(e.key) case final subject?)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(subjectIcon(subject.icon), color: Color(subject.color)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(subject.name, style: theme.textTheme.titleMedium)),
                          TextButton(
                            onPressed: () => _review(context, subject.name, e.value),
                            child: Text('راجع (${e.value.length})'),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final u in _units(store, e.value).entries)
                            ActionChip(
                              label: Text('${u.key} · ${u.value.length}'),
                              onPressed: () => _review(context, u.key, u.value),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }

  Map<String, List<String>> _units(Store store, List<String> keys) {
    final m = <String, List<String>>{};
    for (final k in keys) {
      m.putIfAbsent(store.stats[k]!.unit ?? 'أخرى', () => []).add(k);
    }
    return m;
  }
}
