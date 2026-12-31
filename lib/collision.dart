import 'dart:math';

/// How two bodies come out of a collision, as the physics textbook names it.
enum CollisionKind {
  elastic('مرن'),
  inelastic('غير مرن'),
  sticky('عديم المرونة');

  final String label;
  const CollisionKind(this.label);
}

/// Two bodies colliding on a straight, smooth line. The first is on the left
/// and velocities to the right are positive. SI units throughout.
class Collision {
  final double m1, v1, m2, v2;
  final CollisionKind kind;

  /// Speed of separation over speed of approach, used by [CollisionKind.inelastic].
  /// The curriculum never names it: a question gives a final velocity instead.
  final double bounce;

  const Collision({
    required this.m1,
    required this.v1,
    required this.m2,
    required this.v2,
    required this.kind,
    this.bounce = defaultBounce,
  });

  static const defaultBounce = .5;

  /// The `lab` field of a question. Throws when the numbers are not a collision.
  factory Collision.fromJson(Map<String, dynamic> j) {
    double n(String k) => (j[k] as num).toDouble();
    final kind = CollisionKind.values.byName(j['type']);
    var c = Collision(m1: n('m1'), v1: n('v1'), m2: n('m2'), v2: n('v2'), kind: kind);
    if (c.m1 <= 0 || c.m2 <= 0 || !c.happens) throw const FormatException('not a collision');
    if (kind == CollisionKind.inelastic) {
      final v1f = n('v1f'), v2f = (c.pBefore - c.m1 * v1f) / c.m2;
      final bounce = (v2f - v1f) / (c.v1 - c.v2);
      if (bounce <= 0 || bounce >= 1) throw const FormatException('not an inelastic collision');
      c = c.copyWith(bounce: bounce);
    }
    return c;
  }

  Collision copyWith({double? m1, double? v1, double? m2, double? v2, CollisionKind? kind, double? bounce}) => Collision(
    m1: m1 ?? this.m1,
    v1: v1 ?? this.v1,
    m2: m2 ?? this.m2,
    v2: v2 ?? this.v2,
    kind: kind ?? this.kind,
    bounce: bounce ?? this.bounce,
  );

  /// The first body only reaches the second when it closes in on it.
  bool get happens => v1 > v2;

  double get _e => switch (kind) {
    CollisionKind.elastic => 1,
    CollisionKind.inelastic => bounce,
    CollisionKind.sticky => 0,
  };

  double get v1f => _clean((pBefore - m2 * _e * (v1 - v2)) / (m1 + m2));
  double get v2f => _clean((pBefore + m1 * _e * (v1 - v2)) / (m1 + m2));

  double get pBefore => m1 * v1 + m2 * v2;
  double get pAfter => m1 * v1f + m2 * v2f;
  double get k1 => m1 * v1 * v1 / 2;
  double get k2 => m2 * v2 * v2 / 2;
  double get k1f => m1 * v1f * v1f / 2;
  double get k2f => m2 * v2f * v2f / 2;
  double get kBefore => k1 + k2;
  double get kAfter => k1f + k2f;
  double get lost => _clean(kBefore - kAfter);

  /// The impulse on the second body; the first gets the opposite one.
  double get impulse => m2 * (v2f - v2);

  /// Leaves no 1e-16 where the answer is zero, so "stops" means stops.
  static double _clean(double x) => x.abs() < 1e-9 ? 0 : x;
}

/// "3", "−1.5", "3.33": at most two decimals, with a real minus sign.
String number(double x) {
  final s = x.abs().toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  return x < 0 && s != '0' ? '−$s' : s;
}

/// "= 3" or, when two decimals do not tell the whole value, "≈ 3.33".
String approx(double x) => '${(x * 100 - (x * 100).round()).abs() < 1e-6 ? '=' : '≈'} ${number(x)}';

/// A negative number inside a product needs brackets.
String factor(double x) => x < 0 ? '(${number(x)})' : number(x);

/// A new question on the same law, with numbers the student has not seen.
class CollisionChallenge {
  final Collision collision;
  final String text, explanation;
  final List<String> options;
  final int answer;
  const CollisionChallenge._(this.collision, this.text, this.options, this.answer, this.explanation);

  /// [turn] goes round the kinds of question, so no two in a row are alike.
  factory CollisionChallenge.make(int turn, Random random) {
    while (true) {
      final c = switch (turn % 4) {
        0 => _stickySpeed(random),
        1 => _whichKind(random),
        2 => _elasticTarget(random),
        _ => _lostEnergy(random),
      };
      if (c != null) return c;
    }
  }

  static double _pick(Random r, List<double> from) => from[r.nextInt(from.length)];

  /// Numbers a student can work out by hand.
  static bool _neat(double x) => (x * 2 - (x * 2).round()).abs() < 1e-9;

  static String _moving(double v) =>
      v == 0 ? 'ساكن' : 'يتحرك ${v > 0 ? 'يميناً' : 'يساراً'} بسرعة (${number(v.abs())} m/s)';

  static String _bodies(Collision c) =>
      'جسم كتلته (${number(c.m1)} kg) ${_moving(c.v1)} على سطح أفقي أملس، اصطدم بجسم آخر كتلته (${number(c.m2)} kg) ${_moving(c.v2)}';

  static String velocity(double v) =>
      v == 0 ? 'صفر' : '${number(v.abs())} m/s ${v > 0 ? 'يميناً' : 'يساراً'}';

  /// Null when the wrong answers do not leave four different options.
  static CollisionChallenge? _build(
    Random r, Collision c, String text, String right, List<String> wrong, String explanation,
  ) {
    final options = {right, ...wrong}.take(4).toList();
    if (options.length < 4) return null;
    options.shuffle(r);
    return CollisionChallenge._(c, text, options, options.indexOf(right), explanation);
  }

