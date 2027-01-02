import 'package:material_ui/material_ui.dart';

import '../bubble_exam.dart';
import '../models.dart';
import 'review_screen.dart';

const bubbleLetters = 'أبجد';

/// The answer sheet: a row of circles for each question. While the exam runs
/// a touch shades a circle and a second touch erases it; [marked] shows the
/// corrected sheet instead.
class BubbleSheet extends StatefulWidget {
  final List<Question> questions;
  final Map<int, int> answers;
  final Set<int> flagged;
  final int? current;
  final bool marked;
  final void Function(int question, int option)? onShade;
  final ValueChanged<int> onQuestion;
  const BubbleSheet({
    super.key,
    required this.questions,
    required this.answers,
    this.flagged = const {},
    this.current,
    this.marked = false,
    this.onShade,
    required this.onQuestion,
  });
  @override
  State<BubbleSheet> createState() => _BubbleSheetState();
}

class _BubbleSheetState extends State<BubbleSheet> {
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(BubbleSheet old) {
    super.didUpdateWidget(old);
    final current = widget.current;
    if (current == null || current == old.current) return;
    // Keeps the open question's row in sight; rows are 48 high plus lines.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final position = _scroll.position;
      final top = 24.0 + current * 49 + current ~/ 5 * 9;
      if (top > position.pixels && top + 100 < position.pixels + position.viewportDimension) return;
      _scroll.jumpTo((top - position.viewportDimension / 3).clamp(0, position.maxScrollExtent));
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView.builder(
    controller: _scroll,
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
    itemCount: widget.questions.length + 1,
    itemBuilder: (context, k) {
      if (k == 0) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: widget.marked
              ? const Wrap(alignment: WrapAlignment.center, spacing: 16, runSpacing: 4, children: [
                  _Key(Icons.check_circle, Colors.green, 'صحيحة'),
                  _Key(Icons.cancel, Colors.red, 'خاطئة'),
                  _Key(Icons.circle_outlined, Colors.green, 'الإجابة الصحيحة'),
                ])
              : Text('المس الدائرة لتظليلها، والمسها ثانية لمحوها. والمس رقم السؤال لفتحه.',
                  textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
        );
      }
      final i = k - 1;
      return Column(children: [
        // A wider line after every fifth row keeps the eye on the right row.
        if (i > 0) Divider(height: i % 5 == 0 ? 10 : 1, thickness: i % 5 == 0 ? 2 : .5),
        BubbleRow(
          index: i,
          question: widget.questions[i],
          shaded: widget.answers[i],
          flagged: widget.flagged.contains(i),
          current: i == widget.current,
          marked: widget.marked,
          onShade: widget.onShade == null ? null : (o) => widget.onShade!(i, o),
          onNumber: () => widget.onQuestion(i),
        ),
      ]);
    },
  );
}

/// One question's row of circles.
class BubbleRow extends StatelessWidget {
  final int index;
  final Question question;
  final int? shaded;
  final bool flagged, current, marked;
  final ValueChanged<int>? onShade;
  final VoidCallback? onNumber;
  const BubbleRow({
    super.key,
    required this.index,
    required this.question,
    required this.shaded,
    this.flagged = false,
    this.current = false,
    this.marked = false,
    this.onShade,
    this.onNumber,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: current ? scheme.primaryContainer.withValues(alpha: .5) : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: Row(children: [
        Semantics(
          button: onNumber != null,
          label: 'سؤال ${index + 1}',
          onTap: onNumber,
          excludeSemantics: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onNumber,
            child: SizedBox(
              width: 64,
              height: 48,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('${index + 1}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                if (flagged) const Icon(Icons.flag, size: 16, color: Colors.orange),
              ]),
            ),
          ),
        ),
        for (var o = 0; o < bubbleOptions; o++)
          Expanded(
            child: Center(
              child: _Bubble(
                question: index + 1,
                letter: bubbleLetters[o],
                shaded: shaded == o,
                right: marked ? question.answer == o : null,
                // Fewer options than circles: the rest cannot be shaded.
                exists: o < question.options.length,
                onTap: onShade == null ? null : () => onShade!(o),
              ),
            ),
          ),
        if (marked)
          SizedBox(
            width: 32,
            child: shaded == null
                ? const Icon(Icons.remove, color: Colors.grey, semanticLabel: 'بدون إجابة')
                : shaded == question.answer
                ? const Icon(Icons.check_circle, color: Colors.green, semanticLabel: 'صحيحة')
                : const Icon(Icons.cancel, color: Colors.red, semanticLabel: 'خاطئة'),
          ),
      ]),
    );
  }
}

class _Bubble extends StatelessWidget {
  final int question;
  final String letter;
  final bool shaded, exists;

  /// Whether this is the right answer; null until the sheet is marked.
  final bool? right;
  final VoidCallback? onTap;
  const _Bubble({
    required this.question,
    required this.letter,
    required this.shaded,
    required this.exists,
    required this.right,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pencil = right == null ? scheme.onSurface : (right! ? Colors.green : Colors.red);
    final line = right == true ? Colors.green : (shaded ? pencil : scheme.outline);
    return Semantics(
      button: exists && onTap != null,
      selected: shaded,
      enabled: exists,
      label: 'سؤال $question، الدائرة $letter',
      onTap: exists ? onTap : null,
      excludeSemantics: true,
      child: InkResponse(
        radius: 26,
        onTap: exists ? onTap : null,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Opacity(
              opacity: exists ? 1 : .2,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: shaded ? pencil : Colors.transparent,
                  border: Border.all(color: line, width: right == true ? 3 : 1.5),
                ),
                child: Text(letter, style: TextStyle(height: 1.2, color: shaded ? scheme.surface : scheme.onSurface)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  const _Key(this.icon, this.color, this.label);
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 18, color: color), const SizedBox(width: 4), Text(label)]);
}

/// The student's sheet after marking; a question's number opens its solution.
class MarkedSheetScreen extends StatelessWidget {
  final Exam exam;
  final Attempt attempt;
  const MarkedSheetScreen({super.key, required this.exam, required this.attempt});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('ورقة إجابتك: ${attempt.correct} من ${attempt.total}')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(children: [
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text('المس رقم السؤال لترى حلّه.'),
          ),
          Expanded(
            child: BubbleSheet(
              questions: exam.questions,
              answers: attempt.answers,
              marked: true,
              onQuestion: (i) => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ReviewScreen(exam: exam, attempt: attempt, only: i)),
              ),
            ),
          ),
        ]),
      ),
    ),
  );
}
