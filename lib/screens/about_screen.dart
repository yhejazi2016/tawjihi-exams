import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../store.dart';
import 'reviewers_screen.dart';

/// Developer contact details, shown in «عن التطبيق».
const developerName = 'Yamen Hejazi';
const developerEmail = 'yhejazi2013@gmail.com';
const developerWhatsApp = '+972599306797';
const privacyUrl = 'https://yhejazi2016.github.io/tawjihi-exams/privacy.html';
const ministryUrl = 'https://www.moe.edu.ps/';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _open(BuildContext context, Uri uri, String copyText) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication)
        .catchError((_) => false);
    if (ok || !context.mounted) return;
    await Clipboard.setData(ClipboardData(text: copyText));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('نُسخ: $copyText')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('عن التطبيق')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Image.asset('assets/logo.png', width: 96, height: 96,
                  errorBuilder: (_, _, _) => const Icon(Icons.school, size: 96)),
            ),
          ),
          const SizedBox(height: 12),
          Center(child: Text('مُرشِد', style: theme.textTheme.headlineSmall)),
          Center(
            child: Text('نماذج امتحانات التوجيهي الفلسطيني السابقة',
                style: theme.textTheme.bodyMedium),
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.verified_outlined),
              title: const Text('المعلمون المراجعون'),
              subtitle: const Text('من يراجع أسئلة التطبيق وحلولها'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => openReviewers(context),
            ),
          ),
          const SizedBox(height: 24),
          Text('مصدر الامتحانات', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            'مُرشِد تطبيق مستقل، لا يمثل وزارة التربية والتعليم الفلسطينية ولا أي جهة حكومية، وليس معتمداً منها. '
            'أسئلة الامتحانات الوزارية من أوراق الوزارة المنشورة، أما الإجابات والشروح فمن إعداد الذكاء الاصطناعي وليست مفتاح الإجابات الرسمي.',
            style: theme.textTheme.bodyMedium,
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => _open(context, Uri.parse(ministryUrl), ministryUrl),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: const Text('الموقع الرسمي للوزارة'),
            ),
          ),
          const SizedBox(height: 24),
          Text('مطوّر التطبيق', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(children: [
              const ListTile(
                leading: Icon(Icons.person_outline),
                title: Text(developerName, textDirection: TextDirection.ltr, textAlign: TextAlign.right),
                subtitle: Text('Developer', textDirection: TextDirection.ltr, textAlign: TextAlign.right),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.email_outlined),
                title: const Text(developerEmail, textDirection: TextDirection.ltr, textAlign: TextAlign.right),
                subtitle: const Text('البريد الإلكتروني'),
                onTap: () => _open(context,
                    Uri(scheme: 'mailto', path: developerEmail), developerEmail),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.chat_outlined),
                title: const Text(developerWhatsApp, textDirection: TextDirection.ltr, textAlign: TextAlign.right),
                subtitle: const Text('واتساب'),
                onTap: () => _open(
                    context,
                    Uri.parse('https://wa.me/${developerWhatsApp.substring(1)}'),
                    developerWhatsApp),
              ),
            ]),
          ),
          const SizedBox(height: 24),
          Text('الخصوصية', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            'يرسل التطبيق نتيجة أول إجابة لك عن كل سؤال (صحيحة أو خاطئة)، دون اسمك أو أي معرّف لجهازك، '
            'لنعرف الأسئلة والوحدات التي يصعب فهمها على الطلاب. '
            'وما تكتبه للمعلم الذكي أو ترفعه للخرائط المفاهيمية يُرسل إلى خدمة ذكاء اصطناعي لتجيبك. '
            'وإذا حللت اختباراً أرسله معلمك، وصل إليه الاسم الذي تكتبه وعلامة محاولتك الأولى.',
            style: theme.textTheme.bodyMedium,
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => _open(context, Uri.parse(privacyUrl), privacyUrl),
              icon: const Icon(Icons.privacy_tip_outlined, size: 18),
              label: const Text('سياسة الخصوصية'),
            ),
          ),
          // Lets a student ask for the deletion of what this device sent.
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('معرّف هذا الجهاز'),
            subtitle: Text('${Store.instance.deviceId}\nأرسله إلينا إذا أردت حذف بلاغاتك ونتائجك عند معلميك وسجل استخدامك.'),
            trailing: const Icon(Icons.copy),
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: Store.instance.deviceId));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('نُسخ المعرّف')));
            },
          ),
        ],
      ),
    );
  }
}
