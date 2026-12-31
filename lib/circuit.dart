import 'dart:math';

import 'collision.dart' show approx, number;

/// One branch between the nodes a (top) and b (bottom): a battery, its internal
/// resistance, a resistor and a switch, all in series. SI units throughout.
class CircuitBranch {
  /// The battery's electromotive force: positive when its positive pole faces
  /// a, negative when it faces b, and 0 for a branch without a battery.
  final double e;

  /// The battery's internal resistance, and the resistor.
  final double r, load;
  final bool open;
  const CircuitBranch({this.e = 0, this.r = 0, this.load = 0, this.open = false});

  double get total => r + load;

  CircuitBranch copyWith({double? e, double? r, double? load, bool? open}) =>
      CircuitBranch(e: e ?? this.e, r: r ?? this.r, load: load ?? this.load, open: open ?? this.open);
}

/// Where the parts of a branch lie, from b (0) to a (1). The drawing and the
/// graph of the potential share it, so that they stay in step.
abstract final class Place {
  static const switchLow = .08, switchHigh = .2;
  static const plates = (.30, .34), inner = (.37, .47), load = (.56, .76);

  /// The horizontal wires, on the scale of a branch.
  static const rail = .5;
}

/// Three branches between two nodes, which is the shape of nearly every
/// Kirchhoff question in the book and the papers. Currents are positive
/// towards a.
class Circuit {
  final List<CircuitBranch> branches;
  const Circuit(this.branches);

  /// The `lab` field of a question. Throws when it is not a circuit we can run.
  factory Circuit.fromJson(Map<String, dynamic> j) {
    double n(Map b, String k) => ((b[k] ?? 0) as num).toDouble();
    final c = Circuit([
      for (final b in (j['branches'] as List).cast<Map>())
        CircuitBranch(e: n(b, 'e'), r: n(b, 'r'), load: n(b, 'R'), open: b['open'] == true),
    ]);
    if (c.branches.length != 3 || c.branches.any((b) => b.r < 0 || b.load < 0) || c.problem != null) {
      throw const FormatException('not a circuit');
    }
    return c;
  }

  static const names = ['الأيسر', 'الأوسط', 'الأيمن'];

  Circuit change(int i, CircuitBranch b) => Circuit([for (final (k, old) in branches.indexed) k == i ? b : old]);

  List<int> get closed => [for (final (i, b) in branches.indexed) if (!b.open) i];
  List<int> get batteries => [for (final (i, b) in branches.indexed) if (b.e != 0) i];

  /// Why the circuit cannot run, or null.
  String? get problem => closed.isEmpty
      ? 'كل المفاتيح مفتوحة. أغلق واحداً منها على الأقل.'
      : batteries.isEmpty
      ? 'لا توجد بطارية في الدارة. أضف واحدة على الأقل.'
      : closed.where((i) => branches[i].total == 0).length > 1
      ? 'في الدارة فرعان بلا أي مقاومة، وهذه دائرة قصر. زِد مقاومة أحدهما.'
      : null;

  /// V_a − V_b.
  double get vab {
    var top = 0.0, bottom = 0.0;
    for (final i in closed) {
      final b = branches[i];
      if (b.total == 0) return b.e; // An ideal battery, or a bare wire, sets it.
      top += b.e / b.total;
      bottom += 1 / b.total;
    }
    return top / bottom;
  }

  double current(int i) {
    final b = branches[i];
    if (b.open) return 0;
    final x = b.total == 0
        ? -[for (final k in closed) if (k != i) current(k)].fold(0.0, (s, c) => s + c)
        : (b.e - vab) / b.total;
    return x.abs() < 1e-9 ? 0 : x;
  }

  List<double> get currents => [for (var i = 0; i < branches.length; i++) current(i)];

  /// Between the poles of the battery of branch [i]: less than its
  /// electromotive force while it supplies, more while it is charged.
  double terminal(int i) => branches[i].e.abs() - current(i) * branches[i].e.sign * branches[i].r;

  bool charged(int i) => current(i) * branches[i].e < 0;

