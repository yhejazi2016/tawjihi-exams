import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../book_units.dart';
import '../custom_exam.dart';
import '../models.dart';
import '../regions.dart';
import '../shared_exam.dart';
import '../store.dart';
import '../ui.dart';
import 'exam_draft_screen.dart';
import 'quiz_screen.dart';

/// Opens the exam builder, asking first for the subject when there is none.
Future<void> buildCustomExam(BuildContext context, {Subject? subject, List<Subject> subjects = const [], ExamRequest? request}) async {
  subject ??= await pickSubject(context, 'في أي مادة تريد الاختبار؟', [
    for (final s in subjects)
      if (s.exams.isNotEmpty) s,
  ]);
  if (subject == null || !context.mounted) return;
  await Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => CustomExamScreen(subject: subject!, request: request)),
  );
}

/// The student chooses units, number and kind of questions, and time; the
/// questions come from the past papers already in the app.
class CustomExamScreen extends StatefulWidget {
  final Subject subject;

  /// What the student asked the tutor for, to fill in the choices.
  final ExamRequest? request;

  /// Private code of a teacher making the exam for their students, who then
  /// checks the questions before it gets a code. Pops the [SharedExam].
  final String? teacher;
  const CustomExamScreen({super.key, required this.subject, this.request, this.teacher});
  @override
  State<CustomExamScreen> createState() => _CustomExamScreenState();
}

class _CustomExamScreenState extends State<CustomExamScreen> {
  late Future<List<PracticeItem>> _bank = _load();
  final _units = <String>{};
  late int _count = widget.request?.count ?? 20;
  QuestionKind _kind = QuestionKind.mcq;

  /// Chosen by the student; null follows the suggested time.
  int? _minutes;
  bool _starting = false;

  /// Chooses by the units of the book and not by skill.
  bool _byBook = true;

  bool get _forStudents => widget.teacher != null;

  /// Whether a teacher's exam leaves out what Gaza students are exempt from.
  late bool _gaza = Store.instance.region != Region.westbank;

  /// The subject has topics Gaza students are exempt from, so the teacher chooses.
  bool _choice = false;

  bool _exempt(PracticeItem i) => Store.instance.exemptions.covers(i.key);

  /// Empty when the subject's questions are already sorted by the book's units.
  List<UnitSection> get _sections => Store.instance.bookUnits.of(
    widget.subject.id,
    _choice ? (_gaza ? Region.gaza : Region.westbank) : Store.instance.region,
  );

  /// The questions under the unit names the student chooses from, in order.
  List<PracticeItem> _named(List<PracticeItem> bank) => !_byBook || _sections.isEmpty
      ? bank
      : [
          for (final (section: _, :units) in sortByBook(_sections, bank))
            for (final MapEntry(key: unit, value: items) in units.entries)
              for (final i in items) PracticeItem(i.exam, i.index, i.question, bookUnit: unit.label),
        ];

  Future<void> _check(List<PracticeItem> bank, List<PracticeItem> picked, int minutes) async {
    final exam = await Navigator.push<SharedExam>(
      context,
      MaterialPageRoute(
        builder: (_) => ExamDraftScreen(
          subject: widget.subject,
          teacher: widget.teacher!,
          title: _title(),
          minutes: minutes,
          picked: picked,
          bank: bank,
          region: !_choice
              ? null
              : _gaza
              ? Region.gaza
              : Region.westbank,
        ),
      ),
    );
    if (exam != null && mounted) Navigator.pop(context, exam);
  }

  Future<List<PracticeItem>> _load() async {
    final bank = await loadSubjectItems(widget.subject, withExempt: _forStudents);
    _choice = _forStudents && bank.any(_exempt);
    final request = widget.request;
    if (request != null) {
      // "القواعد" asks for a skill, "القدس بوصلة ومجد" for a unit of the book.
      _units.addAll(request.unitsAmong({for (final i in bank) i.unit}));
      _byBook = _units.isEmpty;
      if (_byBook) {
        final listed = {for (final i in _named(bank)) i.unit};
        _units.addAll(request.unitsNamed({
          for (final s in _sections)
            for (final u in s.units)
              if (listed.contains(u.label)) u.label: '${u.title} ${u.contents ?? ''}',
        }));
      }
    }
    // Multiple choice is marked by the app, so it comes first when there is enough of it.
    final enough = matchingQuestions(_named(bank), units: _units, kind: QuestionKind.mcq).length >= _count;
    _kind = request?.kind ?? (enough ? QuestionKind.mcq : QuestionKind.all);
    return bank;
  }

