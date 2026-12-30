import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../extract_service.dart';
import '../mindmap.dart';
import '../models.dart';
import '../review_service.dart';
import '../store.dart';
import '../ui.dart';
import 'drafts_screen.dart';
import 'question_form_screen.dart';

/// Where a teacher picks a PDF or photos of questions they have, to get them
/// as questions they only need to check.
class ExtractScreen extends StatefulWidget {
  final ReviewerSession session;
  final String code;
  final Map<String, List<String>> units;
  const ExtractScreen({super.key, required this.session, required this.code, required this.units});
  @override
  State<ExtractScreen> createState() => _ExtractScreenState();
}

class _ExtractScreenState extends State<ExtractScreen> {
  late String? _subject = widget.session.subjects.length == 1 ? widget.session.subjects.first : null;
  Uint8List? _pdf;
  String _pdfName = '';
  final _photos = <Uint8List>[];
  final _from = TextEditingController(), _to = TextEditingController();
  bool _busy = false;

  /// How far the reading is, once the first pages are done.
  String? _progress;
  bool _agreed = Store.instance.teacherTerms;
  String? _error;

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  Future<void> _pickPdf() async {
    try {
      final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['pdf']);
      if (f == null) return;
      final bytes = await f.readAsBytes();
      if (!mounted) return;
      setState(() {
        _error = MindMapFile.sniff(bytes, f.name) != 'application/pdf'
            ? 'هذا ليس ملف PDF. افتحه في برنامجه واحفظه بصيغة PDF، أو صوّر صفحاته'
            : bytes.length > maxExtractBytes
            ? 'الملف كبير. اختر ملفاً أصغر من 6 ميغابايت، أو صوّر الصفحات التي تريدها'
            : null;
        if (_error != null) return;
        _pdf = bytes;
        _pdfName = f.name;
        _photos.clear();
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذّر فتح الملف');
    }
  }

  Future<void> _pickPhotos({required bool camera}) async {
    try {
      final picker = ImagePicker();
      final picked = camera
          ? [?await picker.pickImage(source: ImageSource.camera, maxWidth: 2000, maxHeight: 2000, imageQuality: 80)]
          : await picker.pickMultiImage(maxWidth: 2000, maxHeight: 2000, imageQuality: 80);
      if (picked.isEmpty) return;
      final photos = [for (final x in picked) await x.readAsBytes()];
      if (!mounted) return;
      setState(() {
        _pdf = null;
        _photos.addAll(photos.take(maxExtractPhotos - _photos.length));
        _error = _photos.length == maxExtractPhotos && photos.length > 1 ? 'الحد $maxExtractPhotos صور في المرة الواحدة' : null;
      });
    } catch (_) {
      if (mounted) setState(() => _error = camera ? 'تعذّر فتح الكاميرا' : 'تعذّر فتح الصور');
    }
  }

  /// What is still missing, or null.
  String? get _missing {
    if (_subject == null) return 'اختر المبحث';
    if (_pdf != null && (_from.text.isNotEmpty || _to.text.isNotEmpty)) {
      final from = int.tryParse(_from.text) ?? 0, to = int.tryParse(_to.text) ?? 0;
      if (from < 1 || to < from) return 'اكتب رقمي الصفحتين، والأول أصغر من الثاني، أو اتركهما فارغين';
    }
    return _agreed ? null : 'وافق على شروط الإرسال أولاً';
  }

  Future<void> _read() async {
    if (_missing case final missing?) {
      setState(() => _error = missing);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _progress = null;
      _error = null;
    });
    try {
      if (!Store.instance.teacherTerms) await Store.instance.setTeacherTerms(true);
      final subject = _subject!;
      final catalog = await loadCatalog();
      final before = await DraftStore.load(widget.code);
      final pdf = _pdf;
      final notice = await readInParts(
        (r) => extractPart(
          widget.code,
          subject: subject,
          subjectName: catalog.subject(subject)?.name ?? '',
          units: widget.units[subject] ?? const [],
          files: pdf != null ? [pdf] : _photos.sublist(r.from - 1, r.to),
          from: pdf == null ? null : r.from,
          to: pdf == null ? null : r.to,
        ),
        first: pdf == null ? 1 : int.tryParse(_from.text) ?? 1,
        last: pdf == null ? _photos.length : int.tryParse(_to.text),
        knownPages: pdf == null ? _photos.length : plainPageCount(pdf),
        found: (questions, done, pages) async {
          // Kept as it arrives, even if the teacher leaves, because it is already paid for.
          await DraftStore.save(widget.code, [...before, ...questions]);
          if (mounted) setState(() => _progress = 'الصفحات المقروءة: $done${pages > 0 ? ' من $pages' : ''} · الأسئلة: ${questions.length}');
        },
      );
      if (!mounted) return;
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (_) => DraftsScreen(session: widget.session, code: widget.code, units: widget.units, notice: notice),
        ),
      );
    } on ReviewError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذّرت قراءة الملف الآن. حاول بعد قليل');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chosen = _pdf != null || _photos.isNotEmpty;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: const Text('أسئلة من ملف أو صورة')),
        body: AbsorbPointer(
          absorbing: _busy,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'اختر ورقة أسئلة لديك، فيقرؤها الذكاء الاصطناعي ويكتب أسئلتها وخياراتها. ثم تراجع كل سؤال قبل إرساله.',
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
              ),
              const SizedBox(height: 16),
              if (widget.session.subjects.length > 1) ...[
                FutureBuilder<Catalog>(
                  future: loadCatalog(),
                  builder: (context, snap) => DropdownButtonFormField<String>(
                    initialValue: _subject,
                    isExpanded: true,
                    decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'المبحث'),
                    items: [
                      for (final id in widget.session.subjects)
                        DropdownMenuItem(value: id, child: Text(snap.data?.subjectLabel(id) ?? id)),
                    ],
                    onChanged: (v) => setState(() {
                      _subject = v;
                      _error = null;
                    }),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (_pdf != null) ..._pdfCard(theme) else if (_photos.isNotEmpty) _photoList(),
              if (_pdf == null && _photos.length < maxExtractPhotos) ..._sources(first: !chosen),
              if (chosen && !Store.instance.teacherTerms) ...[const SizedBox(height: 16), _terms()],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: theme.colorScheme.error, height: 1.5)),
              ],
              if (chosen) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(padding: const EdgeInsets.all(14)),
                  onPressed: _busy ? null : _read,
                  icon: _busy
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.document_scanner_outlined),
                  label: Text(_busy ? 'نقرأ الأسئلة...' : 'استخرج الأسئلة'),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                _busy
                    ? [
                        ?_progress,
                        'قد يستغرق الملف الطويل عدة دقائق. أبقِ هذه الصفحة مفتوحة.',
                      ].join('\n')
                    : 'يُرسل ما تختاره عبر خادم التطبيق إلى Anthropic، مزوّد الذكاء الاصطناعي، ليقرأه، ولا نحفظه على خادمنا. '
                          'لا تختر ورقة فيها أسماء طلاب أو علاماتهم.\n'
                          'في كل مرة حتى $maxExtractPages صفحة، وفي اليوم نحو 50 صفحة.',
                style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _sources({required bool first}) {
    Widget button(String label, IconData icon, VoidCallback onPressed) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(14)),
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
      ),
    );
    return [
      if (first) button('اختر ملف PDF', Icons.picture_as_pdf_outlined, _pickPdf),
      button(first ? 'اختر صوراً' : 'أضف صوراً أخرى', Icons.photo_library_outlined, () => _pickPhotos(camera: false)),
      button(first ? 'صوّر الورقة' : 'صوّر صفحة أخرى', Icons.photo_camera_outlined, () => _pickPhotos(camera: true)),
    ];
  }

  List<Widget> _pdfCard(ThemeData theme) {
    Widget page(String label, TextEditingController c) => Expanded(
      child: TextField(
        controller: c,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
        decoration: InputDecoration(border: const OutlineInputBorder(), labelText: label),
      ),
    );
    return [
      Card(
        margin: EdgeInsets.zero,
        child: ListTile(
          leading: const Icon(Icons.picture_as_pdf),
          title: Text(_pdfName, maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: IconButton(
            tooltip: 'إزالة الملف',
            icon: const Icon(Icons.close),
            onPressed: () => setState(() => _pdf = null),
          ),
        ),
      ),
      const SizedBox(height: 16),
      const Text('يُقرأ الملف كله. وإن أردت صفحات معينة فحددها، وأول صفحة في الملف رقمها 1.'),
      const SizedBox(height: 8),
      Row(children: [page('من صفحة', _from), const SizedBox(width: 12), page('إلى صفحة', _to)]),
    ];
  }

  Widget _photoList() => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (i, photo) in _photos.indexed)
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(photo, width: 96, height: 128, fit: BoxFit.cover, semanticLabel: 'الصورة ${i + 1}'),
              ),
              PositionedDirectional(
                top: 0,
                end: 0,
                child: IconButton.filledTonal(
                  iconSize: 18,
                  tooltip: 'إزالة الصورة ${i + 1}',
                  onPressed: () => setState(() => _photos.removeAt(i)),
                  icon: const Icon(Icons.close),
                ),
              ),
            ],
          ),
      ],
    ),
  );

  Widget _terms() => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final t in teacherTerms) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('•  $t')),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('أوافق على شروط الإرسال'),
            value: _agreed,
            onChanged: (v) => setState(() {
              _agreed = v ?? false;
              _error = null;
            }),
          ),
        ],
      ),
    ),
  );
}
