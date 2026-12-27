import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../mindmap.dart';
import '../models.dart';
import '../tutor_service.dart';
import '../ui.dart';
import 'ai_report_sheet.dart';
import 'mindmap_summary.dart';
import 'tutor_screen.dart';

/// The student's saved concept maps, and the way to make a new one.
class MindMapsScreen extends StatelessWidget {
  final Catalog catalog;
  final List<Subject> subjects;
  const MindMapsScreen({super.key, required this.catalog, required this.subjects});

  @override
  Widget build(BuildContext context) {
    final store = MindMapStore.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('الخرائط المفاهيمية')),
      // Without the tutor the saved maps stay, but there are no new ones.
      floatingActionButton: !TutorService.available.value ? null : FloatingActionButton.extended(
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => NewMindMapScreen(catalog: catalog, subjects: subjects))),
        icon: const Icon(Icons.add),
        label: const Text('خارطة جديدة'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => Loader<List<MindMap>>(
          future: store.all(),
          onRetry: () {},
          builder: (maps) {
            if (maps.isEmpty) {
              return const EmptyState(Icons.account_tree_outlined,
                  'صوّر صفحة من الكتاب أو الدفتر، أو ارفع ملف شرح، أو الصق نصاً، وسأحوّله إلى خارطة مفاهيمية تساعدك على المراجعة');
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: maps.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final m = maps[i];
                final subject = m.subjectId == null ? null : catalog.subject(m.subjectId!);
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: subject == null ? null : Color(subject.color),
                      child: Icon(m.style.icon, color: subject == null ? null : Colors.white),
                    ),
                    title: Text(bidi(m.title)),
                    subtitle: Text([?subject?.name, formatDate(m.createdAt), '${m.root.count - 1} فكرة'].join(' · ')),
                    trailing: IconButton(
                      tooltip: 'حذف',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('حذف الخارطة؟'),
                            content: Text(m.title),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
                              TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('حذف')),
                            ],
                          ),
                        );
                        if (ok == true) await store.remove(m.id);
                      },
                    ),
                    onTap: () => Navigator.push(
                        context, MaterialPageRoute(builder: (_) => MindMapScreen(map: m, subject: subject))),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Pick a photo, a file or paste text, then ask the server to draw the map.
class NewMindMapScreen extends StatefulWidget {
  final Catalog catalog;
  final List<Subject> subjects;
  final Subject? subject;
  const NewMindMapScreen({super.key, required this.catalog, required this.subjects, this.subject});

  @override
  State<NewMindMapScreen> createState() => _NewMindMapScreenState();
}