  Future<void> _start(List<PracticeItem> bank, int count, int minutes) async {
    if (_starting) return;
    // What the teacher solved on this device says nothing about the students.
    final stats = _forStudents ? const <String, QuestionStat>{} : Store.instance.stats;
    final picked = pickQuestions(bank, units: _units, kind: _kind, count: count, stats: stats);
    if (_forStudents) return _check(bank, picked, minutes);
    _starting = true;
    final now = DateTime.now();
    final custom = CustomExam(
      id: '${CustomExam.type}-${now.millisecondsSinceEpoch}',
      subjectId: widget.subject.id,
      title: _title(),
      duration: minutes,
      created: now,
      keys: [for (final i in picked) i.key],
    );
    await Store.instance.addCustomExam(custom);
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => QuizScreen(exam: custom.build(picked))));
  }

  String _title() => switch (_units.length) {
    0 => 'اختبار في كل الوحدات',
    1 || 2 => 'اختبار في ${_units.map(unitText).join(' و')}',
    final n => 'اختبار في $n وحدات',
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('${_forStudents ? 'اختبار لطلابك' : 'كوّن اختبارك'} · ${widget.subject.name}')),
    body: Loader<List<PracticeItem>>(
      future: _bank,
      onRetry: () => setState(() => _bank = _load()),
      builder: (bank) => _form(
        context,
        _named([
          for (final i in bank)
            if (!_forStudents || !_gaza || !_exempt(i)) i,
        ]),
      ),
    ),
  );

  Widget _form(BuildContext context, List<PracticeItem> bank) {
    final theme = Theme.of(context);
    final perUnit = <String, int>{for (final i in bank) i.unit: 0};
    for (final i in matchingQuestions(bank, kind: _kind)) {
      perUnit[i.unit] = perUnit[i.unit]! + 1;
    }
    final names = perUnit.keys.toList();
    // The book's units keep its order; the others start with the largest.
    if (!_byBook || _sections.isEmpty) names.sort((a, b) => perUnit[b]!.compareTo(perUnit[a]!));
    final matching = matchingQuestions(bank, units: _units, kind: _kind);
    final available = min(matching.length, ExamRequest.maxCount);
    final count = min(_count, available);
    // The share of written questions in the exam is close to that in the bank.
    final written = matching.isEmpty
        ? 0
        : (count * matching.where((i) => i.question.isWritten).length / matching.length).round();
    final minutes =
        _minutes ?? suggestedMinutes(mcq: count - written, written: written, perWritten: writtenMinutes(bank));

    Widget heading(String text, String note) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(text, style: theme.textTheme.titleMedium),
        Text(note, style: theme.textTheme.bodySmall),
      ]),
    );

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              if (_choice) ...[
                heading(
                  'لمن الاختبار؟',
                  _gaza ? 'دون الموضوعات المعفى منها طلاب غزة.' : 'من المنهاج كاملاً، وفيه موضوعات معفى منها طلاب غزة.',
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final (gaza, label) in const [(true, 'طلاب غزة'), (false, 'طلاب الضفة')])
                      ChoiceChip(
                        label: Text(label),
                        selected: _gaza == gaza,
                        // A chosen unit may have no questions on the other list.
                        onSelected: (_) => setState(() {
                          _gaza = gaza;
                          _units.clear();
                        }),
                      ),
                  ],
                ),
              ],
              heading('الوحدات', 'اختر وحدة أو أكثر، أو اترك «كل الوحدات».'),
              if (_sections.isNotEmpty)
                UnitOrder(
                  byBook: _byBook,
                  gaza: _choice ? _gaza : Store.instance.region == Region.gaza,
                  onChanged: (v) => setState(() {
                    _byBook = v;
                    _units.clear();
                  }),
                ),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  FilterChip(
                    label: const Text('كل الوحدات'),
                    selected: _units.isEmpty,
                    onSelected: (_) => setState(_units.clear),
                  ),
                  for (final u in names)
                    FilterChip(
                      label: Text('${unitText(u)} (${perUnit[u]})'),
                      selected: _units.contains(u),
                      onSelected: perUnit[u] == 0 && !_units.contains(u)
                          ? null
                          : (on) => setState(() => on ? _units.add(u) : _units.remove(u)),
                    ),
                ],
              ),
              heading('نوع الأسئلة', _forStudents ? 'أسئلة الاختيار يصحّحها التطبيق، والكتابية يقارنها الطالب بالحل النموذجي بعد التسليم ويقيّم نفسه.' : 'أسئلة الاختيار يصحّحها التطبيق، والكتابية تقارنها بالحل النموذجي بعد التسليم وتقيّم نفسك.'),
              Wrap(
                spacing: 8,
                children: [
                  for (final k in QuestionKind.values)
                    ChoiceChip(
                      label: Text(k.label),
                      selected: _kind == k,
                      onSelected: (_) => setState(() => _kind = k),
                    ),
                ],
              ),
              heading(
                'عدد الأسئلة',
                available < _count
                    ? 'المتاح حسب اختيارك ${questionsCount(available)} فقط.'
                    : _forStudents
                    ? 'تستطيع تبديل أي سؤال في الخطوة التالية.'
                    : 'نبدأ بالأسئلة التي لم تحلّها من قبل.',
              ),
              _Stepper(
                label: questionsCount(count),
                onLess: count > ExamRequest.minCount ? () => setState(() => _count = _down(count)) : null,
                onMore: count < available ? () => setState(() => _count = min(_up(count), available)) : null,
              ),
              heading('الوقت', _minutes == null ? 'وقت مقترح حسب عدد الأسئلة ونوعها.' : 'حدّدت الوقت بنفسك.'),
              _Stepper(
                label: '$minutes دقيقة',
                onLess: minutes > 5 ? () => setState(() => _minutes = _down(minutes)) : null,
                onMore: minutes < 300 ? () => setState(() => _minutes = _up(minutes)) : null,
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
                onPressed: count == 0 ? null : () => _start(bank, count, minutes),
                icon: Icon(_forStudents ? Icons.checklist : Icons.play_arrow),
                label: Text(_forStudents ? 'راجع الأسئلة' : 'ابدأ الاختبار', style: const TextStyle(fontSize: 18)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Steps land on multiples of five.
  static int _down(int n) => max(5, (n - 1) ~/ 5 * 5);
  static int _up(int n) => (n ~/ 5 + 1) * 5;
}

class _Stepper extends StatelessWidget {
  final String label;
  final VoidCallback? onLess, onMore;
  const _Stepper({required this.label, required this.onLess, required this.onMore});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton.filledTonal(tooltip: 'أقل', onPressed: onLess, icon: const Icon(Icons.remove)),
      SizedBox(
        width: 140,
        child: Text(label, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
      ),
      IconButton.filledTonal(tooltip: 'أكثر', onPressed: onMore, icon: const Icon(Icons.add)),
    ],
  );
}
