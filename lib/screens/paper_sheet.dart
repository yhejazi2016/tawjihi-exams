import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../exam_paper.dart';
import '../models.dart';

/// Lets a teacher print an exam: the questions for the students, and the
/// solutions in a file of their own. [load] runs when the first is asked for.
Future<void> showPaperSheet(BuildContext context, Future<ExamPaper> Function() load) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => PaperSheet(load: load),
);

class PaperSheet extends StatefulWidget {
  final Future<ExamPaper> Function() load;
  const PaperSheet({super.key, required this.load});
  @override
  State<PaperSheet> createState() => _PaperSheetState();
}

class _PaperSheetState extends State<PaperSheet> {
  ExamPaper? _paper;
  final _files = <PaperKind, (Uint8List, int)>{};
  PaperKind? _busy;
  String? _progress, _message;
  bool _failed = false;

  void _say(String text, {bool failed = false}) {
    if (!mounted) return;
    setState(() {
      _message = text;
      _failed = failed;
    });
  }

  // Sending needs a press of its own: browsers refuse it when it comes long
  // after the press, and drawing the pages takes a while.
  Future<void> _prepare(PaperKind kind) async {
    final view = View.of(context);
    setState(() {
      _busy = kind;
      _progress = _message = null;
    });
    try {
      final paper = _paper ??= await widget.load();
      final file = await renderPaper(
        paper,
        kind,
        view: view,
        onPage: (page, of) {
          if (mounted) setState(() => _progress = 'الصفحة $page من $of');
        },
      );
      if (!mounted) return;
      setState(() => _files[kind] = file);
      if (paper.missing > 0) _say('${questionsCount(paper.missing)} من هذا الاختبار لم يعد في التطبيق، فلا يظهر في الملف');
    } on PaperError catch (e) {
      _say(e.message, failed: true);
    } catch (_) {
      _say('تعذّر تجهيز الملف. تأكد من الإنترنت وحاول مجدداً', failed: true);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  String _name(PaperKind kind) => paperFileName(kind, _paper!.title);

  Future<void> _save(PaperKind kind) async {
    try {
      final saved = await FilePicker.saveFile(
        fileName: _name(kind),
        bytes: _files[kind]!.$1,
        mimeType: 'application/pdf',
      );
      // A browser only starts a download, and returns nothing.
      if (saved != null || kIsWeb) _say('حُفظت ${kind.label} على جهازك');
    } catch (_) {
      _say('تعذّر حفظ الملف. حاول مجدداً', failed: true);
    }
  }

  Future<void> _share(PaperKind kind) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(_files[kind]!.$1, mimeType: 'application/pdf')],
          fileNameOverrides: [_name(kind)],
        ),
      );
    } catch (_) {
      _say('تعذّر إرسال الملف. احفظه ثم أرسله', failed: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('ملف PDF للطباعة', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            _card(theme, PaperKind.questions, Icons.description_outlined, 'توزّعها على طلابك، وفيها مكان للاسم والعلامة.'),
            const SizedBox(height: 10),
            _card(theme, PaperKind.solutions, Icons.fact_check_outlined, 'لك وحدك: مفتاح الإجابات وحل كل سؤال.'),
            if (_message case final m?) ...[
              const SizedBox(height: 12),
              Text(m, textAlign: TextAlign.center, style: TextStyle(color: _failed ? theme.colorScheme.error : null)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _card(ThemeData theme, PaperKind kind, IconData icon, String note) {
    final file = _files[kind];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(kind.label, style: theme.textTheme.titleMedium),
                      Text(file == null ? note : 'الملف جاهز · ${pagesCount(file.$2)}', style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (_busy == kind)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                  const SizedBox(width: 12),
                  Text(_progress ?? 'جارٍ تجهيز الملف...'),
                ],
              )
            else if (file == null)
              FilledButton.tonal(
                onPressed: _busy == null ? () => _prepare(kind) : null,
                child: Text('جهّز ${kind.label}'),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _save(kind),
                      icon: const Icon(Icons.download_outlined),
                      label: const Text('حفظ'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _share(kind),
                      icon: const Icon(Icons.share_outlined),
                      label: const Text('إرسال'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

String pagesCount(int n) => switch (n) {
  1 => 'صفحة واحدة',
  2 => 'صفحتان',
  >= 3 && <= 10 => '$n صفحات',
  _ => '$n صفحة',
};

/// A file name from the exam's title, without characters file systems refuse.
String paperFileName(PaperKind kind, String title) {
  final name = '${kind.label} - $title'
      .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F\u200E\u200F\u202A-\u202E]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ');
  // Android allows 255 bytes, and an Arabic letter takes two.
  return '${String.fromCharCodes(name.runes.take(70)).replaceAll(RegExp(r'[. ]+$'), '')}.pdf';
}

/// The questions of [exam] still in the bank; one that has left it is not printed.
ExamPaper paperOf(Exam exam, String subject) => ExamPaper(
  title: exam.title,
  subject: subject,
  minutes: exam.duration,
  questions: [
    for (var i = 0; i < exam.questions.length; i++)
      if (exam.origins == null || exam.origins![i] != null) exam.questions[i],
  ],
  missing: exam.origins?.where((o) => o == null).length ?? 0,
);
