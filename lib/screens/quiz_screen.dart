import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../math_text.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'bubble_sheet.dart';
import 'report_sheet.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  final Exam exam;
  const QuizScreen({super.key, required this.exam});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final _pages = PageController();
  final _answers = <int, int>{};

  /// Written questions answered: the text, or empty when solved on paper.
  final _written = <int, String>{};
  final _flagged = <int>{};
  late int _remaining;
  int _index = 0;
  Timer? _timer;
  bool _submitted = false;

  /// Whether the whole answer sheet covers the questions (narrow screens).
  bool _sheetOpen = false;
  final _pagesKey = GlobalKey();

  Exam get exam => widget.exam;

  @override
  void initState() {
    super.initState();
    _remaining = exam.duration * 60;
    final saved = Store.instance.progress(exam.id);
    if (saved != null) {
      _remaining = saved['remaining'] as int;
      (saved['answers'] as Map).forEach((k, v) => _answers[int.parse(k)] = v as int);
      (saved['written'] as Map?)?.forEach((k, v) => _written[int.parse(k)] = v as String);
      // Older versions let the student mark themselves during the exam.
      for (var i = 0; i < exam.questions.length; i++) {
        if (exam.questions[i].isWritten && _answers.remove(i) != null) _written.putIfAbsent(i, () => '');
      }
      _flagged.addAll((saved['flagged'] as List).cast<int>());
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _remaining--);
      if (_remaining % 10 == 0) _save();
      if (_remaining <= 0) _submit(timeUp: true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  void _save() {
    if (!_submitted) Store.instance.saveProgress(exam.id, _answers, _flagged, _remaining, written: _written);
  }

  int get _answered => _answers.length + _written.length;

  void _choose(int option) {
    setState(() => _answers[_index] = option);
    _save();
  }

  void _write(int question, String? answer) {
    final changed = _written.containsKey(question) != (answer != null);
    setState(() => answer == null ? _written.remove(question) : _written[question] = answer);
    // Typing itself is saved with the timer and on leaving the question.
    if (changed) _save();
  }

  /// Shades a circle on the answer sheet, or erases it.
  void _shade(int question, int option) {
    setState(() => _answers[question] == option ? _answers.remove(question) : _answers[question] = option);
    _save();
  }

  void _openFromSheet(int i) {
    setState(() => _sheetOpen = false);
    _pages.jumpToPage(i);
  }

  void _pointToSheet() => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(
      duration: Duration(seconds: 2),
      content: Text('كما في الامتحان: ظلّل الدائرة في ورقة الإجابة.'),
    ));

  void _go(int i) => _pages.animateToPage(i,
      duration: const Duration(milliseconds: 250), curve: Curves.easeOut);

  Future<void> _submit({bool timeUp = false}) async {
    if (_submitted) return;
    if (!timeUp) {
      final missing = exam.questions.length - _answered;
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('تسليم الامتحان؟'),
          content: Text(missing > 0 ? 'لم تجب عن $missing من الأسئلة.' : 'أجبت عن جميع الأسئلة.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('رجوع')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('تسليم')),
          ],
        ),
      );
      if (ok != true || _submitted) return;
    }
    _submitted = true;
    _timer?.cancel();
    var correct = 0;
    for (var i = 0; i < exam.questions.length; i++) {
      if (_answers[i] == exam.questions[i].answer) correct++;
    }
    final attempt = Attempt(
      examId: exam.id,
      finishedAt: DateTime.now(),
      seconds: exam.duration * 60 - _remaining.clamp(0, exam.duration * 60),
      answers: Map.of(_answers),
      written: Map.of(_written),
      correct: correct,
      total: exam.questions.length,
    );
    await Store.instance.addAttempt(attempt, exam: exam);
    await Store.instance.clearProgress(exam.id);
    if (!mounted) return;
    if (timeUp) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('انتهى الوقت وسُلّم الامتحان تلقائياً')));
    }
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => ResultScreen(exam: exam, attempt: attempt, fresh: true)));
  }

  void _openNavigator() => showModalBottomSheet(
        context: context,
        builder: (c) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('الأسئلة', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (var i = 0; i < exam.questions.length; i++)
                  _NavDot(
                    number: i + 1,
                    answered: _answers.containsKey(i) || _written.containsKey(i),
                    flagged: _flagged.contains(i),
                    current: i == _index,
                    onTap: () {
                      Navigator.pop(c);
                      _go(i);
                    },
                  ),
              ]),
              const SizedBox(height: 12),
              const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _Legend(Colors.blue, 'مُجاب'),
                SizedBox(width: 16),
                _Legend(Colors.orange, 'للمراجعة'),
              ]),
            ]),
          ),
        ),
      );

  /// The questions with the answer sheet beside them, or over them on a
  /// narrow screen, where they stay in place underneath.
  Widget _withSheet({required Widget questions, required bool wide, required bool open}) {
    if (!exam.bubbleSheet) return questions;
    final sheet = BubbleSheet(
      questions: exam.questions,
      answers: _answers,
      flagged: _flagged,
      current: _index,
      onShade: _shade,
      onQuestion: _openFromSheet,
    );
    return wide
        ? Row(children: [
            Expanded(child: questions),
            const VerticalDivider(width: 1),
            SizedBox(width: 400, child: sheet),
          ])
        : IndexedStack(index: open ? 1 : 0, children: [questions, sheet]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = exam.questions.length;
    final lowTime = _remaining <= 60;
    final wide = exam.bubbleSheet && MediaQuery.sizeOf(context).width >= 900;
    final sheetOpen = exam.bubbleSheet && !wide && _sheetOpen;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (sheetOpen) return setState(() => _sheetOpen = false);
        _save();
        final leave = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('الخروج من الامتحان؟'),
            content: Text(switch (Store.instance.customExam(exam.id)?.summary) {
              null => 'تُحفظ إجاباتك والوقت المتبقي، وتستطيع المتابعة لاحقاً.',
              final s =>
                'تُحفظ إجاباتك والوقت المتبقي، وتستطيع المتابعة لاحقاً من «${s.isForAll ? s.label : 'اختباراتي'}» في صفحة المادة.',
            }),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('البقاء')),
              FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('خروج')),
            ],
          ),
        );
        if (leave == true && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(sheetOpen ? 'ورقة الإجابة' : 'سؤال ${_index + 1} من $total'),
          actions: [
            Container(
              margin: const EdgeInsetsDirectional.only(end: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: lowTime ? Colors.red : Colors.white24,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(children: [
                const Icon(Icons.timer_outlined, size: 18),
                const SizedBox(width: 4),
                Text(formatDuration(_remaining.clamp(0, 1 << 30)),
                    style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()])),
              ]),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(value: _answered / total, minHeight: 4),
          ),
        ),
        body: _withSheet(wide: wide, open: sheetOpen, questions: PageView.builder(
          key: _pagesKey,
          controller: _pages,
          itemCount: total,
          onPageChanged: (i) {
            setState(() => _index = i);
            _save();
          },
          itemBuilder: (context, i) {
            final q = exam.questions[i];
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(children: [
                  Expanded(
                    child: q.unit == null
                        ? const SizedBox.shrink()
                        : Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Chip(
                              label: Text(q.unit!, overflow: TextOverflow.ellipsis),
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                  ),
                  ReportButton(examId: exam.examIdOf(i), examTitle: exam.examTitleOf(i), question: q),
                  IconButton.filledTonal(
                    tooltip: 'تعليم للمراجعة',
                    isSelected: _flagged.contains(i),
                    selectedIcon: const Icon(Icons.flag, color: Colors.orange),
                    icon: const Icon(Icons.outlined_flag),
                    onPressed: () {
                      setState(() => _flagged.contains(i) ? _flagged.remove(i) : _flagged.add(i));
                      _save();
                    },
                  ),
                ]),
                ExemptMark(exam.keyOf(i)),
                const SizedBox(height: 8),
                MathText(q.text, style: theme.textTheme.titleLarge?.copyWith(height: 1.6)),
                if (q.image != null) ...[
                  const SizedBox(height: 12),
                  QuestionImage(q.image!),
                ],
                const SizedBox(height: 20),
                if (q.isWritten)
                  _WrittenAnswer(
                    key: ValueKey(i),
                    answer: _written[i],
                    onChanged: (v) => _write(i, v),
                  ),
                for (var o = 0; o < q.options.length; o++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _OptionTile(
                      letter: bubbleLetters[o % 4],
                      text: q.options[o],
                      selected: !exam.bubbleSheet && _answers[i] == o,
                      onTap: exam.bubbleSheet ? _pointToSheet : () => _choose(o),
                    ),
                  ),
              ],
            );
          },
        )),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: sheetOpen ? Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _sheetOpen = false),
                  icon: const Icon(Icons.menu_book_outlined),
                  label: const Text('العودة إلى الأسئلة'),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(onPressed: _submit, child: const Text('تسليم')),
            ]) : Column(mainAxisSize: MainAxisSize.min, children: [
              if (exam.bubbleSheet && !wide)
                BubbleRow(
                  index: _index,
                  question: exam.questions[_index],
                  shaded: _answers[_index],
                  flagged: _flagged.contains(_index),
                  current: true,
                  onShade: (o) => _shade(_index, o),
                ),
              Row(children: [
              IconButton(
                tooltip: 'السابق',
                onPressed: _index > 0 ? () => _go(_index - 1) : null,
                icon: const Icon(Icons.arrow_back),
              ),
              Expanded(
                child: wide
                    ? Text('$_answered/$total مُجاب', textAlign: TextAlign.center)
                    : TextButton.icon(
                        onPressed: exam.bubbleSheet ? () => setState(() => _sheetOpen = true) : _openNavigator,
                        icon: Icon(exam.bubbleSheet ? Icons.checklist_rtl : Icons.grid_view),
                        label: Text(exam.bubbleSheet
                            ? 'ورقة الإجابة $_answered/$total'
                            : '$_answered/$total مُجاب'),
                      ),
              ),
              if (_index < total - 1)
                IconButton(
                  tooltip: 'التالي',
                  onPressed: () => _go(_index + 1),
                  icon: const Icon(Icons.arrow_forward),
                )
              else if (!wide)
                FilledButton(onPressed: _submit, child: const Text('تسليم')),
              if (wide) FilledButton(onPressed: _submit, child: const Text('تسليم')),
            ])]),
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String letter, text;
  final bool selected;
  final VoidCallback onTap;
  const _OptionTile({required this.letter, required this.text, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: selected ? scheme.primary : scheme.surfaceContainerHighest,
              child: Text(letter, style: TextStyle(color: selected ? scheme.onPrimary : scheme.onSurface)),
            ),
            const SizedBox(width: 12),
            Expanded(child: MathText(text, plain: (s) => s, plainDirection: textDirectionOf(text), textAlign: TextAlign.right, style: const TextStyle(fontSize: 17))),
          ]),
        ),
      ),
    );
  }
}

