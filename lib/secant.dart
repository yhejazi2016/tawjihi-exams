import 'dart:math';

/// Numbers the way the Palestinian math books print them, for [MathText].
String _digits(String s) =>
    s.replaceAllMapped(RegExp('[0-9]'), (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)]).replaceAll('.', '٫');

String decimal(double x, [int places = 3]) {
  final s = x.abs().toStringAsFixed(places).replaceFirst(RegExp(r'\.?0+$'), '');
  final text = _digits(places == 0 ? x.abs().toStringAsFixed(0) : s);
  return x < 0 && text != '٠' ? '−$text' : text;
}

/// The fraction equal to [x], if it has a small denominator.
(int, int)? _fraction(double x) {
  for (var d = 1; d <= 36; d++) {
    final n = x * d;
    if ((n - n.round()).abs() < 1e-9 * d) return (n.round(), d);
  }
  return null;
}

/// "٣", "−\frac{١}{٣}", or three decimals when there is no neat fraction.
String exact(double x) => switch (_fraction(x)) {
  (final n, 1) => decimal(n.toDouble(), 0),
  (final n, final d) => '${n < 0 ? '−' : ''}\\frac{${_digits('${n.abs()}')}}{${_digits('$d')}}',
  null => decimal(x),
};

/// "= ٣" or, when the digits shown are not the whole value, "≈ ٣٫٣٣٣".
String equals(double x) => '${_fraction(x) == null ? '≈' : '='} ${exact(x)}';
String equalsDecimal(double x) => '${(x * 1000 - (x * 1000).round()).abs() < 1e-6 ? '=' : '≈'} ${decimal(x)}';

String _bracket(double x) => x < 0 ? '(${exact(x)})' : exact(x);

/// "٢س^٢ − س + ١" from its coefficients; an empty symbol is a plain number.
String _sum(List<(double, String)> terms) {
  final out = StringBuffer();
  for (final (c, symbol) in terms) {
    if (c.abs() < 1e-12) continue;
    final size = c.abs();
    if (out.isEmpty) {
      if (c < 0) out.write('−');
    } else {
      out.write(c < 0 ? ' − ' : ' + ');
    }
    out.write(symbol.isEmpty ? exact(size) : size == 1 ? symbol : '${exact(size)}$symbol');
  }
  return out.isEmpty ? '٠' : '$out';
}

/// A function of the kinds the exam questions use:
/// a polynomial + over/(س + shift) + root·√(inner·س + offset).
class Graph {
  /// Coefficients from the constant up.
  final List<double> poly;
  final double over, shift, root, inner, offset;

  /// How the question writes it, when that differs from [formula]'s way.
  final String? rule;

  const Graph(this.poly, {this.over = 0, this.shift = 0, this.root = 0, this.inner = 1, this.offset = 0, this.rule});

  /// `{"poly": [c0, c1, …], "over": [k, q], "root": [r, u, v], "rule": "…"}`.
  factory Graph.fromJson(Map<String, dynamic> j) {
    List<double> n(String k) => [for (final x in (j[k] as List? ?? const [])) (x as num).toDouble()];
    final poly = n('poly'), over = n('over'), root = n('root');
    if (poly.length > 4 || (poly.isEmpty && over.isEmpty && root.isEmpty)) throw const FormatException('not a curve');
    return Graph(
      poly,
      over: over.isEmpty ? 0 : over[0],
      shift: over.isEmpty ? 0 : over[1],
      root: root.isEmpty ? 0 : root[0],
      inner: root.isEmpty ? 1 : root[1],
      offset: root.isEmpty ? 0 : root[2],
      rule: j['rule'] as String?,
    );
  }

  double _c(int i) => i < poly.length ? poly[i] : 0;
  bool get isPolynomial => over == 0 && root == 0;
  bool get isLine => isPolynomial && _c(2) == 0 && _c(3) == 0;

  double at(double x) {
    var y = 0.0;
    for (final c in poly.reversed) {
      y = y * x + c;
    }
    if (over != 0) y += over / (x + shift);
    if (root != 0) y += root * sqrt(max(0, inner * x + offset));
    return y;
  }

  double slope(double x) {
    var m = _c(1) + 2 * _c(2) * x + 3 * _c(3) * x * x;
    if (over != 0) m -= over / ((x + shift) * (x + shift));
    if (root != 0) m += root * inner / (2 * sqrt(inner * x + offset));
    return m;
  }