  /// The power the batteries put in, and the power spent in the resistances
  /// and in charging: the two sides of the book's energy check.
  double get powerIn => [for (final i in batteries) max(0.0, current(i) * branches[i].e)].fold(0, (s, p) => s + p);
  double get powerOut => [
    for (final (i, b) in branches.indexed) pow(current(i), 2) * b.total + max(0.0, -current(i) * b.e),
  ].fold(0, (s, p) => s + p);

  /// The closed loops: up the first branch and down the second.
  List<(int, int)> get loops => [
    for (final i in closed)
      for (final j in closed)
        if (i < j) (i, j),
  ];

  /// The potential above b at each part of branch [i], from b to a.
  List<(double, double)> _climb(int i) {
    final b = branches[i], c = current(i);
    final v1 = b.e, v2 = v1 - c * b.r, v3 = v2 - c * b.load;
    return [
      (0, 0), (Place.plates.$1, 0), (Place.plates.$2, v1), (Place.inner.$1, v1), (Place.inner.$2, v2),
      (Place.load.$1, v2), (Place.load.$2, v3), (1, v3),
    ];
  }

  /// The potential along a whole loop, from b back to b. It ends at zero,
  /// which is Kirchhoff's second law. The first number runs to [loopLength].
  List<(double, double)> walk((int, int) loop) => [
    ..._climb(loop.$1),
    for (final (at, v) in _climb(loop.$2).reversed) (1 + Place.rail + (1 - at), v),
    (loopLength, 0),
  ];
  static const loopLength = 2 + 2 * Place.rail;

  /// The direction the working assumes for each current, as the student would:
  /// out of the positive pole of a battery, and the other way in the rest.
  List<int> get assumed {
    final up = batteries.where((i) => !branches[i].open && branches[i].e > 0).length;
    final down = batteries.where((i) => !branches[i].open && branches[i].e < 0).length;
    final rest = down > up ? 1 : -1;
    final s = [for (final b in branches) b.e == 0 ? rest : b.e.sign.toInt()];
    if (closed.length > 1 && {for (final i in closed) s[i]}.length == 1) s[closed.last] *= -1;
    return s;
  }

  /// The first law at a, with the assumed directions.
  String get junction {
    final s = assumed;
    String side(int sign) => [for (final i in closed) if (s[i] == sign) symbol(i)].join(' + ');
    return '${side(1)} = ${side(-1)}';
  }

  /// The second law round a loop, with the assumed directions.
  String equation((int, int) loop) {
    final s = assumed, out = StringBuffer();
    void term(double x, [String of = '']) {
      if (x == 0) return;
      final size = x.abs() == 1 && of.isNotEmpty ? of : [number(x.abs()), if (of.isNotEmpty) of].join(' ');
      out.write(out.isEmpty ? (x < 0 ? '−$size' : size) : (x < 0 ? ' − $size' : ' + $size'));
    }

    for (final (i, way) in [(loop.$1, 1), (loop.$2, -1)]) {
      term(way * branches[i].e);
      term(-way * s[i] * branches[i].total, symbol(i));
    }
    return '$out = 0';
  }
}

/// I₁, I₂ and I₃, from left to right.
String symbol(int i) => 'I${'₁₂₃'[i]}';

/// "نحو a" or "نحو b".
String toward(double current) => current == 0 ? 'لا يمر تيار' : current > 0 ? 'نحو a' : 'نحو b';

/// A new question on the same laws, about a circuit drawn above it.
class CircuitChallenge {
  /// The circuit in the drawing, and the one that shows the answer.
  final Circuit circuit, solved;
  final String text, explanation;
  final List<String> options;
  final int answer;
  const CircuitChallenge._(this.circuit, this.solved, this.text, this.options, this.answer, this.explanation);

  /// [turn] goes round the kinds of question, so no two in a row are alike.
  factory CircuitChallenge.make(int turn, Random random) {
    while (true) {
      final c = switch (turn % 5) {
        0 => _middle(random),
        1 => _battery(random),
        2 => _terminal(random),
        3 => _switch(random),
        _ => _junction(random),
      };
      if (c != null) return c;
    }
  }

