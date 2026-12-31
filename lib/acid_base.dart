import 'dart:math';

import 'collision.dart' show number;

/// The textbook's constant for water at 25 °C.
const kw = 1e-14;

enum Nature {
  water('water'),
  strongAcid('strong-acid'),
  strongBase('strong-base'),
  weakAcid('weak-acid'),
  weakBase('weak-base'),

  /// Salts, by the weak parent whose ion they carry.
  acidSalt('weak-acid-salt'),
  baseSalt('weak-base-salt'),
  neutralSalt('neutral-salt');

  final String id;
  const Nature(this.id);

  bool get isWeak => this == weakAcid || this == weakBase;
  bool get isSalt => this == acidSalt || this == baseSalt || this == neutralSalt;
  bool get isStrong => this == strongAcid || this == strongBase;
}

/// What is dissolved. A weak acid or base carries its constant [k] and its
/// conjugate [ion]; a salt of one carries the [parent]'s constant and that ion.
class Substance {
  final Nature nature;
  final String formula;

  /// H₃O⁺ or OH⁻ from one unit of a strong acid or base.
  final int each;
  final double k;
  final String? ion, parent;
  const Substance(this.nature, this.formula, {this.each = 1, this.k = 0, this.ion, this.parent});

  factory Substance.fromJson(Map<String, dynamic> j) {
    final s = Substance(
      Nature.values.firstWhere((n) => n.id == j['type']),
      j['formula'] as String? ?? 'H₂O',
      each: j['each'] as int? ?? 1,
      k: (j['k'] as num? ?? 0).toDouble(),
      ion: j['ion'] as String?,
      parent: j['parent'] as String?,
    );
    final pair = s.nature.isWeak || s.nature == Nature.acidSalt || s.nature == Nature.baseSalt;
    if (pair && (s.k <= 0 || s.k >= 1 || s.ion == null)) throw const FormatException('a weak pair needs k and ion');
    if (pair && s.nature.isSalt && s.parent == null) throw const FormatException('a salt needs its parent');
    return s;
  }

  static const water = Substance(Nature.water, 'H₂O');
  static const hcl = Substance(Nature.strongAcid, 'HCl');
  static const naoh = Substance(Nature.strongBase, 'NaOH');
  static const acetic = Substance(Nature.weakAcid, 'CH₃COOH', k: 1.8e-5, ion: 'CH₃COO⁻');
  static const acetate = Substance(Nature.acidSalt, 'CH₃COONa', k: 1.8e-5, ion: 'CH₃COO⁻', parent: 'CH₃COOH');
  static const ammonia = Substance(Nature.weakBase, 'NH₃', k: 1.8e-5, ion: 'NH₄⁺');
  static const ammonium = Substance(Nature.baseSalt, 'NH₄Cl', k: 1.8e-5, ion: 'NH₄⁺', parent: 'NH₃');
  static const nacl = Substance(Nature.neutralSalt, 'NaCl');
}

/// How the pH at one moment is worked out in the textbook.
enum Method { neutral, strongAcid, strongBase, weakAcid, weakBase, buffer, acidicSalt, basicSalt }

/// The solution in the beaker after some of the addition has gone in.
class Moment {
  /// Litres, and moles of: the weak pair, the part of it in base form as
  /// counted from the reactions alone, below zero for H₃O⁺ left over and
  /// above [pair] for OH⁻ left over.
  final double litres, pair, base;

  /// Ka of the pair's acid form, and whether the pair is known by its base.
  final double ka;
  final bool byBase;

  final Method method;
  final double pH;
  const Moment._(this.litres, this.pair, this.base, this.ka, this.byBase, this.method, this.pH);

  /// With [book] the pH comes from the textbook's short formula where that is
  /// close enough; otherwise always from the full equilibrium.
  factory Moment(double litres, double pair, double base, double ka, {required bool byBase, required bool book}) {
    final exact = _solve(litres, pair, base, ka);
    final tiny = 1e-9 * max(pair, base.abs()) + 1e-15;
    double p(double x) => -log(x) / ln10;
    final kb = pair > 0 ? kw / ka : 0.0;
    final (method, value) = switch (base) {
      _ when pair == 0 && base.abs() <= 1e-12 => (Method.neutral, 7.0),
      _ when base < -tiny => (Method.strongAcid, p(-base / litres)),
      _ when base > pair + tiny => (Method.strongBase, 14 - p((base - pair) / litres)),
      _ when base <= tiny => byBase
          ? (Method.acidicSalt, exact)
          : (Method.weakAcid, p(sqrt(ka * pair / litres))),
      _ when base >= pair - tiny => byBase
          ? (Method.weakBase, 14 - p(sqrt(kb * pair / litres)))
          : (Method.basicSalt, exact),
      _ => (Method.buffer, p(ka * (pair - base) / base)),
    };
    // Far from the textbook's assumptions its short formula is not shown.
    final pH = book && (value - exact).abs() < .05 ? value : exact;
    return Moment._(litres, pair, base, ka, byBase, method, pH);
  }

