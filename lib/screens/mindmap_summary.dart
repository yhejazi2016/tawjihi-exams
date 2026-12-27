import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../mindmap.dart';
import '../ui.dart';
import 'mindmap_screen.dart' show branchColors;

const _margin = 12.0, _pad = 10.0, _rowGap = 12.0, _lineGap = 8.0, _indent = 14.0, _dotSpace = 14.0;
const _ink = Color(0xFF212121), _grey = Color(0xFF616161);

/// One idea beside a heading. [depth] 0 has an arrow, deeper ones are indented.
class _Line {
  final MindNode node;
  final int depth;
  final TextPainter text;
  double top = 0;
  _Line(this.node, this.depth, this.text);

  /// Middle of the first line of text, where the arrow and the dot point.
  late final double _middle = text.computeLineMetrics().first.height / 2;
  double get anchor => top + _middle;
}

/// One main branch: its heading on the right, its ideas on the left.
class _Row {
  final MindNode node;
  final Color color;
  final TextPainter label;
  final TextPainter? note;
  final List<_Line> lines;
  Rect rect = Rect.zero, chip = Rect.zero;
  _Row(this.node, this.color, this.label, this.note, this.lines);
}

/// Lays a map out as a coloured summary: one framed row per main branch, read
/// from right to left. It uses the same ideas as the map, so it costs no request.
class SummaryLayout {
  final double width;
  final _rows = <_Row>[];
  late final double _textRight;
  late final Size size;

  /// [from] and [to] pick some of the main branches, for one column of a picture.
  SummaryLayout(MindNode root, this.width, TextScaler scaler, {int from = 0, int? to}) {
    TextPainter paint(List<TextSpan> spans, double maxWidth, [TextAlign align = TextAlign.start]) => TextPainter(
          text: TextSpan(children: spans),
          textDirection: TextDirection.rtl,
          textAlign: align,
          textScaler: scaler,
        )..layout(maxWidth: maxWidth);
    TextSpan span(String s, double size, Color color, [FontWeight weight = FontWeight.normal]) =>
        TextSpan(text: bidiProse(s), style: TextStyle(fontSize: size, color: color, fontWeight: weight, height: 1.4));

    final inner = width - 2 * _margin - 2 * _pad;
    final gap = width < 500 ? 34.0 : 60.0;
    TextSpan heading(MindNode n) => span(n.label, width < 500 ? 16 : 19, _ink, FontWeight.bold);

    // Headings share one width, wide enough not to split a long word.
    var chipW = inner * .32;
    for (final b in root.children) {
      final p = paint([heading(b)], double.infinity);
      chipW = math.max(chipW, p.minIntrinsicWidth + 2 * _pad + 2);
      p.dispose();
    }
    chipW = math.min(chipW, inner * .45);
    _textRight = _margin + _pad + inner - chipW - gap;
    final textW = _textRight - _margin - _pad;

    var y = _margin;

    for (var i = from; i < (to ?? root.children.length); i++) {
      final b = root.children[i];
      final lines = <_Line>[];
      void walk(MindNode n, int depth) {
        final size = depth == 0 ? 15.0 : 13.5;
        final w = textW - _dotSpace - depth * _indent;
        lines.add(_Line(
          n,
          depth,
          paint([
            span(n.label, size, _ink, n.note == null && depth > 0 ? FontWeight.normal : FontWeight.w600),
            if (n.note != null) span(': ${n.note}', size - 1, _grey),
          ], w),
        ));
        for (final c in n.children) {
          walk(c, math.min(depth + 1, 3));
        }
      }

      // A short note fits under its heading; a long one reads better as the first idea.
      final noteBelow = b.note != null && b.children.isNotEmpty && b.note!.length <= 40;
      if (b.note != null && !noteBelow) {
        lines.add(_Line(b, 0, paint([span(b.note!, 14, _ink)], textW - _dotSpace)));
      }
      for (final c in b.children) {
        walk(c, 0);
      }

      final labelW = (lines.isEmpty ? inner : chipW) - 2 * _pad;
      final row = _Row(
        b,
        branchColors[i % branchColors.length],
        paint([heading(b)], labelW, TextAlign.center),
        noteBelow ? paint([span(b.note!, 12.5, _grey)], labelW, TextAlign.center) : null,
        lines,
      );

      var linesH = 0.0;
      for (final l in lines) {
        if (linesH > 0) linesH += l.depth == 0 ? _lineGap : 3;
        l.top = linesH;
        linesH += l.text.height;
      }
      final chipH = row.label.height + (row.note?.height ?? 0) + 2 * _pad;
      final h = math.max(linesH, chipH);
      for (final l in lines) {
        l.top += y + _pad + (h - linesH) / 2;
      }
      row.rect = Rect.fromLTWH(_margin, y, width - 2 * _margin, h + 2 * _pad);
      final w = lines.isEmpty ? inner : chipW;
      row.chip = Rect.fromLTWH(_margin + _pad + inner - w, y + _pad, w, h);
      _rows.add(row);
      y = row.rect.bottom + _rowGap;
    }
    size = Size(width, y - _rowGap + _margin);
  }

