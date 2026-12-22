import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'shell.dart';
import 'units_screen.dart';

/// A subject's exams, filterable by year and type.
class ExamsScreen extends StatefulWidget {
  final Subject subject;
  const ExamsScreen({super.key, required this.subject});
  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  int? _year;
  String? _type;

  @override
  Widget build(BuildContext context) {
    final all = widget.subject.exams;
    final years = {for (final e in all) e.year}.toList()..sort((a, b) => b.compareTo(a));
    final exams =
        all.where((e) => (_year == null || e.year == _year) && (_type == null || e.type == _type)).toList()
          ..sort((a, b) => b.year.compareTo(a.year));

    if (all.isEmpty) {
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
        body: TabBarView(
          children: [
            Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      for (final t in const [(null, 'الكل'), ('trial', 'تجريبي'), ('final', 'وزاري')])
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                            label: Text(t.$2),
                            selected: _type == t.$1,
                            onSelected: (_) => setState(() => _type = t.$1),
                          ),
                        ),
                      const SizedBox(width: 8),
                      DropdownButton<int?>(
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
                Expanded(
                  child: ListenableBuilder(
                    listenable: Store.instance,
                    builder: (context, _) => exams.isEmpty
                        ? const EmptyState(Icons.filter_alt_off, 'لا توجد نماذج بهذه الفلاتر')
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: exams.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 8),
                            itemBuilder: (context, i) {
                              final e = exams[i];
                              final fav = Store.instance.isFavorite(e.id);
                              return ExamTile(
                                exam: e,
                                onTap: () => openExam(context, e),
                                trailing: IconButton(
                                  tooltip: fav ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
                                  icon: Icon(
                                    fav ? Icons.star : Icons.star_border,
                                    color: fav ? Colors.amber : null,
                                  ),
                                  onPressed: () => Store.instance.toggleFavorite(e.id),
                                ),
                              );
                            },
                          ),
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
