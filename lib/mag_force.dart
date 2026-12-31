import 'dart:math';

/// A direction in the book's axes: x to the right, y up, z towards the viewer.
class Dir {
  final int x, y, z;
  const Dir(this.x, this.y, this.z);

  static const none = Dir(0, 0, 0);
  static const right = Dir(1, 0, 0), left = Dir(-1, 0, 0);
  static const up = Dir(0, 1, 0), down = Dir(0, -1, 0);
  static const out = Dir(0, 0, 1), into = Dir(0, 0, -1);
  static const all = [up, down, right, left, out, into];

  static const _keys = {'right': right, 'left': left, 'up': up, 'down': down, 'out': out, 'in': into};

  factory Dir.fromJson(Object? key) => _keys[key]!;

  Dir operator -() => Dir(-x, -y, -z);
  Dir cross(Dir o) => Dir(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);

  /// "نحو اليمين"; the book says "بعيداً عن الناظر" for into the page.
  String get toward => x > 0
      ? 'نحو اليمين'
      : x < 0
      ? 'نحو اليسار'
      : y > 0
      ? 'نحو الأعلى'
      : y < 0
      ? 'نحو الأسفل'
      : z > 0
      ? 'نحو الناظر'
      : 'بعيداً عن الناظر';

  @override
  bool operator ==(Object other) => other is Dir && other.x == x && other.y == y && other.z == z;
  @override
  int get hashCode => Object.hash(x, y, z);
}

/// What flies into the field. SI units.
class Particle {
  final String name;
  final double q, m;
  const Particle(this.name, this.q, this.m);

  static const proton = Particle('بروتون', 1.6e-19, 1.67e-27);
  static const electron = Particle('إلكترون', -1.6e-19, 9.11e-31);
  static const alpha = Particle('جسيم ألفا', 3.2e-19, 6.64e-27);
  static const neutron = Particle('نيوترون', 0, 1.67e-27);
}

/// One run: a particle enters a uniform magnetic field either across the field
/// lines or along them. With [e] it is the velocity selector of the book:
/// v to the right, E down, B into the page.
class MagRun {
  final Particle particle;
  final double v, b;
  final double? e;
  final Dir vDir, bDir;

  const MagRun({
    required this.particle,
    required this.v,
    required this.b,
    this.vDir = Dir.right,
    this.bDir = Dir.into,
    this.e,
  });

  /// The `lab` field of a question. Throws when the numbers cannot be used.
  factory MagRun.fromJson(Map<String, dynamic> j) {
    double n(String k) => (j[k] as num).toDouble();
    final e = j['E'] == null ? null : n('E');
    final run = MagRun(
      particle: Particle('جسيم السؤال', n('q'), n('m')),
      v: n('v'), b: n('B'), e: e,
      vDir: e == null ? Dir.fromJson(j['v_dir']) : Dir.right,
      bDir: e == null ? Dir.fromJson(j['B_dir']) : Dir.into,
    );
    if (run.particle.m <= 0 || run.v <= 0 || run.b <= 0 || (e ?? 1) <= 0) throw const FormatException('not a run');
    return run;
  }

  MagRun copyWith({Particle? particle, double? v, double? b, double? e, Dir? vDir, Dir? bDir}) => MagRun(
    particle: particle ?? this.particle,
    v: v ?? this.v,
    b: b ?? this.b,
    e: e ?? this.e,
    vDir: vDir ?? this.vDir,
    bDir: bDir ?? this.bDir,
  );

  double get q => particle.q;
  bool get selector => e != null;

  /// 1 across the field, 0 along it.
  int get sin => vDir.cross(bDir) == Dir.none ? 0 : 1;

  double get force => q.abs() * v * b * sin;
  Dir get forceDir => q == 0 ? Dir.none : q > 0 ? vDir.cross(bDir) : -vDir.cross(bDir);

  bool get circles => force > 0 && !selector;
  double get radius => particle.m * v / (q.abs() * b);
  double get period => 2 * pi * particle.m / (q.abs() * b);
  double get omega => q.abs() * b / particle.m;
  double get kinetic => particle.m * v * v / 2;

  // The velocity selector.
  double get electricForce => q.abs() * e!;
  Dir get electricDir => q > 0 ? Dir.down : Dir.up;
  double get passSpeed => e! / b;

  /// 1 when the magnetic force wins, −1 when the electric one does, 0 when
  /// they balance.
  int get winner => (v / passSpeed - 1).abs() < 1e-9 ? 0 : v > passSpeed ? 1 : -1;

  /// Where the particle bends to, on the page: up 1, straight 0, down −1.
  int get bend => winner * (q > 0 ? 1 : -1);

  /// The path at [t] from 0 to 1. For a circle it is one turn, in metres. For
  /// a straight line it runs from 0 to 1.
  (double, double, double) at(double t) {
    final d = vDir, f = forceDir;
    if (!circles) return (d.x * t, d.y * t, d.z * t);
    final a = 2 * pi * t, s = radius * _sin(a), c = radius * (1 - cos(a));
    return (s * d.x + c * f.x, s * d.y + c * f.y, s * d.z + c * f.z);
  }

