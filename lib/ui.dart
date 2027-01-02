import 'package:material_ui/material_ui.dart';

import 'custom_exam.dart';
import 'data_service.dart';
import 'math_text.dart';
import 'models.dart';
import 'store.dart';

final data = DataService();

/// The catalogue is loaded once and shared by every screen.
Future<Catalog>? _catalog;
Future<Catalog> loadCatalog({bool refresh = false}) {
  if (refresh || _catalog == null) {
    // Exempt topics come first, so no list is built without them.
    _catalog = (data.catalog(), data.exemptions(), data.bookUnits()).wait.then((r) {
      final (c, exemptions, bookUnits) = r;
      Store.instance.bookUnits = bookUnits;
      Store.instance.setExemptions(exemptions);
      Store.instance.setPublished({for (final s in c.subjects) for (final e in s.exams) e.id});
      return c;
    });
  }
  return _catalog!;
}

const _icons = <String, IconData>{
  'calculate': Icons.calculate,
  'bolt': Icons.bolt,
  'science': Icons.science,
  'eco': Icons.eco,
  'menu_book': Icons.menu_book,
  'translate': Icons.translate,
  'mosque': Icons.mosque,
  'church': Icons.church,
  'history_edu': Icons.history_edu,
  'public': Icons.public,
  'lightbulb': Icons.lightbulb,
  'computer': Icons.computer,
};

IconData subjectIcon(String name) => _icons[name] ?? Icons.book;

String formatDuration(int seconds) {
  final m = seconds ~/ 60, s = seconds % 60;
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

String formatDate(DateTime d) => '${d.year}/${d.month}/${d.day}';

Color gradeColor(double percent) => percent >= 80
    ? Colors.green.shade700
    : percent >= 50
        ? Colors.orange.shade800
        : Colors.red.shade700;

/// Loading / error wrapper for a future.
class Loader<T> extends StatelessWidget {
  final Future<T> future;
  final Widget Function(T value) builder;
  final VoidCallback? onRetry;
  const Loader({super.key, required this.future, required this.builder, this.onRetry});

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
        future: future,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.wifi_off, size: 48),
                const SizedBox(height: 8),
                const Text('تعذّر تحميل البيانات'),
                if (onRetry != null)
                  TextButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
              ]),
            );
          }
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          return builder(snap.data as T);
        },
      );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  const EmptyState(this.icon, this.text, {super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
          ]),
        ),
      );
}

/// One exam row, used in lists, favourites and the recent strip.
class ExamTile extends StatelessWidget {
  final ExamSummary exam;
  final Subject? subject;
  final VoidCallback onTap;
  final Widget? trailing;

  /// When a teacher's exam that is not on the device yet was made.
  final DateTime? created;
  const ExamTile({super.key, required this.exam, this.subject, required this.onTap, this.trailing, this.created});

  @override
  Widget build(BuildContext context) {
    final color = exam.isCustom
        ? Colors.indigo
        : exam.isFinal
            ? Colors.red.shade700
            : Colors.teal.shade700;
    final created = this.created ?? Store.instance.customExam(exam.id)?.created;
    final when = exam.isCustom ? (created == null ? '' : ' · ${formatDate(created)}') : ' · ${exam.year} ${exam.session}';
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: .12),
          child: exam.isCustom
              ? Icon(exam.isFromTeacher || exam.isForAll ? Icons.assignment_ind_outlined : Icons.tune, color: color)
              : Text('${exam.year % 100}', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ),
        title: Text(subject == null ? exam.title : '${subject!.name} · ${exam.title}'),
        subtitle: Text([
          '${exam.label}$when · ${exam.count} سؤال · ${exam.duration} دقيقة',
          if (Store.instance.isExtraExam(exam)) ExemptMark.extraLabel,
        ].join('\n')),
        trailing: trailing,
      ),
    );
  }
}

final _arabic = RegExp(r'[\u0600-\u06FF]');

/// Answers such as "−1" or "eˣ + C" contain no Arabic letters and read
/// wrongly right-to-left, so they are laid out left-to-right.
TextDirection textDirectionOf(String text) =>
    _arabic.hasMatch(text) ? TextDirection.rtl : TextDirection.ltr;

final _ltrRun = RegExp(r'[^\u0600-\u06FF\s][^\u0600-\u06FF]*[^\u0600-\u06FF\s]|[^\u0600-\u06FF\s]');

/// Keeps formulas such as "f′(1) = 3 − 2 = 1" in their written order when
/// they sit inside an Arabic sentence, by isolating each non-Arabic run
/// as left-to-right text (Unicode LRE … PDF).
String bidi(String text) =>
    text.replaceAllMapped(_ltrRun, (m) => '\u202A${m[0]}\u202C');

