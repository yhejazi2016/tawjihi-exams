import 'dart:math';

/// How the two alleles of a trait show in the body.
enum Rule {
  complete('سيادة تامة'),
  incomplete('سيادة غير تامة'),
  codominant('سيادة مشتركة'),
  influenced('صفة متأثرة بالجنس'),

  /// Three alleles: two that show together, and one recessive to both.
  multiple('أليلات متعددة مع سيادة مشتركة');

  final String title;
  const Rule(this.title);
}

const _raised = {
  'A': 'ᴬ', 'B': 'ᴮ', 'D': 'ᴰ', 'E': 'ᴱ', 'G': 'ᴳ', 'H': 'ᴴ', 'K': 'ᴷ', 'L': 'ᴸ', 'M': 'ᴹ', 'N': 'ᴺ', 'P': 'ᴾ', //
  'R': 'ᴿ', 'T': 'ᵀ', 'W': 'ᵂ', 'a': 'ᵃ', 'b': 'ᵇ', 'c': 'ᶜ', 'd': 'ᵈ', 'e': 'ᵉ', 'g': 'ᵍ', 'h': 'ʰ', 'k': 'ᵏ', //
  'l': 'ˡ', 'm': 'ᵐ', 'n': 'ⁿ', 'p': 'ᵖ', 'r': 'ʳ', 't': 'ᵗ', 'w': 'ʷ', 'y': 'ʸ',
};

/// One trait: its alleles and what each genotype looks like.
class Trait {
  final String name;
  final Rule rule;

  /// The symbols, the dominant one first.
  final List<String> alleles;

  /// complete and influenced: of the first allele, of the second.
  /// incomplete and codominant: first, both together, second.
  /// multiple: first, second, both together, neither.
  final List<String> looks;

  /// 'X' or 'Z' when the gene sits on that sex chromosome.
  final String? on;

  /// Genotypes that do not survive, as their alleles written together.
  final Set<String> dies;

  /// Of an influenced trait: the sex in which the first allele is dominant.
  final bool maleDominant;

  /// The book writes the second allele first: AAʸ, b⁺b.
  final bool secondFirst;

  const Trait(
    this.name,
    this.rule,
    this.alleles,
    this.looks, {
    this.on,
    this.dies = const {},
    this.maleDominant = true,
    this.secondFirst = false,
  });

  static const blood = Trait('فصيلة الدم', Rule.multiple, ['Iᴬ', 'Iᴮ', 'i'], [
    'فصيلة الدم A', 'فصيلة الدم B', 'فصيلة الدم AB', 'فصيلة الدم O', //
  ]);

  factory Trait.fromJson(Map<String, dynamic> j) {
    if (j['rule'] == 'blood') return blood;
    final t = Trait(
      j['name'] as String,
      Rule.values.byName(j['rule'] as String),
      [...j['alleles'] as List],
      [...j['looks'] as List],
      on: j['on'] as String?,
      dies: {...j['dies'] as List? ?? const []},
      maleDominant: j['dominant_in'] != 'female',
      secondFirst: j['second_first'] == true,
    );
    final (alleles, looks) = switch (t.rule) {
      Rule.multiple => (3, 4),
      Rule.incomplete || Rule.codominant => (2, 3),
      _ => (2, 2),
    };
    if (t.alleles.length != alleles || t.looks.length != looks) throw const FormatException('wrong alleles or looks');
    if (t.on != null && (!t.alleles.every(_raised.containsKey) || t.rule == Rule.influenced)) {
      throw const FormatException('cannot be written on a sex chromosome');
    }
    return t;
  }

  /// "Aa" → [0, 1], in the written order.
  List<int> parse(String s) {
    final out = <int>[];
    final order = [for (var i = 0; i < alleles.length; i++) i]
      ..sort((a, b) => alleles[b].length - alleles[a].length);
    while (s.isNotEmpty) {
      final i = order.firstWhere((i) => s.startsWith(alleles[i]), orElse: () => throw FormatException('no allele in $s'));
      out.add(i);
      s = s.substring(alleles[i].length);
    }
    return out;
  }

  List<int> sorted(List<int> genes) => [...genes]..sort((a, b) => secondFirst ? b - a : a - b);
  String plain(List<int> genes) => sorted(genes).map((g) => alleles[g]).join();
  bool lethal(List<int> genes) => dies.contains(plain(genes));

  String look(List<int> genes, {bool? male}) {
    final has = genes.toSet(), mixed = has.length > 1;
    return looks[switch (rule) {
      Rule.complete => has.contains(0) ? 0 : 1,
      Rule.incomplete || Rule.codominant => mixed ? 1 : genes.first * 2,
      Rule.influenced => mixed ? (male == maleDominant ? 0 : 1) : genes.first,
      Rule.multiple => has.containsAll({0, 1}) ? 2 : has.contains(0) ? 0 : has.contains(1) ? 1 : 3,
    }];
  }

  /// "XᴬXᵃ", "XᵃY", "Aa".
  String write(List<int> genes) {
    if (on == null) return plain(genes);
    final own = [for (final g in sorted(genes)) '$on${_raised[alleles[g]]}'].join();
    return genes.length == 1 ? '$own${on == 'X' ? 'Y' : 'W'}' : own;
  }
}

