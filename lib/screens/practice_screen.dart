import 'package:material_ui/material_ui.dart';

import '../celebrate.dart';
import '../lab.dart';
import '../math_text.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'report_sheet.dart';
import 'reviewers_screen.dart';

/// Practice mode: no timer, and the answer and its explanation show as
/// soon as the student picks an option. Every answer feeds the mistakes
/// notebook and the mastery map.
class PracticeScreen extends StatefulWidget {
  final String title;
  final List<PracticeItem> items;
  const PracticeScreen({super.key, required this.title, required this.items});
  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late List<PracticeItem> _items = widget.items;
  final _chosen = <int, int>{};
  int _index = 0;

  /// Written questions whose model answer is open, by position.
  final _revealed = <int>{};
  bool _done = false;

  /// Correct answers in a row in this session, and the longest run so far.
  int _streak = 0, _bestStreak = 0;

  /// Where the student last touched, so confetti starts from their answer.
  Offset? _touch;

  int get _correct => _chosen.entries.where((e) => e.value == _items[e.key].question.answer).length;

  void _choose(int option) {
    if (_chosen.containsKey(_index)) return;
    final item = _items[_index];
    final correct = option == item.question.answer;
    setState(() {
      _chosen[_index] = option;
      _streak = correct ? _streak + 1 : 0;
      if (_streak > _bestStreak) _bestStreak = _streak;
    });
    Store.instance.recordAnswer(item, correct);
    if (correct) {
      celebrate(context, origin: _touch, big: isStreakMilestone(_streak) || _leftNotebook(item));
    }
  }

  void _next() {
    setState(() {
      if (_index < _items.length - 1) {
        _index++;
      } else {
        _done = true;
      }
    });
    if (_done && _correct * 100 >= _chosen.length * 80) celebrate(context, big: true);
  }