class _NewMindMapScreenState extends State<NewMindMapScreen> {
  final _text = TextEditingController();
  late Subject? _subject = widget.subject;
  MindMapFile? _file;
  MindMapStyle _style = MindMapStyle.map;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final x = await ImagePicker().pickImage(source: source, maxWidth: 2400, maxHeight: 2400, imageQuality: 85);
      if (x == null) return;
      _setFile(x.name, await x.readAsBytes());
    } catch (_) {
      setState(() => _error = source == ImageSource.camera ? 'تعذّر فتح الكاميرا' : 'تعذّر فتح الصور');
    }
  }

  Future<void> _pickFile() async {
    try {
      final f = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'txt', 'jpg', 'jpeg', 'png', 'webp'],
      );
      if (f == null) return;
      _setFile(f.name, await f.readAsBytes());
    } catch (_) {
      setState(() => _error = 'تعذّر فتح الملف');
    }
  }

  void _setFile(String name, Uint8List bytes) {
    final type = MindMapFile.sniff(bytes, name);
    setState(() {
      _error = null;
      if (type == null) {
        _error = 'نوع الملف غير مدعوم. استخدم صورة أو PDF أو ملفاً نصياً';
      } else if (type == 'text/plain') {
        // A text file is just text: put it in the box so the student can trim it.
        _file = null;
        _text.text = utf8.decode(bytes, allowMalformed: true);
      } else if (bytes.length > MindMapFile.maxBytes) {
        _error = 'الملف أكبر من 4 ميغابايت. اختر صورة أصغر أو صفحات أقل';
      } else {
        _file = MindMapFile(name, type, bytes);
      }
    });
  }

  Future<void> _create() async {
    if (_file == null && _text.text.trim().length < 20) {
      setState(() => _error = 'اختر صورة أو ملفاً، أو الصق شرحاً لا يقل عن سطر');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final map = await MindMapService.create(text: _text.text, file: _file, subject: _subject, style: _style);
      if (!mounted) return;
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => MindMapScreen(map: map, subject: _subject)));
    } on TutorError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final file = _file;
    return Scaffold(
      appBar: AppBar(title: const Text('خارطة مفاهيمية جديدة')),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('1. المادة', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<Subject?>(
              initialValue: _subject,
              decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
              items: [
                const DropdownMenuItem(value: null, child: Text('بدون تحديد')),
                for (final s in widget.subjects) DropdownMenuItem(value: s, child: Text(s.name)),
              ],
              onChanged: (s) => setState(() => _subject = s),
            ),
            const SizedBox(height: 20),
            Text('2. صورة الدرس أو ملف الشرح', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              FilledButton.tonalIcon(
                onPressed: () => _pickImage(ImageSource.camera),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('صوّر'),
              ),
              FilledButton.tonalIcon(
                onPressed: () => _pickImage(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('من الصور'),
              ),
              FilledButton.tonalIcon(
                onPressed: _pickFile,
                icon: const Icon(Icons.attach_file),
                label: const Text('ملف PDF أو نص'),
              ),
            ]),
            if (file != null) ...[
              const SizedBox(height: 12),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (file.mediaType.startsWith('image/'))
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 260),
                      child: Image.memory(file.bytes, fit: BoxFit.contain),
                    ),
                  ListTile(
                    leading: Icon(file.mediaType == 'application/pdf' ? Icons.picture_as_pdf : Icons.image_outlined),
                    title: Text(file.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text('${(file.bytes.length / 1024).round()} كيلوبايت'),
                    trailing: IconButton(
                      tooltip: 'إزالة',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _file = null),
                    ),
                  ),
                ]),
              ),
            ],
            const SizedBox(height: 20),
            Text(file == null ? '3. أو الصق الشرح هنا' : '3. ملاحظة إضافية (اختياري)', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            TextField(
              controller: _text,
              minLines: file == null ? 6 : 2,
              maxLines: 14,
              maxLength: 20000,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: file == null
                    ? 'الصق نص الدرس أو ملخّصك…'
                    : 'مثلاً: ركّز على القوانين، أو هذه صفحات الوحدة الثانية',
              ),
            ),
            const SizedBox(height: 8),
            Text('4. شكل النتيجة', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<MindMapStyle>(
              segments: [
                for (final s in [MindMapStyle.map, MindMapStyle.summary])
                  ButtonSegment(value: s, icon: Icon(s.icon), label: Text(s.label)),
              ],
              selected: {_style},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _style = s.single),
            ),
            const SizedBox(height: 6),
            Text('تستطيع التبديل بينهما لاحقاً في أي وقت', style: theme.textTheme.bodySmall),
            if (_error != null)
              Card(
                color: theme.colorScheme.errorContainer,
                child: ListTile(leading: const Icon(Icons.error_outline), title: Text(_error!)),
              ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _busy ? null : _create,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              icon: _busy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Icon(_style.icon),
              label: Text(_busy
                  ? 'أقرأ المادة وأرسمها… قد يستغرق دقيقة'
                  : _style == MindMapStyle.summary ? 'حوّلها إلى ملخص ملوّن' : 'حوّلها إلى خارطة مفاهيمية'),
            ),
          ],
        ),
      ),
    );
  }
}

