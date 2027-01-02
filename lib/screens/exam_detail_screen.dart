import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'quiz_screen.dart';
import 'student_name_dialog.dart';
import 'units_screen.dart';

class ExamDetailScreen extends StatefulWidget {
  final ExamSummary summary;
  const ExamDetailScreen({super.key, required this.summary});
  @override
  State<ExamDetailScreen> createState() => _ExamDetailScreenState();
}

class _ExamDetailScreenState extends State<ExamDetailScreen> {
  late Future<Exam> _exam = fetchExam(widget.summary.id);

  Future<void> _start(Exam exam, {required bool resume}) async {
    final store = Store.instance;
    if (store.needsStudentName(exam.id)) {
      final student = await askStudentName(
        context,
        initial: store.examReports.lastName,
        sections: store.customExam(exam.id)?.sections ?? const [],
        lastSection: store.examReports.lastSection,
      );
      if (student == null) return;
      await store.examReports.setName(exam.id, student.name, section: student.section);
    }
    if (!resume) await Store.instance.clearProgress(exam.id);
    if (!mounted) return;
    await Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(exam: exam)));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.summary;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.title)),
      body: Loader<Exam>(
        future: _exam,
        onRetry: () => setState(() => _exam = fetchExam(s.id)),
        builder: (exam) {
          final progress = Store.instance.progress(exam.id);
          final best = Store.instance.bestFor(exam.id);
          final units = {for (final q in exam.questions) if (q.unit != null) q.unit!}.toList();
          final exempt = [
            for (var i = 0; i < exam.questions.length; i++)
              if (Store.instance.isExempt(exam.keyOf(i))) i,
          ].length;
          final extra = [
            for (var i = 0; i < exam.questions.length; i++)
              if (Store.instance.isExtra(exam.keyOf(i))) i,
          ].length;
          final sections = Store.instance.customExam(exam.id)?.sections ?? const [];
          final practiceClosed = Store.instance.awaitsFirstAttempt(exam.id);
          final missing = exam.origins?.where((o) => o == null).length ?? 0;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(children: [
                    Text(s.isCustom ? exam.title : '${exam.title} · ${s.year} ${s.session}',
                        textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Chip(label: Text(s.label)),
                    const Divider(height: 32),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                      _Info(Icons.help_outline, '${exam.questions.length}', 'سؤال'),
                      _Info(Icons.timer_outlined, '${exam.duration}', 'دقيقة'),
                      _Info(Icons.emoji_events_outlined,
                          best == null ? '—' : '${best.percent.round()}%', 'أفضل نتيجة'),
                    ]),
                  ]),
                ),
              ),
              if (units.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('الوحدات المشمولة', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [for (final u in units) Chip(label: Text(u))]),
              ],
              if (missing > 0) ...[
                const SizedBox(height: 16),
                Card(
                  color: Colors.amber.shade50,
                  child: ListTile(
                    leading: Icon(Icons.sync_problem, color: Colors.brown.shade700),
                    title: Text('${questionsCount(missing)} من هذا الاختبار لم تصل إلى تطبيقك بعد'),
                    subtitle: const Text('تأكد من الإنترنت وأعد المحاولة قبل أن تبدأ، فما لم يصل يُحسب دون إجابة.'),
                    trailing: TextButton(
                      onPressed: () => setState(() => _exam = fetchExam(s.id)),
                      child: const Text('إعادة'),
                    ),
                  ),
                ),
              ],
              if (exempt > 0) ...[
                const SizedBox(height: 16),
                Card(
                  color: Colors.amber.shade50,
                  child: ListTile(
                    leading: Icon(Icons.event_busy, color: Colors.brown.shade700),
                    title: Text('${questionsCount(exempt)} في هذا الامتحان من موضوعات معفى منها طلاب غزة'),
                    subtitle: const Text('تجد عليها علامة «${ExemptMark.label}»، ويمكنك تركها.'),
                  ),
                ),
              ],
              if (extra > 0) ...[
                const SizedBox(height: 16),
                Card(
                  color: Colors.amber.shade50,
                  child: ListTile(
                    leading: Icon(Icons.add_circle_outline, color: Colors.brown.shade700),
                    title: Text('${questionsCount(extra)} في هذا الامتحان من قواعد لا درس لها في رزمة غزة'),
                    subtitle: const Text('تجد عليها علامة «${ExemptMark.extraLabel}». ابدأ بغيرها، ثم تدرّب عليها إن بقي وقت.'),
                  ),
                ),
              ],
              if (exam.source != null) ...[
                const SizedBox(height: 16),
                Text(exam.source!, style: theme.textTheme.bodySmall),
              ],
              const SizedBox(height: 24),
              Text('${exam.bubbleSheet ? '• تجيب بتظليل الدوائر في ورقة الإجابة.\n' : ''}'
                  '• سؤال في كل صفحة، ويمكنك التنقل بين الأسئلة وتعليم أي سؤال للمراجعة.\n'
                  '• يُسلَّم الامتحان تلقائياً عند انتهاء الوقت.\n'
                  '• إذا أغلقت التطبيق، تُحفظ إجاباتك وتستطيع المتابعة لاحقاً.'),
              if (Store.instance.needsStudentName(exam.id)) ...[
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: Icon(Icons.badge_outlined, color: theme.colorScheme.primary),
                    title: Text(sections.isEmpty ? 'عند البدء تكتب اسمك' : 'عند البدء تكتب اسمك وتختار شعبتك'),
                    subtitle: sections.isEmpty ? null : Text('الشعب: ${sections.join('، ')}'),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              if (progress != null) ...[
                FilledButton.icon(
                  style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
                  onPressed: () => _start(exam, resume: true),
                  icon: const Icon(Icons.play_arrow),
                  label: Text('متابعة المحاولة (${formatDuration(progress['remaining'] as int)} متبقية)'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => _start(exam, resume: false),
                  child: const Text('البدء من جديد'),
                ),
              ] else
                FilledButton.icon(
                  style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
                  onPressed: () => _start(exam, resume: false),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('ابدأ الامتحان', style: TextStyle(fontSize: 18)),
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(14)),
                onPressed: practiceClosed ? null : () => startPractice(context, exam.title, [
                  if (exam.origins case final origins?)
                    ...origins.nonNulls
                  else
                    for (var i = 0; i < exam.questions.length; i++) PracticeItem(s, i, exam.questions[i]),
                ]),
                icon: const Icon(Icons.school_outlined),
                label: const Text('وضع التدريب: الحل بعد كل سؤال، دون مؤقت'),
              ),
              if (practiceClosed)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('يُفتح وضع التدريب بعد أن تسلّم محاولتك الأولى.',
                      textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final IconData icon;
  final String value, label;
  const _Info(this.icon, this.value, this.label);
  @override
  Widget build(BuildContext context) => Column(children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleLarge),
        Text(label),
      ]);
}