/// A name that is all English, such as "Only a game?", keeps its last mark in
/// place on an Arabic page. Any other name is left as it is.
String unitText(String text) => _arabic.hasMatch(text) ? text : '\u202A$text\u202C';

/// Exams already fetched in this session, shared by practice screens.
final _exams = <String, Future<Exam>>{};
Future<Exam> loadExam(String id) => _exams.putIfAbsent(
    id,
    () => data.exam(id).then((exam) async {
          await Store.instance.syncUnits(exam);
          return exam;
        }).catchError((Object e, StackTrace st) {
          _exams.remove(id); // try again next time
          Error.throwWithStackTrace(e, st);
        }));

/// An exam from the catalog, or one the student put together.
ExamSummary? findExam(Catalog catalog, String id) =>
    catalog.exam(id) ?? Store.instance.customExam(id)?.summary;

/// The questions of an exam found with [findExam].
Future<Exam> fetchExam(String id) async {
  final custom = Store.instance.customExam(id);
  return custom == null ? data.exam(id) : loadCustomExam(custom);
}

/// The questions of an exam put together from the bank.
Future<Exam> loadCustomExam(CustomExam custom) async {
  var items = await loadItems(await loadCatalog(), custom.keys);
  if (items.length < custom.keys.length) {
    // A teacher's exam may hold questions published since the app was opened.
    for (final k in custom.keys) {
      _exams.remove(k.split('#').first);
    }
    items = await loadItems(await loadCatalog(refresh: true), custom.keys);
  }
  return custom.build(items);
}

/// Asks the student which subject they mean; null if they close the sheet.
Future<Subject?> pickSubject(BuildContext context, String title, List<Subject> subjects) =>
    showModalBottomSheet<Subject>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          for (final s in subjects)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: Color(s.color),
                child: Icon(subjectIcon(s.icon), color: Colors.white),
              ),
              title: Text(s.name),
              onTap: () => Navigator.pop(context, s),
            ),
        ]),
      ),
    );

/// Builds the question record from attempts made before it existed,
/// so the notebook and mastery map start with the student's history.
Future<void> backfillStats(Catalog catalog) async {
  final store = Store.instance;
  if (!store.needsBackfill) return;
  store.needsBackfill = false;
  for (final a in store.attempts.reversed.toList()) {
    if (catalog.exam(a.examId) == null) continue;
    try {
      await store.recordExam(await loadExam(a.examId), a.answers);
    } catch (_) {
      // Offline or removed: that attempt is simply not counted.
    }
  }
}

/// Every question of a subject, from all its exams, newest exam first.
/// Leaves out those the student is exempt from, unless [withExempt].
Future<List<PracticeItem>> loadSubjectItems(Subject subject, {bool withExempt = false}) async {
  final summaries = [...subject.exams]..sort((a, b) => b.year.compareTo(a.year));
  final exams = await Future.wait([for (final s in summaries) loadExam(s.id)]);
  return [
    for (var k = 0; k < exams.length; k++)
      for (var i = 0; i < exams[k].questions.length; i++)
        if (withExempt || !Store.instance.isExempt(questionKey(summaries[k].id, i)))
          PracticeItem(summaries[k], i, exams[k].questions[i]),
  ];
}

/// The questions behind a list of [questionKey]s, in the same order.
/// Keys whose exam is no longer published are skipped.
Future<List<PracticeItem>> loadItems(Catalog catalog, List<String> keys) async {
  final ids = {for (final k in keys) k.split('#').first};
  final exams = <String, Exam>{};
  await Future.wait([
    for (final id in ids)
      if (catalog.exam(id) != null) loadExam(id).then((e) => exams[id] = e),
  ]);
  final items = <PracticeItem>[];
  for (final k in keys) {
    final parts = k.split('#');
    final exam = exams[parts.first];
    final i = int.tryParse(parts.last) ?? -1;
    if (exam == null || i < 0 || i >= exam.questions.length) continue;
    items.add(PracticeItem(catalog.exam(exam.id)!, i, exam.questions[i]));
  }
  return items;
}

/// Marks a question the student is not examined in, or one that is extra;
/// empty for the others.
class ExemptMark extends StatelessWidget {
  final String questionKey;
  const ExemptMark(this.questionKey, {super.key});

  static const label = 'غير مطلوب لطلاب غزة';
  static const extraLabel = 'إضافي، من أوراق العمل فقط';

  @override
  Widget build(BuildContext context) {
    final exempt = Store.instance.isExempt(questionKey);
    if (!exempt && !Store.instance.isExtra(questionKey)) return const SizedBox.shrink();
    final color = Colors.brown.shade700;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.amber.withValues(alpha: .18),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.amber.shade800),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(exempt ? Icons.event_busy : Icons.add_circle_outline, size: 16, color: color),
          const SizedBox(width: 6),
          Flexible(child: Text(exempt ? label : extraLabel, style: TextStyle(color: color, fontWeight: FontWeight.bold))),
        ]),
      ),
    );
  }
}

