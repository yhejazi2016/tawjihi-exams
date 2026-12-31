import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../secant.dart';

class PlotColors {
  static bool _dark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
  static Color a(BuildContext c) => _dark(c) ? const Color(0xFF90CAF9) : const Color(0xFF1565C0);
  static Color b(BuildContext c) => _dark(c) ? const Color(0xFFFFAB91) : const Color(0xFFD84315);
  static Color tangent(BuildContext c) => _dark(c) ? const Color(0xFFA5D6A7) : const Color(0xFF2E7D32);
}

/// The part of the plane in the picture.
class PlotView {
  final double x0, x1, y0, y1;
  const PlotView(this.x0, this.x1, this.y0, this.y1);

  /// Both points with room around them, and the axes when they are near.
  factory PlotView.of(Secant s) {
    var x0 = min(s.x1, s.x2) - 1.5, x1 = max(s.x1, s.x2) + 1.5;
    if (x1 - x0 < 6) {
      final more = (6 - (x1 - x0)) / 2;
      x0 -= more;
      x1 += more;
    }
    if (x0 > -.6 && x0 < 3) x0 = -.6;
    if (x1 < .6 && x1 > -3) x1 = .6;
    var y0 = min(s.y1, s.y2), y1 = max(s.y1, s.y2);
    final span = max(y1 - y0, 3.0);
    y0 -= span * .45;
    y1 += span * .45;
    if (y0 > 0 && y0 < span) y0 = -span * .15;
    if (y1 < 0 && y1 > -span) y1 = span * .15;
    return PlotView(x0, x1, y0, y1);
  }

  /// So near أ that the curve looks straight.
  factory PlotView.near(Secant s) {
    final half = 1.7 * s.dx.abs();
    final tall = half * max(1.0, max(s.rate.abs(), s.tangent.abs())) * 1.1;
    return PlotView(s.x1 - half, s.x1 + half, s.y1 - tall, s.y1 + tall);
  }
}

/// The curve with أ and ب, the secant through them and the tangent at أ.
/// As in the math books, س grows to the right.
class SecantPlot extends StatelessWidget {
  final Secant s;
  final PlotView view;
  final double height;
  final bool secant, tangent;