extension on MindMapStyle {
  String get label => switch (this) {
        MindMapStyle.map => 'خارطة',
        MindMapStyle.summary => 'ملخص ملوّن',
        MindMapStyle.outline => 'قائمة',
      };

  IconData get icon => switch (this) {
        MindMapStyle.map => Icons.account_tree,
        MindMapStyle.summary => Icons.view_agenda_outlined,
        MindMapStyle.outline => Icons.format_list_bulleted,
      };
}

/// Shows one map, as a drawn mind map, a coloured summary or an outline.
class MindMapScreen extends StatefulWidget {
  final MindMap map;
  final Subject? subject;
  const MindMapScreen({super.key, required this.map, this.subject});

  @override
  State<MindMapScreen> createState() => _MindMapScreenState();
}

class _MindMapScreenState extends State<MindMapScreen> {
  late MindMapStyle _style = widget.map.style;
  bool _exporting = false;

  bool get _summary => _style == MindMapStyle.summary;
  String get _name => _summary ? 'الملخص' : 'الخارطة';

  void _message(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  /// Draws the map, or the summary when that is on screen, and hands it to [use].
  Future<void> _export(Future<void> Function(Uint8List png) use, String failure) async {
    setState(() => _exporting = true);
    try {
      await use(await renderMindMap(widget.map,
          subject: widget.subject?.name, primary: Theme.of(context).colorScheme.primary, summary: _summary));
    } catch (_) {
      _message(failure);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _shareImage() => _export((png) async {
        await SharePlus.instance.share(ShareParams(
          files: [XFile.fromData(png, mimeType: 'image/png')],
          fileNameOverrides: [mindMapFileName(widget.map.title)],
          text: '${_summary ? 'ملخص' : 'خارطة مفاهيمية'}: ${widget.map.title}\nمن تطبيق مُرشِد',
        ));
      }, 'تعذّرت مشاركة $_name. حاول مجدداً');

  Future<void> _saveImage() => _export((png) async {
        final saved = await FilePicker.saveFile(
          fileName: mindMapFileName(widget.map.title),
          bytes: png,
          mimeType: 'image/png',
        );
        // A browser only starts a download, and returns nothing.
        if (saved != null || kIsWeb) _message(_summary ? 'حُفظ الملخص كصورة على جهازك' : 'حُفظت الخارطة كصورة على جهازك');
      }, 'تعذّر حفظ $_name. حاول مجدداً');

  void _showExport() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        Widget option(IconData icon, String title, String subtitle, VoidCallback run) => ListTile(
              leading: Icon(icon),
              title: Text(title),
              subtitle: Text(subtitle),
              onTap: () {
                Navigator.pop(context);
                run();
              },
            );
        return SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            option(Icons.share_outlined, 'مشاركة مع الطلاب', 'أرسل $_name كصورة عبر واتساب أو أي تطبيق آخر', _shareImage),
            option(Icons.download_outlined, 'حفظ على الجهاز', 'صورة واضحة تفتحها دون إنترنت أو تطبعها', _saveImage),
            const SizedBox(height: 8),
          ]),
        );
      },
    );
  }

  void _ask(String text) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => TutorScreen(subject: widget.subject, initialMessage: text)));

  void _showNode(MindNode n, Color color) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(bidiProse(n.label),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: color, fontWeight: FontWeight.bold)),
            if (n.note != null) ...[
              const SizedBox(height: 8),
              Text(bidiProse(n.note!), style: const TextStyle(height: 1.6)),
            ],
            if (n.children.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('يتفرّع منها: ${n.children.map((c) => c.label).join('، ')}',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 16),
            if (TutorService.available.value) FilledButton.tonalIcon(
              onPressed: () {
                Navigator.pop(context);
                _ask('اشرح لي «${n.label}» ضمن درس «${widget.map.title}»');
              },
              icon: const Icon(Icons.school_outlined),
              label: const Text('اشرح لي هذه الفكرة'),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final map = widget.map;
    return Scaffold(
      appBar: AppBar(
        title: Text(bidi(map.title)),
        actions: [
          IconButton(
            tooltip: 'مشاركة أو حفظ',
            icon: _exporting
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.onPrimary))
                : const Icon(Icons.share_outlined),
            onPressed: _exporting ? null : _showExport,
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'copy') {
                await Clipboard.setData(ClipboardData(text: map.toOutline()));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('نُسخت الخارطة كنص')));
                }
              } else if (v == 'report') {
                await reportAiReply(context, reply: map.toOutline(), question: 'خارطة مفاهيمية');
              } else if (v == 'quiz') {
                _ask('اختبرني بثلاثة أسئلة قصيرة على درس «${map.title}» بأفكاره هذه:\n${map.toOutline()}');
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'copy', child: Text('نسخ كنص')),
              if (TutorService.available.value)
                const PopupMenuItem(value: 'quiz', child: Text('اختبرني على هذا الدرس')),
              const PopupMenuItem(value: 'report', child: Text('أبلغ عن الخارطة')),
            ],
          ),
        ],
      ),
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: SegmentedButton<MindMapStyle>(
            segments: [
              for (final s in MindMapStyle.values) ButtonSegment(value: s, label: Text(s.label)),
            ],
            selected: {_style},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _style = s.single),
          ),
        ),
        Expanded(
          child: switch (_style) {
            MindMapStyle.map => MindMapView(map: map, onTap: _showNode),
            MindMapStyle.summary => SummaryView(map: map, onTap: _showNode),
            MindMapStyle.outline => _Outline(map.root, onTap: _showNode),
          },
        ),
      ]),
    );
  }
}

