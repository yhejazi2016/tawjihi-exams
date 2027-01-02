import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../exam_results.dart';
import 'about_screen.dart';

/// Asks for the student's name before a teacher's exam starts, and says who
/// will see it. Returns null when the student goes back.
Future<String?> askStudentName(BuildContext context, {required String initial}) => showDialog<String>(
  context: context,
  builder: (_) => _StudentNameDialog(initial),
);

class _StudentNameDialog extends StatefulWidget {
  final String initial;
  const _StudentNameDialog(this.initial);
  @override
  State<_StudentNameDialog> createState() => _StudentNameDialogState();
}

class _StudentNameDialogState extends State<_StudentNameDialog> {
  late final _name = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _start() {
    final name = studentName(_name.text);
    name == null ? setState(() => _error = 'اكتب اسمك') : Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('ما اسمك؟'),
    scrollable: true,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _name,
          autofocus: true,
          maxLength: 60,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _start(),
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            labelText: 'الاسم كما يعرفه معلمك',
            counterText: '',
            errorText: _error,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'عند التسليم يصل اسمك وعلامة محاولتك الأولى وتاريخها إلى المعلم الذي أرسل الاختبار. '
          'لا تصل إليه إجاباتك، ولا يرى نتيجتك طالب آخر.\n\n'
          'إذا لم ترد إرسالها فارجع، واستعمل وضع التدريب.',
        ),
        TextButton(
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          onPressed: () => launchUrl(Uri.parse(privacyUrl), mode: LaunchMode.externalApplication).ignore(),
          child: const Text('سياسة الخصوصية'),
        ),
      ],
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('رجوع')),
      FilledButton(onPressed: _start, child: const Text('ابدأ الامتحان')),
    ],
  );
}
