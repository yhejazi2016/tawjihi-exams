import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../models.dart';
import '../screens/paper_sheet.dart';
import '../review_service.dart';
import '../shared_exam.dart';
import '../ui.dart';
import 'custom_exam_screen.dart';
import 'exam_results_screen.dart';

/// The exams a teacher made: for their students, each with its code and link,
/// or for all students, each with where its publishing stands.
class MyExamsScreen extends StatefulWidget {
  final List<String> subjects;

  /// The teacher's private code.
  final String code;
  const MyExamsScreen({super.key, required this.subjects, required this.code});
  @override
  State<MyExamsScreen> createState() => _MyExamsScreenState();
}

class _MyExamsScreenState extends State<MyExamsScreen> {
  late Future<(List<SharedExam>, Catalog)> _future = _load();

  Future<(List<SharedExam>, Catalog)> _load() async =>
      (await SharedExamService.mine(widget.code), await loadCatalog());

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _create() async {
    final Catalog catalog;
    try {
      catalog = await loadCatalog();
    } catch (_) {
      return _say('تعذّر تحميل الأسئلة. تأكد من الإنترنت وحاول مجدداً');
    }
    final subjects = [
      for (final id in widget.subjects)
        if (catalog.subject(id) case final s? when s.exams.isNotEmpty) s,
    ];
    if (!mounted) return;
    if (subjects.isEmpty) return _say('لا توجد أسئلة في مبحثك بعد');
    final subject = subjects.length == 1 ? subjects.single : await pickSubject(context, 'في أي مبحث؟', subjects);
    if (subject == null || !mounted) return;
    final exam = await Navigator.push<SharedExam>(
      context,
      MaterialPageRoute(builder: (_) => CustomExamScreen(subject: subject, teacher: widget.code)),
    );
    if (exam == null || !mounted) return;
    _say(
      exam.audience.all
          ? 'أُرسل الاختبار، ويظهر للطلاب بعد أن تنشره إدارة التطبيق.'
          : 'الاختبار جاهز. أرسل رابطه إلى طلابك.',
    );
    setState(() => _future = _load());
  }

  Future<void> _copy(String text, String done) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) _say(done);
  }

  Future<void> _results(SharedExam exam) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => ExamResultsScreen(exam: exam, code: widget.code)),
    );
    if (mounted) setState(() => _future = _load());
  }

  Future<void> _delete(SharedExam exam) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('حذف الاختبار؟'),
        content: Text(
          exam.audience.all
              ? 'لا يظهر للطلاب بعد ذلك. ومن فتحه من قبل يبقى في سجله.'
              : 'يتوقف الرمز والرابط نهائياً. ومن فتح الاختبار من قبل يبقى عنده. وتُحذف نتائج الطلاب فيه.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('حذف')),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    try {
      await SharedExamService.delete(widget.code, exam.code);
      if (mounted) setState(() => _future = _load());
    } on ReviewError catch (e) {
      if (mounted) _say(e.message);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('اختبارات لطلابك')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _create,
      icon: const Icon(Icons.add),
      label: const Text('اختبار جديد'),
    ),
    body: Loader<(List<SharedExam>, Catalog)>(
      future: _future,
      onRetry: () => setState(() => _future = _load()),
      builder: (value) {
        final (exams, catalog) = value;
        return ListView(
          // The last card stays clear of the button.
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Text(
              'كوّن اختباراً من أسئلة مبحثك وأرسل رابطه أو رمزه إلى طلابك، فيفتح كل طالب الأسئلة نفسها بالترتيب نفسه. '
              'يكتب الطالب اسمه قبل أن يبدأ، وتصل إليك علامة محاولته الأولى.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6),
            ),
            const SizedBox(height: 8),
            Text(
              'وإذا اخترت «كل الطلاب» ظهر الاختبار داخل المادة لطلاب الفرع والمنطقة التي تحددها، بعد أن تنشره إدارة التطبيق.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6),
            ),
            const SizedBox(height: 12),
            if (exams.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 32),
                child: EmptyState(Icons.assignment_ind_outlined, 'لم تكوّن اختباراً بعد'),
              ),
            for (final e in exams)
              e.audience.all
                  ? _publicCard(context, e, catalog)
                  : _card(context, e, catalog.subjectLabel(e.subjectId)),
          ],
        );
      },
    ),
  );

  Widget _pdfButton(SharedExam e, String subject) => TextButton.icon(
    onPressed: () => showPaperSheet(context, () async => paperOf(await loadCustomExam(e.toCustom()), subject)),
    icon: const Icon(Icons.picture_as_pdf_outlined),
    label: const Text('ملف PDF'),
  );

  /// It has no code to send: students find it in its subject.
  Widget _publicCard(BuildContext context, SharedExam e, Catalog catalog) {
    final theme = Theme.of(context);
    final (icon, color, status) = switch (e.status) {
      'published' => (Icons.check_circle, Colors.green.shade700, 'منشور لكل الطلاب'),
      'returned' => (Icons.undo, Colors.orange.shade900, 'لم يُنشر. احذفه وكوّن غيره بعد قراءة الملاحظة'),
      _ => (Icons.hourglass_top, theme.colorScheme.onSurfaceVariant, 'بانتظار النشر من إدارة التطبيق'),
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(e.title, style: theme.textTheme.titleMedium),
            Text(
              '${catalog.subjectLabel(e.subjectId)} · ${questionsCount(e.keys.length)} · ${e.duration} دقيقة · ${formatDate(e.created)}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text('لكل الطلاب: ${e.audience.label(catalog)}'),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 6),
                Expanded(child: Text(status, style: TextStyle(color: color))),
              ],
            ),
            if (e.note.isNotEmpty) ...[const SizedBox(height: 4), Text('ملاحظة الإدارة: ${e.note}')],
            Wrap(
              spacing: 4,
              children: [
                _pdfButton(e, catalog.subjectLabel(e.subjectId)),
                TextButton.icon(
                  onPressed: () => _delete(e),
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

  Widget _card(BuildContext context, SharedExam e, String subject) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(e.title, style: theme.textTheme.titleMedium),
            Text(
              '$subject · ${questionsCount(e.keys.length)} · ${e.duration} دقيقة · ${formatDate(e.created)}',
              style: theme.textTheme.bodySmall,
            ),
            if (e.bubbleSheet) Text('الإجابة بورقة الدوائر', style: theme.textTheme.bodySmall),
            if (e.sections.isNotEmpty) Text('الشعب: ${e.sections.join('، ')}', style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('الرمز: '),
                SelectableText(
                  e.code,
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.titleLarge?.copyWith(letterSpacing: 3, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: () => SharePlus.instance.share(ShareParams(text: e.message(subject))),
                  icon: const Icon(Icons.share),
                  label: const Text('إرسال'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _results(e),
                  icon: const Icon(Icons.groups_outlined),
                  label: Text('النتائج (${e.results})'),
                ),
                TextButton.icon(
                  onPressed: () => _copy(e.message(subject), 'نُسخت الرسالة وفيها الرابط والرمز'),
                  icon: const Icon(Icons.copy),
                  label: const Text('نسخ'),
                ),
                _pdfButton(e, subject),
                TextButton.icon(
                  onPressed: () => _delete(e),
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
