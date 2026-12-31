import 'package:material_ui/material_ui.dart';

import '../bubble_exam.dart';
import '../custom_exam.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'quiz_screen.dart';

/// Leads from a subject to its practice exam in the 2027 format.
class BubbleExamCard extends StatelessWidget {
  final Subject subject;
  const BubbleExamCard({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      color: scheme.primaryContainer,
      child: ListTile(
        leading: const Icon(Icons.checklist_rtl),
        title: const Text('تجربة امتحان 2027 بورقة الدوائر'),
        subtitle: Text('$bubbleCount سؤالاً · ${bubbleMinutes(subject.id)} دقيقة'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BubbleExamScreen(subject: subject))),
      ),
    );
  }
}

/// Explains the format, then puts together a paper and starts it.
class BubbleExamScreen extends StatefulWidget {
  final Subject subject;
  const BubbleExamScreen({super.key, required this.subject});
  @override
  State<BubbleExamScreen> createState() => _BubbleExamScreenState();
}

class _BubbleExamScreenState extends State<BubbleExamScreen> {
  late Future<List<PracticeItem>> _bank = loadSubjectItems(widget.subject);
  late final _sessions = bubbleSessions(widget.subject.id);
  late BubbleSession _session = _sessions.first;
  bool _starting = false;

  Future<void> _start(List<PracticeItem> paper) async {
    if (_starting) return;
    _starting = true;
    final now = DateTime.now();
    final custom = CustomExam(
      id: '${CustomExam.type}-${now.millisecondsSinceEpoch}',
      subjectId: widget.subject.id,
      title: ['تجربة 2027 بورقة الدوائر', if (_session.name.isNotEmpty) _session.name].join(' · '),
      duration: bubbleMinutes(widget.subject.id),
      created: now,
      keys: [for (final i in paper) i.key],
      bubbleSheet: true,
    );
    await Store.instance.addCustomExam(custom);
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => QuizScreen(exam: custom.build(paper))));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('تجربة 2027 · ${widget.subject.name}')),
    body: Loader<List<PracticeItem>>(
      future: _bank,
      onRetry: () => setState(() => _bank = loadSubjectItems(widget.subject)),
      builder: (bank) => _body(context, bank),
    ),
  );

  Widget _body(BuildContext context, List<PracticeItem> bank) {
    final theme = Theme.of(context);
    final paper = pickBubblePaper(
      bank,
      subjectId: widget.subject.id,
      branch: Store.instance.branch,
      units: _session.units,
      stats: Store.instance.stats,
      isExtra: Store.instance.isExtra,
    );
    if (paper.isEmpty) return const EmptyState(Icons.hourglass_empty, 'لا توجد أسئلة اختيار كافية لهذه المادة بعد.');
    Widget line(IconData icon, String text) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(text),
    );
    return Column(children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          line(Icons.help_outline, '${questionsCount(paper.length)}، اختيار من متعدد'),
          line(Icons.timer_outlined, '${bubbleMinutes(widget.subject.id)} دقيقة، ثم تُسلَّم الورقة تلقائياً'),
          line(Icons.radio_button_checked, 'تجيب بتظليل الدائرة في ورقة الإجابة، لا بلمس الخيار'),
          line(Icons.fact_check_outlined, 'تُصحَّح ورقتك فور التسليم'),
          if (_sessions.length > 1) ...[
            const SizedBox(height: 16),
            Text('الجلسة', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (final s in _sessions)
                ChoiceChip(
                  label: Text(s.name),
                  selected: s == _session,
                  onSelected: (_) => setState(() => _session = s),
                ),
            ]),
          ],
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                [
                  'هذا الشكل حسب ما نُشر عن امتحان 2027 في قطاع غزة، وليس نموذجاً رسمياً من الوزارة.',
                  if (paper.any((i) => i.exam.isPractice))
                    'أسئلة القواعد وبعض المفردات تدريبية كُتبت للتطبيق، والبقية من نماذج السنوات السابقة.'
                  else
                    'الأسئلة من نماذج السنوات السابقة.',
                  if (Store.instance.extraTopics(widget.subject.id) case final extra when extra.isNotEmpty)
                    'لا تدخل فيه القواعد الإضافية التي ترد في أوراق عمل الرزمة فقط: ${bidi(extra.join('، '))}.',
                ].join('\n'),
                style: const TextStyle(height: 1.6),
              ),
            ),
          ),
        ]),
      ),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
              onPressed: () => _start(paper),
              icon: const Icon(Icons.play_arrow),
              label: const Text('ابدأ الامتحان', style: TextStyle(fontSize: 18)),
            ),
          ),
        ),
      ),
    ]);
  }
}