  /// Whether [pH] comes from the textbook's formula for [method].
  bool get byBook => method != Method.acidicSalt && method != Method.basicSalt && (pH - _formula).abs() < 1e-9;

  double get _formula => switch (method) {
    Method.neutral => 7,
    Method.strongAcid => -log(excess) / ln10,
    Method.strongBase => 14 + log(excess) / ln10,
    Method.weakAcid => -log(sqrt(ka * pair / litres)) / ln10,
    Method.weakBase => 14 + log(sqrt(kw / ka * pair / litres)) / ln10,
    Method.buffer => -log(ka * acidForm / baseForm) / ln10,
    _ => double.nan,
  };

  /// Concentration of the H₃O⁺ or OH⁻ left over from strong acids and bases.
  double get excess => (base < 0 ? -base : max(0, base - pair)) / litres;
  double get acidForm => (pair - base.clamp(0, pair)) / litres;
  double get baseForm => base.clamp(0, pair) / litres;

  double get h => pow(10, -pH).toDouble();
  double get oh => kw / h;

  /// −1 acidic, 0 neutral, 1 basic.
  int get side => (pH - 7).abs() < .05 ? 0 : (pH - 7).sign.toInt();

  /// The charges must balance: [H₃O⁺] + base form in the count = [OH⁻] + base
  /// form in the equilibrium. The left side minus the right falls as pH rises.
  static double _solve(double litres, double pair, double base, double ka) {
    var low = -1.0, high = 15.0;
    for (var i = 0; i < 60; i++) {
      final mid = (low + high) / 2, h = pow(10, -mid).toDouble();
      final off = h + base / litres - kw / h - (pair == 0 ? 0 : pair / litres * ka / (ka + h));
      off > 0 ? low = mid : high = mid;
    }
    return (low + high) / 2;
  }
}

/// What the student sets up: a solution in the beaker, and what is added.
class Mix {
  final Substance solution;

  /// mol/L and mL in the beaker.
  final double c, ml;

  /// A salt of the solution's weak acid or base already in it, and its mol/L.
  final Substance? salt;
  final double saltC;

  final Substance added;

  /// Either a solution of [addC] mol/L, [addMl] mL of it, or [addMol] moles
  /// whose own volume is left out, as many exam questions say.
  final double addC, addMl;
  final double? addMol;

  const Mix({
    required this.solution,
    this.c = 0,
    required this.ml,
    this.salt,
    this.saltC = 0,
    required this.added,
    this.addC = 0,
    this.addMl = 0,
    this.addMol,
  });

  /// The `lab` field of a question. Throws when it cannot be set up.
  factory Mix.fromJson(Map<String, dynamic> j) {
    double n(Map<String, dynamic> m, String k) {
      final v = (m[k] as num).toDouble();
      if (v <= 0) throw FormatException('$k must be above zero');
      return v;
    }

    final s = j['solution'] as Map<String, dynamic>, a = j['add'] as Map<String, dynamic>;
    final solution = Substance.fromJson(s), added = Substance.fromJson(a);
    final salt = s['salt'] as Map<String, dynamic>?;
    final mix = Mix(
      solution: solution,
      c: solution.nature == Nature.water ? 0 : n(s, 'c'),
      ml: n(s, 'ml'),
      salt: salt == null ? null : solution.saltNamed(salt['formula'] as String),
      saltC: salt == null ? 0 : n(salt, 'c'),
      added: added,
      addC: a['mol'] == null ? n(a, 'c') : 0,
      addMl: a['mol'] == null ? n(a, 'ml') : 0,
      addMol: a['mol'] == null ? null : n(a, 'mol'),
    );
    if (solution.nature.isSalt || !(added.nature.isStrong || added.nature.isSalt)) {
      throw const FormatException('not an experiment');
    }
    if (added.nature.isSalt && !mix._fits(added)) throw const FormatException('the salt has another ion');
    return mix;
  }

  /// Only one weak pair can be followed at a time.
  bool _fits(Substance salt) => switch (salt.nature) {
    Nature.neutralSalt => true,
    _ when solution.nature == Nature.water => true,
    Nature.acidSalt => solution.nature == Nature.weakAcid && salt.ion == solution.ion && salt.k == solution.k,
    Nature.baseSalt => solution.nature == Nature.weakBase && salt.ion == solution.ion && salt.k == solution.k,
    _ => false,
  };

  Mix copyWith({
    Substance? solution, double? c, double? ml, Substance? added, double? addC, double? addMl, double? addMol,
  }) => Mix(
    solution: solution ?? this.solution,
    c: c ?? this.c,
    ml: ml ?? this.ml,
    salt: salt,
    // The buffer's two parts keep their proportion.
    saltC: c == null || this.c == 0 ? saltC : saltC * c / this.c,
    added: added ?? this.added,
    addC: addC ?? this.addC,
    addMl: addMl ?? this.addMl,
    addMol: addMol ?? this.addMol,
  );