/// A probability as a fraction in its lowest terms.
class Share {
  final int n, d;
  const Share._(this.n, this.d);
  factory Share(int n, int d) {
    final g = n.gcd(d);
    return Share._(n ~/ g, d ~/ g);
  }

  Share operator *(Share o) => Share(n * o.n, d * o.d);
  double get value => n / d;

  /// "41.5%".
  String get percent {
    final p = value * 100, r = double.parse(p.toStringAsFixed(2));
    return '${r == r.roundToDouble() ? r.round() : r}%';
  }

  /// "صفر", "3/16", or a percentage when the fraction would not be readable.
  @override
  String toString() => n == 0 ? 'صفر' : n == d ? '1' : d <= 64 ? '$n/$d' : percent;

  @override
  bool operator ==(Object other) => other is Share && other.n == n && other.d == d;
  @override
  int get hashCode => Object.hash(n, d);
}

/// One kind of gamete: an allele of each trait, null where the chromosome (Y or
/// W) has no copy of the gene.
class Gamete {
  final List<int?> genes;
  final bool yw;
  final int weight;
  const Gamete(this.genes, this.yw, this.weight);
}

/// One kind of offspring. [genes] keeps the father's allele first. [male] is
/// null when the sex makes no difference to what is seen.
class Child {
  final List<List<int>> genes;
  final bool? male;
  final int weight;
  const Child(this.genes, this.male, this.weight);
}

enum Who {
  plant('النبات الأول', 'النبات الثاني'),
  animal('الذكر', 'الأنثى'),
  human('الأب', 'الأم');

  final String father, mother;
  const Who(this.father, this.mother);
}

/// What the student is asked the probability of.
class Target {
  /// What is seen of each trait, null for any; or the genotypes instead.
  final List<String?> looks;
  final List<String>? genes;
  final bool? male;

  /// The question counts only this sex: "of his sisters".
  final bool? among;
  const Target(this.looks, {this.genes, this.male, this.among});

  String get label => [
    if (male != null) male! ? 'ذكر' : 'أنثى',
    if (genes != null) 'الطراز الجيني ${genes!.join()}' else ...looks.nonNulls,
  ].join('، ') + (among == null ? '' : among! ? ' (من بين الذكور فقط)' : ' (من بين الإناث فقط)');
}

/// Two parents and the traits that are followed.
class Cross {
  final Who who;

  /// Birds and moths: the male is ZZ and the female ZW.
  final bool zw;
  final List<Trait> traits;
  final List<List<int>> father, mother;

  /// Percentage of new combinations between the first two traits when their
  /// genes share a chromosome; null when they are independent.
  final double? crossing;
  final Target? ask;

  const Cross(
    this.who,
    this.traits,
    this.father,
    this.mother, {
    this.zw = false,
    this.crossing,
    this.ask,
  });

  /// The `lab` field of a question. Throws when it cannot be crossed.
  factory Cross.fromJson(Map<String, dynamic> j) {
    final traits = [for (final t in j['traits'] as List) Trait.fromJson(t)];
    List<List<int>> genes(String k) => [for (final (i, s) in (j[k] as List).indexed) traits[i].parse(s as String)];
    final t = j['target'] as Map<String, dynamic>?;
    bool? sex(Object? s) => switch (s) { null => null, 'male' => true, 'female' => false, _ => throw const FormatException('sex') };
    final cross = Cross(
      Who.values.byName(j['who'] as String),
      traits,
      genes('father'),
      genes('mother'),
      zw: j['zw'] == true,
      crossing: (j['crossing'] as num?)?.toDouble(),
      ask: t == null
          ? null
          : Target(
              [...t['looks'] as List? ?? const []],
              genes: t['genes'] == null ? null : [...t['genes'] as List],
              male: sex(t['sex']),
              among: sex(t['among']),
            ),
    );
    cross.check();
    return cross;
  }

  void check() {
    Never bad(String why) => throw FormatException(why);
    if (traits.isEmpty || traits.length > 3 || father.length != traits.length || mother.length != traits.length) {
      bad('one to three traits, with both parents');
    }
    for (final (i, t) in traits.indexed) {
      if (t.on != null && (t.on == 'Z') != zw) bad('X for XY animals, Z for ZW ones');
      if (t.on != null && who == Who.plant) bad('no sexes');
      if (father[i].length != (t.on == 'X' ? 1 : 2) || mother[i].length != (t.on == 'Z' ? 1 : 2)) bad('wrong number of alleles');
      if (t.lethal(father[i]) || t.lethal(mother[i])) bad('a parent that cannot live');
    }
    final onSex = traits.where((t) => t.on != null).length;
    if (crossing != null && (traits.length < 2 || crossing! < 0 || crossing! >= 50 || (traits[0].on != traits[1].on))) {
      bad('linked genes share a chromosome');
    }
    if (onSex > 1 && (crossing == null || traits.length > 2 && traits[2].on != null)) bad('two genes on X are linked');
    final a = ask;
    if (a == null) return;
    if (a.genes == null && a.looks.length != traits.length || (a.genes?.length ?? traits.length) != traits.length) bad('target');
    for (final (i, l) in a.looks.indexed) {
      if (l != null && !traits[i].looks.contains(l)) bad('no such look: $l');
    }
    if ((a.male ?? a.among) != null && who == Who.plant) bad('no sexes');
  }

