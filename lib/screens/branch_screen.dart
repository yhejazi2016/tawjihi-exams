import 'package:material_ui/material_ui.dart';

import '../regions.dart';
import '../store.dart';
import '../ui.dart';
import 'backup_screen.dart';
import 'teacher_exam_screen.dart';

/// First launch: the student picks a branch so the home screen
/// shows only that branch's subjects.
class BranchScreen extends StatelessWidget {
  final bool changing;
  const BranchScreen({super.key, this.changing = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: changing ? AppBar(title: const Text('تغيير الفرع أو المنطقة')) : null,
      body: SafeArea(
        child: Loader(
          future: loadCatalog(),
          builder: (catalog) => ListenableBuilder(
            listenable: Store.instance,
            builder: (context, _) => SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 32),
                  Center(child: Image.asset('assets/logo.png', width: 96, height: 96)),
                  const SizedBox(height: 16),
                  Text('مُرشِد',
                      textAlign: TextAlign.center, style: theme.textTheme.headlineMedium),
                  Text('رفيقك نحو التوجيهي',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary)),
                  const SizedBox(height: 8),
                  Text('امتحانات التوجيهي الفلسطيني التجريبية والوزارية السابقة، حلّها بمؤقت وراجع إجاباتك',
                      textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
                  if (!changing && TeacherExamScreen.fromLink != null) ...[
                    const SizedBox(height: 24),
                    Card(
                      color: theme.colorScheme.primaryContainer,
                      child: const ListTile(
                        leading: Icon(Icons.assignment_ind_outlined),
                        title: Text('وصلك اختبار من معلمك'),
                        subtitle: Text('أجب عما يلي مرة واحدة، ثم يفتح الاختبار.'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 40),
                  if (Store.instance.usesRegions) ...[
                    const RegionChoice(),
                    const SizedBox(height: 32),
                  ],
                  Text('اختر فرعك', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  for (final b in catalog.branches)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: FilledButton.tonal(
                        style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
                        onPressed: Store.instance.usesRegions && Store.instance.region == null ? null : () async {
                          await Store.instance.setBranch(b.id);
                          if (changing && context.mounted) Navigator.pop(context);
                        },
                        child: Text('الفرع ${b.name}', style: const TextStyle(fontSize: 18)),
                      ),
                    ),
                  if (!changing) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () => restoreBackup(context),
                      icon: const Icon(Icons.settings_backup_restore),
                      label: const Text('لديّ نسخة احتياطية'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks where the student studies, and shows what it changes.
class RegionChoice extends StatelessWidget {
  const RegionChoice({super.key});

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: Store.instance, builder: (context, _) => _choice(context));

  Widget _choice(BuildContext context) {
    final theme = Theme.of(context);
    final chosen = Store.instance.region;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('أين تدرس؟', style: theme.textTheme.titleMedium),
      Text('طلاب غزة معفون من موضوعات يُمتحن فيها طلاب الضفة. تستطيع تغيير اختيارك لاحقاً.',
          style: theme.textTheme.bodySmall),
      const SizedBox(height: 12),
      for (final r in Region.values)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: r == chosen ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                width: r == chosen ? 2 : 1,
              ),
            ),
            selected: r == chosen,
            leading: Icon(r == chosen ? Icons.radio_button_checked : Icons.radio_button_off),
            title: Text(r.label),
            subtitle: Text(r.note),
            onTap: () => Store.instance.setRegion(r),
          ),
        ),
    ]);
  }
}
