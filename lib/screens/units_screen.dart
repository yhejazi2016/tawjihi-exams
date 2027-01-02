import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../book_units.dart';
import '../lab.dart';
import '../models.dart';
import '../regions.dart';
import '../store.dart';
import '../ui.dart';
import 'most_repeated_screen.dart';
import 'practice_screen.dart';

/// Questions in one practice session.
const sessionSize = 15;

/// Orders questions for practice: mistakes first, then unseen ones,
/// then ones already answered correctly; shuffled within each group.
List<PracticeItem> practiceOrder(List<PracticeItem> items, {int limit = sessionSize}) {
  final stats = Store.instance.stats;
  int rank(PracticeItem i) {
    final s = stats[i.key];
    if (s == null) return 1;
    if (s.inNotebook || !s.lastCorrect) return 0;
    return 2;
  }

  final rnd = Random();
  final groups = <int, List<PracticeItem>>{};
  for (final i in items) {
    groups.putIfAbsent(rank(i), () => []).add(i);
  }
  return [
    for (final r in [0, 1, 2]) ...?(groups[r]?..shuffle(rnd)),
  ].take(limit).toList();
}

void startPractice(BuildContext context, String title, List<PracticeItem> items) => Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => PracticeScreen(title: title, items: items),
  ),
);

/// The mastery map of a subject: every unit with how much of it the
/// student has mastered, and a way to practise it.
class UnitsView extends StatefulWidget {
  final Subject subject;
  const UnitsView({super.key, required this.subject});
  @override
  State<UnitsView> createState() => _UnitsViewState();
}

class _UnitsViewState extends State<UnitsView> {
  late Future<List<PracticeItem>> _items = loadSubjectItems(widget.subject);
  bool _byBook = true;

  @override
  Widget build(BuildContext context) => Loader<List<PracticeItem>>(
    future: _items,
    onRetry: () => setState(() => _items = loadSubjectItems(widget.subject)),
    builder: (items) =>
        ListenableBuilder(listenable: Store.instance, builder: (context, _) => _map(context, items)),
  );

  Widget _map(BuildContext context, List<PracticeItem> items) {
    final theme = Theme.of(context);
    final stats = Store.instance.stats;
    final gaza = Store.instance.region == Region.gaza;
    final sections = Store.instance.bookUnits.of(widget.subject.id, Store.instance.region);
    final byBook = _byBook && sections.isNotEmpty;
    final units = <String, List<PracticeItem>>{};
    for (final i in items) {
      units.putIfAbsent(i.unit, () => []).add(i);
    }
    final names = units.keys.toList()..sort((a, b) => units[b]!.length.compareTo(units[a]!.length));
    final mastered = items.where((i) => stats[i.key]?.lastCorrect ?? false).length;
    final mistakes = items.where((i) => stats[i.key]?.inNotebook ?? false).toList();
    final pct = items.isEmpty ? 0.0 : mastered * 100 / items.length;

    return ListView(
      // Room for the subject screen's button below.
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('إتقانك في ${widget.subject.name}', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '${pct.round()}%',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: gradeColor(pct),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text('أتقنت $mastered من ${questionsCount(items.length)} في كل النماذج')),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => startPractice(context, widget.subject.name, practiceOrder(items)),
                      icon: const Icon(Icons.school_outlined),
                      label: const Text('تدريب سريع'),
                    ),
                    if (mistakes.isNotEmpty)
                      OutlinedButton.icon(
                        onPressed: () => startPractice(context, 'دفتر الأخطاء', mistakes),
                        icon: const Icon(Icons.error_outline),
                        label: Text('أخطائي (${mistakes.length})'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        MostRepeatedCard(subject: widget.subject),
        LabCards(widget.subject.id),
        const SizedBox(height: 16),
        Text('الوحدات', style: theme.textTheme.titleLarge),
        Text(
          'اضغط على وحدة لتتدرّب على أسئلتها من كل السنوات، ويظهر الحل بعد كل سؤال.',
          style: theme.textTheme.bodySmall,
        ),
        if (sections.isNotEmpty)
          UnitOrder(byBook: byBook, gaza: gaza, onChanged: (v) => setState(() => _byBook = v))
        else
          const SizedBox(height: 8),
        RegionNotes(widget.subject.id),
        if (byBook)
          for (final (:section, :units) in sortByBook(sections, items)) ...[
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(section.title, style: theme.textTheme.titleMedium),
                  if (section.note case final note?) Text(note, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            for (final MapEntry(key: unit, value: items) in units.entries)
              _UnitTile(name: unit.label, contents: unit.contents, items: items),
          ]
        else
          for (final name in names) _UnitTile(name: name, items: units[name]!),
        if (Store.instance.exemptTopics(widget.subject.id) case final exempt when exempt.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(ExemptMark.label, style: theme.textTheme.titleLarge),
          Text('لا تظهر في تدريبك ولا في اختباراتك.', style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (final t in exempt)
                  ListTile(leading: const Icon(Icons.event_busy), title: Text(t), dense: true),
              ],
            ),
          ),
        ],
        if (Store.instance.extraTopics(widget.subject.id) case final extra when extra.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(ExemptMark.extraLabel, style: theme.textTheme.titleLarge),
          Text(
            'لا درس لها في رزمة غزة. تبقى في تدريبك وعليها علامة، ولا تدخل في تجربة امتحان 2027.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (final t in extra)
                  ListTile(leading: const Icon(Icons.add_circle_outline), title: Text(bidi(t)), dense: true),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _UnitTile extends StatelessWidget {
  final String name;
  final String? contents;
  final List<PracticeItem> items;
  const _UnitTile({required this.name, this.contents, required this.items});

  @override
  Widget build(BuildContext context) {
    final stats = Store.instance.stats;
    final seen = items.where((i) => stats.containsKey(i.key)).length;
    final mastered = items.where((i) => stats[i.key]?.lastCorrect ?? false).length;
    final mistakes = items.where((i) => stats[i.key]?.inNotebook ?? false).length;
    final pct = mastered * 100 / items.length;
    // The bar shows how much of the unit is mastered; its colour shows how
    // well the student does on the questions they have tried.
    final color = seen == 0 ? Theme.of(context).colorScheme.outline : gradeColor(mastered * 100 / seen);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          onTap: () => startPractice(context, unitText(name), practiceOrder(items)),
          title: Text(unitText(name)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (contents case final text?) Text(unitText(text), style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: pct / 100,
                minHeight: 6,
                color: color,
                backgroundColor: color.withValues(alpha: .15),
                borderRadius: BorderRadius.circular(3),
              ),
              const SizedBox(height: 4),
              Text(
                seen == 0
                    ? '${questionsCount(items.length)}، لم تبدأ بعد'
                    : 'أتقنت $mastered من ${items.length}${mistakes > 0 ? ' · $mistakes في دفتر الأخطاء' : ''}',
              ),
            ],
          ),
          trailing: Text(
            seen == 0 ? '—' : '${pct.round()}%',
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
      ),
    );
  }
}
