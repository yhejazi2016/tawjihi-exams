import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'math_text.dart';
import 'models.dart';
import 'pdf_file.dart';
import 'ui.dart';

/// The two files a teacher prints: what the students get, and the answers.
enum PaperKind {
  questions('ورقة الأسئلة'),
  solutions('ورقة الحلول');

  final String label;
  const PaperKind(this.label);
}

/// An exam to print on paper.
class ExamPaper {
  final String title, subject;
  final int minutes;
  final List<Question> questions;

  /// How many of the exam's questions have left the bank and are not printed.
  final int missing;
  const ExamPaper({
    required this.title,
    required this.subject,
    required this.minutes,
    required this.questions,
    this.missing = 0,
  });
}

/// A problem the teacher can do something about, in words for them.
class PaperError implements Exception {
  final String message;
  const PaperError(this.message);
}

/// A4, in points.
const paperSize = Size(595, 842);
const _margin = 42.0, _top = 34.0, _footer = 46.0;
const _width = 595 - 2 * _margin;
const _room = 842 - _top - _footer;
const _gap = 15.0; // between questions
const _ink = Color(0xFF000000);
const _body = TextStyle(fontSize: 13, height: 1.5, color: _ink);
const _small = TextStyle(fontSize: 9.5, height: 1.4, color: Color(0xFF444444));

/// Reads left to right when most of its letters are Latin, as in English
/// exams. A formula inside an Arabic question does not turn it around.
TextDirection paperDirection(String text) {
  final arabic = RegExp(r'[\u0621-\u064A]').allMatches(text).length;
  final latin = RegExp('[A-Za-z]').allMatches(text).length;
  return latin > arabic ? TextDirection.ltr : TextDirection.rtl;
}

final _ltrRun = RegExp(r'[^\u0600-\u06FF\s][^\u0600-\u06FF]*[^\u0600-\u06FF\s]|[^\u0600-\u06FF\s]');

/// Like [bidi], but a bracket that opens or closes in the Arabic around a
/// formula, and the signs that join it to a word, stay with the Arabic:
/// "AB) على" and "F = الدفع".
String paperBidi(String text) => text.replaceAllMapped(_ltrRun, (m) {
  final s = m[0]!;
  var start = 0, end = s.length;
  // How many brackets in s[a..b] have no partner there.
  (int open, int close) loose(int a, int b) {
    var open = 0, close = 0;
    for (final c in s.substring(a, b).split('')) {
      if (c == '(') open++;
      if (c == ')') open > 0 ? open-- : close++;
    }
    return (open, close);
  }

  bool joins(int sign, int space) => end - start > 2 && '=/×÷+:.,!?'.contains(s[sign]) && s[space] == ' ';
  while (start < end && (joins(start, start + 1) || ' "«»'.contains(s[start]) || (s[start] == ')') || (s[start] == '(' && loose(start, end).$1 > 0))) {
    start++;
  }
  while (end > start &&
      (joins(end - 1, end - 2) || ' .,:!?"«»'.contains(s[end - 1]) || (s[end - 1] == '(') || (s[end - 1] == ')' && loose(start, end).$2 > 0))) {
    end--;
  }
  return '${s.substring(0, start)}\u202A${s.substring(start, end)}\u202C${s.substring(end)}';
});

String optionLetter(int i, TextDirection direction) =>
    (direction == TextDirection.ltr ? const ['a', 'b', 'c', 'd', 'e', 'f'] : const ['أ', 'ب', 'جـ', 'د', 'هـ', 'و'])[i % 6];