  static CollisionChallenge? _stickySpeed(Random r) {
    final c = Collision(
      m1: _pick(r, [1, 2, 3, 4]), v1: _pick(r, [4, 5, 6, 8, 10]),
      m2: _pick(r, [1, 2, 3, 4]), v2: _pick(r, [-2, -3, -4, -6]),
      kind: CollisionKind.sticky,
    );
    final v = c.v1f;
    if (!_neat(v) || v == 0) return null;
    return _build(
      r, c,
      '${_bodies(c)}، فالتحما وتحركا معاً. ما سرعتهما المشتركة بعد التصادم مباشرة؟',
      velocity(v),
      [
        velocity((c.m1 * c.v1 - c.m2 * c.v2) / (c.m1 + c.m2)), // the direction forgotten
        velocity(-v),
        velocity(c.v1 + c.v2),
        velocity(c.pBefore / c.m1),
      ],
      'الزخم محفوظ، والاتجاه إلى اليمين موجب:\n'
      '${number(c.m1)} × ${factor(c.v1)} + ${number(c.m2)} × ${factor(c.v2)} = (${number(c.m1)} + ${number(c.m2)}) v\n'
      'v = ${number(c.pBefore)} / ${number(c.m1 + c.m2)} = ${number(v)} m/s',
    );
  }

  static CollisionChallenge? _elasticTarget(Random r) {
    final c = Collision(
      m1: _pick(r, [1, 2, 3, 4]), v1: _pick(r, [3, 4, 5, 6, 8, 9, 10]),
      m2: _pick(r, [1, 2, 3, 4, 5, 6]), v2: 0,
      kind: CollisionKind.elastic,
    );
    if (!_neat(c.v1f) || !_neat(c.v2f) || c.m1 == c.m2) return null;
    return _build(
      r, c,
      '${_bodies(c)} تصادماً مرناً. ما سرعة الجسم الأول بعد التصادم مباشرة؟',
      velocity(c.v1f),
      [velocity(-c.v1f), velocity(c.v2f), velocity(c.copyWith(kind: CollisionKind.sticky).v1f), 'صفر'],
      'الزخم محفوظ، والسرعة النسبية تنعكس في التصادم المرن:\n'
      '${number(c.m1 * c.v1)} = ${number(c.m1)} v₁f + ${number(c.m2)} v₂f\n'
      'v₂f − v₁f = ${number(c.v1)}\n'
      'v₁f = ${number(c.v1f)} m/s\n'
      'v₂f = ${number(c.v2f)} m/s',
    );
  }

  static CollisionChallenge? _lostEnergy(Random r) {
    final c = Collision(
      m1: _pick(r, [1, 2, 3, 4]), v1: _pick(r, [2, 3, 4, 5, 6, 8]),
      m2: _pick(r, [1, 2, 3, 4]), v2: 0,
      kind: CollisionKind.sticky,
    );
    if (!_neat(c.v1f) || !_neat(c.lost)) return null;
    String j(double x) => '${number(x)} J';
    return _build(
      r, c,
      '${_bodies(c)}، فالتحما وتحركا معاً. ما مقدار الطاقة الحركية الضائعة نتيجة التصادم؟',
      j(c.lost),
      [j(c.kAfter), j(c.kBefore), j(0), j(c.pBefore)],
      'من حفظ الزخم:\n'
      'v = ${number(c.pBefore)} / ${number(c.m1 + c.m2)} = ${number(c.v1f)} m/s\n'
      'الطاقة الحركية قبل التصادم:\n'
      '½ × ${number(c.m1)} × ${number(c.v1)}² = ${number(c.kBefore)} J\n'
      'وبعده:\n'
      '½ × ${number(c.m1 + c.m2)} × ${number(c.v1f)}² = ${number(c.kAfter)} J\n'
      'فالضائع:\n'
      '${number(c.kBefore)} − ${number(c.kAfter)} = ${number(c.lost)} J',
    );
  }

  static CollisionChallenge? _whichKind(Random r) {
    final kind = CollisionKind.values[r.nextInt(2)]; // sticking together gives itself away
    final c = Collision(
      m1: _pick(r, [1, 2, 3, 4]), v1: _pick(r, [3, 4, 5, 6, 8]),
      m2: _pick(r, [1, 2, 3, 4]), v2: _pick(r, [0, -1, -2, -3]),
      kind: kind,
    );
    if (!_neat(c.v1f) || !_neat(c.v2f) || c.v1f == 0 || c.v2f == 0) return null;
    String after(double v) => '(${number(v.abs())} m/s) ${v > 0 ? 'يميناً' : 'يساراً'}';
    return _build(
      r, c,
      '${_bodies(c)}. بعد التصادم مباشرة أصبحت سرعة الأول ${after(c.v1f)} وسرعة الثاني ${after(c.v2f)}. ما نوع التصادم؟',
      kind.label,
      [for (final k in CollisionKind.values) k.label, 'مستحيل، لأن الزخم غير محفوظ'],
      'الزخم قبل التصادم وبعده ${number(c.pBefore)} kg.m/s، فهو محفوظ.\n'
      'الطاقة الحركية قبل التصادم:\n'
      '${number(c.k1)} + ${number(c.k2)} = ${number(c.kBefore)} J\n'
      'وبعده:\n'
      '${number(c.k1f)} + ${number(c.k2f)} ${approx(c.kAfter)} J\n'
      '${kind == CollisionKind.elastic ? 'الطاقة الحركية محفوظة، فالتصادم مرن.' : 'نقصت الطاقة الحركية ولم يلتحم الجسمان، فالتصادم غير مرن.'}',
    );
  }
}