  /// The stretch around [x] without a gap in the curve.
  (double, double) around(double x) {
    var lo = double.negativeInfinity, hi = double.infinity;
    if (over != 0) x > -shift ? lo = -shift : hi = -shift;
    if (root != 0) inner > 0 ? lo = max(lo, -offset / inner) : hi = min(hi, -offset / inner);
    return (lo, hi);
  }

  bool joins(double a, double b) {
    final (lo, hi) = around(a);
    bool inside(double x) => root != 0 && over == 0 ? x >= lo && x <= hi : x > lo && x < hi;
    return inside(a) && inside(b);
  }

  static const _powers = ['', 'س', 'س^٢', 'س^٣'];
  String get _under => _sum([(inner, 'س'), (offset, '')]);

  String get formula {
    if (rule != null) return rule!;
    var terms = [for (var i = poly.length - 1; i >= 0; i--) if (poly[i] != 0) (poly[i], _powers[i])];
    // "٥ − س^٢" rather than "−س^٢ + ٥".
    if (terms.length > 1 && terms.first.$1 < 0 && terms.last.$1 > 0) terms = terms.reversed.toList();
    return _joined(terms, [
      if (over != 0) (over < 0, '\\frac{${exact(over.abs())}}{${_sum([(1, 'س'), (shift, '')])}}'),
      if (root != 0) (root < 0, '${root.abs() == 1 ? '' : exact(root.abs())}\\sqrt{$_under}'),
    ]);
  }

  String get derivative {
    final half = _fraction(root.abs() * inner.abs() / 2);
    final top = half == null ? exact(root.abs() * inner.abs() / 2) : _digits('${half.$1}');
    final bottom = half == null || half.$2 == 1 ? '' : _digits('${half.$2}');
    return _joined([
      for (var i = poly.length - 1; i > 0; i--) if (poly[i] != 0) (poly[i] * i, _powers[i - 1]),
    ], [
      if (over != 0)
        (over > 0, '\\frac{${exact(over.abs())}}{${shift == 0 ? 'س' : '(${_sum([(1, 'س'), (shift, '')])})'}^٢}'),
      if (root != 0) (root * inner < 0, '\\frac{$top}{$bottom\\sqrt{$_under}}'),
    ]);
  }

  static String _joined(List<(double, String)> terms, List<(bool, String)> more) {
    var out = terms.isEmpty ? '' : _sum(terms);
    for (final (negative, text) in more) {
      out = out.isEmpty ? '${negative ? '−' : ''}$text' : '$out ${negative ? '−' : '+'} $text';
    }
    return out.isEmpty ? '٠' : out;
  }
}

/// Two points of a curve: أ stays at [x1], and ب starts at [x2].
class Secant {
  final Graph curve;
  final double x1, x2;
  const Secant(this.curve, this.x1, this.x2);

  /// The `lab` field of a question. Without `to`, ب starts two units away.
  factory Secant.fromJson(Map<String, dynamic> j) {
    final curve = Graph.fromJson(Map<String, dynamic>.from(j['curve'] as Map));
    final x1 = (j['from'] as num).toDouble();
    final s = Secant(curve, x1, (j['to'] as num?)?.toDouble() ?? x1 + 2);
    if (s.x1 == s.x2 || !curve.joins(s.x1, s.x2) || !curve.slope(s.x1).isFinite && j['to'] == null) {
      throw const FormatException('not two points of one curve');
    }
    return s;
  }

  double get y1 => curve.at(x1);
  double get y2 => curve.at(x2);
  double get dx => x2 - x1;
  double get dy => y2 - y1;

  /// The average rate of change, which is the slope of the secant.
  double get rate => dy / dx;

  /// The derivative at أ, which is the slope of the tangent.
  double get tangent => curve.slope(x1);

  Secant to(double x) => Secant(curve, x1, x);

  /// The rate from أ to أ + هـ, worked out in هـ. Polynomials only.
  String get rateInH {
    double c(int i) => curve._c(i);
    return _sum([(tangent, ''), (c(2) + 3 * c(3) * x1, 'هـ'), (c(3), 'هـ^٢')]);
  }

  String get tangentLine => line(tangent, y1 - tangent * x1);
  static String line(double m, double b) => 'ص = ${_sum([(m, 'س'), (b, '')])}';

