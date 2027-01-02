import 'package:material_ui/material_ui.dart';

import '../bubble_exam.dart';
import '../custom_exam.dart';
import '../exam_paper.dart';
import '../models.dart';
import '../regions.dart';
import '../review_service.dart';
import '../shared_exam.dart';
import '../ui.dart';
import 'audience_picker.dart';
import 'paper_sheet.dart';
import 'reviewer_screen.dart';
import 'section_picker.dart';

/// The teacher reads the questions picked for their students, swaps or drops
/// any of them, names the exam, says who it is for and gets its code. Pops the [SharedExam].
class ExamDraftScreen extends StatefulWidget {
  final Subject subject;
  final String teacher, title;
  final int minutes;
  final List<PracticeItem> picked, bank;

  /// Where the questions are for, or null when it makes no difference.
  final Region? region;
  const ExamDraftScreen({
    super.key,
    required this.subject,
    required this.teacher,
    required this.title,
    required this.minutes,
    required this.picked,
    required this.bank,
    this.region,
  });
  @override
  State<ExamDraftScreen> createState() => _ExamDraftScreenState();
}

class _ExamDraftScreenState extends State<ExamDraftScreen> {
  late final _title = TextEditingController(text: widget.title);
  late final _items = [...widget.picked];
  Audience _audience = const Audience.myClass();
  List<String> _sections = const [];
  bool _changed = false, _sending = false, _bubbleSheet = false;

  /// The sheet has no place for a written answer.
  bool get _canUseSheet => !_items.any((i) => i.question.isWritten);

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  /// Puts another question in place of [at], or at the end.
  Future<void> _choose([int? at]) async {
    final left = questionsToAdd(widget.bank, _items);
    // Those of the same unit are the likeliest replacements.
    final unit = at == null ? null : _items[at].unit;
    final chosen = await Navigator.push<PracticeItem>(
      context,
      MaterialPageRoute(builder: (_) => _QuestionPicker(items: left, unit: unit)),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      at == null ? _items.add(chosen) : _items[at] = chosen;
      _changed = true;
    });
  }

  Future<void> _send() async {
    final title = _title.text.trim();
    if (title.isEmpty) return _say('اكتب اسم الاختبار');
    if (_audience.all && _audience.branches.isEmpty) return _say('اختر فرعاً واحداً على الأقل');
    setState(() => _sending = true);
    try {
      final exam = await SharedExamService.create(
        widget.teacher,
        subject: widget.subject.id,
        title: title,
        duration: widget.minutes,
        keys: [for (final i in _items) i.key],
        audience: _audience,
        sections: _sections,
        bubbleSheet: _bubbleSheet && _canUseSheet,
      );
      if (mounted) Navigator.pop(context, exam);
    } on ReviewError catch (e) {
      if (mounted) _say(e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// The exam as it stands, on paper. It needs no code for that.
  Future<void> _print() async {
    final title = _title.text.trim();
    if (title.isEmpty) return _say('اكتب اسم الاختبار');
    final questions = [for (final i in _items) i.question];
    await showPaperSheet(
      context,
      () async => ExamPaper(
        title: title,
        subject: (await loadCatalog()).subjectLabel(widget.subject.id),
        minutes: widget.minutes,
        questions: questions,
      ),
    );
  }

  Future<void> _leave() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('ترك الأسئلة التي اخترتها؟'),
        content: const Text('لم يُنشأ الاختبار بعد، وستُختار أسئلة جديدة إذا عدت.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('البقاء')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('رجوع')),
        ],
      ),
    );
    if (sure == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope<SharedExam>(
      canPop: !_changed && !_sending,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_sending) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('راجع الأسئلة'),
          actions: [
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: theme.appBarTheme.foregroundColor),
              onPressed: _sending || _items.isEmpty ? null : _print,
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('ملف PDF'),
            ),
          ],
        ),
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _items.length + 2,
          itemBuilder: (context, i) {
            if (i == 0) return _head(theme);
            if (i <= _items.length) return _card(theme, i - 1);
            return OutlinedButton.icon(
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(14)),
              onPressed: _sending || _items.length >= ExamRequest.maxCount ? null : _choose,
              icon: const Icon(Icons.add),
              label: const Text('أضف سؤالاً'),
            );
          },
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
              onPressed: _sending || _items.isEmpty ? null : _send,
              icon: Icon(_audience.all ? Icons.publish : Icons.link),
              label: Text(
                _sending
                    ? 'جارٍ الإنشاء...'
                    : _audience.all
                    ? 'أرسل الاختبار للنشر'
                    : 'أنشئ الاختبار ورابطه',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _head(ThemeData theme) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _title,
          maxLength: 80,
          enabled: !_sending,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            labelText: 'اسم الاختبار',
            helperText: 'يراه طلابك. لا تكتب فيه أسماء أو أرقام هواتف.',
          ),
        ),
        const SizedBox(height: 8),
        Text('${questionsCount(_items.length)} · ${widget.minutes} دقيقة', style: theme.textTheme.titleMedium),
        Text('لا يمكن تعديل الاختبار بعد إنشائه، حتى يحلّ الجميع الأسئلة نفسها.', style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.checklist_rtl),
          title: const Text('الإجابة بورقة الدوائر'),
          subtitle: Text(
            !_canUseSheet
                ? 'لأسئلة الاختيار من متعدد وحدها. احذف الأسئلة الكتابية أو استبدلها لتستعملها.'
                : _bubbleSheet && _items.any((i) => i.question.options.length > bubbleOptions)
                ? 'يظلّل الطالب الدوائر كما في امتحان 2027. وفي الورقة أربع دوائر، فيُحذف خيار خاطئ من كل سؤال له خمسة خيارات.'
                : 'يظلّل الطالب الدوائر كما في امتحان 2027.',
          ),
          value: _bubbleSheet && _canUseSheet,
          onChanged: _sending || !_canUseSheet ? null : (v) => setState(() => _bubbleSheet = v),
        ),
        const SizedBox(height: 8),
        AudiencePicker(
          subject: widget.subject,
          value: _audience,
          items: _items,
          region: widget.region,
          onChanged: _sending ? null : (a) => setState(() {
            _audience = a;
            _sections = const [];
          }),
        ),
        if (!_audience.all) ...[
          const SizedBox(height: 12),
          SectionPicker(
            teacher: widget.teacher,
            value: _sections,
            onChanged: _sending ? null : (s) => setState(() => _sections = s),
          ),
        ],
      ],
    ),
  );

  Widget _card(ThemeData theme, int i) => QuestionCard(
    // A swapped question starts with its solution closed.
    key: ValueKey(_items[i].key),
    item: _items[i],
    number: i + 1,
    actions: [
      TextButton.icon(
        onPressed: _sending ? null : () => _choose(i),
        icon: const Icon(Icons.swap_horiz),
        label: const Text('استبدال'),
      ),
      TextButton.icon(
        onPressed: _sending || _items.length == 1
            ? null
            : () => setState(() {
                _items.removeAt(i);
                _changed = true;
              }),
        icon: const Icon(Icons.delete_outline),
        label: const Text('حذف'),
      ),
    ],
  );
}