  double get solutionMol => c * ml / 1000;
  double get addedMol => addMol ?? addC * addMl / 1000;

  bool get _byBase => solution.nature == Nature.weakBase || added.nature == Nature.baseSalt;
  double get _ka {
    final k = solution.nature.isWeak ? solution.k : added.k;
    return k == 0 ? 0 : (_byBase ? kw / k : k);
  }

  /// The solution once the fraction [t] of the addition is in. The two ends are
  /// worked out as in the textbook, and the curve between them exactly, or it
  /// would break where one short formula gives way to the next.
  Moment at(double t) {
    var pair = 0.0, base = 0.0;
    void put(Substance s, double mol) {
      switch (s.nature) {
        case Nature.strongAcid:
          base -= s.each * mol;
        case Nature.strongBase:
          base += s.each * mol;
        case Nature.weakAcid || Nature.baseSalt:
          pair += mol;
        case Nature.weakBase || Nature.acidSalt:
          pair += mol;
          base += mol;
        case Nature.water || Nature.neutralSalt:
      }
    }

    put(solution, solutionMol);
    if (salt != null) put(salt!, saltC * ml / 1000);
    put(added, addedMol * t);
    return Moment((ml + addMl * t) / 1000, pair, base, _ka, byBase: _byBase, book: t == 0 || t == 1);
  }

  Moment get before => at(0);
  Moment get after => at(1);

  /// A strong acid and a strong base: the pair the curriculum titrates.
  bool get isTitration =>
      solution.nature.isStrong && added.nature.isStrong && solution.nature != added.nature;

  /// mL of the added solution that neutralises the beaker completely.
  double? get neutralMl => isTitration && addC > 0 ? solutionMol * solution.each / (added.each * addC) * 1000 : null;

  bool get isNeutralised => isTitration && after.method == Method.neutral;

  /// Working that the 2024 Gaza packet leaves out: it keeps the meaning and
  /// parts of a buffer, and titration at complete neutralisation only.
  bool get beyondGaza =>
      after.method == Method.buffer || before.method == Method.buffer || (isTitration && !isNeutralised) ||
      (solution.nature.isWeak && added.nature.isStrong);
}

extension SaltOf on Substance {
  /// The salt [formula] of this weak acid or base.
  Substance saltNamed(String formula) {
    if (!nature.isWeak) throw const FormatException('only a weak acid or base has a buffer salt');
    return Substance(
      nature == Nature.weakAcid ? Nature.acidSalt : Nature.baseSalt,
      formula, k: k, ion: ion, parent: this.formula,
    );
  }
}

const _raised = {'-': '⁻', '0': '⁰', '1': '¹', '2': '²', '3': '³', '4': '⁴', '5': '⁵', '6': '⁶', '7': '⁷', '8': '⁸', '9': '⁹'};

/// "0.025" or "1.8 × 10⁻⁵", three significant figures.
String sci(double x) {
  if (x == 0) return '0';
  var e = (log(x) / ln10).floor();
  var m = double.parse((x / pow(10, e)).toStringAsFixed(2));
  if (m >= 10) {
    m /= 10;
    e++;
  }
  if (e >= -3 && e <= 3) return _trim((m * pow(10, e)).toStringAsFixed(max(0, 2 - e)));
  final power = '10${'$e'.split('').map((d) => _raised[d]).join()}';
  return m == 1 ? '1 × $power' : '${_trim(m.toStringAsFixed(2))} × $power';
}

String _trim(String s) => s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;

/// "= 0.02" when three figures tell the whole value, otherwise "≈ 0.0667".
String _is(double x) {
  final e = (log(x) / ln10).floor(), m = x / pow(10, e);
  return '${(m * 100 - (m * 100).round()).abs() < 1e-6 ? '=' : '≈'} ${sci(x)}';
}

/// "= 7" or "≈ 2.87".
String pHText(double pH) => '${(pH * 100 - (pH * 100).round()).abs() < 1e-6 ? '=' : '≈'} ${number(pH)}';

/// One line of working: a sentence, or a formula written left to right.
typedef Line = ({String text, bool formula});

Line _say(String s) => (text: s, formula: false);
Line _write(String s) => (text: s, formula: true);

