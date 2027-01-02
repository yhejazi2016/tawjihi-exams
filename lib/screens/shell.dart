import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../lab.dart';
import '../mindmap.dart';
import '../models.dart';
import '../store.dart';
import '../tutor_service.dart';
import '../ui.dart';
import 'about_screen.dart';
import 'backup_screen.dart';
import 'branch_screen.dart';
import 'custom_exam_screen.dart';
import 'daily_goal_card.dart';
import 'exam_detail_screen.dart';
import 'exams_screen.dart';
import 'notebook_screen.dart';
import 'lab_screen.dart';
import 'mindmap_screen.dart';
import 'books_screen.dart';
import 'result_screen.dart';
import 'reviewers_screen.dart';
import 'teacher_exam_screen.dart';
import 'tutor_screen.dart';

void openExam(BuildContext context, ExamSummary exam) => Navigator.push(
    context, MaterialPageRoute(builder: (_) => ExamDetailScreen(summary: exam)));

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

enum _Tab {
  home('مُرشِد'),
  tutor('المعلم الذكي'),
  mistakes('دفتر الأخطاء'),
  favorites('المفضلة'),
  history('سجل محاولاتي');

  final String title;
  const _Tab(this.title);
}

class _ShellState extends State<Shell> {
  _Tab _selected = _Tab.home;

  // The admin may have hidden the tutor, or brought it back, in the meantime.
  late final _lifecycle = AppLifecycleListener(onResume: TutorService.refreshAvailable);

  @override
  void initState() {
    super.initState();
    _lifecycle;
    // The app was opened from a teacher's link. A student who is new here has
    // chosen their branch by now.
    if (TeacherExamScreen.fromLink case final code?) {
      TeacherExamScreen.fromLink = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => TeacherExamScreen(code: code)));
      });
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([Store.instance, TutorService.available]),
      builder: (context, _) => _scaffold(Store.instance.notebook().length),
    );
  }

  Widget _scaffold(int mistakes) {
    final tabs = [for (final t in _Tab.values) if (t != _Tab.tutor || TutorService.available.value) t];
    final tab = tabs.contains(_selected) ? _selected : _Tab.home;
    return Scaffold(
      appBar: AppBar(title: Text(tab.title), actions: [
        IconButton(
          tooltip: 'المعلمون المراجعون',
          icon: const Icon(Icons.verified_outlined),
          onPressed: () => openReviewers(context),
        ),
        IconButton(
          tooltip: 'عن التطبيق',
          icon: const Icon(Icons.info_outline),
          onPressed: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const AboutScreen())),
        ),
      ]),
      body: ListenableBuilder(
        listenable: Store.instance,
        builder: (context, _) => Loader<Catalog>(
          future: loadCatalog(),
          onRetry: () => setState(() => loadCatalog(refresh: true)),
          builder: (catalog) {
            backfillStats(catalog);
            return RefreshIndicator(
            onRefresh: () async {
              setState(() => loadCatalog(refresh: true));
              unawaited(TutorService.refreshAvailable());
              await loadCatalog();
            },
            child: switch (tab) {
              _Tab.home => _Home(catalog),
              _Tab.tutor => _Tutor(catalog),
              _Tab.mistakes => NotebookView(catalog),
              _Tab.favorites => _Favorites(catalog),
              _Tab.history => _History(catalog),
            },
          );
          },
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabs.indexOf(tab),
        onDestinationSelected: (i) => setState(() => _selected = tabs[i]),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
          if (tabs.contains(_Tab.tutor))
            const NavigationDestination(icon: Icon(Icons.school_outlined), selectedIcon: Icon(Icons.school), label: 'المعلم'),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: mistakes > 0,
              label: Text('$mistakes'),
              child: const Icon(Icons.error_outline),
            ),
            selectedIcon: const Icon(Icons.error),
            label: 'أخطائي',
          ),
          const NavigationDestination(icon: Icon(Icons.star_border), selectedIcon: Icon(Icons.star), label: 'المفضلة'),
          const NavigationDestination(icon: Icon(Icons.history), label: 'سجلي'),
        ],
      ),
    );
  }
}