  /// Called with the س under the finger.
  final ValueChanged<double>? onDrag;
  const SecantPlot(this.s, {
    super.key,
    required this.view,
    required this.height,
    required this.secant,
    required this.tangent,
    this.onDrag,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label:
          'منحنى الاقتران، وعليه النقطة أ عند ${decimal(s.x1, 2)} والنقطة ب عند ${decimal(s.x2, 2)}'
          '${secant ? '، وميل القاطع ${decimal(s.rate, 2)}' : ''}',
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(builder: (context, box) {
          void drag(Offset at) => onDrag!(view.x0 + at.dx / box.maxWidth * (view.x1 - view.x0));
          return GestureDetector(
            onHorizontalDragStart: onDrag == null ? null : (d) => drag(d.localPosition),
            onHorizontalDragUpdate: onDrag == null ? null : (d) => drag(d.localPosition),
            child: CustomPaint(
              size: Size.infinite,
              painter: _Painter(
                s, view,
                secant: secant,
                tangent: tangent,
                a: PlotColors.a(context),
                b: PlotColors.b(context),
                green: PlotColors.tangent(context),
                ink: theme.colorScheme.onSurface,
                paper: theme.colorScheme.surfaceContainerLow,
                text: theme.textTheme.bodyMedium!,
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _Painter extends CustomPainter {
  final Secant s;
  final PlotView v;
  final bool secant, tangent;
  final Color a, b, green, ink, paper;
  final TextStyle text;
  _Painter(this.s, this.v, {
    required this.secant,
    required this.tangent,
    required this.a,
    required this.b,
    required this.green,
    required this.ink,
    required this.paper,
    required this.text,
  });

  static double _nice(double least) {
    final p = pow(10, (log(least) / ln10).floor()).toDouble();
    return [1, 2, 5, 10].map((k) => k * p).firstWhere((d) => d >= least - 1e-12);
  }

  void _write(Canvas c, String t, Offset at, Color color, {double size = 11, bool bold = false, Alignment align = Alignment.center}) {
    final p = TextPainter(
      text: TextSpan(
        text: t,
        style: text.copyWith(
          color: color, fontSize: size, height: 1, fontWeight: bold ? FontWeight.bold : null,
          shadows: [for (final d in const [Offset(1, 0), Offset(-1, 0), Offset(0, 1), Offset(0, -1)]) Shadow(color: paper, offset: d * 1.5)],
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    p.paint(c, at - Offset(p.width * (align.x + 1) / 2, p.height * (align.y + 1) / 2));
    p.dispose();
  }

  void _dashed(Canvas c, Offset from, Offset to, Paint pen) {
    final length = (to - from).distance;
    if (length < 1) return;
    final unit = (to - from) / length;
    for (var d = 0.0; d < length; d += 11) {
      c.drawLine(from + unit * d, from + unit * min(d + 7, length), pen);
    }
  }

  @override
  void paint(Canvas c, Size size) {
    double px(double x) => (x - v.x0) / (v.x1 - v.x0) * size.width;
    double py(double y) => size.height - (y - v.y0) / (v.y1 - v.y0) * size.height;
    Offset at(double x, double y) => Offset(px(x), py(y));
    Paint pen(Color color, double width) => Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Grid and axes. An axis out of the picture leaves its numbers at the edge.
    final grid = pen(ink.withValues(alpha: .08), 1), axis = pen(ink.withValues(alpha: .6), 1.4);
    final soft = ink.withValues(alpha: .7);
    final axisX = px(0).clamp(0.0, size.width), axisY = py(0).clamp(0.0, size.height);
    final stepX = _nice((v.x1 - v.x0) / size.width * 34), stepY = _nice((v.y1 - v.y0) / size.height * 26);
    final numbers = <(String, Offset, Alignment)>[];
    int places(double step) => step >= 1 ? 0 : (-log(step) / ln10).ceil();
    for (var i = (v.x0 / stepX).ceil(); i * stepX <= v.x1; i++) {
      final x = px(i * stepX);
      c.drawLine(Offset(x, 0), Offset(x, size.height), grid);
      if (i != 0 && x > 12 && x < size.width - 26) {
        numbers.add((decimal(i * stepX, places(stepX)), Offset(x, min(axisY + 4, size.height - 14)), Alignment.topCenter));
      }
    }
    for (var i = (v.y0 / stepY).ceil(); i * stepY <= v.y1; i++) {
      final y = py(i * stepY);
      c.drawLine(Offset(0, y), Offset(size.width, y), grid);
      if (i != 0 && y > 22 && y < size.height - 16) {
        final left = axisX < 40;
        numbers.add((
          decimal(i * stepY, places(stepY)),
          Offset(left ? axisX + 5 : axisX - 5, y),
          left ? Alignment.centerLeft : Alignment.centerRight,
        ));
      }
    }
    if (v.y0 <= 0 && v.y1 >= 0) {
      c.drawLine(Offset(0, axisY), Offset(size.width, axisY), axis);
      _write(c, 'س', Offset(size.width - 12, axisY - 12), ink, size: 15, bold: true);
    }
    if (v.x0 <= 0 && v.x1 >= 0) {
      c.drawLine(Offset(axisX, 0), Offset(axisX, size.height), axis);
      _write(c, 'ص', Offset(axisX + 13, 12), ink, size: 15, bold: true);
    }
    for (final (t, o, align) in numbers) {
      _write(c, t, o, soft, align: align);
    }

    // The curve, one dot per pixel, kept near the picture.
    final path = Path();
    final (lo, hi) = s.curve.around(s.x1);
    var on = false;
    for (var i = 0.0; i <= size.width; i++) {
      var x = v.x0 + i / size.width * (v.x1 - v.x0);
      if (x < lo) {
        // A curve that starts inside the picture starts exactly there.
        if (s.curve.over != 0 || x + (v.x1 - v.x0) / size.width < lo) continue;
        x = lo;
      }
      if (x > hi) break;
      final y = s.curve.at(x);
      if (!y.isFinite) continue;
      final o = Offset(px(x), py(y).clamp(-size.height * 4, size.height * 5));
      on ? path.lineTo(o.dx, o.dy) : path.moveTo(o.dx, o.dy);
      on = true;
    }
    c.drawPath(path, pen(a, 3));

    Offset lineAt(double m, double x) => at(x, s.y1 + m * (x - s.x1));
    final pa = at(s.x1, s.y1), pb = at(s.x2, s.y2);
    if (secant) {
      // Δس then Δص, as the books draw them.
      final corner = at(s.x2, s.y1), thin = pen(ink.withValues(alpha: .55), 1.5);
      _dashed(c, pa, corner, thin);
      _dashed(c, corner, pb, thin);
      c.drawLine(lineAt(s.rate, v.x0), lineAt(s.rate, v.x1), pen(b, 2.6));
      final up = s.dy >= 0;
      if ((corner - pa).distance > 34) {
        _write(c, 'Δس', Offset((pa.dx + corner.dx) / 2, pa.dy + (up ? 11 : -11)), ink, size: 13, bold: true);
      }
      if ((pb - corner).distance > 26) {
        _write(c, 'Δص', Offset(corner.dx + (s.dx > 0 ? 17 : -17), (pb.dy + corner.dy) / 2), ink, size: 13, bold: true);
      }
    }
    if (tangent) _dashed(c, lineAt(s.tangent, v.x0), lineAt(s.tangent, v.x1), pen(green, 2.6));

    for (final (p, color, name, side) in [(pa, a, 'أ', -s.dx.sign), (pb, b, 'ب', s.dx.sign)]) {
      c.drawCircle(p, 8.5, Paint()..color = paper);
      c.drawCircle(p, 6.5, Paint()..color = color);
      final apart = (pb - pa).distance > 18;
      final dy = p.dy < 26 ? 18.0 : -16.0;
      _write(c, name, p + Offset(apart ? side * 9 : side * 14, dy), color, size: 17, bold: true);
    }
  }

  @override
  bool shouldRepaint(_Painter old) => true;
}
