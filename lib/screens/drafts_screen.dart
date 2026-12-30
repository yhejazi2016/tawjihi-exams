import 'package:material_ui/material_ui.dart';

import '../extract_service.dart';
import '../models.dart' show questionsCount;
import '../review_service.dart';
import '../ui.dart';
import 'question_form_screen.dart';
import 'reviewer_screen.dart';

/// The questions read out of a teacher's file. Each one leaves the list when
/// the teacher sends or deletes it, so none is sent without being looked at.
class DraftsScreen extends StatefulWidget {
  final ReviewerSession session;
  final String code;
  final Map<String, List<String>> units;

  /// The file holds more questions than were read.
  final bool more;
  const DraftsScreen({super.key, required this.session, required this.code, required this.units, this.more = false});
  @override
  State<DraftsScreen> createState() => _DraftsScreenState();
}

class _DraftsScreenState extends State<DraftsScreen> {
  List<DraftQuestion>? _drafts;
  DraftQuestion? _sending;
  int _sent = 0;

  @override
  void initState() {
    super.initState();
    DraftStore.load(widget.code).then((d) {
      if (mounted) setState(() => _drafts = d);
    });
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));

  Future<void> _remove(DraftQuestion d) async {
    _drafts!.remove(d);
    await DraftStore.save(widget.code, _drafts!);
    if (mounted) setState(() {});
  }

  Future<void> _send(DraftQuestion d) async {
    setState(() => _sending = d);
    try {
      await ReviewService.sendQuestion(
        widget.code,
        subject: d.subject,
        unit: d.question.unit ?? '',
        question: d.question,
        fromFile: true,
      );
      _sent++;
      await _remove(d);
      if (mounted) _say('أُرسل السؤال للنشر');
    } on ReviewError catch (e) {
      if (mounted) _say(e.message);
    } finally {
      if (mounted) setState(() => _sending = null);
    }
  }

  Future<void> _edit(DraftQuestion d) async {
    final sent = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => QuestionFormScreen(session: widget.session, code: widget.code, units: widget.units, draft: d),
      ),
    );
    if (sent != true) return;
    _sent++;
    await _remove(d);
    if (mounted) _say('أُرسل السؤال للنشر');
  }

  Future<void> _delete(DraftQuestion d) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف السؤال؟'),
        content: const Text('لن يُرسل، ولن يظهر هنا مرة أخرى.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('حذف')),
        ],
      ),
    );
    if (sure == true) await _remove(d);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final drafts = _drafts;
    return Scaffold(
      appBar: AppBar(title: const Text('راجع أسئلة ملفك')),
      body: drafts == null
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: drafts.isEmpty ? 1 : drafts.length + 1,
              itemBuilder: (context, i) {
                if (i > 0) return _card(theme, drafts[i - 1], i);
                if (drafts.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: EmptyState(
                      Icons.task_alt,
                      _sent > 0 ? 'راجعت كل الأسئلة، شكراً لك. ستظهر للطلاب بعد نشرها' : 'لا توجد أسئلة بانتظار مراجعتك',
                    ),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('بانتظار مراجعتك: ${questionsCount(drafts.length)}', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'كتبها الذكاء الاصطناعي من ملفك، وقد يخطئ. قارن كل سؤال وإجابته بالأصل، ثم أرسله. '
                        'تبقى محفوظة على جهازك حتى تنتهي منها.',
                        style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
                      ),
                      if (widget.more)
                        _notice(
                          theme,
                          Icons.info_outline,
                          'في الملف أسئلة أخرى لم تُقرأ. استخرجها مرة أخرى مع تحديد الصفحات الباقية.',
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _notice(ThemeData theme, IconData icon, String text, {bool warn = false}) {
    final color = warn ? Colors.orange.shade900 : theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 6),
          Expanded(child: Text(text, style: TextStyle(color: color, height: 1.5))),
        ],
      ),
    );
  }

  Widget _card(ThemeData theme, DraftQuestion d, int number) {
    final missing = d.missing(hasUnits: widget.units[d.subject]?.isNotEmpty ?? false);
    final busy = _sending != null;
    return Card(
      key: ObjectKey(d),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(['السؤال $number', ?d.question.unit].join(' · '), style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            QuestionBody(d.question),
            const SizedBox(height: 8),
            SolutionView(d.question, label: 'الحل'),
            _notice(
              theme,
              d.fromFile ? Icons.description_outlined : Icons.auto_awesome,
              d.fromFile ? 'الإجابة من ملفك.' : 'الإجابة اقترحها الذكاء الاصطناعي، وليست في ملفك.',
            ),
            if (d.unsure)
              _notice(theme, Icons.warning_amber, 'الذكاء الاصطناعي غير متأكد من هذا السؤال، فدقّق فيه.', warn: true),
            if (missing != null) _notice(theme, Icons.edit_note, '$missing.', warn: true),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: busy ? null : () => missing == null ? _send(d) : _edit(d),
              icon: Icon(missing == null ? Icons.check : Icons.edit),
              label: Text(
                _sending == d
                    ? 'جارٍ الإرسال...'
                    : missing == null
                    ? 'صحيح، أرسله للنشر'
                    : 'أكمل السؤال',
              ),
            ),
            Row(
              children: [
                if (missing == null)
                  TextButton.icon(
                    onPressed: busy ? null : () => _edit(d),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('تعديل'),
                  ),
                TextButton.icon(
                  onPressed: busy ? null : () => _delete(d),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('حذف'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