const branchColors = [
  Color(0xFF1E88E5),
  Color(0xFFE53935),
  Color(0xFF43A047),
  Color(0xFFFB8C00),
  Color(0xFF8E24AA),
  Color(0xFF00897B),
  Color(0xFFD81B60),
  Color(0xFF6D4C41),
];

class _Outline extends StatelessWidget {
  final MindNode root;
  final void Function(MindNode, Color) onTap;
  const _Outline(this.root, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    void walk(MindNode n, int depth, Color color) {
      rows.add(InkWell(
        onTap: () => onTap(n, color),
        child: Padding(
          padding: EdgeInsetsDirectional.only(start: 20.0 * depth, top: 6, bottom: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Icon(depth == 0 ? Icons.circle : Icons.circle_outlined, size: depth == 0 ? 12 : 10, color: color),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text.rich(TextSpan(children: [
                TextSpan(
                  text: bidiProse(n.label),
                  style: TextStyle(fontWeight: depth == 0 ? FontWeight.bold : FontWeight.w600, color: color),
                ),
                if (n.note != null) TextSpan(text: '\n${bidiProse(n.note!)}', style: const TextStyle(height: 1.5)),
              ])),
            ),
          ]),
        ),
      ));
      for (final c in n.children) {
        walk(c, depth + 1, color);
      }
    }

    rows.add(Text(bidiProse(root.label), style: Theme.of(context).textTheme.titleLarge));
    for (var i = 0; i < root.children.length; i++) {
      walk(root.children[i], 0, branchColors[i % branchColors.length]);
    }
    return ListView(padding: const EdgeInsets.all(16), children: rows);
  }
}

// ---------------------------------------------------------------- drawing

class _Box {
  final MindNode node;
  final int depth;
  final Color color;
  final _Box? parent;
  final TextPainter label;
  final TextPainter? note;
  final Size size;
  Offset center = Offset.zero;
  double side = 0; // 1 = right of the centre, -1 = left, 0 = the centre itself
  final children = <_Box>[];

  _Box(this.node, this.depth, this.color, this.parent, this.label, this.note, this.size);

  Rect get rect => Rect.fromCenter(center: center, width: size.width, height: size.height);
}

const _padH = 14.0, _padV = 9.0, _gapH = 48.0, _gapV = 14.0;

