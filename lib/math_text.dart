import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'ui.dart';

/// Arabic text with formulas written the way the Palestinian math books print
/// them: right to left, with stacked fractions, mirrored roots, integrals and
/// matrices.
///
/// Formulas sit between dollar signs in a small TeX-like notation, in reading
/// order (the first thing read, on the right, comes first):
///
///     $ق′(س) = \frac{١}{١ + س^٢}$       fraction, prime, power
///     $س_١$  $\sqrt{س}$  $\sqrt[٣]{س}$   index, roots
///     $\int_{١}^{٥} ق(س) دس$            integral, limits optional
///     $\sum_{ر=١}^{ن}$  $\lim_{س → ٢}$  sum, limit (نهـا)
///     $\ln(س)$                          natural logarithm (لو هـ)
///     $\mat{١ & ٢ \\ ٣ & ٤}$  $\det{…}$ matrix, determinant
///     $\cases{س ، & س > ٠ \\ …}$        piecewise function
///     $\left[ ٠ ، \frac{π}{٣} \right]$  brackets that grow and never break
///
/// Letters next to each other form one word (جتا, دس); a space separates two
/// symbols (ب س). Text without a formula is shown exactly as before.
class MathText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  /// How text without formulas is laid out: [bidi] or [bidiProse].
  final String Function(String) plain;
  final TextDirection? plainDirection;

  const MathText(this.text, {super.key, this.style, this.textAlign, this.plain = bidi, this.plainDirection});

  @override
  State<MathText> createState() => _MathTextState();
}

class _MathTextState extends State<MathText> {
  // On the web, fonts for Arabic digits and math signs arrive after the first
  // frame; formulas measured before that are measured again.
  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_fontsChanged);
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_fontsChanged);
    super.dispose();
  }

  void _fontsChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final MathText(:text, :style, :textAlign, :plain, :plainDirection) = widget;
    if (!text.contains(r'$')) {
      return Text(plain(text), style: style, textAlign: textAlign, textDirection: plainDirection);
    }
    final base = DefaultTextStyle.of(context).style.merge(style);
    // One paragraph per line: a formula before a line break is misplaced
    // when both are in the same right-to-left paragraph.
    final lines = [for (final l in text.split('\n')) _line(l, base)];
    return Semantics(
      label: spokenMath(text),
      excludeSemantics: true,
      child: lines.length == 1
          ? lines.single
          : Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, spacing: 4, children: lines),
    );
  }

  Widget _line(String line, TextStyle base) {
    final parts = line.split(r'$');
    return Text.rich(
      TextSpan(children: [
        for (var i = 0; i < parts.length; i++)
          if (i.isEven)
            TextSpan(text: parts[i])
          else
            for (final box in _Parser(parts[i], base).chunks())
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: _Formula(box),
              ),
      ]),
      style: widget.style,
      textAlign: widget.textAlign,
      textDirection: TextDirection.rtl,
    );
  }
}

/// The text without layout commands, for screen readers.
String spokenMath(String text) {
  var s = text;
  final frac = RegExp(r'\\frac\{([^{}]*)\}\{([^{}]*)\}');
  while (frac.hasMatch(s)) {
    s = s.replaceAllMapped(frac, (m) => '(${m[1]}) على (${m[2]})');
  }
  const words = {
    r'\int': 'تكامل ', r'\sum': 'مجموع ', r'\lim': 'نهاية ', r'\sqrt': 'جذر ', r'\ln': 'لوغاريتم ',
    r'\mat': 'مصفوفة ', r'\det': 'محدد ', r'\cases': '', r'\left': '', r'\right': '', r'\\': ' ؛ ',
  };
  words.forEach((k, v) => s = s.replaceAll(k, v));
  return s.replaceAll(RegExp(r'[$\\&]'), ' ').replaceAll(RegExp(r'[{}]'), ' ').replaceAll(RegExp(' +'), ' ');
}

// ---------------------------------------------------------------- layout

/// A laid out piece of a formula. [up] and [down] are measured from the
/// baseline; [paint] gets the left end of the baseline.
abstract class _Box {
  double get w;
  double get up;
  double get down;
  void paint(Canvas c, double x, double y);
}

class _Space extends _Box {
  _Space(this.w);
  @override
  final double w;
  @override
  double get up => 0;
  @override
  double get down => 0;
  @override
  void paint(Canvas c, double x, double y) {}
}