/// Draws the paper off screen and returns it as a PDF.
Future<(Uint8List, int pages)> renderPaper(
  ExamPaper paper,
  PaperKind kind, {
  required ui.FlutterView view,
  void Function(int page, int of)? onPage,
}) async {
  final images = kind == PaperKind.questions ? await _loadImages(paper.questions) : const <String, ui.Image>{};
  _Sheet? sheet;
  try {
    final blocks = kind == PaperKind.questions ? _questionBlocks(paper, images) : _solutionBlocks(paper);
    sheet = _Sheet(view);
    final sizes = await sheet.show([for (final b in blocks) for (final p in b.parts) SizedBox(width: _width, child: p)]);
    final pages = paginate([
      for (final (i, b) in blocks.indexed)
        (
          heights: [for (var k = 0, at = _before(blocks, i); k < b.parts.length; k++) sizes[at + k].height],
          keep: b.keep,
        ),
    ], room: _room, gap: _gap);
    final all = [for (final b in blocks) for (final p in b.parts) p];
    final name = kind == PaperKind.questions ? paper.title : '${kind.label}: ${paper.title}';
    await sheet.show([
      for (final (i, page) in pages.indexed)
        _page([
          for (final (part, space) in page) ...[
            SizedBox(height: space),
            // Only a part taller than a whole page is made smaller.
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: _room),
              child: FittedBox(fit: BoxFit.scaleDown, child: SizedBox(width: _width, child: all[part])),
            ),
          ],
        ], name, i + 1, pages.length),
    ]);
    final packed = <PdfPage>[];
    for (var i = 0; i < pages.length; i++) {
      onPage?.call(i + 1, pages.length);
      // Lets the progress text appear; a browser has one thread for everything.
      await Future<void>.delayed(const Duration(milliseconds: 16));
      // 216 dots per inch: sharp in print, and within what older phones draw in one piece.
      final image = await sheet.parts[i].toImage(pixelRatio: 3);
      try {
        final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        final rgba = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        packed.add(await compute(PdfPage.pack, (rgba, image.width, image.height)));
      } finally {
        image.dispose();
      }
    }
    return (buildPdf(packed, title: name, width: paperSize.width, height: paperSize.height), pages.length);
  } finally {
    sheet?.dispose();
    for (final i in images.values) {
      i.dispose();
    }
  }
}

int _before(List<_Block> blocks, int i) => blocks.take(i).fold(0, (n, b) => n + b.parts.length);

/// Where each part goes: for every page, the parts on it with the space above
/// each. A block marked `keep` moves to the next page rather than being cut,
/// as long as it fits on one; the others are cut between their parts.
List<List<(int part, double space)>> paginate(
  List<({List<double> heights, bool keep})> blocks, {
  required double room,
  required double gap,
}) {
  final pages = <List<(int, double)>>[[]];
  var used = 0.0, part = 0;
  void turn() {
    pages.add([]);
    used = 0;
  }

  for (final (:heights, :keep) in blocks) {
    final total = heights.fold(0.0, (a, b) => a + b);
    final space = pages.last.isEmpty ? 0.0 : gap;
    if (pages.last.isNotEmpty && used + space + total > room) {
      // A block that will be cut still needs its first two parts together.
      final start = heights.take(2).fold(0.0, (a, b) => a + b);
      if ((keep && total <= room) || used + space + start > room) turn();
    }
    for (final (i, full) in heights.indexed) {
      final h = math.min(full, room);
      var above = i == 0 && pages.last.isNotEmpty ? gap : 0.0;
      if (pages.last.isNotEmpty && used + above + h > room) {
        turn();
        above = 0;
      }
      pages.last.add((part++, above));
      used += above + h;
    }
  }
  return pages;
}

/// Pieces that belong together, such as a question with its figure and options.
class _Block {
  final List<Widget> parts;
  final bool keep;
  const _Block(this.parts, {this.keep = true});
}

List<_Block> _questionBlocks(ExamPaper paper, Map<String, ui.Image> images) => [
  _Block([
    _heading(paper, paper.title),
    const _StudentLine(),
    if (paper.questions.any((q) => !q.isWritten))
      const Padding(
        padding: EdgeInsets.only(top: 10),
        child: Text('في أسئلة الاختيار من متعدد، ضع دائرة حول رمز الإجابة الصحيحة.', style: _body),
      ),
  ]),
  for (final (i, q) in paper.questions.indexed) _question(i + 1, q, images[q.image]),
];

_Block _question(int number, Question q, ui.Image? image) {
  final direction = paperDirection(q.text);
  Widget part(Widget child, {double top = 0}) => Directionality(
    textDirection: direction,
    child: Padding(padding: EdgeInsets.only(top: top), child: child),
  );
  final lines = q.text.trim().split('\n');
  return _Block([
    for (final (k, line) in lines.indexed) part(_numbered(k == 0 ? '$number)' : '', _text(line, direction))),
    if (image != null)
      part(
        Center(
          child: ConstrainedBox(
            // Figures were cut from scans, so half a point for a dot is about their size on the original.
            constraints: BoxConstraints(maxWidth: math.min(_width * .8, image.width * .5), maxHeight: 230),
            child: AspectRatio(aspectRatio: image.width / image.height, child: RawImage(image: image, fit: BoxFit.contain)),
          ),
        ),
        top: 6,
      ),
    if (q.options.isNotEmpty)
      part(
        Padding(
          padding: const EdgeInsetsDirectional.only(start: _numberWidth),
          child: _Options([
            for (final (o, text) in q.options.indexed)
              _labelled('${optionLetter(o, direction)})', _option(text, direction)),
          ], direction),
        ),
        top: 5,
      ),
  ]);
}

