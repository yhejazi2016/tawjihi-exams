import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models.dart';
import '../tutor_service.dart';
import '../ui.dart';
import 'tutor_screen.dart';

/// The Google Play build leaves out the download of the full ministry books
/// until there is permission to distribute them. CI sets it with
/// --dart-define=PLAY_STORE=true.
const bookDownloads = !bool.fromEnvironment('PLAY_STORE');

/// Official textbooks: download the PDF, or ask the tutor about the subject.
class BooksScreen extends StatefulWidget {
  final Catalog catalog;
  final List<Subject> subjects;
  const BooksScreen({super.key, required this.catalog, required this.subjects});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  late Future<List<Book>> _books = TutorService.books();

  @override
  Widget build(BuildContext context) {
    final ids = {for (final s in widget.subjects) s.id};
    return Scaffold(
      appBar: AppBar(title: const Text('الكتب المدرسية')),
      body: Loader<List<Book>>(
        future: _books,
        onRetry: () => setState(() => _books = TutorService.books()),
        builder: (all) {
          final books = all.where((b) => ids.contains(b.subject)).toList();
          if (books.isEmpty) {
            return const EmptyState(Icons.menu_book, 'لم تُضف كتب لموادّ فرعك بعد');
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: books.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final b = books[i];
              final subject = widget.catalog.subject(b.subject);
              return Card(
                child: ListTile(
                  leading: Icon(subjectIcon(subject?.icon ?? 'book'),
                      color: subject == null ? null : Color(subject.color)),
                  title: Text(b.title),
                  subtitle: Text([
                    ?b.part,
                    if (b.pages > 0) '${b.pages} صفحة',
                    if (b.searchable && TutorService.available.value) 'المعلم يجيب منه',
                  ].join(' · ')),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (bookDownloads && b.pdfUrl != null)
                      IconButton(
                        tooltip: 'تحميل',
                        icon: const Icon(Icons.download),
                        onPressed: () => launchUrl(Uri.parse(b.pdfUrl!), mode: LaunchMode.externalApplication),
                      ),
                    if (subject != null && TutorService.available.value)
                      IconButton(
                        tooltip: 'اسأل المعلم',
                        icon: const Icon(Icons.forum_outlined),
                        onPressed: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => TutorScreen(subject: subject))),
                      ),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