  Cross copyWith({List<List<int>>? father, List<List<int>>? mother, double? crossing}) => Cross(
    who, traits, father ?? this.father, mother ?? this.mother,
    zw: zw, crossing: crossing ?? this.crossing, ask: ask,
  );

  bool get linked => crossing != null;
  bool get sexLinked => traits.any((t) => t.on != null);
  bool get influenced => traits.any((t) => t.rule == Rule.influenced);
  bool get bySex => sexLinked || influenced;
  bool get hasLethal => traits.any((t) => t.dies.isNotEmpty);

  /// Traits grouped by chromosome; the genes of one group travel together.
  List<List<int>> get blocks => [
    if (linked) [0, 1],
    for (var i = linked ? 2 : 0; i < traits.length; i++) [i],
  ];

  List<Gamete> gametes(List<List<int>> parent) {
    var out = [Gamete(List.filled(traits.length, null), false, 1)];
    final r = ((crossing ?? 0) * 10).round();
    for (final block in blocks) {
      final hemi = parent[block.first].length == 1;
      // Each pick is one homologue per trait of the block, and its weight.
      final picks = block.length == 1
          ? const [([0], 1), ([1], 1)]
          : hemi
          ? const [([0, 0], 1), ([1, 1], 1)]
          : [([0, 0], 1000 - r), ([1, 1], 1000 - r), ([0, 1], r), ([1, 0], r)];
      out = [
        for (final g in out)
          for (final (homologue, w) in picks)
            if (w > 0)
              Gamete(
                [
                  for (final (i, old) in g.genes.indexed)
                    !block.contains(i)
                        ? old
                        : homologue[block.indexOf(i)] < parent[i].length
                        ? parent[i][homologue[block.indexOf(i)]]
                        : null,
                ],
                g.yw || hemi && homologue.first == 1,
                g.weight * w,
              ),
      ];
    }
    final merged = <String, Gamete>{};
    for (final g in out) {
      final k = '${g.genes} ${g.yw}', old = merged[k];
      merged[k] = Gamete(g.genes, g.yw, g.weight + (old?.weight ?? 0));
    }
    return [...merged.values];
  }

  List<Gamete> get fromFather => gametes(father);
  List<Gamete> get fromMother => gametes(mother);

  /// The offspring of two gametes. Its sex is known when a gene sits on a sex
  /// chromosome.
  Child join(Gamete f, Gamete m) => Child(
    [for (var i = 0; i < traits.length; i++) [?f.genes[i], ?m.genes[i]]],
    !sexLinked ? null : zw ? !m.yw : f.yw,
    f.weight * m.weight,
  );

  /// Every kind of offspring; weights add up to one whole. Both sexes are kept
  /// apart whenever the species has them.
  List<Child> get children {
    final out = <String, Child>{};
    for (final f in fromFather) {
      for (final m in fromMother) {
        final c = join(f, m);
        for (final male in who == Who.plant || c.male != null ? [c.male] : [true, false]) {
          final k = '${genotype(c)} $male', old = out[k];
          out[k] = Child(c.genes, male, (male == c.male ? 2 : 1) * c.weight + (old?.weight ?? 0));
        }
      }
    }
    return [...out.values];
  }

  bool dies(Child c) => traits.indexed.any((t) => t.$2.lethal(c.genes[t.$1]));
  List<String> looks(Child c) => [for (final (i, t) in traits.indexed) t.look(c.genes[i], male: c.male)];

  /// The share of [test] in the living offspring (of [among], when given).
  Share chance(bool Function(Child) test, {bool? among}) {
    var n = 0, d = 0;
    for (final c in children) {
      if (dies(c) || among != null && c.male != among) continue;
      d += c.weight;
      if (test(c)) n += c.weight;
    }
    return d == 0 ? Share(0, 1) : Share(n, d);
  }

  bool meets(Child c, Target t) =>
      (t.male == null || c.male == t.male) &&
      (t.genes != null
          ? traits.indexed.every((x) => x.$2.plain(c.genes[x.$1]) == t.genes![x.$1])
          : looks(c).indexed.every((l) => t.looks[l.$1] == null || t.looks[l.$1] == l.$2));

  /// Asked for by the question, or the last look of every trait.
  Target get target =>
      ask ??
      Target([for (final t in traits) t.rule == Rule.influenced ? t.looks.first : t.looks.last],
          male: bySex ? !(zw && sexLinked) : null);
  Share get targetShare => chance((c) => meets(c, target), among: target.among);

