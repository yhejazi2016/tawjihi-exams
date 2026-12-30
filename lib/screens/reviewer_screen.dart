import 'package:material_ui/material_ui.dart';

import '../math_text.dart';
import '../models.dart';
import '../report_service.dart';
import '../review_service.dart';
import '../store.dart';
import '../ui.dart';
import 'my_exams_screen.dart';
import 'my_questions_screen.dart';
import 'question_form_screen.dart';

String _kindLabel(String kind) => ReportKind.values.asNameMap()[kind]?.label ?? kind;

/// The reviewing teacher's page: sign in with a private code, then go
/// through the questions of their subject one at a time.
class ReviewerScreen extends StatefulWidget {
  const ReviewerScreen({super.key});
  @override
  State<ReviewerScreen> createState() => _ReviewerScreenState();
}

class _ReviewerScreenState extends State<ReviewerScreen> {
  final _code = TextEditingController(text: Store.instance.reviewerCode);
  bool _busy = false;
  String? _error;
  ReviewerSession? _session;
  List<PracticeItem> _items = const [];

  @override
  void initState() {
    super.initState();
    if (_code.text.isNotEmpty) _signIn();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final code = _code.text.trim();
    if (code.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final session = await ReviewService.signIn(code, _kindLabel);
      final catalog = await loadCatalog();
      final items = <PracticeItem>[
        for (final id in session.subjects)
          if (catalog.subject(id) case final s?) ...await loadSubjectItems(s, withExempt: true),
      ];
      await Store.instance.setReviewerCode(code);
      if (!mounted) return;
      setState(() {
        _session = session;
        _items = reviewOrder(items, session);
      });
    } on ReviewError catch (e) {
      if (e.signedOut) await Store.instance.setReviewerCode('');
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذّر تحميل الأسئلة. تأكد من الإنترنت وحاول مجدداً');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    await Store.instance.setReviewerCode('');
    if (!mounted) return;
    setState(() {
      _session = null;
      _code.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    return Scaffold(
      appBar: AppBar(
        title: const Text('مراجعة الأسئلة'),
        actions: [
          if (session != null) IconButton(tooltip: 'خروج', icon: const Icon(Icons.logout), onPressed: _signOut),
        ],
      ),
      body: session != null
          ? ReviewDesk(session: session, items: _items, code: Store.instance.reviewerCode)
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 24),
                Icon(Icons.verified_outlined, size: 64, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 16),
                const Text('أدخل رمز المراجعة الخاص بك', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                TextField(
                  controller: _code,
                  enabled: !_busy,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                  textCapitalization: TextCapitalization.characters,
                  autocorrect: false,
                  onSubmitted: (_) => _signIn(),
                  style: const TextStyle(fontSize: 22, letterSpacing: 2),
                  decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'XXXXX-XXXXX'),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  style: FilledButton.styleFrom(padding: const EdgeInsets.all(14)),
                  onPressed: _busy ? null : _signIn,
                  child: Text(_busy ? 'جارٍ تحميل أسئلة مبحثك...' : 'دخول'),
                ),
              ],
            ),
    );
  }
}

Map<String, List<String>> unitNames(List<PracticeItem> items) {
  final counts = <String, Map<String, int>>{};
  for (final i in items) {
    if (i.question.unit case final u?) {
      counts.putIfAbsent(i.exam.subjectId, () => {}).update(u, (n) => n + 1, ifAbsent: () => 1);
    }
  }
  return counts.map((s, units) => MapEntry(s, units.keys.toList()..sort((a, b) => units[b]!.compareTo(units[a]!))));
}

/// Questions students reported come first, then ministry papers, newest first.
/// Teachers do not review what they wrote, unless a student reported it.
List<PracticeItem> reviewOrder(List<PracticeItem> items, ReviewerSession session) {
  final written = session.written;
  int reports(PracticeItem i) => session.reports[reviewKey(i.exam.id, i.question.id)]?.length ?? 0;
  final order = [
    for (var i = 0; i < items.length; i++)
      if (reports(items[i]) > 0 || !written.contains(reviewKey(items[i].exam.id, items[i].question.id))) (i, items[i]),
  ];
  order.sort((a, b) {
    final (ia, x) = a;
    final (ib, y) = b;
    for (final c in [
      reports(y).compareTo(reports(x)),
      (x.exam.isFinal ? 0 : 1).compareTo(y.exam.isFinal ? 0 : 1),
      y.exam.year.compareTo(x.exam.year),
    ]) {
      if (c != 0) return c;
    }
    return ia.compareTo(ib);
  });
  return [for (final (_, item) in order) item];
}