/// The textbook's working for the pH at [m], from concentrations on.
List<Line> _pHLines(Mix mix, Moment m) {
  final weak = mix.solution.nature.isWeak ? mix.solution : mix.added;
  final conc = m.pair / m.litres;
  final acid = m.byBase ? weak.ion : (weak.nature.isSalt ? weak.parent : weak.formula);
  final base = m.byBase ? (weak.nature.isSalt ? weak.parent : weak.formula) : weak.ion;
  final last = _write('pH ${pHText(m.pH)}');
  List<Line> fromOh() => [_write('[H₃O⁺] = 10⁻¹⁴ / [OH⁻] ${_is(m.h)} mol/L'), last];
  if (!m.byBook && m.method != Method.acidicSalt && m.method != Method.basicSalt) {
    return [_say('التركيز هنا خارج شروط التقريب في الكتاب، فحسبه التطبيق بالاتزان الكامل.'), last];
  }
  return switch (m.method) {
    Method.neutral => [_write('[H₃O⁺] = [OH⁻] = 1 × 10⁻⁷ mol/L'), last],
    Method.strongAcid => [_write('[H₃O⁺] ${_is(m.excess)} mol/L'), last],
    Method.strongBase => [_write('[OH⁻] ${_is(m.excess)} mol/L'), ...fromOh()],
    Method.weakAcid => [
      _write('$acid + H₂O ⇌ $base + H₃O⁺'),
      _write('[H₃O⁺] = √(Ka × C) = √(${sci(m.ka)} × ${sci(conc)})'),
      _write('[H₃O⁺] ${_is(m.h)} mol/L'),
      last,
    ],
    Method.weakBase => [
      _write('$base + H₂O ⇌ $acid + OH⁻'),
      _write('[OH⁻] = √(Kb × C) = √(${sci(kw / m.ka)} × ${sci(conc)})'),
      _write('[OH⁻] ${_is(m.oh)} mol/L'),
      ...fromOh(),
    ],
    Method.buffer when m.byBase => [
      _write('[$base] ${_is(m.baseForm)} mol/L'),
      _write('[$acid] ${_is(m.acidForm)} mol/L'),
      _write('[OH⁻] = Kb × [$base] / [$acid]'),
      _write('[OH⁻] = ${sci(kw / m.ka)} × ${sci(m.baseForm)} / ${sci(m.acidForm)} ${_is(m.oh)} mol/L'),
      ...fromOh(),
    ],
    Method.buffer => [
      _write('[$acid] ${_is(m.acidForm)} mol/L'),
      _write('[$base] ${_is(m.baseForm)} mol/L'),
      _write('[H₃O⁺] = Ka × [$acid] / [$base]'),
      _write('[H₃O⁺] = ${sci(m.ka)} × ${sci(m.acidForm)} / ${sci(m.baseForm)} ${_is(m.h)} mol/L'),
      last,
    ],
    Method.acidicSalt => [
      _write('$acid + H₂O ⇌ $base + H₃O⁺'),
      _say('يتميّه الأيون $acid وينتج H₃O⁺، فيصبح المحلول حمضياً.'),
      last,
      _say('الكتاب يطلب تفسير التميّه، لا حساب هذه القيمة. حسبها التطبيق.'),
    ],
    Method.basicSalt => [
      _write('$base + H₂O ⇌ $acid + OH⁻'),
      _say('يتميّه الأيون $base وينتج OH⁻، فيصبح المحلول قاعدياً.'),
      last,
      _say('الكتاب يطلب تفسير التميّه، لا حساب هذه القيمة. حسبها التطبيق.'),
    ],
  };
}

String _times(int each) => each == 1 ? '' : '$each × ';

extension Working on Mix {
  List<Line> get linesBefore => solution.nature.isStrong
      ? [
          _say('${solution.formula} يتأين كلياً:'),
          ..._pHLines(this, before),
        ]
      : _pHLines(this, before);