class _Home extends StatelessWidget {
  final Catalog catalog;
  const _Home(this.catalog);

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    final branch = catalog.branches.where((b) => b.id == store.branch).firstOrNull;
    final subjects = store.subjectsOf(catalog);
    final recent = [
      for (final id in store.recentExamIds.take(5))
        ?findExam(catalog, id),
    ];
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Students who chose their branch before the regions existed.
        if (store.usesRegions && store.region == null) ...[
          const Card(child: Padding(padding: EdgeInsets.all(16), child: RegionChoice())),
          const SizedBox(height: 12),
        ],
        const DailyGoalCard(),
        const SizedBox(height: 12),
        Card(
          color: theme.colorScheme.primaryContainer,
          child: ListTile(
            leading: const Icon(Icons.science_outlined, size: 36),
            title: const Text('المختبر'),
            subtitle: Text(subjects.any((s) => experimentsOf(s.id).isNotEmpty)
                ? 'جرّب بنفسك، ثم حلّ ما جاء عن التجربة في الامتحانات السابقة'
                : 'تجارب موادّك قريباً'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LabScreen(subjects: subjects))),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.tune),
            title: const Text('كوّن اختبارك'),
            subtitle: const Text('اختر المادة والوحدات وعدد الأسئلة، وحلّها بمؤقّت وعلامة'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => buildCustomExam(context, subjects: subjects),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.assignment_ind_outlined),
            title: const Text('اختبار من معلمك'),
            subtitle: const Text('افتحه بالرمز الذي أرسله إليك معلمك'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TeacherExamScreen())),
          ),
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('موادّ الفرع ${branch?.name ?? ''}', style: theme.textTheme.titleLarge),
              if (store.usesRegions && store.region != null)
                Text('${store.region!.label}: ${store.region!.note}', style: theme.textTheme.bodySmall),
            ]),
          ),
          TextButton.icon(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const BranchScreen(changing: true))),
            icon: const Icon(Icons.swap_horiz),
            label: const Text('تغيير'),
          ),
        ]),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: MediaQuery.sizeOf(context).width > 700 ? 4 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.3,
          children: [for (final s in subjects) _SubjectCard(s)],
        ),
        if (!TutorService.available.value) _WithoutTutor(catalog, subjects),
        if (recent.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text('آخر ما حللت', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final e in recent)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ExamTile(
                exam: e,
                subject: catalog.subject(e.subjectId),
                onTap: () => openExam(context, e),
                trailing: _ScoreChip(store.bestFor(e.id)),
              ),
            ),
        ],
      ],
    );
  }
}

/// What the tutor tab holds that works without the tutor: the textbooks and
/// the student's saved concept maps. On the home tab while the tutor is hidden.
class _WithoutTutor extends StatelessWidget {
  final Catalog catalog;
  final List<Subject> subjects;
  const _WithoutTutor(this.catalog, this.subjects);

  @override
  Widget build(BuildContext context) {
    void open(Widget screen) => Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    return Column(children: [
      if (bookDownloads) ...[
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.menu_book),
            title: const Text('الكتب المدرسية'),
            subtitle: const Text('حمّل كتب موادّك'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => open(BooksScreen(catalog: catalog, subjects: subjects)),
          ),
        ),
      ],
      ListenableBuilder(
        listenable: MindMapStore.instance,
        builder: (context, _) => FutureBuilder(
          future: MindMapStore.instance.all(),
          builder: (context, maps) => maps.data?.isNotEmpty != true
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.account_tree_outlined),
                      title: const Text('خرائطي المفاهيمية'),
                      subtitle: const Text('الخرائط التي حفظتها'),
                      trailing: const Icon(Icons.chevron_left),
                      onTap: () => open(MindMapsScreen(catalog: catalog, subjects: subjects)),
                    ),
                  ),
                ),
        ),
      ),
    ]);
  }
}

/// Tutor tab: pick a subject to chat about, or open the textbooks.
class _Tutor extends StatelessWidget {
  final Catalog catalog;
  const _Tutor(this.catalog);