  /// The target as a product of independent parts, each with its name.
  List<(String, Share)> get factors {
    final t = target, sex = t.male ?? t.among;
    bool seen(Child c, int i) => t.genes != null
        ? traits[i].plain(c.genes[i]) == t.genes![i]
        : t.looks[i] == null || t.looks[i] == traits[i].look(c.genes[i], male: c.male);
    String name(int i) => t.genes != null ? t.genes![i] : t.looks[i] ?? '';
    final out = <(String, Share)>[];
    if (t.male != null && t.among == null && !sexLinked) out.add((t.male! ? 'ذكر' : 'أنثى', chance((c) => c.male == t.male)));
    for (final block in blocks) {
      final onSex = traits[block.first].on != null;
      final names = [
        if (onSex && t.male != null && t.among == null) t.male! ? 'ذكر' : 'أنثى',
        for (final i in block) if (name(i).isNotEmpty) name(i),
      ];
      if (names.isEmpty) continue;
      out.add((
        names.join('، '),
        chance(
          (c) => (!onSex || t.male == null || c.male == t.male) && block.every((i) => seen(c, i)),
          among: onSex ? t.among : sex,
        ),
      ));
    }
    return out;
  }

  /// Crossing over is counted in percentages, everything else in fractions.
  String show(Share s) => (crossing ?? 0) > 0 && s.n > 0 ? s.percent : '$s';

  /// What is seen, with the sex where it matters, and how much of the living.
  Map<String, Share> get phenotypes {
    final keys = <String>{for (final c in children) if (!dies(c)) phenotype(c)};
    return {for (final k in keys) k: chance((c) => phenotype(c) == k)};
  }

  String phenotype(Child c) =>
      [if (bySex && c.male != null) c.male! ? 'ذكر' : 'أنثى', ...looks(c)].join('، ');

  int get kindsOfLooks => {for (final c in children) if (!dies(c)) looks(c).join('، ')}.length;

  bool get _short => traits.every((t) => t.on == null && t.alleles.every((a) => a.length == 1));

  /// "RrGg", "Bb XʰY".
  String genotype(Child c) => _write(c.genes);
  String get fatherGenes => _write(father, phased: true);
  String get motherGenes => _write(mother, phased: true);

  /// With its two chromosomes apart when the genes are linked: "BG/bg".
  String phased(Child c) => _write(c.genes, phased: true);

  String _write(List<List<int>> genes, {bool phased = false}) {
    final parts = <String>[];
    var from = 0;
    if (linked && traits[0].on != null) {
      // Both genes on X: Xᴮᴴ Xᵇʰ.
      parts.add([
        for (var h = 0; h < genes[0].length; h++)
          '${traits[0].on}${_raised[traits[0].alleles[genes[0][h]]]}${_raised[traits[1].alleles[genes[1][h]]]}',
        if (genes[0].length == 1) traits[0].on == 'X' ? 'Y' : 'W',
      ].join(' '));
      from = 2;
    } else if (linked && phased) {
      final two = [for (var h = 0; h < 2; h++) traits[0].alleles[genes[0][h]] + traits[1].alleles[genes[1][h]]];
      if (genes[0][0] > genes[0][1] || genes[0][0] == genes[0][1] && genes[1][0] > genes[1][1]) {
        two.setAll(0, [two[1], two[0]]);
      }
      parts.add(two.join('/'));
      from = 2;
    }
    for (var i = from; i < traits.length; i++) {
      parts.add(traits[i].write(genes[i]));
    }
    return parts.join(_short && !(linked && phased) ? '' : ' ');
  }

  String writeGamete(Gamete g) {
    final parts = <String>[];
    for (final block in blocks) {
      final on = traits[block.first].on;
      parts.add(
        g.genes[block.first] == null
            ? (on == 'X' ? 'Y' : 'W')
            : [?on, for (final i in block) on == null ? traits[i].alleles[g.genes[i]!] : _raised[traits[i].alleles[g.genes[i]!]]!].join(),
      );
    }
    return parts.join(_short ? '' : ' ');
  }

  /// The genotypes a parent may have for a trait.
  List<List<int>> choices(int i, {required bool male}) {
    final t = traits[i], n = t.alleles.length;
    if (t.on == (male ? 'X' : 'Z')) {
      return [for (var a = 0; a < n; a++) if (!t.lethal([a])) [a]];
    }
    return [
      for (var a = 0; a < n; a++)
        for (var b = a; b < n; b++)
          if (!t.lethal([a, b])) [a, b],
    ];
  }

  /// When all the living offspring share one genotype, crossing them gives the
  /// second generation.
  Cross? get next {
    final alive = [for (final c in children) if (!dies(c)) c];
    final sexes = who == Who.plant ? [null, null] : [true, false];
    final pair = [for (final s in sexes) [for (final c in alive) if (c.male == s) c]];
    if (pair.any((p) => p.length != 1)) return null;
    final cross = copyWith(father: pair[0].single.genes, mother: pair[1].single.genes);
    return cross.fatherGenes == fatherGenes && cross.motherGenes == motherGenes ? null : cross;
  }