  List<Line> get linesAfter {
    final m = after, litres = sci(m.litres);
    String mol(String ion, int each, double c, double ml, double total) => c > 0
        ? 'n($ion) = ${_times(each)}${sci(c)} × ${sci(ml / 1000)} ${_is(total)} mol'
        : 'n($ion) = ${_times(each)}${sci(total / each)} ${each == 1 ? '' : '${_is(total)} '}mol';
    String ionOf(Substance s) => s.nature == Nature.strongAcid ? 'H₃O⁺' : 'OH⁻';
    final a = addedMol * added.each, s = solutionMol * solution.each;
    final addedLine = _write(mol(ionOf(added), added.each, addMol == null ? addC : 0, addMl, a));

    if (added.nature == Nature.neutralSalt) {
      return [
        _say('أيونات ${added.formula} لا تتميّه، لأنها آتية من حمض قوي وقاعدة قوية. فلا يتغير الرقم الهيدروجيني.'),
        _write('pH ${pHText(m.pH)}'),
      ];
    }
    if (added.nature.isSalt) {
      return [
        if (solution.nature != Nature.water)
          _say(
            'الأيون المشترك ${added.ion} يزيح الاتزان نحو المواد المتفاعلة، فيقل تأين ${solution.formula} '
            'ويقل ${solution.nature == Nature.weakAcid ? '[H₃O⁺]' : '[OH⁻]'}.',
          ),
        ..._pHLines(this, m),
      ];
    }
    if (solution.nature == Nature.water) {
      return [addedLine, _write('V = $litres L'), ..._pHLines(this, m)];
    }
    if (solution.nature.isStrong) {
      final own = _write(mol(ionOf(solution), solution.each, c, ml, s));
      if (!isTitration) {
        return [own, addedLine, _write('n = ${sci(s)} + ${sci(a)} ${_is(s + a)} mol'), _write('V = $litres L'), ..._pHLines(this, m)];
      }
      if (isNeutralised) {
        return [
          own,
          addedLine,
          _say('تساوى عدد المولات، فهذه نقطة التكافؤ: تعادل تام ومحلول متعادل.'),
          ..._pHLines(this, m),
        ];
      }
      return [
        own,
        addedLine,
        _say('الفائض من ${m.method == Method.strongAcid ? 'H₃O⁺' : 'OH⁻'} بعد التعادل:'),
        _write('${sci(max(s, a))} − ${sci(min(s, a))} ${_is((s - a).abs())} mol'),
        _write('V = $litres L'),
        ..._pHLines(this, m),
      ];
    }
    // A weak acid or base, or its buffer, with a strong acid or base.
    final target = added.nature == Nature.strongBase
        ? (solution.nature == Nature.weakAcid ? solution.formula : solution.ion!)
        : (solution.nature == Nature.weakBase ? solution.formula : solution.ion!);
    final product = target == solution.formula ? solution.ion! : solution.formula;
    final reagent = ionOf(added);
    return [
      addedLine,
      if ((target == (solution.nature == Nature.weakAcid ? solution.formula : solution.ion) ? before.acidForm : before.baseForm) > 0)
        _write('$target + $reagent → $product + H₂O'),
      ..._pHLines(this, m),
    ];
  }

  /// What to take away from this run.
  String get lesson {
    final a = after, b = before;
    if (added.nature == Nature.neutralSalt) return 'ملح الحمض القوي والقاعدة القوية لا يغيّر الرقم الهيدروجيني.';
    if (added.nature.isSalt && solution.nature == Nature.water) {
      return added.nature == Nature.acidSalt
          ? '${added.formula} ملح من حمض ضعيف (${added.parent}) وقاعدة قوية، فتأثير محلوله قاعدي.'
          : '${added.formula} ملح من قاعدة ضعيفة (${added.parent}) وحمض قوي، فتأثير محلوله حمضي.';
    }
    if (added.nature.isSalt) {
      return 'إضافة الأيون المشترك إلى ${solution.nature == Nature.weakAcid ? 'حمض ضعيف ترفع' : 'قاعدة ضعيفة تخفض'} '
          'الرقم الهيدروجيني، والناتج محلول منظم. أما ثابت التأين فلا يتغير.';
    }
    if (isNeutralised) {
      return 'عند نقطة التكافؤ يتساوى عدد مولات H₃O⁺ من الحمض مع عدد مولات OH⁻ من القاعدة، '
          'ويكون pH = 7 لأن الحمض والقاعدة قويان.';
    }
    if (isTitration) {
      return 'المادة التي يزيد عدد مولات أيوناتها هي التي تحدد تأثير المحلول. وحول نقطة التكافؤ يقفز الرقم الهيدروجيني فجأة.';
    }
    if (b.method == Method.buffer && a.method == Method.buffer) {
      return 'المحلول المنظم يقاوم التغير: تغيّر pH بمقدار ${number((a.pH - b.pH).abs())} فقط. '
          'مكوناته حمض ضعيف وملحه، أو قاعدة ضعيفة وملحها.';
    }
    if (b.method == Method.buffer) {
      return 'للمحلول المنظم حدّ: الكمية المضافة استهلكت أحد مكوّنيه، فتغيّر الرقم الهيدروجيني كثيراً.';
    }
    if (solution.nature == Nature.water) {
      return 'الماء ليس محلولاً منظماً، فكمية قليلة من حمض قوي أو قاعدة قوية تغيّر رقمه الهيدروجيني كثيراً.';
    }
    if (a.method == Method.basicSalt || a.method == Method.acidicSalt) {
      return 'تفاعلت كمية ${solution.formula} كلها وبقي ملحه. أيون الملح يتميّه، فلا يكون pH هنا 7.';
    }
    if (a.method == Method.buffer) {
      return 'تحوّل جزء من ${solution.formula} إلى ${solution.ion}، فاجتمع الاثنان في الكأس وصار المحلول منظماً.';
    }
    return a.pH > b.pH
        ? 'كلما قلّ [H₃O⁺] زاد الرقم الهيدروجيني.'
        : a.pH < b.pH
        ? 'كلما زاد [H₃O⁺] قلّ الرقم الهيدروجيني.'
        : 'لم يتغير [H₃O⁺]، فلم يتغير الرقم الهيدروجيني.';
  }
}