class _Glyphs extends _Box {
  _Glyphs(String text, TextStyle style, {this.flip = false, double upEm = .78, double downEm = .3})
      : _p = TextPainter(
          text: TextSpan(text: text, style: style.copyWith(height: 1, letterSpacing: 0)),
          textDirection: flip ? TextDirection.ltr : TextDirection.rtl,
        )..layout(),
        up = style.fontSize! * upEm,
        down = style.fontSize! * downEm;
  final TextPainter _p;
  final bool flip;
  @override
  final double up, down;
  @override
  double get w => _p.width;
  @override
  void paint(Canvas c, double x, double y) {
    final top = y - _p.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    if (!flip) return _p.paint(c, Offset(x, top));
    c
      ..save()
      ..translate(x + w, top)
      ..scale(-1, 1);
    _p.paint(c, Offset.zero);
    c.restore();
  }
}

/// Children in reading order, the first on the right.
class _Row extends _Box {
  _Row(this.items)
      : w = items.fold(0, (a, b) => a + b.w),
        up = items.fold(0, (a, b) => math.max(a, b.up)),
        down = items.fold(0, (a, b) => math.max(a, b.down));
  final List<_Box> items;
  @override
  final double w, up, down;
  @override
  void paint(Canvas c, double x, double y) {
    var right = x + w;
    for (final b in items) {
      right -= b.w;
      b.paint(c, right, y);
    }
  }
}

/// Anything placed by hand: children with offsets, plus strokes.
class _Custom extends _Box {
  _Custom(this.w, this.up, this.down, this._paint);
  @override
  final double w, up, down;
  final void Function(Canvas c, double x, double y) _paint;
  @override
  void paint(Canvas c, double x, double y) => _paint(c, x, y);
}

class _Formula extends LeafRenderObjectWidget {
  const _Formula(this.box);
  final _Box box;
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFormula(box);
  @override
  void updateRenderObject(BuildContext context, _RenderFormula r) => r.box = box;
}

class _RenderFormula extends RenderBox {
  _RenderFormula(this._box);
  _Box _box;
  set box(_Box b) {
    _box = b;
    markNeedsLayout();
  }

  /// A formula wider than the screen shrinks to fit.
  double _scale(BoxConstraints c) => _box.w > c.maxWidth ? c.maxWidth / _box.w : 1;
  Size _sizeFor(BoxConstraints c) => Size(_box.w, _box.up + _box.down) * _scale(c);

  @override
  double computeMinIntrinsicWidth(double height) => _box.w;
  @override
  double computeMaxIntrinsicWidth(double height) => _box.w;
  @override
  double computeMinIntrinsicHeight(double width) => _sizeFor(BoxConstraints(maxWidth: width)).height;
  @override
  double computeMaxIntrinsicHeight(double width) => _sizeFor(BoxConstraints(maxWidth: width)).height;
  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(_sizeFor(constraints));
  @override
  double? computeDryBaseline(BoxConstraints constraints, TextBaseline baseline) => _box.up * _scale(constraints);
  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) => _box.up * _scale(constraints);
  @override
  void performLayout() => size = computeDryLayout(constraints);

  @override
  void paint(PaintingContext context, Offset offset) {
    final s = _scale(constraints);
    context.canvas
      ..save()
      ..translate(offset.dx, offset.dy)
      ..scale(s);
    _box.paint(context.canvas, 0, _box.up);
    context.canvas.restore();
  }
}

// ---------------------------------------------------------------- parser

final _token = RegExp(r'\\[a-z]+|\\\\|\\[{},]|[٠-٩]+(?:[.٫][٠-٩]+)?|[0-9]+(?:\.[0-9]+)?|[\u0621-\u064A]+|\s+|.', dotAll: true);
final _letters = RegExp(r'^[\u0621-\u064A]+$');
final _digits = RegExp(r'^[٠-٩0-9]');
const _relations = '=≠<>≤≥∈∉⟹⟺≈';
const _operators = '+−×÷±·∘';
const _opening = '([';

class _Parser {
  _Parser(String source, this.style)
      : _t = [for (final m in _token.allMatches(source.trim())) m[0]!];

  final TextStyle style;
  final List<String> _t;
  int _i = 0;

  String? get _peek => _i < _t.length ? _t[_i] : null;

  TextStyle _sized(double size) => style.copyWith(fontSize: size);
  double get _size => style.fontSize ?? 14;

  /// The formula in pieces, so a long one can wrap between them: a piece
  /// starts at a relation, or at a plus or minus outside any brackets.
  List<_Box> chunks() {
    final out = <_Box>[];
    _sequence(_size, onBreak: out.add);
    return out;
  }