  /// How [n] real offspring might come out: chance, not the exact ratio.
  Map<String, int> sample(int n, Random random) {
    final alive = [for (final c in children) if (!dies(c)) c];
    final total = alive.fold(0, (s, c) => s + c.weight);
    final out = {for (final k in phenotypes.keys) k: 0};
    for (var i = 0; i < n; i++) {
      var at = random.nextDouble() * total;
      var pick = alive.last;
      for (final c in alive) {
        at -= c.weight;
        if (at < 0) {
          pick = c;
          break;
        }
      }
      out.update(phenotype(pick), (x) => x + 1);
    }
    return out;
  }
}

/// Why a trait shows the way it does.
String reason(Trait t, {bool zw = false}) {
  final a = t.alleles, l = t.looks;
  final how = switch (t.rule) {
    Rule.complete => 'الأليل ${a[0]} سائد على ${a[1]}: يكفي وجوده ليظهر «${l[0]}»، ولا يظهر «${l[1]}» إلا في غياب ${a[0]}.',
    Rule.incomplete => 'لا يسود أحد الأليلين على الآخر، فالفرد غير النقي ${t.plain([0, 1])} له صفة وسطية: «${l[1]}».',
    Rule.codominant => 'الأليلان سائدان معاً، فيظهر تأثيرهما كاملاً في الفرد غير النقي ${t.plain([0, 1])}: «${l[1]}».',
    Rule.influenced =>
      'الجين على كروموسوم جسمي، لكن الهرمونات الجنسية تؤثر في ظهوره: الأليل ${a[0]} سائد عند ${t.maleDominant ? 'الذكور' : 'الإناث'} '
          'ومتنحٍّ عند ${t.maleDominant ? 'الإناث' : 'الذكور'}. فالطراز ${t.plain([0, 1])} يعطي «${l[t.maleDominant ? 0 : 1]}» في الذكر و«${l[t.maleDominant ? 1 : 0]}» في الأنثى.',
    Rule.multiple =>
      'للجين ثلاثة أليلات في النوع، ولا يحمل الفرد منها إلا أليلين. ${a[0]} و${a[1]} يظهران معاً (سيادة مشتركة)، وكلاهما سائد على ${a[2]}.',
  };
  return [
    how,
    if (t.on == 'X') 'الجين محمول على الكروموسوم X، ولا نظير له على Y، فيكفي الذكرَ أليل واحد لتظهر الصفة. والذكر يأخذ X من أمه فقط.',
    if (t.on == 'Z') 'الجين محمول على الكروموسوم Z. الذكر هنا ZZ والأنثى ZW، فالأنثى تأخذ Z من أبيها فقط.',
    if (t.dies.isNotEmpty) 'والطراز ${t.dies.join(' و')} مميت، فلا يدخل في نسب الأفراد الحية.',
  ].join(' ');
}

/// An example to start from.
class Scenario {
  final String title, source;
  final Cross cross;
  const Scenario(this.title, this.source, this.cross);
}

const _flower = Trait('لون الأزهار', Rule.complete, ['P', 'p'], ['أرجواني', 'أبيض']);
const _seedColour = Trait('لون البذور', Rule.complete, ['Y', 'y'], ['أصفر', 'أخضر']);
const _seedShape = Trait('شكل البذور', Rule.complete, ['R', 'r'], ['أملس', 'مجعد']);
const _fourOClock = Trait('لون الأزهار', Rule.incomplete, ['R', 'W'], ['أحمر', 'زهري', 'أبيض']);
const _hen = Trait('لون الريش', Rule.codominant, ['Cᴮ', 'Cᵂ'], ['أسود', 'رزي', 'أبيض']);
const _daltonism = Trait('رؤية الألوان', Rule.complete, ['A', 'a'], ['سليم', 'مصاب بعمى الألوان'], on: 'X');
const _bald = Trait('الصلع', Rule.influenced, ['b', 'b⁺'], ['صلع', 'شعر طبيعي'], secondFirst: true);
const _mouse = Trait('لون الفراء', Rule.complete, ['Aʸ', 'A'], ['أصفر', 'رمادي'], dies: {'AʸAʸ'}, secondFirst: true);
const _body = Trait('لون الجسم', Rule.complete, ['B', 'b'], ['رمادي', 'أسود']);
const _wing = Trait('الأجنحة', Rule.complete, ['G', 'g'], ['أجنحة طبيعية', 'أجنحة ضامرة']);
const _feather = Trait('لون الريش', Rule.incomplete, ['B', 'W'], ['أسود', 'رمادي', 'أبيض'], on: 'Z');