List<_Block> _solutionBlocks(ExamPaper paper) => [
  _Block([
    _heading(paper, '${PaperKind.solutions.label}: ${paper.title}'),
    if (paper.questions.any((q) => !q.isWritten)) _AnswerKey(paper.questions),
  ]),
  for (final (i, q) in paper.questions.indexed) _solution(i + 1, q),
  const _Block([
    Text(
      'الإجابات والحلول من إعداد الذكاء الاصطناعي وليست مفتاح الإجابات الرسمي، ولا تتحمل وزارة التربية والتعليم أي '
      'مسؤولية عنها. راجعها قبل التصحيح.',
      style: _small,
    ),
  ]),
];

_Block _solution(int number, Question q) {
  final own = paperDirection(q.text);
  final lines = [
    if (q.isWritten) ...?q.modelAnswer?.trim().split('\n'),
    ...?q.explanation?.trim().split('\n'),
  ];
  final answered = !q.isWritten && q.answer >= 0 && q.answer < q.options.length;
  // In an Arabic solution a line of symbols alone keeps its own order; an
  // English one may be explained in Arabic.
  Widget line(String text) => own == TextDirection.rtl
      ? _text(text, textDirectionOf(text), align: TextAlign.right)
      : _text(text, paperDirection(text), align: TextAlign.left);

  final parts = [
    if (answered)
      _numbered(
        '$number)',
        _labelled('${optionLetter(q.answer, own)})', _option(q.options[q.answer], own, bold: true), bold: true),
      ),
    for (final (k, text) in lines.indexed) _numbered(k == 0 && !answered ? '$number)' : '', line(text)),
    if (!answered && lines.isEmpty) _numbered('$number)', const Text('لا يوجد حل لهذا السؤال في التطبيق.', style: _body)),
  ];
  return _Block([for (final p in parts) Directionality(textDirection: own, child: p)], keep: false);
}

Widget _text(String line, TextDirection direction, {TextAlign align = TextAlign.start}) {
  if (line.trim().isEmpty) return const SizedBox(height: 7);
  final plain = direction == TextDirection.ltr ? (String s) => s : paperBidi;
  final text = MathText(line, style: _body, plain: plain, plainDirection: direction, textAlign: align);
  // Fractions on lines under each other would touch.
  return line.contains(r'\frac') ? Padding(padding: const EdgeInsets.only(bottom: 4), child: text) : text;
}

/// Laid out as the exam screen does it: a lone formula keeps its own order but
/// stays next to its letter.
Widget _option(String text, TextDirection around, {bool bold = false}) => MathText(
  text,
  style: bold ? _body.copyWith(fontWeight: FontWeight.bold) : _body,
  plain: (s) => s,
  plainDirection: around == TextDirection.ltr ? around : textDirectionOf(text),
  textAlign: around == TextDirection.ltr ? TextAlign.left : TextAlign.right,
);

const _numberWidth = 27.0;

Widget _numbered(String number, Widget child) => Row(
  crossAxisAlignment: number.isEmpty ? CrossAxisAlignment.start : CrossAxisAlignment.baseline,
  textBaseline: TextBaseline.alphabetic,
  children: [
    SizedBox(width: _numberWidth, child: Text(number, style: _body.copyWith(fontWeight: FontWeight.bold))),
    Expanded(child: child),
  ],
);

Widget _labelled(String label, Widget child, {bool bold = false}) => Row(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.baseline,
  textBaseline: TextBaseline.alphabetic,
  children: [
    Text(label, style: bold ? _body.copyWith(fontWeight: FontWeight.bold) : _body),
    const SizedBox(width: 6),
    Flexible(child: child),
  ],
);

Widget _heading(ExamPaper paper, String title) => Column(
  children: [
    Text(title, textAlign: TextAlign.center, style: _body.copyWith(fontSize: 18, fontWeight: FontWeight.bold)),
    const SizedBox(height: 2),
    Text(
      '${paper.subject} · ${questionsCount(paper.questions.length)} · الزمن: ${paper.minutes} دقيقة',
      textAlign: TextAlign.center,
      style: _body,
    ),
    const SizedBox(height: 8),
  ],
);

