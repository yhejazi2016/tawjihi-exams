import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../ui.dart';
import 'units_screen.dart';

/// The numbered steps at the top of an experiment.
class LabSteps extends StatelessWidget {
  final List<String> labels;
  final int current;
  final bool Function(int) open;
  final void Function(int) go;
  const LabSteps(this.labels, this.current, {super.key, required this.open, required this.go});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Row(children: [
        for (final (i, label) in labels.indexed)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == current,
              child: InkWell(
                onTap: open(i) ? () => go(i) : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: i == current ? scheme.primary : scheme.outlineVariant,
                        width: i == current ? 3 : 1,
                      ),
                    ),
                  ),
                  child: Text(
                    '${i + 1}. $label',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: i == current ? scheme.primary : open(i) ? scheme.onSurface : scheme.outline,
                      fontWeight: i == current ? FontWeight.bold : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

/// Where the Access exercises lead: the questions of past papers. Those tied
/// to the same exercise come first, then the rest of the topic.
Future<void> practiseAccess(BuildContext context, String title, {required Set<String> kinds, required String topic}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final subject = (await loadCatalog()).subject('it')!;
    final items = await loadSubjectItems(subject);
    bool tied(PracticeItem i) => kinds.contains(i.question.lab?['kind']);
    final order = [
      ...practiceOrder([...items.where(tied)]),
      ...practiceOrder([...items.where((i) => !tied(i) && i.question.topic == topic)]),
    ];
    if (context.mounted) startPractice(context, title, order.take(sessionSize).toList());
  } catch (_) {
    messenger.showSnackBar(const SnackBar(content: Text('تعذّر تحميل الأسئلة')));
  }
}

const _word = r'[A-Za-z0-9_\[\]<>=*+/.%-]*[A-Za-z0-9_\]<>=*+/%-]';
final _code = RegExp('$_word(?: $_word)*');

/// Arabic sentences with field names, signs and formulas in them. A sign such
/// as >= would otherwise be mirrored and read as the opposite one.
String codeProse(String text) => text.replaceAllMapped(_code, (m) => '\u202A${m[0]}\u202C');

/// SQL or a formula on lines of its own, left to right.
class CodeText extends StatelessWidget {
  final String code;
  final TextAlign align;
  const CodeText(this.code, {super.key, this.align = TextAlign.left});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Text(
      code,
      textDirection: TextDirection.ltr,
      textAlign: align,
      style: const TextStyle(fontWeight: FontWeight.w600, height: 1.6),
    ),
  );
}

/// A tinted box: where the numbers come from, or what to take away.
class LabNote extends StatelessWidget {
  final String title;
  final String? text;
  final Widget? child;
  const LabNote(this.title, {super.key, this.text, this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: theme.textTheme.titleSmall),
          if (text != null) Text(codeProse(text!), style: const TextStyle(height: 1.6)),
          ?child,
        ]),
      ),
    );
  }
}

/// A right or wrong line with its reason.
class LabVerdict extends StatelessWidget {
  final bool right;
  final String text;
  const LabVerdict(this.right, this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = right
        ? (dark ? Colors.green.shade300 : Colors.green.shade800)
        : (dark ? Colors.red.shade300 : Colors.red.shade800);
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(right ? Icons.check_circle : Icons.error_outline, size: 20, color: color),
          const SizedBox(width: 6),
          Expanded(child: Text(codeProse(text), style: TextStyle(color: color, height: 1.5))),
        ]),
      ),
    );
  }
}