/// Lays the map out like a hand-drawn mind map: the topic in the middle,
/// main branches split between right (first, as Arabic is read) and left.
class _Layout {
  final List<_Box> boxes = [];
  late final Size size;

  /// [noteLines] cuts long notes; null shows them in full.
  _Layout(MindNode root, TextScaler scaler, Color primary, {int? noteLines = 4}) {
    _Box make(MindNode n, int depth, Color color, _Box? parent) {
      final maxW = depth == 0 ? 220.0 : depth == 1 ? 190.0 : 170.0;
      final label = TextPainter(
        text: TextSpan(
          text: bidiProse(n.label),
          style: TextStyle(
            fontSize: depth == 0 ? 19 : depth == 1 ? 16 : 14,
            fontWeight: depth <= 1 ? FontWeight.bold : FontWeight.w600,
            color: depth <= 1 ? Colors.white : const Color(0xFF212121),
            height: 1.3,
          ),
        ),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
        textScaler: scaler,
      )..layout(maxWidth: maxW);
      final note = n.note == null
          ? null
          : (TextPainter(
              text: TextSpan(
                text: bidiProse(n.note!),
                style: TextStyle(
                  fontSize: 12,
                  color: depth <= 1 ? Colors.white.withValues(alpha: .9) : const Color(0xFF616161),
                  height: 1.35,
                ),
              ),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              textScaler: scaler,
              maxLines: noteLines,
              ellipsis: noteLines == null ? null : '…',
            )..layout(maxWidth: maxW));
      final w = math.max(label.width, note?.width ?? 0) + 2 * _padH;
      final h = label.height + (note == null ? 0 : note.height + 4) + 2 * _padV;
      final box = _Box(n, depth, color, parent, label, note, Size(w, h));
      boxes.add(box);
      for (var i = 0; i < n.children.length; i++) {
        final c = depth == 0 ? branchColors[i % branchColors.length] : color;
        box.children.add(make(n.children[i], depth + 1, c, box));
      }
      return box;
    }

    final centre = make(root, 0, primary, null);

    final heights = <_Box, double>{};
    double height(_Box b) => heights[b] ??= math.max(
        b.size.height,
        b.children.isEmpty
            ? 0
            : b.children.map(height).reduce((a, c) => a + c) + _gapV * (b.children.length - 1));

    // Split main branches, in order, where both sides come out closest in height.
    final hs = [for (final b in centre.children) height(b)];
    final total = hs.fold(0.0, (s, h) => s + h);
    var split = hs.length, best = double.infinity, acc = 0.0;
    for (var i = 1; i <= hs.length; i++) {
      acc += hs[i - 1];
      final diff = (total - 2 * acc).abs();
      if (diff < best) {
        best = diff;
        split = i;
      }
    }
    final right = centre.children.sublist(0, split), left = centre.children.sublist(split);

    // Column widths per side and depth, so each level lines up.
    final colW = <(double, int), double>{};
    void measure(_Box b, double side) {
      b.side = side;
      colW[(side, b.depth)] = math.max(colW[(side, b.depth)] ?? 0, b.size.width);
      for (final c in b.children) {
        measure(c, side);
      }
    }

    for (final b in right) {
      measure(b, 1);
    }
    for (final b in left) {
      measure(b, -1);
    }

    double innerEdge(double side, int depth) {
      var x = centre.size.width / 2 + _gapH;
      for (var d = 1; d < depth; d++) {
        x += (colW[(side, d)] ?? 0) + _gapH;
      }
      return x * side;
    }

    // Places a subtree in the band starting at [top]; returns the node's centre y.
    double place(_Box b, double top) {
      final h = height(b);
      double cy;
      if (b.children.isEmpty) {
        cy = top + h / 2;
      } else {
        final kids = b.children.map(height).reduce((a, c) => a + c) + _gapV * (b.children.length - 1);
        var y = top + (h - kids) / 2;
        final ys = <double>[];
        for (final c in b.children) {
          ys.add(place(c, y));
          y += height(c) + _gapV;
        }
        cy = (ys.first + ys.last) / 2;
      }
      final inner = innerEdge(b.side, b.depth);
      b.center = Offset(inner + b.side * b.size.width / 2, cy);
      return cy;
    }

    for (final group in [right, left]) {
      if (group.isEmpty) continue;
      final h = group.map(height).reduce((a, c) => a + c) + _gapV * 2 * (group.length - 1);
      var y = -h / 2;
      for (final b in group) {
        place(b, y);
        y += height(b) + _gapV * 2;
      }
    }

    var bounds = centre.rect;
    for (final b in boxes) {
      bounds = bounds.expandToInclude(b.rect);
    }
    const margin = 32.0;
    final shift = Offset(margin - bounds.left, margin - bounds.top);
    for (final b in boxes) {
      b.center += shift;
    }
    size = Size(bounds.width + 2 * margin, bounds.height + 2 * margin);
  }