class _StudentLine extends StatelessWidget {
  const _StudentLine();

  @override
  Widget build(BuildContext context) {
    Widget blank(String label, int flex) => Expanded(
      flex: flex,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 52),
            child: FittedBox(fit: BoxFit.scaleDown, child: Text('$label: ', style: _body)),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 5),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(width: .7, color: _ink))),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 2, 8),
      decoration: BoxDecoration(border: Border.all(width: .8, color: _ink), borderRadius: BorderRadius.circular(4)),
      child: Row(children: [blank('الاسم', 5), blank('الشعبة', 2), blank('التاريخ', 3), blank('العلامة', 2)]),
    );
  }
}

/// The letters of all the multiple choice answers together, for quick marking.
class _AnswerKey extends StatelessWidget {
  final List<Question> questions;
  const _AnswerKey(this.questions);

  @override
  Widget build(BuildContext context) => Wrap(
    textDirection: paperDirection(questions.map((q) => q.text).join()),
    alignment: WrapAlignment.center,
    spacing: 5,
    runSpacing: 5,
    children: [
      for (final (i, q) in questions.indexed)
        if (!q.isWritten && q.answer >= 0 && q.answer < q.options.length)
          Container(
            width: 46,
            padding: const EdgeInsets.symmetric(vertical: 1),
            decoration: BoxDecoration(border: Border.all(width: .6, color: _ink), borderRadius: BorderRadius.circular(3)),
            child: Column(
              children: [
                Text('${i + 1}', style: _small),
                Text(
                  optionLetter(q.answer, paperDirection(q.text)),
                  style: _body.copyWith(fontWeight: FontWeight.bold, height: 1.35),
                ),
              ],
            ),
          ),
    ],
  );
}

Widget _page(List<Widget> parts, String title, int number, int of) => Container(
  width: paperSize.width,
  height: paperSize.height,
  color: const Color(0xFFFFFFFF),
  padding: const EdgeInsets.fromLTRB(_margin, _top, _margin, 22),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: parts)),
      Container(height: .6, color: const Color(0xFF888888)),
      const SizedBox(height: 4),
      Row(
        children: [
          Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: _small)),
          const SizedBox(width: 12),
          Text('صفحة $number من $of', style: _small),
          const Expanded(child: Text('من تطبيق مُرشِد', textAlign: TextAlign.end, style: _small)),
        ],
      ),
    ],
  ),
);

/// The figures of the questions, at their full size. A paper that lacks one
/// cannot be solved, so a failed download stops the export.
Future<Map<String, ui.Image>> _loadImages(List<Question> questions) async {
  final images = <String, ui.Image>{};
  try {
    await Future.wait([
      for (final url in {for (final q in questions) ?q.image})
        () async {
          final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 30));
          if (res.statusCode != 200) throw http.ClientException('${res.statusCode}');
          final codec = await ui.instantiateImageCodec(res.bodyBytes);
          images[url] = (await codec.getNextFrame()).image;
          codec.dispose();
        }(),
    ]);
    return images;
  } catch (_) {
    for (final i in images.values) {
      i.dispose();
    }
    final missing = questions.indexWhere((q) => q.image != null && !images.containsKey(q.image)) + 1;
    throw PaperError('تعذّر تحميل صورة السؤال $missing. تأكد من الإنترنت وحاول مجدداً');
  }
}

/// A widget tree of its own that is never on screen. It ignores the phone's
/// text size and dark mode, so the same exam gives the same paper everywhere.
class _Sheet {
  _Sheet(ui.FlutterView view)
    : _view = RenderView(
        view: view,
        configuration: const ViewConfiguration(
          logicalConstraints: BoxConstraints(maxWidth: 595),
          physicalConstraints: BoxConstraints(maxWidth: 595),
        ),
      ) {
    _pipeline.rootNode = _view;
    _view.prepareInitialFrame();
  }

  final RenderView _view;
  final _pipeline = PipelineOwner();
  final _owner = BuildOwner(focusManager: FocusManager());
  RenderObjectToWidgetElement<RenderBox>? _root;

  /// What was given to [show], in order.
  List<RenderRepaintBoundary> parts = [];

