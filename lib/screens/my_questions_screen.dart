import 'package:material_ui/material_ui.dart';

import '../extract_service.dart';
import '../models.dart';
import '../review_service.dart';
import '../ui.dart';
import 'drafts_screen.dart';
import 'extract_screen.dart';
import 'question_form_screen.dart';
import 'reviewer_screen.dart';

/// The questions a teacher wrote, and where each one stands.
class MyQuestionsScreen extends StatefulWidget {
  final ReviewerSession session;
  final String code;

  /// Unit names per subject, for the form.
  final Map<String, List<String>> units;
  const MyQuestionsScreen({super.key, required this.session, required this.code, required this.units});
  @override
  State<MyQuestionsScreen> createState() => _MyQuestionsScreenState();
}

class _MyQuestionsScreenState extends State<MyQuestionsScreen> {
  bool _busy = false;

  /// Read from the teacher's files and not checked yet.
  int _drafts = 0;

  @override
  void initState() {
    super.initState();
    _countDrafts();
  }

  Future<void> _countDrafts() async {
    final drafts = await DraftStore.load(widget.code);
    if (mounted) setState(() => _drafts = drafts.length);
  }

  Future<void> _openFile({required bool drafts}) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => drafts
            ? DraftsScreen(session: widget.session, code: widget.code, units: widget.units)
            : ExtractScreen(session: widget.session, code: widget.code, units: widget.units),
      ),
    );
    if (!mounted) return;
    await _countDrafts();
    await _reload();
  }

  List<MyQuestion> get _questions => widget.session.questions;

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));

  Future<void> _reload() async {
    try {
      final questions = await ReviewService.myQuestions(widget.code);
      if (mounted) setState(() => widget.session.questions = questions);
    } on ReviewError catch (e) {
      if (mounted) _say(e.message);
    }
  }

  Future<void> _open([MyQuestion? question]) async {
    final sent = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => QuestionFormScreen(
          session: widget.session,
          code: widget.code,
          units: widget.units,
          question: question,
        ),
      ),
    );
    if (sent != true || !mounted) return;
    _say('وصل سؤالك، شكراً لك. سيظهر للطلاب بعد نشره.');
    await _reload();
  }

  Future<void> _delete(MyQuestion q) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف السؤال؟'),
        content: const Text('سيُحذف نهائياً ولن يصل إلى الطلاب.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('حذف')),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ReviewService.deleteQuestion(widget.code, q.id!);
      if (mounted) setState(() => _questions.remove(q));
    } on ReviewError catch (e) {
      if (mounted) _say(e.message);
      await _reload();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('أسئلة من عندك')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _open,
      icon: const Icon(Icons.add),
      label: const Text('سؤال جديد'),
    ),
    body: RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
        // The last card stays clear of the button.
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Text(
            'اكتب أسئلة لطلاب مبحثك. بعد نشرها تظهر في التدريب مع بقية أسئلة الوحدة. وهنا أيضاً تصحيحاتك لأسئلة التطبيق.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6),
          ),
          const SizedBox(height: 12),
          if (_drafts > 0)
            Card(
              color: Theme.of(context).colorScheme.tertiaryContainer,
              child: ListTile(
                leading: const Icon(Icons.fact_check_outlined),
                title: const Text('راجع أسئلة ملفك'),
                subtitle: Text('بانتظار مراجعتك: ${questionsCount(_drafts)}'),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => _openFile(drafts: true),
              ),
            ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.document_scanner_outlined),
              title: const Text('أسئلة من ملف أو صورة'),
              subtitle: const Text('لديك ورقة أسئلة؟ اختر ملف PDF أو صورة، وراجع الأسئلة بدلاً من كتابتها'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => _openFile(drafts: false),
            ),
          ),
          const SizedBox(height: 12),
          if (_questions.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 32),
              child: EmptyState(Icons.post_add, 'لم تكتب أسئلة بعد'),
            ),
          FutureBuilder<Catalog>(
            future: loadCatalog(),
            builder: (context, snap) => Column(children: [for (final q in _questions) _card(q, snap.data)]),
          ),
        ],
      ),
    ),
  );

  Widget _card(MyQuestion q, Catalog? catalog) {
    final theme = Theme.of(context);
    final (icon, color, label) = switch (q.status) {
      'published' => (Icons.check_circle, Colors.green.shade700, 'منشور للطلاب'),
      'returned' => (Icons.reply, Colors.orange.shade900, 'أُعيد إليك للتعديل'),
      _ => (Icons.schedule, theme.colorScheme.outline, 'بانتظار النشر'),
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 6),
                Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [
                if (q.corrects != null) 'تصحيح لسؤال في التطبيق',
                if (widget.session.subjects.length > 1) catalog?.subjectLabel(q.subject) ?? q.subject,
                if (q.unit.isNotEmpty) q.unit,
                if (q.hasImage) 'مع صورة',
              ].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            QuestionBody(q.question),
            const SizedBox(height: 8),
            SolutionView(q.question),
            if (q.isReturned)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'المطلوب: ${q.note}',
                  style: TextStyle(color: Colors.orange.shade900, fontWeight: FontWeight.w600, height: 1.5),
                ),
              ),
            if (!q.isPublished)
              Row(
                children: [
                  TextButton.icon(
                    onPressed: _busy ? null : () => _open(q),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('تعديل'),
                  ),
                  TextButton.icon(
                    onPressed: _busy ? null : () => _delete(q),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('حذف'),
                  ),
                ],
              )
            else
              const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