  static T _pick<T>(Random r, List<T> from) => from[r.nextInt(from.length)];
  static bool _neat(double x) => (x * 10 - (x * 10).round()).abs() < 1e-9;

  static CircuitChallenge? _build(
    Random r, Circuit circuit, String text, String right, List<String> wrong, String explanation, {Circuit? solved,
  }) {
    final options = {right, ...wrong}.take(4).toList();
    if (options.length < 4) return null;
    options.shuffle(r);
    return CircuitChallenge._(circuit, solved ?? circuit, text, options, options.indexOf(right), explanation);
  }

  /// A battery on each side and a resistor between them, with neat currents.
  /// The right-hand battery is charged when [charging].
  static Circuit? _two(Random r, {bool charging = false}) {
    final v = _pick(r, [6.0, 8.0, 9.0, 10.0, 12.0]);
    final i1 = _pick(r, [1.0, 2.0, 3.0, 4.0]), i3 = _pick(r, [.5, 1.0, 2.0, 3.0]) * (charging ? -1 : 1);
    final r1 = _pick(r, [1.0, 2.0, 3.0]), r3 = _pick(r, [1.0, 2.0, 3.0]);
    final e3 = v + i3 * (r3 + 1);
    if (i1 + i3 <= 0 || e3 <= 0 || i1 == i3 || !_neat(v / (i1 + i3))) return null;
    return Circuit([
      CircuitBranch(e: v + i1 * (r1 + 1), r: 1, load: r1), CircuitBranch(load: v / (i1 + i3)), CircuitBranch(e: e3, r: 1, load: r3),
    ]);
  }

  static CircuitChallenge? _middle(Random r) {
    final c = _two(r, charging: r.nextInt(3) == 0);
    if (c == null) return null;
    final [i1, i2, i3] = c.currents;
    String n(double x) => '${number(x)} A';
    return _build(
      r, c,
      'في الدارة المرسومة، ما مقدار التيار المار في الفرع الأوسط؟',
      n(i2.abs()),
      [n(i1), n(i3.abs()), n((i1 - i3).abs()), n(i2.abs() + 1), n(i2.abs() * 2)],
      'القانون الأول عند a، ثم القانون الثاني في حلقتين:\n'
      '${c.junction}\n${c.equation((0, 1))}\n${c.equation((1, 2))}\n'
      'بحل المعادلات:\n${[for (var i = 0; i < 3; i++) '${symbol(i)} = ${number(c.current(i) * c.assumed[i])} A'].join('\n')}',
    );
  }

  static CircuitChallenge? _battery(Random r) {
    final (x, y) = _pick(r, [(3.0, 6.0), (4.0, 12.0), (6.0, 6.0), (12.0, 6.0), (12.0, 12.0), (20.0, 5.0)]);
    final p = x * y / (x + y), s = _pick(r, [1.0, 2.0, 3.0]), i = _pick(r, [1.0, 2.0, 3.0]), e = i * (p + s + 1);
    final c = Circuit([CircuitBranch(e: e, r: 1, load: s), CircuitBranch(load: x), CircuitBranch(load: y)]);
    String n(double x) => '${number(x)} A';
    return _build(
      r, c,
      'في الدارة المرسومة، ما شدة التيار المار في البطارية؟',
      n(i),
      [n(e / (x + y + s + 1)), n(e / (p + s)), n(i * y / (x + y)), n(e / p), n(i * 2)],
      'المقاومتان ${number(x)} Ω و ${number(y)} Ω على التوازي:\n'
      'R = ${number(x)} × ${number(y)} / (${number(x)} + ${number(y)}) = ${number(p)} Ω\n'
      'وهي على التوالي مع المقاومة ${number(s)} Ω والمقاومة الداخلية 1 Ω:\n'
      'I = Σε / ΣR = ${number(e)} / (${number(p)} + ${number(s)} + 1) = ${number(i)} A',
    );
  }