  /// Lays out [widgets] one under the other and returns their sizes.
  Future<List<Size>> show(List<Widget> widgets) async {
    final found = List<RenderRepaintBoundary?>.filled(widgets.length, null);
    _root = RenderObjectToWidgetAdapter<RenderBox>(
      container: _view,
      child: MediaQuery(
        data: const MediaQueryData(size: paperSize),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: DefaultTextStyle(
            style: _body,
            child: OverflowBox(
              alignment: Alignment.topCenter,
              minWidth: 0,
              maxWidth: paperSize.width,
              minHeight: 0,
              maxHeight: double.infinity,
              fit: OverflowBoxFit.deferToChild,
              child: Column(
                // Not the last widgets with new contents, but new ones.
                key: UniqueKey(),
                mainAxisSize: MainAxisSize.min,
                children: [for (final (i, w) in widgets.indexed) _Probe((r) => found[i] = r, child: w)],
              ),
            ),
          ),
        ),
      ),
    ).attachToRenderTree(_owner, _root);
    await _settle();
    parts = [for (final r in found) r!];
    return [for (final r in parts) r.size];
  }

  void _flush() {
    _owner.buildScope(_root!);
    _owner.finalizeTree();
    _pipeline
      ..flushLayout()
      ..flushCompositingBits()
      ..flushPaint();
  }

  /// A browser downloads the fonts for Arabic digits and math signs when they
  /// are first laid out, and says so when they arrive.
  Future<void> _settle() async {
    _flush();
    if (!kIsWeb) return;
    var last = DateTime.now();
    final end = last.add(const Duration(seconds: 12));
    void changed() => last = DateTime.now();
    PaintingBinding.instance.systemFonts.addListener(changed);
    try {
      while (DateTime.now().isBefore(end) && DateTime.now().difference(last) < const Duration(milliseconds: 900)) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    } finally {
      PaintingBinding.instance.systemFonts.removeListener(changed);
    }
    _flush();
  }

  void dispose() {
    _root = RenderObjectToWidgetAdapter<RenderBox>(container: _view).attachToRenderTree(_owner, _root);
    _flush();
    _pipeline.rootNode = null;
    _view.dispose();
    _pipeline.dispose();
    _owner.focusManager.dispose();
  }
}

class _Probe extends SingleChildRenderObjectWidget {
  final void Function(RenderRepaintBoundary) found;
  const _Probe(this.found, {super.child});

  @override
  RenderRepaintBoundary createRenderObject(BuildContext context) {
    final r = RenderRepaintBoundary();
    found(r);
    return r;
  }
}

/// Options side by side, four or two to a row when they are short enough.
class _Options extends MultiChildRenderObjectWidget {
  final TextDirection direction;
  const _Options(List<Widget> children, this.direction) : super(children: children);

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderOptions(direction);
}

class _OptionData extends ContainerBoxParentData<RenderBox> {}

class _RenderOptions extends RenderBox
    with ContainerRenderObjectMixin<RenderBox, _OptionData>, RenderBoxContainerDefaultsMixin<RenderBox, _OptionData> {
  _RenderOptions(this.direction);
  final TextDirection direction;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _OptionData) child.parentData = _OptionData();
  }

  @override
  void performLayout() {
    final options = getChildrenAsList();
    final width = constraints.maxWidth;
    final widest = options.fold(0.0, (w, c) => math.max(w, c.getMaxIntrinsicWidth(double.infinity))) + 14;
    final columns = options.length > 1 && widest <= width / 4 ? 4 : options.length > 1 && widest <= width / 2 ? 2 : 1;
    final cell = width / columns;
    var y = 0.0;
    for (var i = 0; i < options.length; i += columns) {
      final row = options.sublist(i, math.min(i + columns, options.length));
      final up = <double>[];
      for (final c in row) {
        c.layout(BoxConstraints(maxWidth: columns == 1 ? cell : cell - 10), parentUsesSize: true);
        up.add(c.getDistanceToBaseline(TextBaseline.alphabetic) ?? c.size.height);
      }
      final base = up.reduce(math.max);
      var height = 0.0;
      for (final (k, c) in row.indexed) {
        final x = direction == TextDirection.rtl ? width - k * cell - c.size.width : k * cell;
        (c.parentData! as _OptionData).offset = Offset(x, y + base - up[k]);
        height = math.max(height, base - up[k] + c.size.height);
      }
      y += height + 3;
    }
    size = constraints.constrain(Size(width, y));
  }

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);
}