  @override
  Widget build(BuildContext context) {
    final subjects = Store.instance.subjectsOf(catalog);
    final theme = Theme.of(context);
    void chat([Subject? s]) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => TutorScreen(subject: s, subjects: subjects)));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: theme.colorScheme.primaryContainer,
          child: ListTile(
            leading: const Icon(Icons.school, size: 36),
            title: const Text('اسأل المعلم الذكي'),
            subtitle: const Text('يشرح لك دروس المنهاج الفلسطيني ويجيب من الكتب المدرسية'),
            onTap: chat,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.menu_book),
            title: const Text('الكتب المدرسية'),
            subtitle: const Text(bookDownloads ? 'حمّل كتب موادّك' : 'الكتب التي يجيب منها المعلم'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => BooksScreen(catalog: catalog, subjects: subjects))),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.account_tree_outlined),
            title: const Text('الخرائط المفاهيمية'),
            subtitle: const Text('حوّل صورة درس أو ملف شرح إلى خارطة ذهنية أو ملخص ملوّن'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => MindMapsScreen(catalog: catalog, subjects: subjects))),
          ),
        ),
        const SizedBox(height: 16),
        Text('اختر المادة', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        for (final s in subjects)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Color(s.color),
                  child: Icon(subjectIcon(s.icon), color: Colors.white),
                ),
                title: Text(s.name),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => chat(s),
              ),
            ),
          ),
      ],
    );
  }
}

class _SubjectCard extends StatelessWidget {
  final Subject subject;
  const _SubjectCard(this.subject);

  @override
  Widget build(BuildContext context) {
    final color = Color(subject.color);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => ExamsScreen(subject: subject))),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withValues(alpha: .75)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(subjectIcon(subject.icon), color: Colors.white, size: 32),
              const Spacer(),
              Text(subject.name,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              Text(subject.exams.isEmpty ? 'قريباً' : '${subject.exams.length} نموذج',
                  style: const TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreChip extends StatelessWidget {
  final Attempt? attempt;
  const _ScoreChip(this.attempt);

  @override
  Widget build(BuildContext context) {
    final a = attempt;
    if (a == null) return const SizedBox.shrink();
    if (a.pending > 0) return Text('قيّم إجاباتك', style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.bold));
    return Text('${a.percent.round()}%',
        style: TextStyle(color: gradeColor(a.percent), fontWeight: FontWeight.bold, fontSize: 16));
  }
}

class _Favorites extends StatelessWidget {
  final Catalog catalog;
  const _Favorites(this.catalog);

  @override
  Widget build(BuildContext context) {
    final favs = [
      for (final id in Store.instance.favorites)
        ?findExam(catalog, id),
    ];
    if (favs.isEmpty) {
      return ListView(children: const [
        SizedBox(height: 80),
        EmptyState(Icons.star_border, 'اضغط على النجمة بجانب أي نموذج ليظهر هنا'),
      ]);
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: favs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, i) => ExamTile(
        exam: favs[i],
        subject: catalog.subject(favs[i].subjectId),
        onTap: () => openExam(context, favs[i]),
        trailing: IconButton(
          icon: const Icon(Icons.star, color: Colors.amber),
          onPressed: () => Store.instance.toggleFavorite(favs[i].id),
        ),
      ),
    );
  }
}

class _History extends StatelessWidget {
  final Catalog catalog;
  const _History(this.catalog);

  @override
  Widget build(BuildContext context) {
    final attempts = [
      for (final a in Store.instance.attempts)
        if (findExam(catalog, a.examId) != null) a,
    ];
    if (attempts.isEmpty) {
      return ListView(children: const [
        SizedBox(height: 80),
        EmptyState(Icons.history, 'لم تحل أي نموذج بعد. ابدأ من الرئيسية'),
        Padding(padding: EdgeInsets.all(16), child: BackupCard()),
      ]);
    }
    // An attempt still waiting for the student's own marks has no score yet.
    final scores = [for (final a in attempts) if (a.pending == 0) a.percent];
    final avg = scores.isEmpty ? null : scores.reduce((a, b) => a + b) / scores.length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              _Stat('${attempts.length}', 'محاولة'),
              _Stat(avg == null ? '—' : '${avg.round()}%', 'المعدل'),
              _Stat('${{for (final a in attempts) a.examId}.length}', 'نموذج مختلف'),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        const BackupCard(),
        const SizedBox(height: 12),
        for (final a in attempts)
          if (findExam(catalog, a.examId) case final e?)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  title: Text('${catalog.subject(e.subjectId)?.name ?? ''} · ${e.title}'),
                  subtitle: Text('${formatDate(a.finishedAt)} · ${a.correct}/${a.graded} · ${formatDuration(a.seconds)}'),
                  trailing: _ScoreChip(a),
                  onTap: () async {
                    final exam = await fetchExam(e.id);
                    if (!context.mounted) return;
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => ResultScreen(exam: exam, attempt: a)));
                  },
                ),
              ),
            ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String value, label;
  const _Stat(this.value, this.label);
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        Text(label),
      ]);
}
