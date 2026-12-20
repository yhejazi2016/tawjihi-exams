import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../store.dart';
import '../ui.dart';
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
  final _flagged = <int>{};
  late int _remaining;
  int _index = 0;
  Timer? _timer;
  bool _submitted = false;

  Exam get exam => widget.exam;

  @override
  void initState() {
    super.initState();
    _remaining = exam.duration * 60;
    final saved = Store.instance.progress(exam.id);
    if (saved != null) {
      _remaining = saved['remaining'] as int;
      (saved['answers'] as Map).forEach((k, v) => _answers[int.parse(k)] = v as int);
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
    if (!_submitted) Store.instance.saveProgress(exam.id, _answers, _flagged, _remaining);
  }

  void _choose(int option) {
    setState(() => _answers[_index] = option);
    _save();
  }

  void _go(int i) => _pages.animateToPage(i,
      duration: const Duration(milliseconds: 250), curve: Curves.easeOut);

  Future<void> _submit({bool timeUp = false}) async {
    if (_submitted) return;
    if (!timeUp) {
      final missing = exam.questions.length - _answers.length;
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
        context, MaterialPageRoute(builder: (_) => ResultScreen(exam: exam, attempt: attempt)));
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
                    answered: _answers.containsKey(i),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = exam.questions.length;
    final lowTime = _remaining <= 60;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        _save();
        final leave = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('الخروج من الامتحان؟'),
            content: const Text('تُحفظ إجاباتك والوقت المتبقي، وتستطيع المتابعة لاحقاً.'),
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
          title: Text('سؤال ${_index + 1} من $total'),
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
            child: LinearProgressIndicator(value: _answers.length / total, minHeight: 4),
          ),
        ),
        body: PageView.builder(
          controller: _pages,
          itemCount: total,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (context, i) {
            final q = exam.questions[i];
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(children: [
                  if (q.unit != null) Chip(label: Text(q.unit!), visualDensity: VisualDensity.compact),
                  const Spacer(),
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
                const SizedBox(height: 8),
                Text(bidi(q.text), style: theme.textTheme.titleLarge?.copyWith(height: 1.6)),
                if (q.image != null) ...[
                  const SizedBox(height: 12),
                  Image.network(q.image!, errorBuilder: (_, _, _) => const SizedBox.shrink()),
                ],
                const SizedBox(height: 20),
                for (var o = 0; o < q.options.length; o++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _OptionTile(
                      letter: 'أبجد'[o % 4],
                      text: q.options[o],
                      selected: _answers[i] == o,
                      onTap: () => _choose(o),
                    ),
                  ),
              ],
            );
          },
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Row(children: [
              IconButton(
                tooltip: 'السابق',
                onPressed: _index > 0 ? () => _go(_index - 1) : null,
                icon: const Icon(Icons.arrow_back),
              ),
              Expanded(
                child: TextButton.icon(
                  onPressed: _openNavigator,
                  icon: const Icon(Icons.grid_view),
                  label: Text('${_answers.length}/$total مُجاب'),
                ),
              ),
              if (_index < total - 1)
                IconButton(
                  tooltip: 'التالي',
                  onPressed: () => _go(_index + 1),
                  icon: const Icon(Icons.arrow_forward),
                )
              else
                FilledButton(onPressed: _submit, child: const Text('تسليم')),
            ]),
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
            Expanded(child: Text(text, textDirection: textDirectionOf(text), textAlign: TextAlign.right, style: const TextStyle(fontSize: 17))),
          ]),
        ),
      ),
    );
  }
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