  static CircuitChallenge? _terminal(Random r) {
    final charging = r.nextBool(), c = _two(r, charging: charging);
    if (c == null) return null;
    final b = c.branches[2], i = c.current(2).abs(), v = c.terminal(2);
    String n(double x) => '${number(x)} V';
    return _build(
      r, c,
      'في الدارة المرسومة، تيار الفرع الأيمن ${number(i)} A ${toward(c.current(2))}. ما فرق الجهد بين قطبي بطاريته؟',
      n(v),
      [n(2 * b.e - v), n(b.e), n(c.vab), n(c.branches[0].e), n(v + 2)],
      charging
          ? 'التيار يدخل من القطب الموجب، فالبطارية في حالة شحن، وفرق الجهد أكبر من القوة الدافعة:\n'
                'V = ε + I r = ${number(b.e)} + ${number(i)} × 1 = ${number(v)} V'
          : 'التيار يخرج من القطب الموجب، فالبطارية في حالة تفريغ، وفرق الجهد أقل من القوة الدافعة:\n'
                'V = ε − I r = ${number(b.e)} − ${number(i)} × 1 = ${number(v)} V',
    );
  }

  static CircuitChallenge? _switch(Random r) {
    final s = _pick(r, [1.0, 2.0, 3.0, 4.0]), x = _pick(r, [2.0, 3.0, 4.0, 6.0, 8.0, 12.0]);
    final y = _pick(r, [3.0, 4.0, 6.0, 12.0]), e = _pick(r, [12.0, 15.0, 18.0, 20.0, 24.0, 30.0, 40.0]);
    final c = Circuit([CircuitBranch(e: e, load: s), CircuitBranch(load: x), CircuitBranch(load: y)]);
    final after = c.change(2, c.branches[2].copyWith(open: true)), v = after.vab;
    if (!_neat(v) || !_neat(c.vab)) return null;
    String n(double x) => '${number(x)} V';
    return _build(
      r, c,
      'البطارية في الدارة المرسومة مهملة المقاومة الداخلية، وفرق الجهد بين a و b يساوي ${n(c.vab)}. كم يصبح عند فتح مفتاح الفرع الأيمن؟',
      n(v),
      [n(c.vab), n(e), n(e * s / (s + x)), n(c.vab / 2), n(v + 2)],
      'بعد فتح المفتاح تبقى المقاومتان ${number(s)} Ω و ${number(x)} Ω على التوالي:\n'
      'I = ${number(e)} / (${number(s)} + ${number(x)}) ${approx(after.current(0))} A\n'
      'V = I R = ${number(e)} × ${number(x)} / ${number(s + x)} = ${number(v)} V\n'
      'زادت المقاومة المكافئة بفتح المفتاح، فقل التيار وقل الهبوط في المقاومة ${number(s)} Ω، وزاد فرق الجهد بين a و b.',
      solved: after,
    );
  }

  static CircuitChallenge? _junction(Random r) {
    final c = _two(r, charging: r.nextBool());
    if (c == null) return null;
    final [i1, i2, i3] = c.currents;
    String n(double size, bool up) => '${number(size)} A نحو ${up ? 'a' : 'b'}';
    final sum = i1 + i3.abs(), gap = (i1 - i3.abs()).abs();
    return _build(
      r, c,
      'في الدارة المرسومة، تيار الفرع الأيسر ${number(i1)} A ${toward(i1)}، وتيار الفرع الأيمن ${number(i3.abs())} A ${toward(i3)}. ما تيار الفرع الأوسط؟',
      n(i2.abs(), i2 > 0),
      [n(sum, true), n(sum, false), n(gap, true), n(gap, false)],
      'مجموع التيارات الداخلة إلى a يساوي مجموع الخارجة منها:\n'
      '${i3 > 0 ? '${number(i1)} + ${number(i3)} = I₂' : '${number(i1)} = I₂ + ${number(-i3)}'}\n'
      'I₂ = ${number(i2.abs())} A\n'
      'وهو يخرج من a، فاتجاهه نحو b.',
    );
  }
}