  /// "\frac{ق(٥) − ق(٣)}{٥ − ٣} = \frac{٣٠ − ١٤}{٢} = ٨"
  String get working =>
      '\\frac{ق(${exact(x2)}) − ق(${exact(x1)})}{${exact(x2)} − ${_bracket(x1)}} '
      '${_fraction(y1) == null || _fraction(y2) == null ? '≈' : '='} '
      '\\frac{${exact(y2)} − ${_bracket(y1)}}{${exact(dx)}} ${equals(rate)}';
}

/// A curve the student may start from, with where أ may move on it.
class Sample {
  final Secant start;
  final double min, max;
  const Sample(this.start, this.min, this.max);
}

const samples = [
  Sample(Secant(Graph([0, 0, .5]), 1, 3), -3, 4),
  Sample(Secant(Graph([0, 4, -1], rule: '٤س − س^٢'), 1, 4), -1, 5),
  Sample(Secant(Graph([0, -3, 0, 1]), -1, 1.5), -2, 2),
  Sample(Secant(Graph([], root: 1), 1, 4), .5, 6),
  Sample(Secant(Graph([], over: 4), 1, 4), .5, 5),
  Sample(Secant(Graph([1, 2]), 0, 2), -2, 3),
];

/// A new question on the same idea, of the kinds the branch's exams ask.
class SecantChallenge {
  final Secant setup;
  final String text, explanation;
  final List<String> options;
  final int answer;
  const SecantChallenge._(this.setup, this.text, this.options, this.answer, this.explanation);

  /// [turn] goes round the kinds of question, so no two in a row are alike.
  factory SecantChallenge.make(int turn, Random random, {required bool literary}) {
    final kinds = literary
        ? [_rate, _points, _missing, _derivative]
        : [_rate, _inH, _derivative, _normal, _tangentLine];
    while (true) {
      final c = kinds[turn % kinds.length](random);
      if (c != null) return c;
    }
  }

  static double _pick(Random r, List<double> from) => from[r.nextInt(from.length)];

  static Secant _parabola(Random r) {
    final x1 = _pick(r, [-2, -1, 0, 1, 2]);
    return Secant(
      Graph([_pick(r, [-3, -2, -1, 0, 1, 2, 3, 5]), _pick(r, [-4, -3, -2, 0, 1, 2, 3, 4]), _pick(r, [-2, -1, 1, 2, 3])]),
      x1,
      x1 + _pick(r, [1, 2, 3, 4]),
    );
  }

  /// Null when the wrong answers do not leave four different options.
  static SecantChallenge? _build(Random r, Secant s, String text, String right, List<String> wrong, String explanation) {
    final options = {right, ...wrong}.take(4).toList();
    if (options.length < 4) return null;
    options.shuffle(r);
    return SecantChallenge._(s, text, [for (final o in options) '\$$o\$'], options.indexOf(right), explanation);
  }

  static List<String> _all(List<double> values) => [for (final v in values) exact(v)];

  static SecantChallenge? _rate(Random r) {
    final s = _parabola(r);
    return _build(
      r, s,
      'إذا كان \$ق(س) = ${s.curve.formula}\$ ، فما متوسط التغير للاقتران \$ق(س)\$ عندما تتغير \$س\$ من \$${exact(s.x1)}\$ إلى \$${exact(s.x2)}\$؟',
      exact(s.rate),
      _all([s.dy, -s.rate, s.tangent, (s.y1 + s.y2) / s.dx, s.y2]),
      '\$ق(${exact(s.x1)}) = ${exact(s.y1)}\$\n'
      '\$ق(${exact(s.x2)}) = ${exact(s.y2)}\$\n'
      'متوسط التغير \$= ${s.working}\$',
    );
  }

  static SecantChallenge? _points(Random r) {
    final s = _parabola(r);
    if (s.dy == 0) return null;
    return _build(
      r, s,
      'ما ميل القاطع لمنحنى الاقتران \$ق(س)\$ المار بالنقطتين \$أ(${exact(s.x1)} ، ${exact(s.y1)})\$ ، \$ب(${exact(s.x2)} ، ${exact(s.y2)})\$؟',
      exact(s.rate),
      _all([1 / s.rate, -s.rate, s.dy, s.dx]),
      'ميل القاطع \$= \\frac{Δص}{Δس} = \\frac{${exact(s.y2)} − ${_bracket(s.y1)}}{${exact(s.x2)} − ${_bracket(s.x1)}} = ${exact(s.rate)}\$',
    );
  }