const scenarios = [
  Scenario('صفة مندلية', 'البازيلاء', Cross(Who.plant, [_flower], [[0, 1]], [[0, 1]])),
  Scenario('صفتان مستقلتان', 'البازيلاء', Cross(Who.plant, [_seedColour, _seedShape], [[0, 1], [0, 1]], [[0, 1], [0, 1]])),
  Scenario('سيادة غير تامة', 'نبات الساعة الرابعة', Cross(Who.plant, [_fourOClock], [[0, 1]], [[0, 1]])),
  Scenario('سيادة مشتركة', 'الدجاج', Cross(Who.animal, [_hen], [[0, 1]], [[1, 1]], zw: true)),
  Scenario('فصائل الدم', 'الإنسان', Cross(Who.human, [Trait.blood], [[0, 2]], [[1, 2]])),
  Scenario('مرتبطة بالجنس', 'عمى الألوان عند الإنسان', Cross(Who.human, [_daltonism], [[0]], [[0, 1]])),
  Scenario('مرتبطة بالجنس في الطيور', 'مثال على نظام ZZ وZW', Cross(Who.animal, [_feather], [[0, 1]], [[0]], zw: true)),
  Scenario('متأثرة بالجنس', 'الصلع عند الإنسان', Cross(Who.human, [_bald], [[1, 0]], [[1, 0]])),
  Scenario('جينات قاتلة', 'لون الفئران', Cross(Who.animal, [_mouse], [[0, 1]], [[0, 1]])),
  Scenario(
    'ارتباط وعبور',
    'ذبابة الفاكهة، بنتائج مورغان في الكتاب',
    Cross(Who.animal, [_body, _wing], [[1, 1], [1, 1]], [[0, 1], [0, 1]], crossing: 17),
  ),
];

/// A new question on the unit, with the cross that shows its answer.
class GeneticsChallenge {
  final Cross cross;
  final String text, explanation;
  final List<String> options;
  final int answer;
  const GeneticsChallenge._(this.cross, this.text, this.options, this.answer, this.explanation);

  static const kinds = 9;

  /// [turn] goes round the kinds of question, so no two in a row are alike.
  factory GeneticsChallenge.make(int turn, Random r) {
    while (true) {
      final c = switch (turn % kinds) {
        0 => _unknownParent(r),
        1 => _sexLinked(r),
        2 => _blood(r),
        3 => _linkage(r),
        4 => _middle(r),
        5 => _baldness(r),
        6 => _gametes(r),
        7 => _bird(r),
        _ => _lethal(r),
      };
      if (c != null) return c;
    }
  }

  static T _pick<T>(Random r, List<T> from) => from[r.nextInt(from.length)];

  static GeneticsChallenge? _build(Random r, Cross cross, String text, String right, List<String> wrong, String why) {
    final options = {right, ...wrong}.take(4).toList();
    if (options.length < 4) return null;
    options.shuffle(r);
    return GeneticsChallenge._(cross, text, options, options.indexOf(right), why);
  }

  static List<String> _shares(Random r, List<String> from) => [...from]..shuffle(r);
  static const _common = ['صفر', '1/8', '1/4', '3/8', '1/2', '3/4', '1'];

  /// The working of the target: each part, then their product.
  static String _product(Cross c) {
    final f = c.factors;
    return [
      for (final (name, share) in f) 'احتمال ($name): $share',
      if (f.length > 1) 'الاحتمال: ${f.map((x) => '${x.$2}').join(' × ')} = ${c.targetShare}',
    ].join('\n');
  }

  static GeneticsChallenge? _unknownParent(Random r) {
    const pairs = [
      [_seedColour, _seedShape],
      [_flower, Trait('طول الساق', Rule.complete, ['T', 't'], ['طويل', 'قصير'])],
    ];
    final traits = _pick(r, pairs);
    const all = [[0, 0], [0, 1], [1, 1]];
    final unknown = [_pick(r, all), _pick(r, all)];
    final cross = Cross(Who.plant, traits, const [[0, 1], [0, 1]], unknown);
    final ph = cross.phenotypes;
    if (ph.length < 2) return null;
    final unit = 160 + 16 * r.nextInt(6);
    final right = cross.motherGenes;
    final others = [
      for (final a in all) for (final b in all) cross.copyWith(mother: [a, b]).motherGenes,
    ]..shuffle(r);
    String each(int i) {
      final t = traits[i];
      return switch (unknown[i]) {
        [0, 0] => '${t.name}: كل النسل «${t.looks[0]}»، فالمجهول ${t.plain([0, 0])}.',
        [0, 1] => '${t.name}: «${t.looks[0]}» إلى «${t.looks[1]}» بنسبة 3 إلى 1، فالمجهول ${t.plain([0, 1])}.',
        _ => '${t.name}: «${t.looks[0]}» إلى «${t.looks[1]}» بنسبة 1 إلى 1، فالمجهول ${t.plain([1, 1])}.',
      };
    }

    return _build(
      r, cross,
      'لُقّح نبات بازيلاء طرازه الجيني ${cross.fatherGenes} مع نبات مجهول، فكان النسل: '
      '${ph.entries.map((e) => '(${(e.value.value * unit).round()}) ${e.key.replaceAll('، ', ' ')}').join('، ')}. ما الطراز الجيني للنبات المجهول؟',
      right,
      others,
      'ندرس كل صفة وحدها:\n${each(0)}\n${each(1)}',
    );
  }

