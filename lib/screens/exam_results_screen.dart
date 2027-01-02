import 'package:material_ui/material_ui.dart';

import '../exam_results.dart';
import '../review_service.dart';
import '../shared_exam.dart';
import '../ui.dart';

/// The students who solved one exam and their scores, for the teacher who
/// sent it.
class ExamResultsScreen extends StatefulWidget {
  final SharedExam exam;

  /// The teacher's private code.
  final String code;

  /// Loads the results; replaced in tests.
  final Future<List<ExamResult>> Function(String teacher, String code) load;
  const ExamResultsScreen({super.key, required this.exam, required this.code, this.load = ExamResult.of});
  @override
  State<ExamResultsScreen> createState() => _ExamResultsScreenState();
}

class _ExamResultsScreenState extends State<ExamResultsScreen> {
  late Future<List<ExamResult>> _future = widget.load(widget.code, widget.exam.code);

  void _reload() => setState(() => _future = widget.load(widget.code, widget.exam.code));

  Future<void> _delete(ExamResult r) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('حذف النتيجة؟'),
        content: Text('تُحذف نتيجة ${r.name} نهائياً.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('حذف')),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    try {
      await ExamResult.delete(widget.code, r.id);
      if (mounted) _reload();
    } on ReviewError catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _move(ExamResult r, String section) async {
    try {
      await ExamResult.move(widget.code, r.id, section);
      if (mounted) _reload();
    } on ReviewError catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  static String _summary(List<ExamResult> results) {
    final percents = [for (final r in results) ?r.percent];
    return [
      'عدد الطلاب: ${results.length}',
      if (percents.isNotEmpty) 'المتوسط: ${(percents.reduce((a, b) => a + b) / percents.length).round()}%',
    ].join(' · ');
  }

  /// The results of one section under its name.
  List<Widget> _group(ThemeData theme, String section, List<ExamResult> results) => [
    Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Row(
        children: [
          Expanded(child: Text(section.isEmpty ? 'دون شعبة' : section, style: theme.textTheme.titleMedium)),
          Text(results.isEmpty ? 'لم تصل نتيجة بعد' : _summary(results), style: theme.textTheme.bodyMedium),
        ],
      ),
    ),
    const Divider(height: 8),
    for (final r in results) _row(theme, r),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('نتائج الطلاب'),
        actions: [IconButton(tooltip: 'تحديث', onPressed: _reload, icon: const Icon(Icons.refresh))],
      ),
      body: Loader<List<ExamResult>>(
        future: _future,
        onRetry: _reload,
        builder: (results) {
          final sections = widget.exam.sections;
          final others = [for (final r in results) if (!sections.contains(r.section)) r];
          final hasWritten = results.any((r) => r.writtenTotal > 0);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(widget.exam.title, style: theme.textTheme.titleLarge),
              if (results.isNotEmpty) Text(_summary(results), style: theme.textTheme.bodyLarge),
              const SizedBox(height: 8),
              Text(
                'تظهر هنا المحاولة الأولى لكل طالب، بالاسم ${sections.isEmpty ? 'الذي كتبه' : 'والشعبة اللذين كتبهما'} بنفسه. النتائج لك وحدك لمتابعة طلابك، فلا تنشرها.'
                '${hasWritten ? ' الأسئلة الكتابية يقيّمها الطالب بنفسه بعد التسليم، فتتغيّر علامته عندما يقيّمها.' : ''}',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              if (results.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 32),
                  child: EmptyState(Icons.groups_outlined, 'لم تصل نتيجة بعد. تظهر هنا عندما يسلّم طالب الاختبار.'),
                ),
              if (sections.isEmpty)
                for (final r in results) _row(theme, r)
              else if (results.isNotEmpty) ...[
                for (final s in sections) ..._group(theme, s, [for (final r in results) if (r.section == s) r]),
                if (others.isNotEmpty) ..._group(theme, '', others),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _row(ThemeData theme, ExamResult r) {
    final percent = r.percent;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(r.name),
        subtitle: Text(
          [
            if (r.writtenTotal > 0 && r.mcqTotal > 0) 'اختيار من متعدد: ${r.mcqCorrect} من ${r.mcqTotal}',
            if (r.writtenTotal > 0) 'كتابية بتقييم الطالب: ${r.writtenCorrect} من ${r.writtenTotal - r.pending}',
            if (r.pending > 0) 'لم يقيّم بعد: ${r.pending}',
            formatDate(r.created),
          ].join('\n'),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  percent == null ? '—' : '${percent.round()}%',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: percent == null ? null : gradeColor(percent),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('${r.correct} من ${r.graded}', style: theme.textTheme.bodySmall),
              ],
            ),
            if (widget.exam.sections.isEmpty)
              IconButton(tooltip: 'حذف النتيجة', onPressed: () => _delete(r), icon: const Icon(Icons.delete_outline))
            else
              PopupMenuButton<VoidCallback>(
                tooltip: 'نقل أو حذف',
                onSelected: (action) => action(),
                itemBuilder: (_) => [
                  for (final s in widget.exam.sections)
                    if (s != r.section) PopupMenuItem(value: () => _move(r, s), child: Text('نقل إلى $s')),
                  PopupMenuItem(value: () => _delete(r), child: const Text('حذف النتيجة')),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