  double _heightOf(int row) => _rows[row].rect.height + _rowGap;

  void dispose() {
    for (final r in _rows) {
      r.label.dispose();
      r.note?.dispose();
      for (final l in r.lines) {
        l.text.dispose();
      }
    }
  }

  /// The idea at [p] with its branch's colour, or null between rows.
  (MindNode, Color)? hit(Offset p) {
    for (final r in _rows) {
      if (!r.rect.contains(p)) continue;
      if (p.dx < _textRight + 4) {
        for (final l in r.lines) {
          if (p.dy >= l.top - 4 && p.dy <= l.top + l.text.height + 4) return (l.node, r.color);
        }
      }
      return (r.node, r.color);
    }
    return null;
  }

  void paint(Canvas canvas) {
    for (final r in _rows) {
      final frame = RRect.fromRectAndRadius(r.rect, const Radius.circular(12));
      final fill = Paint()..color = r.color;
      final stroke = Paint()
        ..color = r.color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.8;
      canvas
        ..drawRRect(frame, Paint()..color = Colors.white)
        ..drawRRect(frame, stroke)
        ..drawRRect(RRect.fromRectAndRadius(r.chip, const Radius.circular(10)),
            Paint()..color = r.color.withValues(alpha: .18));

      final textH = r.label.height + (r.note?.height ?? 0);
      final top = r.chip.center.dy - textH / 2;
      r.label.paint(canvas, Offset(r.chip.center.dx - r.label.width / 2, top));
      r.note?.paint(canvas, Offset(r.chip.center.dx - r.note!.width / 2, top + r.label.height));

      if (r.lines.isEmpty) continue;
      final from = r.chip.centerLeft;
      for (final l in r.lines) {
        final x = _textRight - l.depth * _indent;
        if (l.depth == 0) {
          final tip = Offset(_textRight + 5, l.anchor);
          final mid = (from.dx + tip.dx) / 2;
          canvas
            ..drawPath(
                Path()
                  ..moveTo(from.dx, from.dy)
                  ..cubicTo(mid, from.dy, mid, tip.dy, tip.dx + 5, tip.dy),
                stroke)
            ..drawPath(
                Path()
                  ..moveTo(tip.dx, tip.dy)
                  ..lineTo(tip.dx + 8, tip.dy - 4.5)
                  ..lineTo(tip.dx + 8, tip.dy + 4.5)
                  ..close(),
                fill);
        }
        canvas.drawCircle(Offset(x - 5, l.anchor), l.depth == 0 ? 3.5 : 2.2, fill);
        l.text.paint(canvas, Offset(x - _dotSpace - l.text.width, l.top));
      }
      canvas.drawCircle(from, 6, fill);
    }
  }
}

/// The summary for a picture. Long ones are set in two to four columns, right to
/// left, because one tall strip would be too narrow to read on a phone.
class SummaryColumns {
  static const _width = 720.0;
  final _columns = <SummaryLayout>[];
  late final Size size;