  void _restart(List<PracticeItem> items) => setState(() {
    _items = items;
    _chosen.clear();
    _revealed.clear();
    _index = 0;
    _streak = 0;
    _bestStreak = 0;
    _done = false;
  });

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: const EmptyState(Icons.check_circle_outline, 'لا توجد أسئلة هنا الآن'),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_done ? widget.title : '${widget.title} · ${_index + 1}/${_items.length}'),
        bottom: _done
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(4),
                child: LinearProgressIndicator(value: (_index + 1) / _items.length, minHeight: 4),
              ),
      ),
      body: Listener(
        onPointerDown: (e) => _touch = e.position,
        child: _done ? _summary(context) : _question(context),
      ),
      bottomNavigationBar: _done || !_chosen.containsKey(_index)
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CheerLine(
                      key: ValueKey(_index),
                      correct: _chosen[_index] == _items[_index].question.answer,
                      streak: _streak,
                      turn: _index,
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(padding: const EdgeInsets.all(14)),
                      onPressed: _next,
                      child: Text(_index < _items.length - 1 ? 'السؤال التالي' : 'إنهاء التدريب'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _question(BuildContext context) {
    final item = _items[_index];
    final q = item.question;
    final chosen = _chosen[_index];
    final theme = Theme.of(context);
    return ListView(
      key: ValueKey(_index),
      padding: const EdgeInsets.all(20),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            if (q.unit != null) Chip(label: Text(q.unit!), visualDensity: VisualDensity.compact),
            Chip(
              label: Text('${item.exam.typeLabel} ${item.exam.year} · ${item.exam.title}'),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        ExemptMark(item.key),
        const SizedBox(height: 8),
        QuestionBody(q),
        const SizedBox(height: 20),
        if (q.isWritten) ..._written(context, q, chosen),
        for (var o = 0; o < q.options.length; o++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _Option(
              letter: 'أبجد'[o % 4],
              text: q.options[o],
              state: chosen == null
                  ? _OptionState.open
                  : o == q.answer
                  ? _OptionState.right
                  : o == chosen
                  ? _OptionState.wrong
                  : _OptionState.idle,
              onTap: () => _choose(o),
            ),
          ),
        if (chosen != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: (chosen == q.answer ? Colors.green : Colors.red).withValues(alpha: .07),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: (chosen == q.answer ? Colors.green : Colors.red).withValues(alpha: .3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  q.isWritten
                      ? (chosen == q.answer ? 'قيّمت إجابتك: أصبت' : 'قيّمت إجابتك: لم تُصب')
                      : (chosen == q.answer ? 'إجابة صحيحة' : 'إجابة خاطئة'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: chosen == q.answer ? Colors.green.shade800 : Colors.red.shade800,
                  ),
                ),
                if (_notebookNote(item, chosen == q.answer) case final note?)
                  Text(note, style: theme.textTheme.bodySmall),
                if (q.explanation != null &&
                    !(q.isWritten && (q.modelAnswer == null || q.explanation == q.modelAnswer))) ...[
                  const SizedBox(height: 8),
                  MathText('الحل: ${q.explanation!}', style: const TextStyle(height: 1.6)),
                ],
              ],
            ),
          ),
          LabButton(q),
          ReviewedBy(examId: item.exam.id, question: q),
        ],
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ReportButton(examId: item.exam.id, examTitle: item.exam.title, question: q),
        ),
      ],
    );
  }

  /// A written question: the student solves it on paper, opens the model
  /// answer and marks themselves. In an exam this waits for the review.
  List<Widget> _written(BuildContext context, Question q, int? chosen) {
    final theme = Theme.of(context);
    final model = q.modelAnswer ?? q.explanation ?? '';
    if (chosen == null && !_revealed.contains(_index)) {
      return [
        Text('حلّ السؤال على ورقة، ثم اعرض الحل النموذجي وقيّم إجابتك.', style: theme.textTheme.bodyMedium),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(14)),
          icon: const Icon(Icons.visibility_outlined),
          label: const Text('عرض الحل النموذجي'),
          onPressed: () => setState(() => _revealed.add(_index)),
        ),
      ];
    }
    return [
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الحل النموذجي', style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            MathText(model, plain: bidiProse, style: const TextStyle(fontSize: 16, height: 1.6)),
          ],
        ),
      ),
      const SizedBox(height: 12),
      if (chosen == null) ...[
        Text('قارن إجابتك بالحل:', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.green.shade800),
                onPressed: () => _choose(1),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('أصبت'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade800),
                onPressed: () => _choose(0),
                icon: const Icon(Icons.highlight_off),
                label: const Text('لم أُصب'),
              ),
            ),
          ],
        ),
      ],
    ];
  }

  /// Whether the answer just given was the one that cleared an old mistake.
  bool _leftNotebook(PracticeItem item) {
    final s = Store.instance.stats[item.key];
    return s != null && s.wrong > 0 && s.streak == QuestionStat.masteredStreak;
  }

  /// Tells the student where the question stands in the mistakes notebook.
  String? _notebookNote(PracticeItem item, bool correct) {
    final s = Store.instance.stats[item.key];
    if (s == null || s.wrong == 0) return null;
    if (!correct) return 'السؤال في دفتر أخطائك حتى تجيب عنه صحيحاً مرتين متتاليتين.';
    if (s.inNotebook) return 'أجب عنه صحيحاً مرة أخرى ليخرج من دفتر أخطائك.';
    return _leftNotebook(item) ? 'أحسنت، خرج السؤال من دفتر أخطائك.' : null;
  }

  Widget _summary(BuildContext context) {
    final total = _chosen.length;
    final pct = total == 0 ? 0.0 : _correct * 100 / total;
    final wrong = [
      for (final e in _chosen.entries)
        if (e.value != _items[e.key].question.answer) _items[e.key],
    ];
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 24),
        CountUp(
          value: pct,
          builder: (v) => Text(
            '${v.round()}%',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displayMedium
                ?.copyWith(color: gradeColor(pct), fontWeight: FontWeight.bold),
          ),
        ),
        Text('أجبت صحيحاً عن $_correct من $total', textAlign: TextAlign.center),
        if (_bestStreak >= 3) ...[
          const SizedBox(height: 12),
          Center(child: PopIn(child: StreakBadge('أطول سلسلة: ${streakLabel(_bestStreak)}'))),
        ],
        const SizedBox(height: 32),
        if (wrong.isNotEmpty) ...[
          FilledButton.icon(
            style: FilledButton.styleFrom(padding: const EdgeInsets.all(14)),
            onPressed: () => _restart(wrong),
            icon: const Icon(Icons.replay),
            label: Text('أعد الأسئلة التي أخطأت فيها (${wrong.length})'),
          ),
          const SizedBox(height: 8),
        ],
        OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('رجوع')),
      ],
    );
  }
}

enum _OptionState { open, idle, right, wrong }

class _Option extends StatelessWidget {
  final String letter, text;
  final _OptionState state;
  final VoidCallback onTap;
  const _Option({required this.letter, required this.text, required this.state, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color? accent, IconData? icon) = switch (state) {
      _OptionState.right => (Colors.green.shade700, Icons.check),
      _OptionState.wrong => (Colors.red.shade700, Icons.close),
      _ => (null, null),
    };
    return Material(
      color: accent?.withValues(alpha: .12) ?? scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: accent ?? scheme.outlineVariant, width: accent == null ? 1 : 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: state == _OptionState.open ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: accent ?? scheme.surfaceContainerHighest,
                child: icon != null
                    ? Icon(icon, size: 18, color: Colors.white)
                    : Text(letter, style: TextStyle(color: scheme.onSurface)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MathText(
                  text,
                  plain: (s) => s,
                  plainDirection: textDirectionOf(text),
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 17),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