  /// The sine, whose usual name is taken by [sin].
  static double _sin(double a) => cos(a - pi / 2);

  /// The path between the plates at phase [a] (the angle ωt), across and up, in
  /// units of mE/(qB²): the exact motion under both fields, for any particle.
  (double, double) between(double a) {
    final over = v / passSpeed - 1, side = q > 0 ? 1 : -1;
    return (a + over * _sin(a), side * over * (1 - cos(a)));
  }
}

/// "0.125", "300", "3.2 × 10⁻¹³": three significant digits.
String sci(double x) {
  if (x == 0) return '0';
  final parts = x.abs().toStringAsExponential(2).split('e');
  final exp = int.parse(parts[1]);
  String trim(String s) => s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;
  final sign = x < 0 ? '−' : '';
  if (exp >= -2 && exp <= 2) return '$sign${trim(double.parse('${parts[0]}e$exp').toStringAsFixed(2 - exp))}';
  final power = '$exp'.replaceAllMapped(RegExp('[-0-9]'), (m) => m[0] == '-' ? '⁻' : '⁰¹²³⁴⁵⁶⁷⁸⁹'[int.parse(m[0]!)]);
  return '$sign${trim(parts[0])} × 10$power';
}

/// "= 0.125" or, when three digits do not tell the whole value, "≈ 0.104".
String sciEq(double x) => '${(double.parse(x.toStringAsExponential(2)) - x).abs() <= x.abs() * 1e-6 ? '=' : '≈'} ${sci(x)}';

/// A new question on the same laws, with its own run to try.
class MagChallenge {
  final MagRun run;
  final String text, explanation;
  final List<String> options;
  final int answer;
  const MagChallenge._(this.run, this.text, this.options, this.answer, this.explanation);

  /// [turn] goes round the kinds of question, so no two in a row are alike.
  factory MagChallenge.make(int turn, Random random) {
    while (true) {
      final c = switch (turn % 5) {
        0 => _direction(random),
        1 => _radius(random),
        2 => _selector(random),
        3 => _change(random),
        _ => _amount(random),
      };
      if (c != null) return c;
    }
  }

  static T _pick<T>(Random r, List<T> from) => from[r.nextInt(from.length)];

  static MagChallenge? _build(
    Random r, MagRun run, String text, String right, List<String> wrong, String explanation,
  ) {
    final options = {right, ...wrong}.take(4).toList();
    if (options.length < 4) return null;
    options.shuffle(r);
    return MagChallenge._(run, text, options, options.indexOf(right), explanation);
  }

  static MagChallenge? _direction(Random r) {
    final run = MagRun(
      particle: _pick(r, [Particle.proton, Particle.electron]),
      v: 2e6, b: .2, vDir: _pick(r, Dir.all.sublist(0, 4)), bDir: _pick(r, [Dir.into, Dir.out, Dir.up, Dir.right]),
    );
    if (!run.circles) return null;
    final others = [...Dir.all]..remove(run.forceDir)..remove(-run.forceDir)..shuffle(r);
    return _build(
      r, run,
      'يتحرك ${run.particle.name} ${run.vDir.toward} في مجال مغناطيسي منتظم يتجه ${run.bDir.toward}. ما اتجاه القوة المغناطيسية المؤثرة فيه لحظة دخوله؟',
      run.forceDir.toward,
      [(-run.forceDir).toward, for (final d in others) d.toward],
      handRule(run),
    );
  }

  static MagChallenge? _radius(Random r) {
    final q = _pick(r, [2.0, 4.0, 5.0]), m = _pick(r, [1.0, 2.0, 4.0]);
    final v = _pick(r, [1.0, 2.0, 3.0, 4.0, 5.0]), b = _pick(r, [.1, .2, .4, .5]);
    final run = MagRun(particle: Particle('جسيم السؤال', q * 1e-6, m * 1e-12), v: v * 1e4, b: b);
    final x = run.radius;
    if (sciEq(x).startsWith('≈')) return null;
    return _build(
      r, run,
      'دخل جسيم شحنته (${sci(q)} μC) وكتلته (${sci(m * 1e-12)} kg) بسرعة (${sci(run.v)} m/s) عمودياً على مجال مغناطيسي منتظم شدته (${sci(b)} T). ما نصف قطر مساره الدائري؟',
      '${sci(x)} m',
      ['${sci(x * 2)} m', '${sci(x / 2)} m', '${sci(x * 10)} m', '${sci(x * b)} m'],
      'القوة المغناطيسية هي القوة المركزية:\n'
      'r = mv / (qB)\n'
      'r = ${sci(m * 1e-12)} × ${sci(run.v)} / (${sci(run.q)} × ${sci(b)})\n'
      'r = ${sci(x)} m',
    );
  }