  SummaryColumns(MindNode root) {
    final single = SummaryLayout(root, _width, TextScaler.noScaling);
    final heights = [for (var i = 0; i < root.children.length; i++) single._heightOf(i)];
    single.dispose();

    var starts = [0], side = double.infinity;
    for (var n = 1; n <= math.min(4, heights.length); n++) {
      final (tried, tallest) = _split(heights, n);
      final longest = math.max(tallest, tried.length * _width);
      if (longest < side) {
        side = longest;
        starts = tried;
      }
      if (tallest <= 1.8 * tried.length * _width) break;
    }
    for (var i = 0; i < starts.length; i++) {
      _columns.add(SummaryLayout(root, _width, TextScaler.noScaling,
          from: starts[i], to: i + 1 < starts.length ? starts[i + 1] : null));
    }
    size = Size(_width * _columns.length, _columns.map((c) => c.size.height).reduce(math.max));
  }

  /// Where each of at most [n] columns starts so that the tallest is as short as possible.
  static (List<int>, double) _split(List<double> heights, int n) {
    if (heights.isEmpty) return ([0], 0);
    final caps = <double>[
      for (var i = 0; i < heights.length; i++)
        for (var j = i + 1; j <= heights.length; j++) heights.sublist(i, j).fold(0.0, (a, h) => a + h),
    ]..sort();
    for (final cap in caps) {
      final starts = [0];
      var sum = 0.0;
      for (var i = 0; i < heights.length; i++) {
        if (i > starts.last && sum + heights[i] > cap + .01) {
          starts.add(i);
          sum = 0;
        }
        sum += heights[i];
      }
      if (starts.length <= n && heights.every((h) => h <= cap + .01)) return (starts, cap);
    }
    return ([0], caps.last);
  }

  void paint(Canvas canvas) {
    for (var i = 0; i < _columns.length; i++) {
      canvas
        ..save()
        ..translate(size.width - (i + 1) * _width, 0);
      _columns[i].paint(canvas);
      canvas.restore();
    }
  }

  void dispose() {
    for (final c in _columns) {
      c.dispose();
    }
  }
}

class _SummaryPainter extends CustomPainter {
  final SummaryLayout layout;
  _SummaryPainter(this.layout);

  @override
  void paint(Canvas canvas, Size size) => layout.paint(canvas);

  @override
  bool shouldRepaint(_SummaryPainter old) => old.layout != layout;
}

/// The coloured summary on screen. Tapping an idea opens it, as on the map.
class SummaryView extends StatefulWidget {
  final MindMap map;
  final void Function(MindNode, Color) onTap;
  const SummaryView({super.key, required this.map, required this.onTap});

  @override
  State<SummaryView> createState() => _SummaryViewState();
}

class _SummaryViewState extends State<SummaryView> {
  SummaryLayout? _layout;
  TextScaler? _scaler;

  @override
  void dispose() {
    _layout?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return ColoredBox(
      color: const Color(0xFFF7F9FC),
      child: LayoutBuilder(builder: (context, c) {
        final width = math.min(c.maxWidth, 760.0);
        var layout = _layout;
        if (layout == null || layout.width != width || _scaler != scaler) {
          layout?.dispose();
          _scaler = scaler;
          layout = _layout = SummaryLayout(widget.map.root, width, scaler);
        }
        final shown = layout;
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Center(
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  bidiProse(widget.map.title),
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                ),
              ),
              if (widget.map.root.note != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Text(bidiProse(widget.map.root.note!),
                      textAlign: TextAlign.center, style: const TextStyle(color: _grey, height: 1.5)),
                ),
              GestureDetector(
                onTapUp: (d) {
                  final hit = shown.hit(d.localPosition);
                  if (hit != null) widget.onTap(hit.$1, hit.$2);
                },
                child: CustomPaint(size: shown.size, painter: _SummaryPainter(shown)),
              ),
            ]),
          ),
        );
      }),
    );
  }
}