  static GeneticsChallenge? _sexLinked(Random r) {
    final hemophilia = r.nextBool();
    final sick = hemophilia ? 'نزف الدم (الهيموفيليا)' : 'عمى الألوان';
    final t = hemophilia
        ? const Trait('تخثر الدم', Rule.complete, ['H', 'h'], ['سليم', 'مصاب بنزف الدم'], on: 'X')
        : _daltonism;
    final father = r.nextInt(2), mother = _pick(r, const [[0, 1], [1, 1], [0, 1]]);
    final male = r.nextBool();
    final cross = Cross(Who.human, [t], [[father]], [mother], ask: Target([t.looks[1]], male: male));
    return _build(
      r, cross,
      'تزوج رجل ${father == 0 ? 'سليم من' : 'مصاب بمرض'} $sick من فتاة ${mother.first == 0 ? 'سليمة منه، لكن والدها مصاب به' : 'مصابة به'}. '
      'ما احتمال إنجاب ${male ? 'ذكر مصاب' : 'أنثى مصابة'}؟',
      '${cross.targetShare}',
      _shares(r, const ['صفر', '1/4', '1/2', '3/4', '1']),
      'المرض متنحٍّ ومحمول على الكروموسوم X.\n'
      '${mother.first == 0 ? 'الفتاة أخذت الأليل المتنحي من والدها، فهي حاملة للمرض.\n' : ''}'
      'الأب: ${cross.fatherGenes}، والأم: ${cross.motherGenes}.\n${_product(cross)}',
    );
  }

  static GeneticsChallenge? _blood(Random r) {
    const genes = [[0, 2], [1, 2], [0, 1], [2, 2], [0, 0], [1, 1]];
    final father = _pick(r, genes), mother = _pick(r, genes), look = _pick(r, Trait.blood.looks);
    final cross = Cross(Who.human, const [Trait.blood], [father], [mother], ask: Target([look]));
    if ('$father' == '$mother' && father[0] == father[1]) return null;
    return _build(
      r, cross,
      'تزوج رجل طرازه الجيني لفصيلة الدم ${cross.fatherGenes} من فتاة طرازها ${cross.motherGenes}. ما احتمال إنجاب طفل $look؟'
          .replaceFirst('طفل فصيلة الدم', 'طفل فصيلة دمه'),
      '${cross.targetShare}',
      _shares(r, const ['صفر', '1/4', '1/2', '3/4', '1']),
      'غاميتات الأب: ${cross.fromFather.map(cross.writeGamete).join('، ')}.\n'
      'غاميتات الأم: ${cross.fromMother.map(cross.writeGamete).join('، ')}.\n'
      'الأليلان Iᴬ وIᴮ سائدان معاً، وكلاهما سائد على i.\n${_product(cross)}',
    );
  }

  static GeneticsChallenge? _linkage(Random r) {
    final percent = 4 + r.nextInt(18), total = _pick(r, const [200, 400, 600, 1000]);
    final fresh = total * percent ~/ 100;
    if (fresh.isOdd) return null;
    final other = (total - fresh) ~/ 2, distance = r.nextBool();
    final cross = Cross(Who.animal, const [_body, _wing], const [[1, 1], [1, 1]], const [[0, 1], [0, 1]], crossing: percent.toDouble());
    String n(int x) => distance ? '$x' : '$x%';
    return _build(
      r, cross,
      'لُقّحت أنثى ذبابة فاكهة رمادية طبيعية الأجنحة (غير نقية للصفتين) مع ذكر أسود ضامر الأجنحة، فنتج: '
      '($other) رمادي طبيعي، ($other) أسود ضامر، (${fresh ~/ 2}) رمادي ضامر، (${fresh ~/ 2}) أسود طبيعي. '
      '${distance ? 'ما المسافة بين الجينين بوحدة خريطة؟' : 'ما نسبة الارتباط بين الجينين؟'}',
      n(distance ? percent : 100 - percent),
      [n(distance ? 100 - percent : percent), n(distance ? percent * 2 : 100 - 2 * percent), n(50), n(distance ? percent + 5 : 95 - percent)],
      'الأفراد الأقل عدداً هي التراكيب الجينية الجديدة الناتجة عن العبور.\n'
      'نسبة التراكيب الجديدة: $fresh / $total × 100% = $percent%\n'
      '${distance ? 'كل 1% من التراكيب الجديدة يقابل وحدة خريطة واحدة، فالمسافة $percent.' : 'نسبة الارتباط: 100% − $percent% = ${100 - percent}%'}',
    );
  }

  static GeneticsChallenge? _middle(Random r) {
    final hen = r.nextBool(), t = hen ? _hen : _fourOClock;
    const all = [[0, 0], [0, 1], [1, 1]];
    final a = _pick(r, all), b = _pick(r, all), look = _pick(r, t.looks);
    if (a[0] == a[1] && b[0] == b[1]) return null;
    final cross = Cross(hen ? Who.animal : Who.plant, [t], [a], [b], zw: hen, ask: Target([look]));
    return _build(
      r, cross,
      hen
          ? 'حدث تزاوج بين ديك لون ريشه ${t.look(a)} ودجاجة لون ريشها ${t.look(b)}. ما احتمال ظهور فرد لون ريشه $look؟'
          : 'لُقّح نبات ساعة رابعة لون أزهاره ${t.look(a)} مع نبات لون أزهاره ${t.look(b)}. ما احتمال ظهور نبات لون أزهاره $look؟',
      '${cross.targetShare}',
      _shares(r, const ['صفر', '1/4', '1/2', '3/4', '1']),
      '${hen ? 'لون ريش الدجاج سيادة مشتركة' : 'لون الأزهار هنا سيادة غير تامة'}، فالطراز الجيني يُعرف من الشكل مباشرة.\n'
      'الأبوان: ${cross.fatherGenes} و${cross.motherGenes}.\n${_product(cross)}',
    );
  }