/// A written question: the student writes the answer here, or on paper. The
/// model answer waits for the review, after the exam is handed in.
class _WrittenAnswer extends StatefulWidget {
  /// Null when unanswered, empty when solved on paper.
  final String? answer;
  final ValueChanged<String?> onChanged;
  const _WrittenAnswer({super.key, required this.answer, required this.onChanged});
  @override
  State<_WrittenAnswer> createState() => _WrittenAnswerState();
}

class _WrittenAnswerState extends State<_WrittenAnswer> {
  late final _text = TextEditingController(text: widget.answer);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(
          controller: _text,
          minLines: 3,
          maxLines: 8,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'اكتب إجابتك هنا، أو حلّ السؤال على ورقة',
          ),
          onChanged: (v) => widget.onChanged(v.trim().isEmpty ? null : v),
        ),
        if (widget.answer?.isNotEmpty != true)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('حللته على ورقة'),
            value: widget.answer != null,
            onChanged: (v) => widget.onChanged(v! ? '' : null),
          ),
        const SizedBox(height: 8),
        Row(children: [
          const Icon(Icons.lock_clock_outlined, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text('يظهر الحل النموذجي بعد تسليم الامتحان، لتقارن إجابتك به وتقيّمها.',
                style: Theme.of(context).textTheme.bodySmall),
          ),
        ]),
      ]);
}

class _NavDot extends StatelessWidget {
  final int number;
  final bool answered, flagged, current;
  final VoidCallback onTap;
  const _NavDot({required this.number, required this.answered, required this.flagged, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = flagged ? Colors.orange : answered ? Colors.blue : Colors.grey.shade300;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
          border: current ? Border.all(width: 3, color: Colors.black87) : null,
        ),
        child: Text('$number',
            style: TextStyle(color: answered || flagged ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend(this.color, this.label);
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(width: 14, height: 14, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(label),
      ]);
}
