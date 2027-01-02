import 'package:material_ui/material_ui.dart';

import '../custom_exam.dart';
import '../models.dart';
import '../shared_exam.dart';
import '../store.dart';
import '../ui.dart';
import 'bubble_exam_screen.dart';
import 'custom_exam_screen.dart';
import 'shell.dart';
import 'units_screen.dart';

/// A subject's exams, filterable by year and type.
class ExamsScreen extends StatefulWidget {
  final Subject subject;

  /// Gets the exams teachers offer to all students.
  final Future<List<SharedExam>> Function(String subjectId) offered;
  const ExamsScreen({super.key, required this.subject, this.offered = SharedExamService.forAll});
  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  int? _year;
  String? _type;

  /// Null while loading, or when the server could not be reached.
  List<SharedExam>? _offered;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _loadOffered();
  }

  Future<void> _loadOffered() async {
    if (_failed) setState(() => _failed = false);
    try {
      final exams = await widget.offered(widget.subject.id);
      if (mounted) setState(() => _offered = exams);
    } catch (_) {
      // The rest of the subject does not need the internet.
      if (mounted) setState(() => _failed = true);
    }
  }

  /// Exams for all students of this branch and region, newest first. Without
  /// the server, those the student opened before.
  List<CustomExam> _forAll() {
    final store = Store.instance;
    return switch (_offered) {
      final exams? => [
        for (final e in exams)
          if (e.audience.includes(branch: store.branch, region: store.region)) e.toCustom(),
      ],
      null => [
        for (final c in store.customExams)
          if (c.subjectId == widget.subject.id && c.summary.isForAll) c,
      ],
    };
  }

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: Store.instance, builder: (context, _) => _screen(context));

  /// On the device, so it opens without internet and its results stay in the
  /// student's record even if the teacher deletes it.
  Future<void> _keep(CustomExam? exam) async {
    if (exam != null) await Store.instance.addCustomExam(exam);
  }

  Future<void> _remove(ExamSummary exam) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('حذف الاختبار؟'),
        content: const Text('يُحذف الاختبار ونتائجه من سجلك، وتبقى أخطاؤك في دفتر الأخطاء.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('رجوع')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('حذف')),
        ],
      ),
    );
    if (ok == true) await Store.instance.removeCustomExam(exam.id);
  }

  Widget _screen(BuildContext context) {
    final own = [
      for (final c in Store.instance.customExams)
        if (c.subjectId == widget.subject.id && !c.summary.isForAll) c.summary,
    ];
    final showOwn = _type == CustomExam.type && own.isNotEmpty;
    final forAll = {for (final c in _forAll()) c.id: c};
    final all = [...widget.subject.exams, for (final c in forAll.values) c.summary];
    const order = {'teachers': 1, 'practice': 2};
    final years = {for (final e in all) e.year}.toList()..sort((a, b) => b.compareTo(a));
    final type = _type == CustomExam.type ? null : _type;
    final exams = showOwn
        ? own
        : (all.where((e) => (_year == null || e.year == _year) && (type == null || e.section == type)).toList()
            // Below the real papers come what teachers made, then practice sets.
            ..sort((a, b) {
              final section = (order[a.section] ?? 0) - (order[b.section] ?? 0);
              if (section != 0) return section;
              if (a.isForAll && b.isForAll) return forAll[b.id]!.created.compareTo(forAll[a.id]!.created);
              return a.isForAll != b.isForAll ? (a.isForAll ? -1 : 1) : b.year.compareTo(a.year);
            }));

    if (widget.subject.exams.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.subject.name)),
        body: const EmptyState(Icons.hourglass_empty, 'لم تُضف نماذج لهذه المادة بعد. تابعنا قريباً'),
      );
    }
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.subject.name),
          bottom: TabBar(
            labelColor: onPrimary,
            unselectedLabelColor: onPrimary.withValues(alpha: .7),
            indicatorColor: onPrimary,
            tabs: const [
              Tab(icon: Icon(Icons.description_outlined), text: 'النماذج'),
              Tab(icon: Icon(Icons.insights), text: 'الوحدات والتدريب'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => buildCustomExam(context, subject: widget.subject),
          icon: const Icon(Icons.tune),
          label: const Text('كوّن اختبارك'),
        ),
        body: TabBarView(
          children: [
            Column(
              children: [
                BubbleExamCard(subject: widget.subject),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      for (final t in [
                        (null, 'الكل'),
                        ('trial', 'تجريبي'),
                        ('final', 'وزاري'),
                        ('teachers', 'من المعلمين'),
                        if (all.any((e) => e.isPractice)) ('practice', 'تدريبي'),
                        if (own.isNotEmpty) (CustomExam.type, 'اختباراتي'),
                      ])
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                            label: Text(t.$2),
                            selected: (showOwn ? _type : type) == t.$1,
                            onSelected: (_) => setState(() => _type = t.$1),
                          ),
                        ),
                      const SizedBox(width: 8),
                      if (!showOwn) DropdownButton<int?>(
                        value: _year,
                        hint: const Text('كل السنوات'),
                        underline: const SizedBox(),
                        items: [
                          const DropdownMenuItem(value: null, child: Text('كل السنوات')),
                          for (final y in years) DropdownMenuItem(value: y, child: Text('$y')),
                        ],
                        onChanged: (v) => setState(() => _year = v),
                      ),
                    ],
                  ),
                ),
                if (type == 'teachers' && _failed)
                  ListTile(
                    leading: const Icon(Icons.wifi_off),
                    title: const Text('تعذّر تحميل اختبارات المعلمين الجديدة'),
                    trailing: TextButton(onPressed: _loadOffered, child: const Text('إعادة')),
                  ),
                Expanded(
                  child: exams.isEmpty
                        ? type == 'teachers' && _year == null
                          ? _offered == null && !_failed
                            ? const Center(child: CircularProgressIndicator())
                            : const EmptyState(Icons.assignment_ind_outlined, 'لا توجد اختبارات من المعلمين لفرعك في هذه المادة بعد')
                          : const EmptyState(Icons.filter_alt_off, 'لا توجد نماذج بهذه الفلاتر')
                        : ListView.separated(
                            // Room for the button below.
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                            itemCount: exams.length + 1,
                            separatorBuilder: (_, i) => SizedBox(height: i == 0 ? 0 : 8),
                            itemBuilder: (context, i) {
                              if (i == 0) return RegionNotes(widget.subject.id);
                              final e = exams[i - 1];
                              final fav = Store.instance.isFavorite(e.id);
                              return ExamTile(
                                exam: e,
                                created: forAll[e.id]?.created,
                                onTap: () async {
                                  await _keep(forAll[e.id]);
                                  if (context.mounted) openExam(context, e);
                                },
                                trailing: e.isCustom && !e.isForAll ? IconButton(
                                  tooltip: 'حذف الاختبار',
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _remove(e),
                                ) : IconButton(
                                  tooltip: fav ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
                                  icon: Icon(
                                    fav ? Icons.star : Icons.star_border,
                                    color: fav ? Colors.amber : null,
                                  ),
                                  onPressed: () async {
                                    await _keep(forAll[e.id]);
                                    await Store.instance.toggleFavorite(e.id);
                                  },
                                ),
                              );
                            },
                          ),
                ),
              ],
            ),
            UnitsView(subject: widget.subject),
          ],
        ),
      ),
    );
  }
}
