import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../review_service.dart';
import '../ui.dart';
import 'join_reviewers_screen.dart';
import 'reviewer_screen.dart';

void openReviewers(BuildContext context) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => const ReviewersScreen()));

/// «المعلمون المراجعون»: the teachers who check the solutions, and the way
/// into the reviewers' own page.
class ReviewersScreen extends StatefulWidget {
  const ReviewersScreen({super.key});
  @override
  State<ReviewersScreen> createState() => _ReviewersScreenState();
}

class _ReviewersScreenState extends State<ReviewersScreen> {
  late Future<(List<Reviewer>, Catalog)> _future = _load();

  Future<(List<Reviewer>, Catalog)> _load() async => (await ReviewService.reviewers(), await loadCatalog());

  Future<void> _signIn() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const ReviewerScreen()));
    if (mounted) setState(() => _future = _load());
  }

  Future<void> _join(Catalog catalog) async {
    final sent = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => JoinReviewersScreen(catalog: catalog)),
    );
    if (sent != true || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('وصل طلبك، شكراً لك. إذا قُبل فسنرسل لك الرمز على واتساب.'),
        duration: Duration(seconds: 6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('المعلمون المراجعون')),
      body: Loader<(List<Reviewer>, Catalog)>(
        future: _future,
        onRetry: () => setState(() => _future = _load()),
        builder: (value) {
          final (reviewers, catalog) = value;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'معلمون يراجعون أسئلة مبحثهم وحلولها في التطبيق، ويضيفون أسئلة من عندهم. وتظهر أسماؤهم تحت الأسئلة التي كتبوها والحلول التي اعتمدوها.',
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
              ),
              const SizedBox(height: 16),
              if (reviewers.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: EmptyState(Icons.verified_outlined, 'لم ينضم معلمون بعد. ستظهر أسماؤهم هنا فور بدء المراجعة.'),
                ),
              for (final r in reviewers)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(r.name),
                      subtitle: Text(
                        [
                          {for (final s in r.subjects) catalog.subject(s)?.name ?? s}.join('، '),
                          if (r.school.isNotEmpty) r.school,
                          if (r.reviewed > 0) 'راجع ${questionsCount(r.reviewed)}',
                        ].join('\n'),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                'المراجعة جهد شخصي من المعلمين، ولا تمثّل وزارة التربية والتعليم.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              Text('هل أنت معلم؟', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.login),
                      title: const Text('دخول المعلمين'),
                      subtitle: const Text('بالرمز الخاص الذي وصلك'),
                      trailing: const Icon(Icons.chevron_left),
                      onTap: _signIn,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.person_add_alt),
                      title: const Text('انضم إلى المراجعين'),
                      subtitle: const Text('أرسل طلبك، وإذا قُبل يصلك رمزك على واتساب'),
                      trailing: const Icon(Icons.chevron_left),
                      onTap: () => _join(catalog),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Under a solution: the teacher who wrote the question and those who
/// approved it. Nothing when there are none.
class ReviewedBy extends StatefulWidget {
  final String examId;
  final Question question;
  const ReviewedBy({super.key, required this.examId, required this.question});
  @override
  State<ReviewedBy> createState() => _ReviewedByState();
}

class _ReviewedByState extends State<ReviewedBy> {
  late final _credits = _load();

  Future<List<(IconData, String)>> _load() async {
    final author = await ReviewService.authorOf(widget.examId, widget.question);
    final names = await ReviewService.approvedBy(widget.examId, widget.question);
    return [
      if (author != null) (Icons.edit, 'كتب السؤال: $author'),
      if (names.isNotEmpty) (Icons.verified, 'راجع الحل واعتمده: ${names.join('، ')}'),
    ];
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<(IconData, String)>>(
    future: _credits,
    builder: (context, snap) {
      final credits = snap.data ?? const <(IconData, String)>[];
      if (credits.isEmpty) return const SizedBox.shrink();
      final color = Colors.green.shade800;
      return InkWell(
        onTap: () => openReviewers(context),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            spacing: 6,
            children: [
              for (final (icon, text) in credits)
                Row(
                  children: [
                    Icon(icon, size: 20, color: color),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
            ],
          ),
        ),
      );
    },
  );
}
