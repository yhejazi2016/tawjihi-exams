import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models.dart';
import '../review_service.dart';
import 'about_screen.dart';

/// A teacher asks to review questions. Pops with true once the request is sent.
class JoinReviewersScreen extends StatefulWidget {
  final Catalog catalog;
  const JoinReviewersScreen({super.key, required this.catalog});
  @override
  State<JoinReviewersScreen> createState() => _JoinReviewersScreenState();
}

class _JoinReviewersScreenState extends State<JoinReviewersScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(), _school = TextEditingController(), _phone = TextEditingController();
  final _subjects = <String>{};

  /// Local WhatsApp accounts are registered under either code.
  String _country = '970';
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _school.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final valid = _form.currentState!.validate();
    setState(() => _error = valid && _subjects.isEmpty ? 'اختر مبحثك' : null);
    if (!valid || _subjects.isEmpty) return;
    setState(() => _sending = true);
    try {
      await ReviewService.join(
        name: _name.text.trim(),
        school: _school.text.trim(),
        subjects: _subjects.toList(),
        phone: whatsAppNumber(_phone.text, _country)!,
      );
      if (mounted) Navigator.pop(context, true);
    } on ReviewError catch (e) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = e.message;
        });
      }
    }
  }

  Future<void> _whatsApp() async {
    final uri = Uri.https('wa.me', developerWhatsApp.substring(1), {
      'text': [
        'السلام عليكم، أنا معلم/ة وأرغب في مراجعة أسئلة مبحثي في تطبيق مُرشِد.',
        'الاسم: ${_name.text.trim()}',
        'المبحث: ${_subjects.map(widget.catalog.subjectLabel).join('، ')}',
        'المدرسة: ${_school.text.trim()}',
      ].join('\n'),
    });
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) => false);
    if (!ok && mounted) setState(() => _error = 'تعذّر فتح واتساب. راسلنا على $developerEmail');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const gap = SizedBox(height: 16);
    return Scaffold(
      appBar: AppBar(title: const Text('انضم إلى المراجعين')),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'املأ بياناتك، وسنراجع طلبك ونرسل لك رمز الدخول على واتساب إذا قُبل.',
                style: TextStyle(height: 1.6),
              ),
              gap,
              TextFormField(
                controller: _name,
                maxLength: 60,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'الاسم الكامل',
                  counterText: '',
                ),
                validator: (v) => v!.trim().length < 3 ? 'اكتب اسمك الكامل' : null,
              ),
              gap,
              TextFormField(
                controller: _school,
                maxLength: 80,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'المدرسة', counterText: ''),
                validator: (v) => v!.trim().isEmpty ? 'اكتب اسم مدرستك' : null,
              ),
              gap,
              Text('المبحث الذي تدرّسه', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final s in widget.catalog.subjects)
                    FilterChip(
                      label: Text(widget.catalog.subjectLabel(s.id)),
                      selected: _subjects.contains(s.id),
                      onSelected: (on) => setState(() => on ? _subjects.add(s.id) : _subjects.remove(s.id)),
                    ),
                ],
              ),
              gap,
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: DropdownButton<String>(
                        value: _country,
                        onChanged: (v) => setState(() => _country = v!),
                        items: [
                          for (final c in ['970', '972']) DropdownMenuItem(value: c, child: Text('+$c')),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        maxLength: 20,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: 'رقم الواتساب',
                          hintText: '0599123456',
                          counterText: '',
                        ),
                        validator: (v) => whatsAppNumber(v!, _country) == null ? 'رقم الواتساب غير صحيح' : null,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'لا يرى رقمك إلا إدارة التطبيق، ونستخدمه للتواصل معك بشأن المراجعة فقط. ولا يظهر اسمك للطلاب إلا إذا وافقت بعد دخولك.',
                style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
              ),
              gap,
              if (_error != null) ...[
                Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                const SizedBox(height: 8),
                if (_subjects.isNotEmpty) ...[
                  OutlinedButton.icon(
                    onPressed: _whatsApp,
                    icon: const Icon(Icons.chat_outlined),
                    label: const Text('إرسال عبر واتساب'),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
              FilledButton(
                style: FilledButton.styleFrom(padding: const EdgeInsets.all(14)),
                onPressed: _sending ? null : _send,
                child: Text(_sending ? 'جارٍ الإرسال...' : 'إرسال الطلب'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