/// A new question on the unit, with an experiment that shows its answer.
class AcidBaseChallenge {
  final Mix mix;
  final String text, explanation;
  final List<String> options;
  final int answer;
  const AcidBaseChallenge._(this.mix, this.text, this.options, this.answer, this.explanation);

  /// [turn] goes round the kinds of question. The last two need working that
  /// the Gaza packet leaves out, so they come only with [full].
  factory AcidBaseChallenge.make(int turn, Random random, {required bool full}) {
    final kinds = [_neutralVolume, _commonIon, _strongPH, _saltEffect, _weakPH, _bufferPair, if (full) _leftOver, if (full) _bufferPH];
    while (true) {
      final c = kinds[turn % kinds.length](random);
      if (c != null) return c;
    }
  }

  static T _pick<T>(Random r, List<T> from) => from[r.nextInt(from.length)];

  static AcidBaseChallenge? _build(Random r, Mix mix, String text, String right, List<String> wrong, String why) {
    final options = {right, ...wrong}.take(4).toList();
    if (options.length < 4) return null;
    options.shuffle(r);
    return AcidBaseChallenge._(mix, text, options, options.indexOf(right), why);
  }

  static const _acids = [
    Substance.hcl,
    Substance(Nature.strongAcid, 'HNO₃'),
    Substance(Nature.strongAcid, 'H₂SO₄', each: 2),
  ];
  static const _bases = [
    Substance.naoh,
    Substance(Nature.strongBase, 'KOH'),
    Substance(Nature.strongBase, 'Ba(OH)₂', each: 2),
  ];

  /// Weak acids and bases of the textbook's tables, each with a salt.
  static const _pairs = [
    (Substance(Nature.weakAcid, 'HF', k: 6.8e-4, ion: 'F⁻'), 'NaF'),
    (Substance(Nature.weakAcid, 'HNO₂', k: 5.6e-4, ion: 'NO₂⁻'), 'KNO₂'),
    (Substance(Nature.weakAcid, 'HCOOH', k: 1.8e-4, ion: 'HCOO⁻'), 'HCOONa'),
    (Substance.acetic, 'CH₃COONa'),
    (Substance(Nature.weakAcid, 'HCN', k: 4.2e-10, ion: 'CN⁻'), 'KCN'),
    (Substance.ammonia, 'NH₄Cl'),
    (Substance(Nature.weakBase, 'CH₃NH₂', k: 5e-4, ion: 'CH₃NH₃⁺'), 'CH₃NH₃Cl'),
    (Substance(Nature.weakBase, 'N₂H₄', k: 1.3e-6, ion: 'N₂H₅⁺'), 'N₂H₅Cl'),
  ];

  static AcidBaseChallenge? _neutralVolume(Random r) {
    final acidFirst = r.nextBool();
    final a = _pick(r, acidFirst ? _acids : _bases), b = _pick(r, acidFirst ? _bases : _acids);
    final c = _pick(r, const [.1, .2, .3, .4]), ml = _pick(r, const [20.0, 40.0, 50.0, 60.0, 100.0]);
    final addC = _pick(r, const [.1, .2, .4, .5]);
    final mix = Mix(solution: a, c: c, ml: ml, added: b, addC: addC, addMl: 1);
    final v = mix.neutralMl!;
    if ((v - v.round()).abs() > 1e-6 || v > 300 || v < 10) return null;
    String t(double x) => '${number(x)} مل';
    return _build(
      r, mix.copyWith(addMl: v.roundToDouble()),
      'ما حجم محلول ${b.formula} الذي تركيزه (${number(addC)} مول/لتر) اللازم لمعادلة (${number(ml)} مل) من محلول ${a.formula} الذي تركيزه (${number(c)} مول/لتر) تعادلاً تاماً؟',
      t(v),
      [
        t(c * ml / addC), // the second H₃O⁺ or OH⁻ forgotten
        t(addC * ml / c),
        t(v * 2),
        t(v / 2),
        t(v + ml),
      ],
      'عند نقطة التكافؤ يتساوى عدد مولات H₃O⁺ مع عدد مولات OH⁻:\n'
      '${_times(a.each)}${number(c)} × ${number(ml)} = ${_times(b.each)}${number(addC)} × V\n'
      'V = ${number(c * ml * a.each)} / ${number(addC * b.each)} = ${number(v)} mL',
    );
  }

