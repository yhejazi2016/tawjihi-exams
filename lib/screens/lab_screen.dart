import 'package:material_ui/material_ui.dart';

import '../lab.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'units_screen.dart';

String _experimentsCount(int n) => switch (n) {
  1 => 'تجربة واحدة',
  2 => 'تجربتان',
  <= 10 => '$n تجارب',
  _ => '$n تجربة',
};

/// The way into every experiment: a card for each subject of the student's
/// branch, those with experiments first.
class LabScreen extends StatelessWidget {
  final List<Subject> subjects;
  const LabScreen({super.key, required this.subjects});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ready = [for (final s in subjects) if (experimentsOf(s.id).isNotEmpty) s];
    final soon = [for (final s in subjects) if (experimentsOf(s.id).isEmpty) s];
    void open(Subject s) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => LabSubjectScreen(subject: s)));
    return Scaffold(
      appBar: AppBar(title: const Text('المختبر')),
      body: _Narrow(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('خمّن، جرّب، ثم حلّ', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              'غيّر الأرقام أو الكلمات بنفسك وشاهد ما يحدث، ثم حلّ ما جاء عن الموضوع في الامتحانات السابقة.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            for (final s in ready)
              Padding(padding: const EdgeInsets.only(bottom: 12), child: _ReadyCard(s, () => open(s))),
            if (soon.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(ready.isEmpty ? 'موادّك' : 'بقية موادّك', style: theme.textTheme.titleLarge),
              Text('نجهّز تجاربها، وأسئلتها السابقة مفتوحة لك الآن.', style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 260,
                  mainAxisExtent: 32 + MediaQuery.textScalerOf(context).scale(68),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                children: [for (final s in soon) _SoonCard(s, () => open(s))],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Narrow extends StatelessWidget {
  final Widget child;
  const _Narrow({required this.child});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: child),
  );
}

class _ReadyCard extends StatelessWidget {
  final Subject subject;
  final VoidCallback onTap;
  const _ReadyCard(this.subject, this.onTap);

  @override
  Widget build(BuildContext context) {
    final color = Color(subject.color);
    final list = experimentsOf(subject.id);
    return Card(
      clipBehavior: Clip.antiAlias,
      color: color,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.white.withValues(alpha: .18),
              child: Icon(subjectIcon(subject.icon), color: Colors.white, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  subject.name,
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_experimentsCount(list.length)}: ${list.map((e) => e.title).join('، ')}',
                  style: const TextStyle(color: Colors.white),
                ),
              ]),
            ),
            const Icon(Icons.chevron_right, color: Colors.white),
          ]),
        ),
      ),
    );
  }
}

class _SoonCard extends StatelessWidget {
  final Subject subject;
  final VoidCallback onTap;
  const _SoonCard(this.subject, this.onTap);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = Color(subject.color);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: .12),
              child: Icon(subjectIcon(subject.icon), color: color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subject.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text('قريباً', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// A subject's experiments, each with the past questions it prepares for.
class LabSubjectScreen extends StatefulWidget {
  final Subject subject;
  const LabSubjectScreen({super.key, required this.subject});
  @override
  State<LabSubjectScreen> createState() => _LabSubjectScreenState();
}

class _LabSubjectScreenState extends State<LabSubjectScreen> {
  late Future<List<PracticeItem>> _items = loadSubjectItems(widget.subject);

  @override
  Widget build(BuildContext context) {
    final s = widget.subject;
    final theme = Theme.of(context);
    final list = experimentsOf(s.id);
    return Scaffold(
      appBar: AppBar(title: Text('المختبر: ${s.name}')),
      body: _Narrow(
        // The experiments work offline, so they never wait for the questions.
        child: FutureBuilder(
          future: _items,
          builder: (context, snap) => ListenableBuilder(
            listenable: Store.instance,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (list.isEmpty)
                  Card(
                    child: ListTile(
                      leading: Icon(subjectIcon(s.icon), color: Color(s.color), size: 32),
                      title: const Text('تجارب هذه المادة قريباً'),
                      subtitle: s.exams.isEmpty ? null : const Text('حتى تجهز، تدرّب على أسئلتها السابقة.'),
                    ),
                  ),
                for (final e in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ExperimentCard(e, [
                      for (final i in snap.data ?? const <PracticeItem>[])
                        if (e.topics.contains(i.question.topic) || i.question.lab?['kind'] == e.kind) i,
                    ]),
                  ),
                if (s.exams.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  if (snap.hasError) ...[
                    const Text('تعذّر تحميل الأسئلة السابقة', textAlign: TextAlign.center),
                    TextButton(
                      onPressed: () => setState(() => _items = loadSubjectItems(s)),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ] else if (snap.data?.isEmpty != true)
                    OutlinedButton.icon(
                      onPressed: snap.hasData ? () => startPractice(context, s.name, practiceOrder(snap.data!)) : null,
                      icon: const Icon(Icons.school_outlined),
                      label: Text('تدرّب على أسئلة ${s.name} السابقة'),
                    ),
                ],
                if (list.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    'نضيف تجارب أخرى إلى هذه المادة.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExperimentCard extends StatelessWidget {
  final Experiment experiment;

  /// Past questions of its topics or tied to it; empty until they load.
  final List<PracticeItem> items;
  const _ExperimentCard(this.experiment, this.items);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final e = experiment;
    final stats = Store.instance.stats;
    final mastered = items.where((i) => stats[i.key]?.lastCorrect ?? false).length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Icon(e.icon, color: theme.colorScheme.primary, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Text(e.title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            ),
          ]),
          const SizedBox(height: 8),
          Text(e.subtitle),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => e.open())),
            icon: const Icon(Icons.science_outlined),
            label: const Text('ابدأ التجربة'),
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('أسئلتها في الامتحانات السابقة: أتقنت $mastered من ${items.length}'),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: mastered / items.length,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => startPractice(context, e.title, practiceOrder(items)),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('حلّ أسئلتها السابقة'),
            ),
          ],
        ]),
      ),
    );
  }
}
