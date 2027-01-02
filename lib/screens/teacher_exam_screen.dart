import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../review_service.dart';
import '../shared_exam.dart';
import '../store.dart';
import '../ui.dart';
import 'exam_detail_screen.dart';

/// Where a student opens an exam their teacher sent, by its code or by the
/// link that carries it, and finds those opened before.
class TeacherExamScreen extends StatefulWidget {
  final String? code;
  const TeacherExamScreen({super.key, this.code});

  /// The code in the address the web app was opened with, until it is used.
  static String? fromLink;

  @override
  State<TeacherExamScreen> createState() => _TeacherExamScreenState();
}

class _TeacherExamScreenState extends State<TeacherExamScreen> {
  late final _input = TextEditingController(text: widget.code);
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.code != null) _open();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    final code = examCode(_input.text);
    if (code == null) {
      return setState(() => _error = 'الرمز ستة أحرف وأرقام إنجليزية، مثل K7M2QX. تستطيع أيضاً لصق الرابط هنا.');
    }
    // One opened before is on the device, and opens without internet.
    final own = Store.instance.customExams.where((c) => c.summary.isFromTeacher && c.id.endsWith(code)).firstOrNull;
    if (own != null) {
      // Not while the first frame is still being built.
      await Future<void>.delayed(Duration.zero);
      return _show(own.summary);
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final exam = (await SharedExamService.open(code)).toCustom();
      await Store.instance.addCustomExam(exam);
      _show(exam.summary);
    } on ReviewError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _show(ExamSummary exam) {
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ExamDetailScreen(summary: exam)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final opened = [
      for (final c in Store.instance.customExams)
        if (c.summary.isFromTeacher) c.summary,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('اختبار من معلمك')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('اكتب الرمز الذي أرسله إليك معلمك، أو الصق الرابط.', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          TextField(
            controller: _input,
            enabled: !_busy,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            onSubmitted: (_) => _open(),
            style: const TextStyle(fontSize: 22, letterSpacing: 2),
            decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'XXXXXX'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, textAlign: TextAlign.center, style: TextStyle(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(padding: const EdgeInsets.all(14)),
            onPressed: _busy ? null : _open,
            child: Text(_busy ? 'جارٍ فتح الاختبار...' : 'افتح الاختبار'),
          ),
          const SizedBox(height: 12),
          Text(
            'تكتب اسمك قبل أن تبدأ، فتصل علامة محاولتك الأولى إلى المعلم الذي أرسل الاختبار.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          if (opened.isNotEmpty) ...[
            const SizedBox(height: 28),
            Text('اختبارات فتحتها', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            FutureBuilder<Catalog>(
              future: loadCatalog(),
              builder: (context, snap) => Column(
                children: [
                  for (final e in opened)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ExamTile(exam: e, subject: snap.data?.subject(e.subjectId), onTap: () => _show(e)),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