/// One question of the bank as a teacher picks it, its solution on demand.
class QuestionCard extends StatefulWidget {
  final PracticeItem item;
  final int? number;
  final List<Widget> actions;
  const QuestionCard({super.key, required this.item, this.number, required this.actions});
  @override
  State<QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<QuestionCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final PracticeItem(:exam, :unit, :question) = widget.item;
    final year = exam.title.contains('${exam.year}') ? '' : ' ${exam.year}';
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              [if (widget.number case final n?) 'سؤال $n', unit, '${exam.title}$year'].join(' · '),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            QuestionBody(question),
            if (_open) ...[const SizedBox(height: 8), SolutionView(question)],
            Wrap(
              children: [
                ...widget.actions,
                TextButton.icon(
                  onPressed: () => setState(() => _open = !_open),
                  icon: Icon(_open ? Icons.expand_less : Icons.expand_more),
                  label: Text(_open ? 'إخفاء الحل' : question.isWritten ? 'الحل' : 'الخيارات والحل'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The rest of the bank, by unit. Pops the chosen [PracticeItem].
class _QuestionPicker extends StatefulWidget {
  final List<PracticeItem> items;
  final String? unit;
  const _QuestionPicker({required this.items, this.unit});
  @override
  State<_QuestionPicker> createState() => _QuestionPickerState();
}

class _QuestionPickerState extends State<_QuestionPicker> {
  late final _units = {for (final i in widget.items) i.unit}.toList()..sort();
  late String? _unit = _units.contains(widget.unit) ? widget.unit : null;
  QuestionKind _kind = QuestionKind.all;

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final i in widget.items)
        if ((_unit == null || i.unit == _unit) && _kind.accepts(i.question)) i,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('اختر سؤالاً')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButton<String?>(
                    value: _unit,
                    isExpanded: true,
                    items: [
                      const DropdownMenuItem(value: null, child: Text('كل الوحدات')),
                      for (final u in _units) DropdownMenuItem(value: u, child: Text(u, overflow: TextOverflow.ellipsis)),
                    ],
                    onChanged: (u) => setState(() => _unit = u),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<QuestionKind>(
                  value: _kind,
                  items: [
                    for (final k in QuestionKind.values)
                      DropdownMenuItem(value: k, child: Text(k == QuestionKind.all ? 'كل الأنواع' : k.label)),
                  ],
                  onChanged: (k) => setState(() => _kind = k!),
                ),
              ],
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? const EmptyState(Icons.filter_alt_off, 'لا توجد أسئلة أخرى بهذا الاختيار')
                : ListView.builder(
                    // Another filter starts from the top.
                    key: ValueKey((_unit, _kind)),
                    padding: const EdgeInsets.all(16),
                    itemCount: shown.length,
                    itemBuilder: (context, i) => QuestionCard(
                      key: ValueKey(shown[i].key),
                      item: shown[i],
                      actions: [
                        FilledButton.tonal(
                          onPressed: () => Navigator.pop(context, shown[i]),
                          child: const Text('اختيار'),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
