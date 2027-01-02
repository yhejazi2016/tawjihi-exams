import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../exam_results.dart';
import 'about_screen.dart';

/// What the student says of themselves. The section is null when the exam has
/// none, and empty when theirs is not among them.
typedef StudentEntry = ({String name, String? section});

/// Asks for the student's name, and their section if the exam has any, before
/// a teacher's exam starts, and says who will see them. Returns null when the
/// student goes back.
Future<StudentEntry?> askStudentName(
  BuildContext context, {
  required String initial,
  List<String> sections = const [],
  String lastSection = '',
}) => showDialog<StudentEntry>(
  context: context,
  builder: (_) => _StudentNameDialog(initial, sections, lastSection),
);

class _StudentNameDialog extends StatefulWidget {
  final String initial, lastSection;
  final List<String> sections;
  const _StudentNameDialog(this.initial, this.sections, this.lastSection);
  @override
  State<_StudentNameDialog> createState() => _StudentNameDialogState();
}

class _StudentNameDialogState extends State<_StudentNameDialog> {
  late final _name = TextEditingController(text: widget.initial);
  late String? _section = widget.sections.contains(widget.lastSection) ? widget.lastSection : null;
  String? _error;
  bool _noSection = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _start() {
    final name = studentName(_name.text);
    final noSection = widget.sections.isNotEmpty && _section == null;
    if (name == null || noSection) {
      return setState(() {
        _error = name == null ? 'اكتب اسمك' : null;
        _noSection = noSection;
      });
    }
    Navigator.pop(context, (name: name, section: _section));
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
        if (widget.sections.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('ما شعبتك؟', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final s in [...widget.sections, ''])
                ChoiceChip(
                  label: Text(s.isEmpty ? 'شعبتي ليست هنا' : s),
                  selected: _section == s,
                  onSelected: (_) => setState(() {
                    _section = s;
                    _noSection = false;
                  }),
                ),
            ],
          ),
          if (_noSection)
            Text('اختر شعبتك', style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
        const SizedBox(height: 12),
        Text(
          'عند التسليم يصل اسمك ${widget.sections.isEmpty ? '' : 'وشعبتك '}وعلامة محاولتك الأولى وتاريخها إلى المعلم الذي أرسل الاختبار. '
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
