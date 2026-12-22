import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models.dart';
import '../review_service.dart';
import '../ui.dart';
import 'about_screen.dart';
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

  Future<void> _join() async {
    final uri = Uri.https('wa.me', developerWhatsApp.substring(1), {
      'text': 'السلام عليكم، أنا معلم/ة وأرغب في مراجعة أسئلة مبحثي في تطبيق مُرشِد.\nالاسم:\nالمبحث:\nالمدرسة:',
    });
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) => false);
    if (ok || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('تعذّر فتح واتساب. راسلنا على $developerEmail')));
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
                'معلمون يراجعون أسئلة مبحثهم وحلولها في التطبيق. وعندما يعتمد أحدهم حلاً يظهر اسمه تحت السؤال.',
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
                      leading: const Icon(Icons.chat_outlined),
                      title: const Text('انضم إلى المراجعين'),
                      subtitle: const Text('راسلنا عبر واتساب لتحصل على رمز'),
                      trailing: const Icon(Icons.chevron_left),
                      onTap: _join,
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

/// Under a solution that teachers approved: their names. Nothing otherwise.
class ReviewedBy extends StatefulWidget {
  final String examId;
  final Question question;
  const ReviewedBy({super.key, required this.examId, required this.question});
  @override
  State<ReviewedBy> createState() => _ReviewedByState();
}

class _ReviewedByState extends State<ReviewedBy> {
  late final _names = ReviewService.approvedBy(widget.examId, widget.question);

  @override
  Widget build(BuildContext context) => FutureBuilder<List<String>>(
    future: _names,
    builder: (context, snap) {
      final names = snap.data ?? const <String>[];
      if (names.isEmpty) return const SizedBox.shrink();
      final color = Colors.green.shade800;
      return InkWell(
        onTap: () => openReviewers(context),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(Icons.verified, size: 20, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'راجع الحل واعتمده: ${names.join('، ')}',
                  style: TextStyle(color: color, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
