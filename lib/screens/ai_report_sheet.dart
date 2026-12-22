import 'package:material_ui/material_ui.dart';

import '../report_service.dart';

/// Lets the student flag something the AI wrote, without leaving the app.
/// [question] is what they asked, so that the reply can be understood.
Future<void> reportAiReply(BuildContext context, {required String reply, String question = ''}) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _AiReportSheet(reply: reply, question: question),
  );
  if (sent != true || !context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('وصل بلاغك، شكراً لك. سنراجع الرد.')));
}

class _AiReportSheet extends StatefulWidget {
  final String reply, question;
  const _AiReportSheet({required this.reply, required this.question});
  @override
  State<_AiReportSheet> createState() => _AiReportSheetState();
}

class _AiReportSheetState extends State<_AiReportSheet> {
  final _note = TextEditingController();
  AiReportKind? _kind;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    final error = await sendAiReport(
      kind: _kind!,
      question: widget.question,
      reply: widget.reply,
      note: _note.text.trim(),
    );
    if (!mounted) return;
    if (error == null) return Navigator.pop(context, true);
    setState(() {
      _sending = false;
      _error = error;
    });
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
            Text('أبلغ عن هذا الرد', style: theme.textTheme.titleLarge),
            Text('سيصلنا نص الرد وسؤالك لنراجعهما.', style: theme.textTheme.bodySmall),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final k in AiReportKind.values)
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
              decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'ملاحظتك (اختياري)'),
            ),
            if (_error != null) ...[
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              const SizedBox(height: 8),
            ],
            FilledButton(
              style: FilledButton.styleFrom(padding: const EdgeInsets.all(14)),
              onPressed: _kind != null && !_sending ? _send : null,
              child: Text(_sending ? 'جارٍ الإرسال...' : 'إرسال البلاغ'),
            ),
          ],
        ),
      ),
    );
  }
}