  static AcidBaseChallenge? _strongPH(Random r) {
    final base = r.nextBool(), n = 1 + r.nextInt(4);
    final s = base ? _pick(r, _bases.sublist(0, 2)) : _pick(r, _acids.sublist(0, 2));
    final c = pow(10, -n).toDouble(), pH = base ? 14 - n : n;
    return _build(
      r,
      Mix(solution: s, c: c, ml: 50, added: base ? Substance.hcl : Substance.naoh, addC: c, addMl: 50),
      'ما الرقم الهيدروجيني pH لمحلول ${s.formula} تركيزه (${number4(c)} مول/لتر)؟',
      '$pH',
      ['${14 - pH}', '7', '${pH + 1}', '${pH - 1}'],
      '${s.formula} ${base ? 'قاعدة قوية تتأين' : 'حمض قوي يتأين'} كلياً:\n'
      '${base ? '[OH⁻]' : '[H₃O⁺]'} = ${number4(c)} mol/L\n'
      '${base ? 'pOH = $n\npH = 14 − $n = $pH' : 'pH = $n'}',
    );
  }

  static AcidBaseChallenge? _commonIon(Random r) {
    final (weak, salt) = _pick(r, _pairs);
    final acid = weak.nature == Nature.weakAcid, k = acid ? 'Ka' : 'Kb';
    return _build(
      r,
      Mix(solution: weak, c: .1, ml: 1000, added: weak.saltNamed(salt), addMol: .1),
      'ماذا يحدث عند إذابة بلورات من ملح $salt في محلول ${weak.formula}؟',
      acid ? 'تزداد قيمة pH' : 'تقل قيمة pH',
      [acid ? 'تقل قيمة pH' : 'تزداد قيمة pH', 'تزداد قيمة $k', 'تقل قيمة $k'],
      'الأيون المشترك ${weak.ion} يزيح اتزان تأين ${weak.formula} نحو المواد المتفاعلة، '
      'فيقل ${acid ? '[H₃O⁺] وتزداد' : '[OH⁻] وتقل'} قيمة pH.\n'
      'أما قيمة $k فثابتة لا تتغير إلا بتغير درجة الحرارة.',
    );
  }

  static AcidBaseChallenge? _saltEffect(Random r) {
    final basic = r.nextBool();
    final of = [for (final p in _pairs) if ((p.$1.nature == Nature.weakAcid) == basic) p]..shuffle(r);
    final other = _pick(r, [for (final p in _pairs) if ((p.$1.nature == Nature.weakAcid) != basic) p]);
    final (weak, salt) = of.first;
    final neutral = [...const ['NaCl', 'KNO₃', 'KCl', 'NaNO₃']]..shuffle(r);
    return _build(
      r,
      Mix(solution: Substance.water, ml: 1000, added: weak.saltNamed(salt), addMol: .1),
      'أي الأملاح الآتية يكون تأثير محلوله ${basic ? 'قاعدياً' : 'حمضياً'} في الماء؟',
      salt,
      [other.$2, neutral[0], neutral[1]],
      '$salt ملح من ${basic ? 'حمض ضعيف (${weak.formula}) وقاعدة قوية' : 'قاعدة ضعيفة (${weak.formula}) وحمض قوي'}، '
      'فيتميّه الأيون ${weak.ion} وينتج ${basic ? 'OH⁻' : 'H₃O⁺'}.',
    );
  }

  static AcidBaseChallenge? _bufferPair(Random r) {
    final (weak, salt) = _pick(r, _pairs);
    final wrong = [...const ['HCl / NaCl', 'HNO₃ / KNO₃', 'HClO₄ / NaClO₄', 'NaOH / NaCl', 'KOH / KNO₃']]..shuffle(r);
    return _build(
      r,
      Mix(
        solution: weak, c: .1, ml: 1000, salt: weak.saltNamed(salt), saltC: .1,
        added: weak.nature == Nature.weakAcid ? Substance.naoh : Substance.hcl, addMol: .01,
      ),
      'أي الأزواج الآتية يصلح كمحلول منظم؟',
      '${weak.formula} / $salt',
      wrong.take(3).toList(),
      'المحلول المنظم يتكون من حمض ضعيف وأحد أملاحه، أو قاعدة ضعيفة وأحد أملاحها. '
      '${weak.formula} ${weak.nature == Nature.weakAcid ? 'حمض ضعيف' : 'قاعدة ضعيفة'} و$salt ملح ${weak.nature == Nature.weakAcid ? 'له' : 'لها'}. '
      'والأزواج الأخرى فيها حمض قوي أو قاعدة قوية.',
    );
  }

