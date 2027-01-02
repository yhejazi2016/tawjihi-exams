import 'package:material_ui/material_ui.dart';

import '../review_service.dart';
import '../shared_exam.dart';

/// The teacher's own sections or groups: written once, kept on the server,
/// and picked for each exam so that its results are shown by section.
class SectionPicker extends StatefulWidget {
  /// The teacher's private code.
  final String teacher;
  final List<String> value;

  /// Null while the exam is being sent.
  final ValueChanged<List<String>>? onChanged;

  /// Replaced in tests.
  final Future<List<String>> Function(String teacher) load;
  final Future<List<String>> Function(String teacher, List<String> sections) save;
  const SectionPicker({
    super.key,
    required this.teacher,
    required this.value,
    required this.onChanged,
    this.load = SharedExamService.sections,
    this.save = SharedExamService.saveSections,
  });
  @override
  State<SectionPicker> createState() => _SectionPickerState();
}

class _SectionPickerState extends State<SectionPicker> {
  List<String>? _all;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_error != null) setState(() => _error = null);
    try {
      final all = await widget.load(widget.teacher);
      if (mounted) setState(() => _all = all);
    } on ReviewError catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<bool> _save(List<String> next) async {
    setState(() => _saving = true);
    try {
      final saved = await widget.save(widget.teacher, next);
      if (mounted) setState(() => _all = saved);
      return mounted;
    } on ReviewError catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// In the order of the teacher's list, whatever order they were tapped in.
  void _select(Set<String> chosen) => widget.onChanged?.call([for (final s in _all!) if (chosen.contains(s)) s]);

  Future<void> _add() async {
    final name = await showDialog<String>(context: context, builder: (_) => _NewSection(_all!));
    if (name == null || !mounted) return;
    if (await _save([..._all!, name])) _select({...widget.value, name});
  }

  Future<void> _remove(String section) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('حذف «$section» من شعبك؟'),
        content: const Text('لا تظهر في اختباراتك القادمة. وتبقى في الاختبارات السابقة مع نتائجها.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('حذف')),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    if (await _save([for (final s in _all!) if (s != section) s])) _select({...widget.value}..remove(section));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = widget.onChanged != null && !_saving;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('الشعب أو المجموعات (اختياري)', style: theme.textTheme.titleSmall),
        Text(
          'يختار الطالب شعبته عندما يكتب اسمه، فتظهر لك النتائج مقسّمة حسب الشعبة. والرابط واحد للجميع.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        if (_error case final error?)
          Row(
            children: [
              Expanded(child: Text(error, style: TextStyle(color: theme.colorScheme.error))),
              TextButton(onPressed: _load, child: const Text('إعادة')),
            ],
          )
        else if (_all == null)
          const LinearProgressIndicator()
        else
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final s in _all!)
                FilterChip(
                  label: Text(s),
                  selected: widget.value.contains(s),
                  onSelected: enabled ? (on) => _select(on ? {...widget.value, s} : ({...widget.value}..remove(s))) : null,
                  onDeleted: enabled ? () => _remove(s) : null,
                  deleteButtonTooltipMessage: 'حذف الشعبة',
                ),
              if (_all!.length < maxSections)
                TextButton.icon(
                  onPressed: enabled ? _add : null,
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة شعبة'),
                ),
            ],
          ),
      ],
    );
  }
}

class _NewSection extends StatefulWidget {
  final List<String> taken;
  const _NewSection(this.taken);
  @override
  State<_NewSection> createState() => _NewSectionState();
}

class _NewSectionState extends State<_NewSection> {
  final _name = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() {
    final name = _name.text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (name.isEmpty) return setState(() => _error = 'اكتب اسم الشعبة');
    if (widget.taken.contains(name)) return setState(() => _error = 'هذه الشعبة موجودة');
    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('شعبة جديدة'),
    content: TextField(
      controller: _name,
      autofocus: true,
      maxLength: 30,
      onSubmitted: (_) => _done(),
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        labelText: 'اسم الشعبة أو المجموعة',
        hintText: 'علمي أ',
        helperText: 'يراه طلابك، فلا تكتب فيه أسماءهم.',
        helperMaxLines: 2,
        errorText: _error,
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
      FilledButton(onPressed: _done, child: const Text('إضافة')),
    ],
  );
}