  _Box _group(double size) {
    while (_peek?.trim().isEmpty ?? false) {
      _i++;
    }
    if (_peek == '{') {
      _i++;
      final b = _sequence(size, end: const {'}'});
      _i++;
      return b;
    }
    return _atom(size, _t[_i++]);
  }

  /// Reads symbols until one of [end] (left unread) or the end of the text.
  _Box _sequence(double size, {Set<String> end = const {}, void Function(_Box)? onBreak}) {
    var row = <_Box>[];
    var depth = 0;
    var bars = false; // inside |…|
    var operand = false; // the last symbol was one, so "−" here is binary
    var word = false; // the last symbol was letters
    var spaced = false;
    void flush() {
      if (row.isEmpty) return;
      onBreak!(_Row(row));
      row = [];
    }

    while (_i < _t.length && !end.contains(_peek)) {
      final t = _t[_i++];
      if (t.trim().isEmpty) {
        spaced = true;
        continue;
      }
      if (t == '^' || t == '_') {
        String? sup, sub;
        _Box? supBox, subBox;
        void read(String k) {
          final b = _group(math.max(size * .68, 8));
          if (k == '^') {
            sup = k;
            supBox = b;
          } else {
            sub = k;
            subBox = b;
          }
        }

        read(t);
        if ((_peek == '^' && sup == null) || (_peek == '_' && sub == null)) read(_t[_i++]);
        final base = row.isEmpty ? _Space(0) : row.removeLast();
        row.add(_scripts(base, supBox, subBox, size));
        operand = true;
        continue;
      }
      if (t == '′' || t == '″' || t == '‴') {
        row.add(_primes('′″‴'.indexOf(t) + 1, size));
        continue;
      }
      final relation = _relations.contains(t);
      final operator = _operators.contains(t);
      if (relation || (operator && operand)) {
        // A long formula may wrap before this sign.
        // Short starts such as "س >" stay with what follows.
        final long = row.fold(0.0, (a, b) => a + b.w) > size * 3;
        if (onBreak != null && depth == 0 && operand && long && !'×÷·∘'.contains(t)) flush();
        final gap = size * (t == '·' || t == '∘' ? .16 : relation ? .28 : .2);
        row
          ..add(_Space(row.isEmpty && !operand ? 0 : gap))
          ..add(_atom(size, t))
          ..add(_Space(gap));
        operand = word = false;
        spaced = false;
        continue;
      }
      if (t == '،' || t == '؛') {
        row
          ..add(_atom(size, t))
          ..add(_Space(size * .3));
        if (onBreak != null && depth == 0) flush();
        operand = word = false;
        spaced = false;
        continue;
      }
      final isWord = _letters.hasMatch(t) || t == r'\ln' || t == r'\lim' || t == r'\int' || t == r'\sum';
      if ((word && spaced && (isWord || _digits.hasMatch(t) || t.startsWith(r'\'))) ||
          (operand && isWord && spaced)) {
        row.add(_Space(size * .24));
      }
      if (t == '(' || t == '[' || t == r'\{') depth++;
      if (t == ')' || t == ']' || t == r'\}') depth--;
      row.add(_atom(size, t));
      if (t == '|') bars = !bars;
      operand = !(_opening.contains(t) || (t == '|' && bars) || t == r'\{' || operator);
      word = isWord;
      spaced = false;
    }
    if (onBreak != null) {
      flush();
      return _Space(0);
    }
    return _Row(row);
  }

  _Box _atom(double size, String t) {
    final st = _sized(size);
    switch (t) {
      case r'\frac':
        final small = math.max(size * .86, 9.0);
        return _fraction(_group(small), _group(small), size);
      case r'\sqrt':
        _Box? index;
        if (_peek == '[') {
          _i++;
          index = _sequence(math.max(size * .6, 8), end: const {']'});
          _i++;
        }
        return _root(_group(size), index, size);
      case r'\int':
        return _withLimits(_Glyphs('∫', _sized(size * 1.45), flip: true, upEm: .74, downEm: .2), size);
      case r'\sum':
        return _withLimits(_Glyphs('∑', _sized(size * 1.25), flip: true, upEm: .76, downEm: .16), size);
      case r'\lim':
        return _withLimits(_Glyphs('نهـــا', st, downEm: .12), size);
      case r'\ln':
        return _Row([
          _scripts(_Glyphs('لـو', st), null, _Glyphs('هـ', _sized(math.max(size * .62, 8)), upEm: .5, downEm: .2), size),
          _Space(size * .06),
        ]);
      case r'\mat':
        return _fenced(_grid(size), '[', ']', size);
      case r'\det':
        return _fenced(_grid(size), '|', '|', size);
      case r'\cases':
        return _fenced(_grid(size, columnGap: .5, start: true), '{', '', size);
      case r'\left':
        final open = _delimiter();
        final inner = _sequence(size, end: const {r'\right'});
        _i++;
        return _fenced(inner, open, _delimiter(), size);
      case r'\,':
        return _Space(size * .3);
      case r'\{':
        return _Glyphs('{', st);
      case r'\}':
        return _Glyphs('}', st);
      case '→':
        return _Glyphs('←', st);
      case '⟹':
        return _Glyphs('⟸', st);
    }
    // Brackets and signs such as "<" are mirrored by the text engine itself.
    return _digits.hasMatch(t) ? _Glyphs(t, st, upEm: .74, downEm: .06) : _Glyphs(t, st);
  }

  String _delimiter() {
    while (_t[_i].trim().isEmpty) {
      _i++;
    }
    return _t[_i++].replaceAll(r'\', '');
  }

  Paint _pen(double size) => Paint()
    ..color = style.color ?? const Color(0xFF000000)
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(size * .06, 1)
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  double _axis(double size) => size * .3;

  _Box _scripts(_Box base, _Box? sup, _Box? sub, double size) {
    final rise = math.max(size * .4, base.up - size * .34);
    final drop = math.max(size * .26, base.down - size * .12);
    final gap = size * .05;
    final sw = math.max(sup?.w ?? 0, sub?.w ?? 0);
    return _Custom(
      base.w + sw + gap,
      math.max(base.up, sup == null ? 0 : rise + sup.up),
      math.max(base.down, sub == null ? 0 : drop + sub.down),
      (c, x, y) {
        base.paint(c, x + sw + gap, y);
        sup?.paint(c, x + sw - sup.w, y - rise);
        sub?.paint(c, x + sw - sub.w, y + drop);
      },
    );
  }

  /// The derivative mark: a slanted stroke over the left of the symbol.
  _Box _primes(int count, double size) {
    final step = size * .17;
    return _Custom(size * .22 + step * (count - 1), size * .95, 0, (c, x, y) {
      for (var k = 0; k < count; k++) {
        final left = x + size * .02 + k * step;
        c.drawLine(Offset(left, y - size * .6), Offset(left + size * .2, y - size * .9), _pen(size));
      }
    });
  }

  _Box _fraction(_Box top, _Box bottom, double size) {
    final axis = _axis(size), pad = size * .1, side = size * .08;
    final w = math.max(top.w, bottom.w) + 2 * pad;
    return _Custom(
      w + 2 * side,
      axis + pad + top.down + top.up,
      math.max(0, pad + bottom.up + bottom.down - axis),
      (c, x, y) {
        final l = x + side;
        c.drawLine(Offset(l, y - axis), Offset(l + w, y - axis), _pen(size)..strokeCap = StrokeCap.butt);
        top.paint(c, l + (w - top.w) / 2, y - axis - pad - top.down);
        bottom.paint(c, l + (w - bottom.w) / 2, y - axis + pad + bottom.up);
      },
    );
  }

  _Box _root(_Box body, _Box? index, double size) {
    final pad = size * .1, tick = size * .55;
    final up = body.up + pad;
    final extra = index == null ? 0.0 : math.max(0.0, index.w - tick * .45);
    return _Custom(body.w + 2 * pad + tick + extra, up + pad, body.down, (c, x, y) {
      final right = x + body.w + 2 * pad; // where the tick starts
      final bottom = y + math.min(body.down, size * .12);
      c.drawPath(
        Path()
          ..moveTo(x, y - up)
          ..lineTo(right, y - up)
          ..lineTo(right + tick * .45, bottom)
          ..lineTo(right + tick * .75, y - size * .32)
          ..lineTo(right + tick * .95, y - size * .24),
        _pen(size),
      );
      body.paint(c, x + pad, y);
      index?.paint(c, right + tick * .5, y - size * .5);
    });
  }

  /// Limits go above and below the sign, as the exam papers print them.
  _Box _withLimits(_Box sign, double size) {
    _Box? over, under;
    while (_peek == '^' || _peek == '_') {
      final k = _t[_i++];
      final b = _group(math.max(size * .62, 8));
      k == '^' ? over = b : under = b;
    }
    final w = [sign.w, over?.w ?? 0.0, under?.w ?? 0.0].reduce(math.max), gap = size * .06;
    return _Custom(
      w + size * .1,
      sign.up + (over == null ? 0 : 3 * gap + over.down + over.up),
      sign.down + (under == null ? 0 : 3 * gap + under.up + under.down),
      (c, x, y) {
        final l = x + size * .1;
        sign.paint(c, l + (w - sign.w) / 2, y);
        over?.paint(c, l + (w - over.w) / 2, y - sign.up - gap - over.down);
        under?.paint(c, l + (w - under.w) / 2, y + sign.down + gap + under.up);
      },
    );
  }

  /// Rows separated by "\\" and columns by "&", the first column on the right.
  _Box _grid(double size, {double columnGap = .8, bool start = false}) {
    while (_t[_i].trim().isEmpty) {
      _i++;
    }
    _i++; // {
    final rows = <List<_Box>>[[]];
    while (true) {
      rows.last.add(_sequence(size, end: const {'&', r'\\', '}'}));
      final t = _t[_i++];
      if (t == '}') break;
      if (t == r'\\') rows.add([]);
    }
    final columns = rows.map((r) => r.length).reduce(math.max);
    double cell(List<_Box> r, int k) => k < r.length ? r[k].w : 0;
    final widths = [for (var k = 0; k < columns; k++) rows.map((r) => cell(r, k)).reduce(math.max)];
    final ups = [for (final r in rows) r.map((b) => b.up).fold(size * .74, math.max)];
    final downs = [for (final r in rows) r.map((b) => b.down).fold(size * .12, math.max)];
    final gap = size * columnGap, leading = size * .28;
    final w = widths.reduce((a, b) => a + b) + gap * (columns - 1);
    var h = leading * (rows.length - 1);
    for (var r = 0; r < rows.length; r++) {
      h += ups[r] + downs[r];
    }
    final up = h / 2 + _axis(size);
    return _Custom(w, up, h - up, (c, x, y) {
      var top = y - up;
      for (var r = 0; r < rows.length; r++) {
        var right = x + w;
        for (var k = 0; k < rows[r].length; k++) {
          final b = rows[r][k];
          b.paint(c, start ? right - b.w : right - widths[k] / 2 - b.w / 2, top + ups[r]);
          right -= widths[k] + gap;
        }
        top += ups[r] + downs[r] + leading;
      }
    });
  }

  _Box _fenced(_Box inner, String open, String close, double size) {
    // Brackets around one line of text are ordinary characters.
    if (inner.up < size * 1.25 && inner.down < size * .5) {
      return _Row([
        if (open.isNotEmpty) _Glyphs(open, _sized(size)),
        inner,
        if (close.isNotEmpty) _Glyphs(close, _sized(size)),
      ]);
    }
    final pad = size * .12, arm = size * .28;
    final axis = _axis(size);
    final half = math.max(inner.up - axis, inner.down + axis) + pad;
    final before = open.isEmpty ? 0.0 : arm + pad, after = close.isEmpty ? pad : arm + pad;
    return _Custom(inner.w + before + after + size * .1, half + axis, half - axis, (c, x, y) {
      final l = x + size * .05;
      inner.paint(c, l + after, y);
      final top = y - axis - half, bottom = y - axis + half;
      if (open.isNotEmpty) _stretch(c, open, l + after + inner.w + pad, arm, top, bottom, size);
      if (close.isNotEmpty) _stretch(c, close, l, arm, top, bottom, size);
    });
  }

  /// Draws a tall bracket, mirrored because the formula runs right to left.
  void _stretch(Canvas c, String d, double x, double arm, double top, double bottom, double size) {
    final pen = _pen(size), h = bottom - top, mid = (top + bottom) / 2;
    if (d == '|') {
      c.drawLine(Offset(x + arm / 2, top), Offset(x + arm / 2, bottom), pen);
      return;
    }
    // Opening shapes curve away to the right here, closing ones to the left.
    final opening = '([{'.contains(d);
    final back = opening ? x + arm * .85 : x + arm * .15;
    final tip = opening ? x + arm * .15 : x + arm * .85;
    final path = Path()..moveTo(tip, top);
    switch (d) {
      case '[' || ']':
        path
          ..lineTo(back, top)
          ..lineTo(back, bottom)
          ..lineTo(tip, bottom);
      case '(' || ')':
        path.cubicTo(back, top + h * .25, back, bottom - h * .25, tip, bottom);
      default: // braces
        final m = x + arm / 2, r = math.min(h / 4, size * .5);
        path
          ..quadraticBezierTo(m, top, m, top + r)
          ..lineTo(m, mid - r)
          ..quadraticBezierTo(m, mid, back, mid)
          ..quadraticBezierTo(m, mid, m, mid + r)
          ..lineTo(m, bottom - r)
          ..quadraticBezierTo(m, bottom, tip, bottom);
    }
    c.drawPath(path, pen);
  }
}