  _Box? hit(Offset p) {
    for (final b in boxes) {
      if (b.rect.inflate(4).contains(p)) return b;
    }
    return null;
  }
}

class _MapPainter extends CustomPainter {
  final _Layout layout;
  _MapPainter(this.layout);

  @override
  void paint(Canvas canvas, Size size) {
    for (final b in layout.boxes) {
      final p = b.parent;
      if (p == null) continue;
      final start = p.depth == 0 ? p.center : Offset(p.center.dx + b.side * p.size.width / 2, p.center.dy);
      final end = Offset(b.center.dx - b.side * b.size.width / 2, b.center.dy);
      final mid = (start.dx + end.dx) / 2;
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(mid, start.dy, mid, end.dy, end.dx, end.dy);
      canvas.drawPath(
        path,
        Paint()
          ..color = b.color.withValues(alpha: b.depth == 1 ? .9 : .7)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = b.depth == 1 ? 5 : b.depth == 2 ? 3 : 2,
      );
    }
    for (final b in layout.boxes) {
      final r = RRect.fromRectAndRadius(b.rect, Radius.circular(b.depth == 0 ? 24 : 14));
      if (b.depth <= 1) {
        canvas.drawRRect(r.shift(const Offset(0, 2)), Paint()..color = Colors.black.withValues(alpha: .12));
        canvas.drawRRect(r, Paint()..color = b.color);
      } else {
        canvas.drawRRect(r, Paint()..color = Colors.white);
        canvas.drawRRect(
            r,
            Paint()
              ..color = b.color
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6);
      }
      final top = b.rect.top + _padV;
      b.label.paint(canvas, Offset(b.center.dx - b.label.width / 2, top));
      b.note?.paint(canvas, Offset(b.center.dx - b.note!.width / 2, top + b.label.height + 4));
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.layout != layout;
}

/// The drawn map, which the student can pan and zoom. Tapping an idea opens it.
class MindMapView extends StatefulWidget {
  final MindMap map;
  final void Function(MindNode, Color) onTap;
  const MindMapView({super.key, required this.map, required this.onTap});

  @override
  State<MindMapView> createState() => _MindMapViewState();
}

class _MindMapViewState extends State<MindMapView> {
  final _transform = TransformationController();
  _Layout? _layout;
  Size? _fittedTo;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final primary = Theme.of(context).colorScheme.primary;
    final layout = _layout ??= _Layout(widget.map.root, scaler, primary);
    return LayoutBuilder(builder: (context, c) {
      final view = c.biggest;
      if (_fittedTo != view) {
        // Start with the whole map in view (unless it would be unreadably small), centred.
        _fittedTo = view;
        final s = math.max(.35, math.min(1.0, math.min(view.width / layout.size.width, view.height / layout.size.height) * .96));
        final mid = layout.boxes.first.center.dy * s;
        _transform.value = Matrix4.identity()
          ..translateByDouble((view.width - layout.size.width * s) / 2, view.height / 2 - mid, 0, 1)
          ..scaleByDouble(s, s, 1, 1);
      }
      return ColoredBox(
        color: const Color(0xFFF7F9FC),
        child: InteractiveViewer(
          transformationController: _transform,
          constrained: false,
          boundaryMargin: EdgeInsets.all(math.max(view.width, view.height)),
          minScale: .2,
          maxScale: 3,
          child: GestureDetector(
            onTapUp: (d) {
              final b = layout.hit(d.localPosition);
              if (b != null) widget.onTap(b.node, b.color);
            },
            child: CustomPaint(size: layout.size, painter: _MapPainter(layout)),
          ),
        ),
      );
    });
  }
}

// ---------------------------------------------------------------- picture

/// A file name made from the title, without characters that file systems refuse.
String mindMapFileName(String title) {
  final name = title
      .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F\u200E\u200F\u202A-\u202E]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp(r'^[. ]+|[. ]+$'), '');
  // Android allows 255 bytes, and an Arabic letter takes two.
  final short = String.fromCharCodes(name.runes.take(60)).trim();
  return '${short.isEmpty ? 'خارطة مفاهيمية' : short}.png';
}