  static AcidBaseChallenge? _weakPH(Random r) {
    final base = r.nextBool(), a = 4 + r.nextInt(6), b = r.nextInt(3);
    if ((a + b).isOdd || a - b < 3) return null; // keeps x small beside C
    final x = (a + b) ~/ 2, pH = base ? 14 - x : x;
    final weak = base
        ? Substance(Nature.weakBase, 'B', k: pow(10, -a).toDouble(), ion: 'BH⁺')
        : Substance(Nature.weakAcid, 'HA', k: pow(10, -a).toDouble(), ion: 'A⁻');
    final c = pow(10, -b).toDouble(), k = base ? 'Kb' : 'Ka', ion = base ? '[OH⁻]' : '[H₃O⁺]';
    return _build(
      r,
      Mix(solution: weak, c: c, ml: 1000, added: weak.saltNamed(base ? 'BHCl' : 'NaA'), addMol: c),
      'ما الرقم الهيدروجيني pH لمحلول ${base ? 'القاعدة الضعيفة' : 'الحمض الضعيف'} الافتراضي ${weak.formula} الذي تركيزه (${number4(c)} مول/لتر)، إذا كان $k = ${sci(weak.k)}؟',
      '$pH',
      ['${14 - pH}', '$a', '${pH + 1}', '${pH - 1}'],
      '$ion = √($k × C)\n'
      '$ion = √(${sci(weak.k)} × ${number4(c)}) = ${sci(pow(10, -x).toDouble())} mol/L\n'
      '${base ? 'pOH = $x\npH = 14 − $x = $pH' : 'pH = $x'}',
    );
  }

  static AcidBaseChallenge? _leftOver(Random r) {
    final acidFirst = r.nextBool();
    final a = _pick(r, acidFirst ? _acids : _bases), b = _pick(r, acidFirst ? _bases : _acids);
    const cs = [.1, .2, .3, .4, .5], vs = [50.0, 100.0, 150.0, 200.0, 300.0];
    final mix = Mix(solution: a, c: _pick(r, cs), ml: _pick(r, vs), added: b, addC: _pick(r, cs), addMl: _pick(r, vs));
    final m = mix.after, pH = m.pH.round();
    if (m.method == Method.neutral || (m.pH - pH).abs() > 1e-6 || pH < 1 || pH > 13) return null;
    final sm = mix.solutionMol * a.each, am = mix.addedMol * b.each, acidic = m.method == Method.strongAcid;
    return _build(
      r, mix,
      'أُضيف (${number(mix.addMl)} مل) من محلول ${b.formula} تركيزه (${number(mix.addC)} مول/لتر) إلى (${number(mix.ml)} مل) من محلول ${a.formula} تركيزه (${number(mix.c)} مول/لتر). ما الرقم الهيدروجيني للمحلول الناتج؟',
      '$pH',
      ['${14 - pH}', '7', '${acidic ? pH + 1 : pH - 1}', '${acidic ? pH + 2 : pH - 2}'],
      'عدد المولات في الكأس ثم المضافة:\n'
      '${_times(a.each)}${number(mix.c)} × ${sci(mix.ml / 1000)} = ${sci(sm)} mol\n'
      '${_times(b.each)}${number(mix.addC)} × ${sci(mix.addMl / 1000)} = ${sci(am)} mol\n'
      'الفائض من ${acidic ? 'H₃O⁺' : 'OH⁻'} مقسوماً على الحجم الكلي:\n'
      '${sci((sm - am).abs())} / ${sci(m.litres)} = ${sci(m.excess)} mol/L\n'
      'pH = $pH',
    );
  }

  static AcidBaseChallenge? _bufferPH(Random r) {
    final p = 4 + r.nextInt(3), withAcid = r.nextBool();
    final x = _pick(r, const [.05, .1, .15]), end = _pick(r, const [.2, .25, .3]);
    final weak = Substance(Nature.weakAcid, 'HA', k: pow(10, -p).toDouble(), ion: 'A⁻');
    final c = withAcid ? end - x : end + x, salt = withAcid ? end + x : end - x;
    return _build(
      r,
      Mix(
        solution: weak, c: c, ml: 1000, salt: weak.saltNamed('NaA'), saltC: salt,
        added: withAcid ? Substance.hcl : Substance.naoh, addMol: x,
      ),
      'محلول منظم حجمه 1 لتر فيه (${number(c)} مول) من الحمض الضعيف HA و(${number(salt)} مول) من الملح NaA، و Ka = ${sci(weak.k)}. ما قيمة pH بعد إضافة (${number(x)} مول) من ${withAcid ? 'HCl' : 'NaOH'}؟ (أهمل التغير في الحجم)',
      '$p',
      ['${p - 1}', '${p + 1}', '${14 - p}', '7'],
      '${withAcid ? 'يتفاعل HCl مع الأيون A⁻ فيتحول إلى HA' : 'يتفاعل NaOH مع الحمض HA فيتحول إلى A⁻'}:\n'
      '[HA] = ${number(c)} ${withAcid ? '+' : '−'} ${number(x)} = ${number(end)} mol/L\n'
      '[A⁻] = ${number(salt)} ${withAcid ? '−' : '+'} ${number(x)} = ${number(end)} mol/L\n'
      '[H₃O⁺] = ${sci(weak.k)} × ${number(end)} / ${number(end)} = ${sci(weak.k)} mol/L\n'
      'pH = $p',
    );
  }
}

/// A concentration written out, as exam papers do: 0.0001.
String number4(double x) => _trim(x.toStringAsFixed(4));
