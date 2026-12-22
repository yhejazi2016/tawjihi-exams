import 'package:material_ui/material_ui.dart';

import 'data_service.dart';
import 'models.dart';

final data = DataService();

/// The catalogue is loaded once and shared by every screen.
Future<Catalog>? _catalog;
Future<Catalog> loadCatalog({bool refresh = false}) {
  if (refresh || _catalog == null) _catalog = data.catalog();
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
  const ExamTile({super.key, required this.exam, this.subject, required this.onTap, this.trailing});

  @override
  Widget build(BuildContext context) {
    final color = exam.isFinal ? Colors.red.shade700 : Colors.teal.shade700;
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: .12),
          child: Text('${exam.year % 100}', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ),
        title: Text(subject == null ? exam.title : '${subject!.name} · ${exam.title}'),
        subtitle: Text('${exam.typeLabel} · ${exam.year} ${exam.session} · ${exam.count} سؤال · ${exam.duration} دقيقة'),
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

final _proseRun = RegExp(r'[^\u0600-\u06FF\s][^\u0600-\u06FF\n]*[^\u0600-\u06FF\s]|[^\u0600-\u06FF\s]');
final _hasLetterOrDigit = RegExp(r'[\p{L}\p{N}]', unicode: true);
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
      if (!_hasLetterOrDigit.hasMatch(core)) return s;
      return '${s.substring(0, start)}\u202A$core\u202C${s.substring(end)}';
    });