  static MagChallenge? _selector(Random r) {
    final particle = _pick(r, [Particle.proton, Particle.electron]);
    final b = _pick(r, [.1, .2, .5]), pass = _pick(r, [2e5, 4e5, 5e5]), ratio = _pick(r, [.5, 1.0, 1.5]);
    final run = MagRun(particle: particle, v: pass * ratio, b: b, e: pass * b);
    const names = {1: 'ينحرف نحو الأعلى', 0: 'يكمل في خط مستقيم', -1: 'ينحرف نحو الأسفل'};
    return _build(
      r, run,
      'دخل ${particle.name} منتقي السرعات متحركاً نحو اليمين بسرعة (${sci(run.v)} m/s). المجال الكهربائي (${sci(run.e!)} V/m) نحو الأسفل، والمجال المغناطيسي (${sci(b)} T) بعيداً عن الناظر. ماذا يحدث له؟',
      names[run.bend]!,
      [...names.values, 'يتحرك في دائرة كاملة'],
      'السرعة التي تمر دون انحراف:\n'
      'v = E / B = ${sci(run.e!)} / ${sci(b)} = ${sci(pass)} m/s\n'
      '${selectorReason(run)}',
    );
  }

  static MagChallenge? _change(Random r) {
    final speed = r.nextBool(), period = r.nextBool();
    final run = MagRun(particle: Particle.proton, v: speed ? 4e6 : 2e6, b: speed ? .2 : .4);
    final what = period ? 'لزمنه الدوري' : 'لنصف قطر مساره';
    final right = speed ? (period ? 'يبقى كما هو' : 'يتضاعف') : 'يقل إلى النصف';
    return _build(
      r, run,
      'يدور جسيم مشحون في مجال مغناطيسي منتظم عمودي على سرعته. ماذا يحدث $what إذا تضاعفت ${speed ? 'سرعته' : 'شدة المجال'} فقط؟',
      right,
      ['يتضاعف', 'يقل إلى النصف', 'يبقى كما هو', 'يصبح أربعة أمثاله'],
      period
          ? 'T = 2πm / (qB)\n${speed ? 'الزمن الدوري لا يعتمد على السرعة: الجسيم الأسرع يدور في دائرة أكبر في الزمن نفسه.' : 'الزمن الدوري يتناسب عكسياً مع شدة المجال.'}'
          : 'r = mv / (qB)\n${speed ? 'نصف القطر يتناسب طردياً مع السرعة.' : 'نصف القطر يتناسب عكسياً مع شدة المجال.'}',
    );
  }

  static MagChallenge? _amount(Random r) {
    final q = _pick(r, [2.0, 3.0, 4.0, 5.0]), v = _pick(r, [100.0, 200.0, 300.0, 500.0]), b = _pick(r, [.2, .3, .4, .5]);
    final along = r.nextInt(4) == 0;
    final run = MagRun(
      particle: Particle('جسيم السؤال', q * 1e-6, 1e-12), v: v, b: b, bDir: along ? Dir.right : Dir.up,
    );
    final full = q * 1e-6 * v * b;
    String n(double x) => x == 0 ? 'صفر' : '${sci(x)} N';
    return _build(
      r, run,
      'يتحرك جسيم شحنته (${sci(q)} μC) بسرعة (${sci(v)} m/s) نحو اليمين، في مجال مغناطيسي منتظم شدته (${sci(b)} T) يتجه ${run.bDir.toward}. ما مقدار القوة المغناطيسية المؤثرة فيه؟',
      n(run.force),
      [n(full), 'صفر', n(full / b), n(full * 10), n(full / 2)],
      along
          ? 'السرعة موازية للمجال، فالزاوية بينهما صفر:\nF = qvB sin 0 = 0\nلا تتأثر الشحنة بقوة مغناطيسية.'
          : 'السرعة عمودية على المجال:\nF = qvB sin 90\nF = ${sci(run.q)} × ${sci(v)} × ${sci(b)}\nF = ${sci(full)} N',
    );
  }
}

/// The open-hand rule as the book states it, applied to this run.
String handRule(MagRun run) {
  if (run.q == 0) return 'النيوترون غير مشحون، فلا تؤثر فيه قوة مغناطيسية.';
  if (run.sin == 0) return 'السرعة على خط المجال نفسه، فلا توجد مركبة عمودية عليه، ولا تنشأ قوة مغناطيسية.';
  final hand = run.q > 0 ? 'الشحنة موجبة، فنستخدم اليد اليمنى المفتوحة' : 'الشحنة سالبة، فنستخدم اليد اليسرى المفتوحة';
  return '$hand: الإبهام مع السرعة (${run.vDir.toward})، والأصابع مع المجال (${run.bDir.toward})، '
      'فتخرج القوة من راحة اليد ${run.forceDir.toward}.';
}

/// Why the particle bends, or does not, between the plates.
String selectorReason(MagRun run) => switch (run.winner) {
  0 => 'السرعة تساوي E / B، فالقوتان متساويتان مقداراً ومتعاكستان اتجاهاً، ومحصلتهما صفر.',
  1 => 'السرعة أكبر من E / B، فالقوة المغناطيسية أكبر، وينحرف الجسيم باتجاهها (${run.forceDir.toward}).',
  _ => 'السرعة أقل من E / B، فالقوة الكهربائية أكبر، وينحرف الجسيم باتجاهها (${run.electricDir.toward}).',
};
