import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../backup.dart';
import '../store.dart';
import '../ui.dart';

/// Opens [BackupScreen] from the history tab.
class BackupCard extends StatelessWidget {
  const BackupCard({super.key});

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: const Icon(Icons.save_outlined),
      title: const Text('نسخة احتياطية'),
      subtitle: const Text('احفظ سجلك في ملف، واستعده على أي جهاز'),
      trailing: const Icon(Icons.chevron_left),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BackupScreen())),
    ),
  );
}

/// Lets the student pick a backup file, shows what is in it, and adds it to
/// the record on this device. True when it was restored.
Future<bool> restoreBackup(BuildContext context) async {
  // Outlives the first-launch screen, which goes once a branch is restored.
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) => messenger.showSnackBar(SnackBar(content: Text(text)));
  try {
    // Not limited to .json: some file apps then grey the file out.
    final file = await FilePicker.pickFile();
    if (file == null) return false;
    final bytes = await file.readAsBytes();
    if (bytes.length > Backup.maxBytes) throw const BackupError('هذا الملف ليس نسخة احتياطية من مُرشِد');
    final backup = Backup.parse(bytes);
    if (!context.mounted) return false;
    final ok = await showDialog<bool>(context: context, builder: (_) => _ConfirmRestore(backup));
    if (ok != true) return false;
    await backup.restore();
    say('استُعيدت النسخة الاحتياطية');
    return true;
  } on BackupError catch (e) {
    say(e.message);
  } catch (_) {
    say('تعذّرت استعادة النسخة. حاول مجدداً');
  }
  return false;
}

class _ConfirmRestore extends StatelessWidget {
  final Backup backup;
  const _ConfirmRestore(this.backup);

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('استعادة هذه النسخة؟'),
    content: SingleChildScrollView(
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final (label, value) in [
          ('تاريخ النسخة', formatDate(backup.created)),
          ('المحاولات', '${backup.attempts.length}'),
          ('الأسئلة التي أجبت عنها', '${backup.stats.length}'),
          ('الاختبارات التي كوّنتها', '${backup.customExams.length}'),
          ('الخرائط المفاهيمية', '${backup.mindMaps.length}'),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              Expanded(child: Text(label)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            ]),
          ),
        const SizedBox(height: 8),
        const Text('تُضاف إلى السجل الموجود على هذا الجهاز، ولا يُحذف منه شيء.'),
      ]),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('رجوع')),
      FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('استعادة')),
    ],
  );
}

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});
  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      _say('تعذّر إنشاء النسخة. حاول مجدداً');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _say(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save() => _run(() async {
    final backup = await Backup.create();
    final saved = await FilePicker.saveFile(
      fileName: backup.fileName,
      bytes: backup.toBytes(),
      mimeType: 'application/json',
    );
    // A browser only starts a download, and returns nothing.
    if (saved != null || kIsWeb) _say('حُفظت النسخة الاحتياطية على جهازك');
  });

  Future<void> _share() => _run(() async {
    final backup = await Backup.create();
    await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(backup.toBytes(), mimeType: 'application/json')],
      fileNameOverrides: [backup.fileName],
    ));
  });

  Future<void> _restore() => _run(() async {
    // Back to the history, where the restored attempts are.
    if (await restoreBackup(context) && mounted) Navigator.pop(context);
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget option(IconData icon, String title, String subtitle, VoidCallback run) => Card(
      child: ListTile(
        enabled: !_busy,
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        onTap: run,
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('نسخة احتياطية')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'سجلك محفوظ على هذا الجهاز فقط. احفظ منه نسخة حتى لا يضيع إذا غيّرت هاتفك أو حذفت التطبيق.',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 20),
          Text('حفظ نسخة', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          option(Icons.send_outlined, 'إرسال النسخة', 'أرسلها إلى نفسك عبر واتساب أو البريد أو Drive', _share),
          const SizedBox(height: 8),
          option(Icons.download_outlined, 'حفظ على الجهاز', 'ثم انقل الملف إلى مكان آخر، فقد يضيع مع الهاتف', _save),
          const SizedBox(height: 20),
          Text('استعادة نسخة', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          option(Icons.settings_backup_restore, 'اختيار ملف النسخة', 'تُضاف إلى سجلك الحالي ولا تحذف منه شيئاً', _restore),
          const SizedBox(height: 20),
          Text(
            'في النسخة: محاولاتك ونتائجك، واختباراتك، والامتحانات غير المكتملة، ودفتر أخطائك، والمفضلة، وهدفك اليومي، '
            'وخرائطك المفاهيمية. احتفظ بالملف لنفسك، فمن يستعيده يُضاف سجلك إلى سجله.',
            style: theme.textTheme.bodySmall,
          ),
          if (Store.instance.reviewerCode.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('رمز المعلم المراجع لا يدخل في النسخة. احتفظ به وحده.', style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