  static SecantChallenge? _missing(Random r) {
    final s = _parabola(r);
    if (s.dx == 1 || s.dy == 0) return null;
    return _build(
      r, s,
      'إذا كان متوسط التغير للاقتران \$ق(س)\$ عندما تتغير \$س\$ من \$${exact(s.x1)}\$ إلى \$${exact(s.x2)}\$ يساوي \$${exact(s.rate)}\$ ، وكان \$ق(${exact(s.x1)}) = ${exact(s.y1)}\$ ، فما قيمة \$ق(${exact(s.x2)})\$؟',
      exact(s.y2),
      _all([s.dy, s.y1 + s.rate, s.y1 - s.dy, s.rate / s.dx + s.y1]),
      '\$Δص =\$ متوسط التغير \$× Δس = ${exact(s.rate)} × ${exact(s.dx)} = ${exact(s.dy)}\$\n'
      '\$ق(${exact(s.x2)}) = ق(${exact(s.x1)}) + Δص = ${exact(s.y1)} + ${_bracket(s.dy)} = ${exact(s.y2)}\$',
    );
  }

  static SecantChallenge? _derivative(Random r) {
    final s = _parabola(r);
    return _build(
      r, s,
      'إذا كان \$ق(س) = ${s.curve.formula}\$ ، فما قيمة \$ق′(${exact(s.x1)})\$؟',
      exact(s.tangent),
      _all([s.y1, s.rate, -s.tangent, s.tangent - s.curve.poly[1], s.tangent + 2]),
      '\$ق′(س) = ${s.curve.derivative}\$\n'
      '\$ق′(${exact(s.x1)}) = ${exact(s.tangent)}\$\n'
      'وهو ميل المماس للمنحنى عند هذه النقطة.',
    );
  }

  static SecantChallenge? _inH(Random r) {
    final s = _parabola(r), a = s.curve.poly[2], m = s.tangent;
    if (m == 0) return null;
    return _build(
      r, s,
      'إذا كان \$ق(س) = ${s.curve.formula}\$ ، فما متوسط التغير للاقتران \$ق(س)\$ عندما تتغير \$س\$ من \$${exact(s.x1)}\$ إلى \$${exact(s.x1)} + هـ\$؟',
      s.rateInH,
      [_sum([(m, 'هـ'), (a, 'هـ^٢')]), _sum([(m, ''), (-a, 'هـ')]), exact(m)],
      '\$Δص = ق(${exact(s.x1)} + هـ) − ق(${exact(s.x1)}) = ${_sum([(m, 'هـ'), (a, 'هـ^٢')])}\$\n'
      'نقسم على \$Δس = هـ\$:\n'
      'متوسط التغير \$= ${s.rateInH}\$\n'
      'وعندما تقترب \$هـ\$ من الصفر يصبح \$ق′(${exact(s.x1)}) = ${exact(m)}\$',
    );
  }

  static SecantChallenge? _normal(Random r) {
    final s = _parabola(r), m = s.tangent;
    if (m == 0 || m.abs() == 1) return null;
    return _build(
      r, s,
      'إذا كان \$ق(س) = ${s.curve.formula}\$ ، فما ميل العمودي على المماس لمنحنى \$ق(س)\$ عند \$س = ${exact(s.x1)}\$؟',
      exact(-1 / m),
      _all([m, 1 / m, -m]),
      'ميل المماس: \$ق′(س) = ${s.curve.derivative}\$\n'
      '\$ق′(${exact(s.x1)}) = ${exact(m)}\$\n'
      'ميل العمودي سالب مقلوب ميل المماس، فيساوي \$${exact(-1 / m)}\$',
    );
  }

  static SecantChallenge? _tangentLine(Random r) {
    final s = _parabola(r), m = s.tangent, b = s.y1 - m * s.x1;
    if (m == 0) return null;
    return _build(
      r, s,
      'ما معادلة المماس لمنحنى الاقتران \$ق(س) = ${s.curve.formula}\$ عند \$س = ${exact(s.x1)}\$؟',
      s.tangentLine,
      [Secant.line(m, s.y1), Secant.line(-m, s.y1 + m * s.x1), Secant.line(m, -b), Secant.line(s.rate, s.y1 - s.rate * s.x1)],
      'نقطة التماس \$(${exact(s.x1)} ، ${exact(s.y1)})\$\n'
      'ميل المماس \$ق′(${exact(s.x1)}) = ${exact(m)}\$\n'
      '\$ص − ${_bracket(s.y1)} = ${_bracket(m)}(س − ${_bracket(s.x1)})\$\n'
      '\$${s.tangentLine}\$',
    );
  }
}