/// The whole map as a PNG, with its title above and the app's name below.
/// Notes are written in full, because a picture cannot be tapped to read more.
/// [summary] draws the coloured summary instead of the tree.
Future<Uint8List> renderMindMap(MindMap map, {String? subject, required Color primary, bool summary = false}) async {
  final Size body;
  final void Function(Canvas) paintBody;
  if (summary) {
    final layout = SummaryColumns(map.root);
    body = layout.size;
    paintBody = layout.paint;
  } else {
    final layout = _Layout(map.root, TextScaler.noScaling, primary, noteLines: null);
    body = layout.size;
    paintBody = (canvas) => _MapPainter(layout).paint(canvas, layout.size);
  }
  final width = math.max(body.width, 480.0);

  TextPainter text(String s, double size, Color color, [FontWeight weight = FontWeight.normal]) => TextPainter(
        text: TextSpan(text: s, style: TextStyle(fontSize: size, color: color, fontWeight: weight, height: 1.35)),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
      )..layout(maxWidth: width - 48);

  final title = text(bidiProse(map.title), 26, primary, FontWeight.bold);
  final under = subject == null ? null : text(subject, 16, const Color(0xFF616161));
  // The tree shows this note in its centre.
  final intro = summary && map.root.note != null ? text(bidiProse(map.root.note!), 15, const Color(0xFF616161)) : null;
  final brand = text('مُرشِد · رفيقك نحو التوجيهي', 15, primary, FontWeight.bold);
  final note = text(
      summary
          ? 'أُعدّ هذا الملخص بالذكاء الاصطناعي، فراجعه مع كتابك'
          : 'أُعدّت هذه الخارطة بالذكاء الاصطناعي، فراجعها مع كتابك',
      12, const Color(0xFF616161));

  final header = 24 + title.height + (under?.height ?? 0) + (intro?.height ?? 0);
  final footer = 12 + brand.height + note.height + 20;
  final size = Size(width, header + body.height + footer);
  // Sharp enough to zoom into, within what older phones can draw in one piece.
  final scale = math.min(3.0, 4096 / size.longestSide);

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(scale);
  canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
  void centred(TextPainter t, double y) => t.paint(canvas, Offset((width - t.width) / 2, y));
  centred(title, 24);
  if (under != null) centred(under, 24 + title.height);
  if (intro != null) centred(intro, header - intro.height);
  canvas
    ..save()
    ..translate((width - body.width) / 2, header);
  paintBody(canvas);
  canvas.restore();
  final bottom = header + body.height + 12;
  centred(brand, bottom);
  centred(note, bottom + brand.height);

  final picture = recorder.endRecording();
  final image = await picture.toImage((size.width * scale).floor(), (size.height * scale).floor());
  picture.dispose();
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return Uint8List.fromList(data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
  } finally {
    image.dispose();
  }
}
