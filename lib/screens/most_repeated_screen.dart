import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../most_repeated.dart';
import '../store.dart';
import '../ui.dart';
import 'units_screen.dart';

/// Opens [MostRepeatedScreen] from a subject that has past papers.
class MostRepeatedCard extends StatelessWidget {
  final Subject subject;
  const MostRepeatedCard({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    if (!subject.exams.any((e) => e.isPastPaper)) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Card(
        child: ListTile(
          leading: Icon(Icons.repeat, color: Theme.of(context).colorScheme.primary),
          title: const Text('الأكثر تكراراً'),
          subtitle: const Text('ما تكرّر في الامتحانات الوزارية السابقة، لتعرف بماذا تبدأ'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => MostRepeatedScreen(subject: subject)),
          ),
        ),
      ),
    );
  }
}

/// The units and ideas past ministry papers asked about most.
class MostRepeatedScreen extends StatefulWidget {
  final Subject subject;
  const MostRepeatedScreen({super.key, required this.subject});
  @override
  State<MostRepeatedScreen> createState() => _MostRepeatedScreenState();
}

class _MostRepeatedScreenState extends State<MostRepeatedScreen> {
  static const _first = 10;
  late Future<MostRepeated> _counts = _load();
  bool _all = false;

  Future<MostRepeated> _load() async {
    final (items, topics) = await (loadSubjectItems(widget.subject), data.topics()).wait;
    return MostRepeated.of(widget.subject, items, topics, isExempt: Store.instance.isExemptTopic);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('الأكثر تكراراً: ${widget.subject.name}')),
    body: Loader<MostRepeated>(
      future: _counts,
      onRetry: () => setState(() => _counts = _load()),
      builder: _list,
    ),
  );

  Widget _list(MostRepeated r) {
    if (r.questions == 0) {
      return const EmptyState(Icons.hourglass_empty, 'لا توجد امتحانات وزارية سابقة لهذه المادة بعد');
    }
    final theme = Theme.of(context);
    final shown = _all ? r.topics : r.topics.take(_first).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        _Basis(counts: r, exempt: Store.instance.exemptTopics(widget.subject.id).isNotEmpty),
        if (r.topics.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('الأفكار', style: theme.textTheme.titleLarge),
          Text(
            'مرتّبة بعدد الدورات التي وردت فيها. اضغط على فكرة لتتدرّب على أسئلتها.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          for (final (i, t) in shown.indexed) _IdeaTile(rank: i + 1, idea: t, counts: r),
          if (r.topics.length > shown.length)
            Center(
              child: TextButton.icon(
                onPressed: () => setState(() => _all = true),
                icon: const Icon(Icons.expand_more),
                label: Text('عرض كل الأفكار (${r.topics.length})'),
              ),
            ),
          if (r.unsorted.isNotEmpty)
            Text(
              'لم تُفصَّل أفكار هذه الوحدات بعد: ${r.unsorted.join('، ')}.',
              style: theme.textTheme.bodySmall,
            ),
        ],
        const SizedBox(height: 16),
        Text('الوحدات', style: theme.textTheme.titleLarge),
        Text('نصيب كل وحدة من أسئلة الامتحانات السابقة.', style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        for (final u in r.units) _UnitShare(unit: u, counts: r),
      ],
    );
  }
}

/// What the counts are taken from and what they do not say.
class _Basis extends StatelessWidget {
  final MostRepeated counts;
  final bool exempt;
  const _Basis({required this.counts, required this.exempt});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSecondaryContainer;
    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'هذا ما ورد سابقاً، وليس توقعاً لامتحان 2027',
              style: theme.textTheme.titleMedium?.copyWith(color: color),
            ),
            const SizedBox(height: 6),
            Text(
              'ابدأ به مذاكرتك، ولا تترك بقية المادة.',
              style: TextStyle(color: color),
            ),
            const SizedBox(height: 6),
            Text(
              [
                'حُسب من ${questionsCount(counts.questions)} في ${sessionsCount(counts.sessions)} وزارية: ${counts.years.join('، ')}.',
                if (exempt) 'لا يشمل ما أُعفي منه طلاب غزة.',
                if (counts.topics.isNotEmpty)
                  'صنّف الذكاء الاصطناعي الأسئلة بحسب الفكرة، والسؤال متعدد الأفكار يُحسب مع فكرته الرئيسة، فالأعداد تقريبية.',
              ].join(' '),
              style: theme.textTheme.bodySmall?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

String sessionsCount(int n) => switch (n) {
  1 => 'دورة واحدة',
  2 => 'دورتين',
  <= 10 => '$n دورات',
  _ => '$n دورة',
};

class _IdeaTile extends StatelessWidget {
  final int rank;
  final Repeated idea;
  final MostRepeated counts;
  const _IdeaTile({required this.rank, required this.idea, required this.counts});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final extra = idea.items.where((i) => Store.instance.isExtra(i.key)).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          onTap: () => startPractice(context, idea.title, practiceOrder(idea.items)),
          leading: CircleAvatar(
            backgroundColor: scheme.primary.withValues(alpha: .12),
            child: Text('$rank', style: TextStyle(color: scheme.primary, fontWeight: FontWeight.bold)),
          ),
          title: Text(idea.title),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (idea.unit != null) Text(idea.unit!, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              Text(
                'في ${idea.sessions.length} من ${sessionsCount(counts.sessions)} · ${questionsCount(idea.items.length)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (extra > 0)
                Text(extra == idea.items.length ? ExemptMark.extraLabel : '${questionsCount(extra)}: ${ExemptMark.extraLabel}'),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [for (final y in counts.years) _Year(y, on: idea.years.contains(y))],
              ),
            ],
          ),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}

/// A year, filled in when the idea came up in it.
class _Year extends StatelessWidget {
  final int year;
  final bool on;
  const _Year(this.year, {required this.on});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: on ? 'ورد في $year' : 'لم يرد في $year',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: on ? scheme.primary : null,
          border: Border.all(color: on ? scheme.primary : scheme.outlineVariant),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          '$year',
          style: TextStyle(
            fontSize: 12,
            color: on ? scheme.onPrimary : scheme.outline,
            decoration: on ? null : TextDecoration.lineThrough,
          ),
        ),
      ),
    );
  }
}

class _UnitShare extends StatelessWidget {
  final Repeated unit;
  final MostRepeated counts;
  const _UnitShare({required this.unit, required this.counts});

  @override
  Widget build(BuildContext context) {
    final share = unit.items.length / counts.questions;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          onTap: () => startPractice(context, unit.title, practiceOrder(unit.items)),
          title: Text(unit.title),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),
              LinearProgressIndicator(value: share, minHeight: 6, borderRadius: BorderRadius.circular(3)),
              const SizedBox(height: 4),
              Text(
                '${questionsCount(unit.items.length)} · في ${unit.sessions.length} من ${sessionsCount(counts.sessions)}',
              ),
            ],
          ),
          trailing: Text(
            share < .01 ? 'أقل من 1%' : '${(share * 100).round()}%',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
      ),
    );
  }
}