  static GeneticsChallenge? _baldness(Random r) {
    final father = _pick(r, const [[1, 0], [1, 1]]), mother = _pick(r, const [[1, 0], [0, 0]]), male = r.nextBool();
    final cross = Cross(Who.human, const [_bald], [father], [mother], ask: Target(const ['صلع'], male: male));
    return _build(
      r, cross,
      'تزوج رجل ${father[1] == 0 ? 'أصلع (غير نقي للصفة)' : 'طبيعي الشعر'} من فتاة ${mother[0] == 0 ? 'صلعاء' : 'طبيعية الشعر (غير نقية للصفة)'}. '
      'ما احتمال إنجاب ${male ? 'ذكر أصلع' : 'أنثى صلعاء'}؟',
      '${cross.targetShare}',
      _shares(r, _common),
      'أليل الصلع b سائد عند الذكور ومتنحٍّ عند الإناث.\n'
      'الأب: ${cross.fatherGenes}، والأم: ${cross.motherGenes}.\n${_product(cross)}',
    );
  }

  static GeneticsChallenge? _gametes(Random r) {
    const traits = [
      Trait('الصفة الأولى', Rule.complete, ['A', 'a'], ['A سائد', 'a متنحٍّ']),
      Trait('الصفة الثانية', Rule.complete, ['B', 'b'], ['B سائد', 'b متنحٍّ']),
      Trait('الصفة الثالثة', Rule.complete, ['R', 'r'], ['R سائد', 'r متنحٍّ']),
    ];
    const all = [[0, 0], [0, 1], [0, 1], [1, 1]];
    final genes = [for (var i = 0; i < 3; i++) _pick(r, all)];
    final cross = Cross(Who.plant, traits, genes, const [[1, 1], [1, 1], [1, 1]]);
    final n = genes.where((g) => g[0] != g[1]).length;
    return _build(
      r, cross,
      'كم نوعاً من الغاميتات ينتج فرد طرازه الجيني ${cross.fatherGenes}، إذا كانت الجينات مستقلة؟',
      '${cross.fromFather.length}',
      const ['1', '2', '4', '8'],
      'عدد الصفات غير النقية: $n\n'
      'عدد أنواع الغاميتات: 2 مرفوعة إلى القوة $n، أي ${1 << n}\n'
      'وهي: ${cross.fromFather.map(cross.writeGamete).join('، ')}.',
    );
  }

  static GeneticsChallenge? _bird(Random r) {
    const all = [[0, 0], [0, 1], [1, 1]];
    final father = _pick(r, all), mother = r.nextInt(2), male = r.nextBool();
    final look = _pick(r, male ? _feather.looks : const ['أسود', 'أبيض']);
    final cross = Cross(Who.animal, const [_feather], [father], [[mother]], zw: true, ask: Target([look], male: male));
    return _build(
      r, cross,
      'في نوع من الطيور، لون الريش مرتبط بالجنس وسيادته غير تامة (الأسود والأبيض يعطيان الرمادي). '
      'حدث تزاوج بين ذكر ${_feather.look(father)} وأنثى ${const ['سوداء', 'بيضاء'][mother]}. ما احتمال ظهور ${male ? 'ذكر $look' : 'أنثى ${look == 'أسود' ? 'سوداء' : 'بيضاء'}'}؟',
      '${cross.targetShare}',
      _shares(r, const ['صفر', '1/4', '1/2', '3/4', '1']),
      'في الطيور الذكر ZZ والأنثى ZW، فالأنثى تأخذ Z من أبيها فقط.\n'
      'الذكر: ${cross.fatherGenes}، والأنثى: ${cross.motherGenes}.\n${_product(cross)}',
    );
  }

  static GeneticsChallenge? _lethal(Random r) {
    final look = r.nextInt(2), both = r.nextBool();
    final cross = Cross(Who.animal, const [_mouse], const [[0, 1]], [both ? const [0, 1] : const [1, 1]], ask: Target([_mouse.looks[look]]));
    return _build(
      r, cross,
      'أليل اللون الأصفر في الفئران سائد في اللون، ومميت إذا كان نقياً. حدث تزاوج بين فأر أصفر وأنثى ${both ? 'صفراء' : 'رمادية'}. '
      'ما احتمال أن يكون الفأر المولود حياً ${_mouse.looks[look]}؟',
      '${cross.targetShare}',
      _shares(r, const ['1/4', '1/3', '1/2', '2/3', '3/4']),
      'الأبوان: ${cross.fatherGenes} و${cross.motherGenes}.\n'
      '${both ? 'ربع الأجنة AʸAʸ ويموت، فيبقى بين الأحياء 2 أصفر إلى 1 رمادي.' : 'لا يظهر الطراز المميت هنا، لأن أحد الأبوين لا يحمل أليله.'}\n'
      '${_product(cross)}',
    );
  }
}