class ReviewDesk extends StatefulWidget {
  final ReviewerSession session;
  final List<PracticeItem> items;
  final String code;
  const ReviewDesk({super.key, required this.session, required this.items, required this.code});
  @override
  State<ReviewDesk> createState() => _ReviewDeskState();
}

class _ReviewDeskState extends State<ReviewDesk> {
  final _note = TextEditingController();
  late final Map<String, String> _versions = {for (final i in widget.items) _key(i): questionVersion(i.question)};
  bool _showDone = false;
  String? _subject;
  int _pos = 0;
  bool _writing = false, _sending = false;

  ReviewerSession get _s => widget.session;
  String _key(PracticeItem i) => reviewKey(i.exam.id, i.question.id);
  bool _isDone(PracticeItem i) =>
      _s.reviews[_key(i)]?.version == _versions[_key(i)] || _s.correcting.contains(_key(i));

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _go(int pos) => setState(() {
    _pos = pos;
    _writing = false;
    _note.clear();
  });

  /// Floats above the verdict buttons, so the next question can be marked at once.
  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 120),
        duration: const Duration(seconds: 2),
      ),
    );

  Future<void> _submit(PracticeItem item, bool ok) async {
    setState(() => _sending = true);
    try {
      final review = await ReviewService.submit(
        widget.code,
        item.exam.id,
        item.question,
        ok: ok,
        note: ok ? '' : _note.text.trim(),
      );
      _s.reviews[_key(item)] = review;
      if (!mounted) return;
      _say(ok ? 'سُجّل اعتمادك للحل' : 'وصلت ملاحظتك، شكراً لك');
      // The question leaves the waiting list, so the same position is the next one.
      _go(_pos);
    } on ReviewError catch (e) {
      if (mounted) _say(e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _correct(PracticeItem item) async {
    final sent = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => QuestionFormScreen(session: _s, code: widget.code, units: _units, corrects: item),
      ),
    );
    if (sent != true || !mounted) return;
    setState(() => _sending = true);
    try {
      _s.questions = await ReviewService.myQuestions(widget.code);
      if (mounted) _go(_pos);
    } on ReviewError {
      // The correction did arrive; the list catches up at the next sign-in.
    } finally {
      if (mounted) {
        _say('وصل تصحيحك، شكراً لك. سيظهر للطلاب بعد نشره.');
        setState(() => _sending = false);
      }
    }
  }

  Future<void> _setConsent(bool consent) async {
    try {
      await ReviewService.setConsent(widget.code, consent);
      if (mounted) setState(() => _s.consent = consent);
    } on ReviewError catch (e) {
      if (mounted) _say(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mine = [
      for (final i in widget.items)
        if (_subject == null || i.exam.subjectId == _subject) i,
    ];
    final done = [
      for (final i in mine)
        if (_isDone(i)) i,
    ];
    final waiting = [
      for (final i in mine)
        if (!_isDone(i)) i,
    ];
    final list = _showDone ? done : waiting;
    final item = list.isEmpty ? null : list[_pos.clamp(0, list.length - 1)];
    return Column(
      children: [
        Expanded(child: _page(theme, mine.length, done.length, waiting.length, item)),
        if (item != null) _actions(theme, item, list.length),
      ],
    );
  }

  Widget _page(ThemeData theme, int total, int done, int waiting, PracticeItem? item) => ListView(
    // A new question starts at the top.
    key: ValueKey('$_showDone$_subject${item == null ? '' : _key(item)}'),
    padding: const EdgeInsets.all(16),
    children: [
      Text('أهلاً ${_s.name}', style: theme.textTheme.titleLarge),
      Text('راجعت $done من ${questionsCount(total)}'),
      const SizedBox(height: 8),
      LinearProgressIndicator(value: total == 0 ? 0 : done / total, minHeight: 6),
      const SizedBox(height: 12),
      // The request stays on top until the teacher agrees.
      if (!_s.consent) ...[_consentCard(theme), const SizedBox(height: 12)],
      _myQuestions(theme),
      const SizedBox(height: 8),
      Card(
        child: ListTile(
          leading: const Icon(Icons.assignment_ind_outlined),
          title: const Text('اختبارات لطلابك'),
          subtitle: const Text('كوّن اختباراً وأرسل رابطه، فيحلّ كل طلابك الأسئلة نفسها'),
          trailing: const Icon(Icons.chevron_left),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => MyExamsScreen(subjects: _s.subjects, code: widget.code)),
          ),
        ),
      ),
      const SizedBox(height: 12),
      SegmentedButton<bool>(
        segments: [
          ButtonSegment(value: false, label: Text('بانتظارك ($waiting)')),
          ButtonSegment(value: true, label: Text('راجعتها ($done)')),
        ],
        selected: {_showDone},
        onSelectionChanged: _sending
            ? null
            : (v) {
                _showDone = v.first;
                _go(0);
              },
      ),
      if (_s.subjects.length > 1) ...[
        const SizedBox(height: 8),
        FutureBuilder<Catalog>(
          future: loadCatalog(),
          builder: (context, snap) => Wrap(
            spacing: 8,
            children: [
              for (final id in [null, ..._s.subjects])
                ChoiceChip(
                  label: Text(id == null ? 'كل المباحث' : snap.data?.subjectLabel(id) ?? id),
                  selected: _subject == id,
                  onSelected: _sending
                      ? null
                      : (_) {
                          _subject = id;
                          _go(0);
                        },
                ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 12),
      if (item == null)
        Padding(
          padding: const EdgeInsets.only(top: 40),
          child: EmptyState(
            _showDone ? Icons.rate_review_outlined : Icons.task_alt,
            _showDone ? 'لم تراجع أسئلة بعد' : 'راجعت كل الأسئلة، شكراً لك',
          ),
        )
      else
        _question(theme, item),
      if (_s.consent) ...[const SizedBox(height: 12), _consentCard(theme)],
    ],
  );

  Widget _myQuestions(ThemeData theme) {
    int count(String status) => _s.questions.where((q) => q.status == status).length;
    final returned = count('returned');
    final counts = [
      if (returned > 0) 'أُعيد إليك للتعديل: $returned',
      if (count('open') case final n when n > 0) 'بانتظار النشر: $n',
      if (count('published') case final n when n > 0) 'منشور: $n',
    ];
    return Card(
      color: returned > 0 ? theme.colorScheme.tertiaryContainer : null,
      child: ListTile(
        leading: const Icon(Icons.post_add),
        title: const Text('أسئلة من عندك'),
        subtitle: Text(counts.isEmpty ? 'اكتب أسئلة لطلاب مبحثك' : counts.join(' · ')),
        trailing: const Icon(Icons.chevron_left),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MyQuestionsScreen(session: _s, code: widget.code, units: _units),
            ),
          );
          if (mounted) setState(() {});
        },
      ),
    );
  }

  /// Unit names in use per subject, those with most questions first.
  late final Map<String, List<String>> _units = unitNames(widget.items);

  Widget _consentCard(ThemeData theme) => Card(
    color: _s.consent ? null : theme.colorScheme.primaryContainer,
    child: SwitchListTile(
      title: const Text('أوافق على عرض اسمي للطلاب'),
      subtitle: Text(
        '${[_s.name, if (_s.school.isNotEmpty) _s.school].join('، ')}\n'
        'يظهر في قائمة المعلمين المراجعين، وتحت الحلول التي تعتمدها والأسئلة التي تكتبها. يمكنك إيقافه في أي وقت.',
      ),
      value: _s.consent,
      onChanged: _setConsent,
    ),
  );

  Widget _question(ThemeData theme, PracticeItem item) {
    final q = item.question;
    final ExamSummary(:title, :year) = item.exam;
    final exam = title.contains('$year') ? title : '$title $year';
    final earlier = _s.reviews[_key(item)];
    final reports = _s.reports[_key(item)] ?? const [];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('$exam · سؤال ${item.index + 1}', style: theme.textTheme.titleSmall),
            if (q.unit != null) Text(q.unit!, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            QuestionBody(q),
            const SizedBox(height: 12),
            SolutionView(q),
            if (reports.isNotEmpty) _notice(Icons.report_outlined, 'أبلغ الطلاب عن خطأ:\n${reports.join('\n')}'),
            if (_s.correcting.contains(_key(item))) _notice(Icons.schedule, 'أرسلت تصحيحاً لهذا السؤال، وهو بانتظار النشر.'),
            if (earlier != null && !_isDone(item))
              _notice(
                Icons.history,
                'عُدّل السؤال بعد مراجعتك${earlier.note.isEmpty ? '.' : '. كانت ملاحظتك: ${earlier.note}'}',
              ),
            if (earlier != null && earlier.version == _versions[_key(item)])
              _notice(
                earlier.ok ? Icons.check_circle_outline : Icons.edit_note,
                earlier.ok ? 'اعتمدت هذا الحل.' : 'طلبت تعديلاً: ${earlier.note}',
              ),
          ],
        ),
      ),
    );
  }

  /// Always in reach below the question, however long it is.
  Widget _actions(ThemeData theme, PracticeItem item, int count) => Material(
    elevation: 8,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_writing) ...[
              FilledButton.icon(
                style: FilledButton.styleFrom(padding: const EdgeInsets.all(14)),
                onPressed: _sending ? null : () => _correct(item),
                icon: const Icon(Icons.edit),
                label: const Text('أصحّح السؤال بنفسي'),
              ),
              const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('أو اكتب ملاحظة لإدارة التطبيق')),
              TextField(
                controller: _note,
                minLines: 2,
                maxLines: 5,
                maxLength: 1000,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'ما الخطأ، وما الصواب؟'),
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _sending || _note.text.trim().isEmpty ? null : () => _submit(item, false),
                      child: Text(_sending ? 'جارٍ الإرسال...' : 'إرسال الملاحظة'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(onPressed: _sending ? null : () => _go(_pos), child: const Text('إلغاء')),
                ],
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        padding: const EdgeInsets.all(14),
                      ),
                      onPressed: _sending ? null : () => _submit(item, true),
                      icon: const Icon(Icons.check),
                      label: const Text('الحل صحيح'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(14)),
                      onPressed: _sending ? null : () => setState(() => _writing = true),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('يحتاج تعديلاً'),
                    ),
                  ),
                ],
              ),
              if (count > 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: _sending ? null : () => _go((_pos.clamp(0, count - 1) - 1 + count) % count),
                      child: const Text('السابق'),
                    ),
                    TextButton(
                      onPressed: _sending ? null : () => _go((_pos.clamp(0, count - 1) + 1) % count),
                      child: Text(_showDone ? 'التالي' : 'تخطَّ الآن'),
                    ),
                  ],
                ),
            ],
          ],
        ),
      ),
    ),
  );

  Widget _notice(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.orange.shade900),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, style: TextStyle(color: Colors.orange.shade900, height: 1.5)),
        ),
      ],
    ),
  );
}

/// The options with the right one marked, then the solution, as a teacher
/// checks them.
class SolutionView extends StatelessWidget {
  final Question question;
  final String label;
  const SolutionView(this.question, {super.key, this.label = 'الحل في التطبيق'});

  @override
  Widget build(BuildContext context) {
    final q = question;
    final theme = Theme.of(context);
    final solution = {if (q.isWritten && q.modelAnswer != null) q.modelAnswer!, ?q.explanation}.join('\n\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var o = 0; o < q.options.length; o++)
          Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: o == q.answer ? Colors.green.withValues(alpha: .12) : null,
              border: Border.all(color: o == q.answer ? Colors.green : theme.colorScheme.outlineVariant),
            ),
            child: Row(
              children: [
                Expanded(
                  child: MathText(
                    q.options[o],
                    plain: (s) => s,
                    plainDirection: textDirectionOf(q.options[o]),
                    textAlign: TextAlign.right,
                  ),
                ),
                if (o == q.answer) const Icon(Icons.check, color: Colors.green),
              ],
            ),
          ),
        if (solution.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: MathText('$label:\n$solution', plain: bidiProse, style: const TextStyle(height: 1.6)),
          ),
      ],
    );
  }
}
