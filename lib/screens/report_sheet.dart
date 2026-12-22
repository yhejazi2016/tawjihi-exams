import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models.dart';
import '../report_service.dart';
import 'about_screen.dart';

/// «أبلغ عن خطأ», shown with every question. [compact] is the icon alone.
class ReportButton extends StatelessWidget {
  final String examId, examTitle;
  final Question question;
  final bool compact;
  const ReportButton({
    super.key,
    required this.examId,
    required this.examTitle,
    required this.question,
    this.compact = false,
  });

  Future<void> _open(BuildContext context) async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ReportSheet(examId: examId, examTitle: examTitle, question: question),
    );
    if (sent != true || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('وصل بلاغك، شكراً لك. سنراجع السؤال.')));
  }

  @override
  Widget build(BuildContext context) => compact
      ? IconButton(
          tooltip: 'أبلغ عن خطأ',
          icon: const Icon(Icons.report_outlined),
          onPressed: () => _open(context),
        )
      : TextButton.icon(
          icon: const Icon(Icons.report_outlined),
          label: const Text('أبلغ عن خطأ'),
          onPressed: () => _open(context),
        );
}

class _ReportSheet extends StatefulWidget {
  final String examId, examTitle;
  final Question question;
  const _ReportSheet({required this.examId, required this.examTitle, required this.question});
  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  final _note = TextEditingController();
  ReportKind? _kind;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _ready => _kind != null && (_kind != ReportKind.other || _note.text.trim().isNotEmpty);

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    final error = await sendReport(
      examId: widget.examId,
      questionId: widget.question.id,
      kind: _kind!,
      note: _note.text.trim(),
    );
    if (!mounted) return;
    if (error == null) return Navigator.pop(context, true);
    setState(() {
      _sending = false;
      _error = error;
    });
  }

  Future<void> _whatsApp() async {
    final text = [
      'بلاغ عن خطأ في سؤال',
      '${widget.examTitle} · سؤال ${widget.question.id}',
      'الرمز: ${widget.examId}#${widget.question.id}',
      'نوع الخطأ: ${_kind!.label}',
      if (_note.text.trim().isNotEmpty) _note.text.trim(),
    ].join('\n');
    final uri = Uri.https('wa.me', developerWhatsApp.substring(1), {'text': text});
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) => false);
    if (!ok && mounted) setState(() => _error = 'تعذّر فتح واتساب. راسلنا على $developerEmail');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('أبلغ عن خطأ', style: theme.textTheme.titleLarge),
            Text('${widget.examTitle} · سؤال ${widget.question.id}', style: theme.textTheme.bodySmall),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final k in ReportKind.values)
                  ChoiceChip(
                    label: Text(k.label),
                    selected: _kind == k,
                    onSelected: (_) => setState(() => _kind = k),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              minLines: 2,
              maxLines: 5,
              maxLength: 500,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: _kind == ReportKind.other ? 'اكتب ما الخطأ' : 'ما الصواب برأيك؟ (اختياري)',
              ),
            ),
            if (_error != null) ...[
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _ready ? _whatsApp : null,
                icon: const Icon(Icons.chat_outlined),
                label: const Text('إرسال عبر واتساب'),
              ),
              const SizedBox(height: 8),
            ],
            FilledButton(
              style: FilledButton.styleFrom(padding: const EdgeInsets.all(14)),
              onPressed: _ready && !_sending ? _send : null,
              child: Text(_sending ? 'جارٍ الإرسال...' : 'إرسال البلاغ'),
            ),
          ],
        ),
      ),
    );
  }
}