/// Advice for Gaza students of a subject; empty when there is none.
class RegionNotes extends StatelessWidget {
  final String subjectId;
  const RegionNotes(this.subjectId, {super.key});

  @override
  Widget build(BuildContext context) => Column(children: [
    for (final text in Store.instance.regionNotes(subjectId))
      Card(
        margin: const EdgeInsets.only(bottom: 8),
        color: Colors.amber.shade50,
        child: ListTile(
          leading: Icon(Icons.lightbulb_outline, color: Colors.brown.shade700),
          title: const Text('لطلاب غزة'),
          subtitle: Text(bidi(text)),
        ),
      ),
  ]);
}

/// Chooses between the units of the book, or of the Gaza packet, and skills.
class UnitOrder extends StatelessWidget {
  final bool byBook, gaza;
  final ValueChanged<bool> onChanged;
  const UnitOrder({super.key, required this.byBook, required this.gaza, required this.onChanged});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: SegmentedButton<bool>(
      segments: [
        ButtonSegment(value: true, label: Text(gaza ? 'حسب الرزمة' : 'حسب الكتاب')),
        const ButtonSegment(value: false, label: Text('حسب المهارة')),
      ],
      selected: {byBook},
      showSelectedIcon: false,
      onSelectionChanged: (s) => onChanged(s.single),
    ),
  );
}

/// A question's text and figure, shared by the exam and practice screens.
class QuestionBody extends StatelessWidget {
  final Question question;
  const QuestionBody(this.question, {super.key});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MathText(question.text, style: Theme.of(context).textTheme.titleLarge?.copyWith(height: 1.6)),
          if (question.image != null) ...[
            const SizedBox(height: 12),
            QuestionImage(question.image!),
          ],
        ],
      );
}

/// A question's figure. Figures come from the network even though the
/// question itself may come from the bundled copy, so a failed download says
/// so and offers a retry instead of leaving a question about a missing picture.
class QuestionImage extends StatefulWidget {
  final String url;
  const QuestionImage(this.url, {super.key});
  @override
  State<QuestionImage> createState() => _QuestionImageState();
}

class _QuestionImageState extends State<QuestionImage> {
  int _attempt = 0;

  @override
  Widget build(BuildContext context) => Image.network(
        widget.url,
        // A new key makes Flutter download the picture again.
        key: ValueKey((widget.url, _attempt)),
        semanticLabel: 'صورة السؤال',
        loadingBuilder: (_, child, progress) => progress == null
            ? child
            : const SizedBox(height: 160, child: Center(child: CircularProgressIndicator())),
        errorBuilder: (context, _, _) {
          final scheme = Theme.of(context).colorScheme;
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.image_not_supported_outlined, size: 32, color: scheme.onSurfaceVariant),
              const SizedBox(height: 8),
              const Text(
                'لهذا السؤال صورة لم تُحمَّل. تأكّد من اتصالك بالإنترنت ثم أعد المحاولة.',
                textAlign: TextAlign.center,
              ),
              TextButton.icon(
                onPressed: () => setState(() => _attempt++),
                icon: const Icon(Icons.refresh),
                label: const Text('إعادة المحاولة'),
              ),
            ]),
          );
        },
      );
}

final _proseRun = RegExp(r'[^\u0600-\u06FF\s][^\u0600-\u06FF\n]*[^\u0600-\u06FF\s]|[^\u0600-\u06FF\s]');
// Greek letters and signs alone, as in جا(π ÷ ٦), belong to an Arabic formula.
final _hasLatin = RegExp('[A-Za-z0-9]');
const _edgePunct = ' ().,،؛:!?؟«»"\'-';

/// Like [bidi], for longer prose such as the tutor's replies: punctuation
/// and brackets at the edges of a formula stay with the Arabic sentence, so
/// "(أ)." and "(ص 12)" keep their right-to-left shape.
String bidiProse(String text) => text.replaceAllMapped(_proseRun, (m) {
      var s = m[0]!;
      var start = 0, end = s.length;
      int count(String c, int a, int b) => s.substring(a, b).split(c).length - 1;
      while (start < end && _edgePunct.contains(s[start]) &&
          !(s[start] == '(' && count('(', start, end) <= count(')', start, end))) {
        start++;
      }
      while (end > start && _edgePunct.contains(s[end - 1]) &&
          !(s[end - 1] == ')' && count(')', start, end) <= count('(', start, end))) {
        end--;
      }
      final core = s.substring(start, end);
      if (!_hasLatin.hasMatch(core)) return s;
      return '${s.substring(0, start)}\u202A$core\u202C${s.substring(end)}';
    });
