import 'package:material_ui/material_ui.dart';

import '../store.dart';
import '../ui.dart';

/// First launch: the student picks a branch so the home screen
/// shows only that branch's subjects.
class BranchScreen extends StatelessWidget {
  final bool changing;
  const BranchScreen({super.key, this.changing = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: changing ? AppBar(title: const Text('تغيير الفرع')) : null,
      body: SafeArea(
        child: Loader(
          future: loadCatalog(),
          builder: (catalog) => SingleChildScrollView(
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
                const SizedBox(height: 40),
                Text('اختر فرعك', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                for (final b in catalog.branches)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: FilledButton.tonal(
                      style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
                      onPressed: () async {
                        await Store.instance.setBranch(b.id);
                        if (changing && context.mounted) Navigator.pop(context);
                      },
                      child: Text('الفرع ${b.name}', style: const TextStyle(fontSize: 18)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
