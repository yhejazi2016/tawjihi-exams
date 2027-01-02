import 'dart:math';

/// The seven tenses of units 1 and 3 of the book (English for Palestine 12),
/// which are also those of the 2024 Gaza packet. Future forms are left out.
enum Tense {
  presentSimple(
    'present-simple', 'المضارع البسيط', 'Present simple',
    'عادة تتكرر أو حقيقة ثابتة',
    'verb / verb + s', 'usually, always, often, every day',
  ),
  presentContinuous(
    'present-continuous', 'المضارع المستمر', 'Present continuous',
    'فعل يجري الآن',
    'am / is / are + verb + ing', 'now, at the moment, Look!, Listen!',
  ),
  perfectSimple(
    'perfect-simple', 'المضارع التام البسيط', 'Present perfect simple',
    'إنجاز تمّ حتى الآن، دون ذكر وقته',
    'have / has + past participle', 'so far, yet, already, just, never',
  ),
  perfectContinuous(
    'perfect-continuous', 'المضارع التام المستمر', 'Present perfect continuous',
    'فعل بدأ في الماضي وما زال مستمراً',
    'have / has + been + verb + ing', 'since, for, all day, still',
  ),
  pastSimple(
    'past-simple', 'الماضي البسيط', 'Past simple',
    'فعل حدث وانتهى في وقت محدد',
    'verb + ed / irregular', 'yesterday, last night, two days ago',
  ),
  pastContinuous(
    'past-continuous', 'الماضي المستمر', 'Past continuous',
    'فعل كان يجري حين وقع حدث آخر',
    'was / were + verb + ing', 'while, when + past simple',
  ),
  pastPerfect(
    'past-perfect', 'الماضي التام', 'Past perfect',
    'فعل انتهى قبل حدث آخر في الماضي',
    'had + past participle', 'by the time, before, after, because',
  );

  /// [id] is the name used in the data files, [meaning] what an action in this
  /// tense says about time.
  final String id, arabic, english, meaning, pattern, signals;
  const Tense(this.id, this.arabic, this.english, this.meaning, this.pattern, this.signals);

  static Tense of(String id) => values.firstWhere((t) => t.id == id);

  /// What a state verb takes in place of a continuous tense.
  Tense get simple => switch (this) {
    presentContinuous => presentSimple,
    perfectContinuous => perfectSimple,
    pastContinuous => pastSimple,
    _ => this,
  };
  bool get continuous => simple != this;

  /// The tense it is most often mixed up with.
  Tense get rival => switch (this) {
    presentSimple => presentContinuous,
    presentContinuous => presentSimple,
    perfectSimple => perfectContinuous,
    perfectContinuous => perfectSimple,
    pastSimple => pastContinuous,
    pastContinuous => pastSimple,
    pastPerfect => pastSimple,
  };

  /// The same for a state verb, which has the simple tenses only.
  String get stateMeaning => switch (simple) {
    presentSimple => 'حالة قائمة في الحاضر',
    perfectSimple => 'حالة بدأت في الماضي وما زالت قائمة',
    pastSimple => 'حالة كانت في الماضي',
    _ => 'حالة سبقت حدثاً آخر في الماضي',
  };
}

enum Who {
  i('I', 'you'),
  she('She', 'she'),
  they('They', 'they');

  /// In a question «I» becomes «you», as people ask it.
  final String label, asked;
  const Who(this.label, this.asked);
}

enum Shape {
  statement('إثبات'),
  negative('نفي'),
  question('سؤال');

  final String label;
  const Shape(this.label);
}

enum Part { plain, verb, cue }

/// What surrounds the verb in one tense. The words that tell the tense, the
/// cue, are between brackets.
class Cell {
  final String mid, rest;

  /// The rest of a negative or a question, when it is worded differently.
  final String? other;
  const Cell(this.rest, {this.mid = '', this.other});

  String get cue => mid.isNotEmpty ? mid : rest.substring(rest.indexOf('[') + 1, rest.indexOf(']'));
}

class Verb {
  /// [id] tells two uses of one verb apart; [base] is what an exam prints
  /// between brackets.
  final String id, base, s, past, participle, ing;

  /// A state, not an action: no continuous tenses.
  final bool state;

  /// Nobody says it of themselves: «I am sleeping».
  final bool notI;
  final Map<Tense, Cell> cells;
  const Verb(this.id, this.base, this.s, this.past, this.participle, this.ing, this.cells, {this.state = false, this.notI = false});

  List<Who> get people => [for (final w in Who.values) if (!notI || w != Who.i) w];

  List<Tense> get tenses => [for (final t in Tense.values) if (cells.containsKey(t) || state && cells.containsKey(t.simple)) t];
  Cell cell(Tense t) => cells[t] ?? cells[t.simple]!;
}

const _ps = Tense.presentSimple, _pc = Tense.presentContinuous;
const _hs = Tense.perfectSimple, _hc = Tense.perfectContinuous;
const _ds = Tense.pastSimple, _dc = Tense.pastContinuous, _dp = Tense.pastPerfect;

/// Every sentence is written by hand for its tense, to sound natural with each
/// subject, as a statement, a negative and a question.
const verbs = [
  Verb('write', 'write', 'writes', 'wrote', 'written', 'writing', {
    _ps: Cell('emails [every morning]'),
    _pc: Cell('emails [right now]'),
    _hs: Cell('three emails [so far today]', other: 'any emails [yet]'),
    _hc: Cell("emails [since eight o'clock]", other: 'emails [for long]'),
    _ds: Cell('three emails [yesterday]', other: 'any emails [yesterday]'),
    _dc: Cell('emails [when the lights went out]'),
    _dp: Cell('three emails [by the time the meeting started]', other: 'any emails [by the time the meeting started]'),
  }),
  Verb('play', 'play', 'plays', 'played', 'played', 'playing', {
    _ps: Cell('football [every Friday]'),
    _pc: Cell('football [at the moment]'),
    _hs: Cell('three matches [so far this week]', other: 'any matches [yet]'),
    _hc: Cell('football [for two hours now]', other: 'football [for long]'),
    _ds: Cell('football [last Friday]'),
    _dc: Cell('football [when it started to rain]'),
    _dp: Cell('two matches [by the time the sun set]', other: 'any matches [by the time the sun set]'),
  }),
  Verb('cook', 'cook', 'cooks', 'cooked', 'cooked', 'cooking', {
    _ps: Cell('dinner [every day]'),
    _pc: Cell('dinner [now]'),
    _hs: Cell('two dishes [so far]', other: 'any dishes [yet]'),
    _hc: Cell("dinner [since five o'clock]", other: 'dinner [for long]'),
    _ds: Cell('dinner [last night]'),
    _dc: Cell('dinner [when the doorbell rang]'),
    _dp: Cell('dinner [by the time the guests arrived]'),
  }),
  Verb('repair', 'repair', 'repairs', 'repaired', 'repaired', 'repairing', {
    _ps: Cell('cars [every day]'),
    _pc: Cell('the car [at the moment]'),
    _hs: Cell('two cars [so far today]', other: 'any cars [yet]'),
    _hc: Cell('the car [since the morning]', other: 'the car [for long]'),
    _ds: Cell('the car [two days ago]'),
    _dc: Cell('the car [when the phone rang]'),
    _dp: Cell('the car [by the time the rain started]'),
  }),
  Verb('study', 'study', 'studies', 'studied', 'studied', 'studying', {
    _ps: Cell('in the library [twice a week]'),
    _pc: Cell('for the exam [right now]'),
    _hs: Cell('three units [so far]', other: 'any units [yet]'),
    _hc: Cell("for the exam [since two o'clock]", other: 'for the exam [for long]'),
    _ds: Cell('two units [last night]', other: 'any units [last night]'),
    _dc: Cell('for the exam [when the power went off]'),
    _dp: Cell('all the units [by the time the exams began]'),
  }),
  Verb('eat', 'eat', 'eats', 'ate', 'eaten', 'eating', {
    _ps: Cell('breakfast at home [every morning]'),
    _pc: Cell('breakfast [right now]'),
    _hs: Cell('three apples [so far today]', other: 'any fruit [yet]'),
    _hc: Cell('sweets [since the party began]', other: 'sweets [for long]'),
    _ds: Cell('fish [last night]'),
    _dc: Cell('breakfast [when the phone rang]'),
    _dp: Cell('two sandwiches [by the time the bus arrived]', other: 'any food [by the time the bus arrived]'),
  }),
  Verb('work', 'work', 'works', 'worked', 'worked', 'working', {
    _ps: Cell('in a clinic [every Sunday]'),
    _pc: Cell('in the garden [at the moment]'),
    _hc: Cell('hard [since the morning]', other: 'here [for long]'),
    _ds: Cell('in the garden [yesterday]'),
    _dc: Cell('in the garden [when the phone rang]'),
    _dp: Cell('in three cities [by the time the company closed]', other: 'in the city [before that year]'),
  }),
  Verb('wait', 'wait', 'waits', 'waited', 'waited', 'waiting', {
    _ps: Cell('for the bus here [every morning]'),
    _pc: Cell('for the bus [at the moment]'),
    _hc: Cell('for the bus [for half an hour now]', other: 'for the bus [for long]'),
    _ds: Cell('for an hour [yesterday]', other: 'for the bus [yesterday]'),
    _dc: Cell('for the bus [when it started to rain]'),
    _dp: Cell('for an hour [by the time the bus came]', other: 'for long [when the bus came]'),
  }),
  Verb('sleep', 'sleep', 'sleeps', 'slept', 'slept', 'sleeping', notI: true, {
    _ps: Cell('for eight hours', mid: 'usually'),
    _pc: Cell('in the next room [right now]'),
    _hc: Cell("[since ten o'clock]", other: '[for long]'),
    _ds: Cell('for six hours [last night]', other: 'well [last night]'),
    _dc: Cell('[when the doorbell rang]'),
  }),
  Verb('think-about', 'think', 'thinks', 'thought', 'thought', 'thinking', {
    _ps: Cell('about the future [every day]'),
    _pc: Cell('about buying a new phone [at the moment]'),
    _hc: Cell('about the problem [since last week]', other: 'about the problem [for long]'),
    _ds: Cell('about the problem [last night]'),
    _dc: Cell('about the exam [when the teacher came in]'),
  }),
  Verb('have-lunch', 'have', 'has', 'had', 'had', 'having', {
    _ps: Cell('lunch at home [every Friday]'),
    _pc: Cell('lunch [right now]'),
    _hc: Cell('lunch [for an hour now]', other: 'lunch [for long]'),
    _ds: Cell('lunch at home [yesterday]'),
    _dc: Cell('lunch [when the phone rang]'),
    _dp: Cell('lunch [by the time the bus came]'),
  }),
  Verb('look-out', 'look', 'looks', 'looked', 'looked', 'looking', {
    _ps: Cell('out of the window [every few minutes]'),
    _pc: Cell('out of the window [right now]'),
    _hc: Cell('out of the window [for ten minutes now]', other: 'out of the window [for long]'),
    _ds: Cell('out of the window [a minute ago]'),
    _dc: Cell('out of the window [when the car stopped]'),
  }),

  // States.
  Verb('know', 'know', 'knows', 'knew', 'known', 'knowing', state: true, {
    _ps: Cell('what to do', mid: 'always'),
    _pc: Cell('the answer [now]'),
    _hs: Cell('Rana [for ten years]', other: 'Rana [for long]'),
    _ds: Cell('the answer [yesterday]'),
    _dc: Cell('the answer [when the teacher asked]'),
    _dp: Cell('the truth [for a week before the news came out]', other: 'the truth [before the news came out]'),
  }),
  Verb('have-own', 'have', 'has', 'had', 'had', 'having', state: true, {
    _ps: Cell('a pen in this bag', mid: 'always'),
    _pc: Cell('two phones [now]'),
    _hs: Cell('this phone [for four years]', other: 'this phone [for long]'),
    _ds: Cell('an old car [in 2015]'),
    _dc: Cell('an old car [when the accident happened]'),
    _dp: Cell('the same car [for ten years before the accident]', other: 'a car [before that day]'),
  }),
  Verb('look-seem', 'look', 'looks', 'looked', 'looked', 'looking', state: true, {
    _ps: Cell('tired [every evening]'),
    _pc: Cell('tired [now]'),
    _ds: Cell('tired [yesterday]'),
    _dc: Cell('tired [when the match ended]'),
  }),
  Verb('believe', 'believe', 'believes', 'believed', 'believed', 'believing', state: true, {
    _ps: Cell('good news', mid: 'usually'),
    _pc: Cell('the story [now]'),
    _hs: Cell('in hard work [since 2010]', other: 'in luck [for long]'),
    _ds: Cell('the story [yesterday]'),
    _dc: Cell('the story [when the teacher told it]'),
    _dp: Cell('the story [for years before the truth came out]', other: 'the story [before the truth came out]'),
  }),
];

Verb verbOf(String id) => verbs.firstWhere((v) => v.id == id);

/// Keeps English words left to right inside an Arabic sentence.
String en(String s) => '\u202A$s\u202C';

/// A verb in a tense: one sentence of the experiment.
class Sentence {
  final Verb verb;

  /// The tense the student asked for. A state verb may take another: [tense].
  final Tense asked;
  final Who who;
  final Shape shape;
  Sentence(this.verb, Tense asked, {Who who = Who.she, this.shape = Shape.statement})
    : asked = verb.tenses.contains(asked) ? asked : verb.tenses.first,
      who = verb.people.contains(who) ? who : Who.she;

  /// The `lab` field of a question.
  factory Sentence.fromJson(Map<String, dynamic> j) {
    final v = verbOf(j['verb'] as String), t = Tense.of(j['tense'] as String);
    if (!v.tenses.contains(t)) throw const FormatException('the verb has no sentence in this tense');
    return Sentence(v, t, who: Who.values.byName(j['who'] as String? ?? 'she'));
  }

  Sentence copy({Verb? verb, Tense? asked, Who? who, Shape? shape}) =>
      Sentence(verb ?? this.verb, asked ?? this.asked, who: who ?? this.who, shape: shape ?? this.shape);
  bool same(Sentence o) => verb == o.verb && asked == o.asked && who == o.who && shape == o.shape;

  Tense get tense => verb.state ? asked.simple : asked;

  /// The verb refused the tense asked for.
  bool get refused => tense != asked;
  Cell get cell => verb.cell(asked);
  String get cue => cell.cue;
  String get meaning => verb.state ? tense.stateMeaning : tense.meaning;

  bool get _third => who == Who.she;
  String get _have => _third ? 'has' : 'have';
  String _be(bool past, bool asking) => past
      ? (who == Who.they || asking && who == Who.i ? 'were' : 'was')
      : switch (who) { Who.she => 'is', Who.they => 'are', Who.i => asking ? 'are' : 'am' };

  /// The helping verb and the form after it, in any tense.
  (String, String) _pair(Tense t, {bool asking = false}) => switch (t) {
    _ps => (_third ? 'does' : 'do', verb.base),
    _pc => (_be(false, asking), verb.ing),
    _hs => (_have, verb.participle),
    _hc => (_have, 'been ${verb.ing}'),
    _ds => ('did', verb.base),
    _dc => (_be(true, asking), verb.ing),
    _dp => ('had', verb.participle),
  };

  /// What fills the blank of a statement.
  String form([Tense? t]) => switch (t ?? tense) {
    _ps => _third ? verb.s : verb.base,
    _ds => verb.past,
    final t => '${_pair(t).$1} ${_pair(t).$2}',
  };
  String get answer => form();

  /// Forms that are wrong in this sentence beyond doubt. Tenses that could be
  /// argued for (had cooked and cooked before «by the time») are not offered.
  List<String> get wrongForms {
    if (tense == _ps) {
      return [form(_pc), _third ? verb.base : verb.s, '${_be(false, false)} ${verb.base}'];
    }
    final tenses = verb.state
        ? switch (tense) {
            _hs => const [_pc, _hc, _ps],
            // «was looking tired» is heard, so it is not called wrong.
            _ds => [verb.id == 'look-seem' ? _hc : _dc, _hs, _ps],
            _ => const [_hc, _hs, _ps],
          }
        : switch (tense) {
            _pc => const [_ps, _dc, _ds],
            _hs => const [_hc, _ps, _pc],
            _hc => const [_pc, _ps, _dc],
            _ds => const [_hs, _ps, _pc],
            _dc => const [_pc, _ps, _hc],
            _ => const [_hs, _pc, _ps],
          };
    return [for (final t in tenses) form(t)];
  }

  List<String> get choices => [answer, ...wrongForms]..sort();

  /// Four meanings to choose from, the right one among them.
  List<String> get meanings {
    if (verb.state) return [for (final t in const [_ps, _hs, _ds, _dp]) t.stateMeaning];
    final others = switch (tense) {
      _ps => const [_pc, _ds, _hs],
      _pc => const [_ps, _ds, _hc],
      _hs => const [_ps, _pc, _hc],
      _hc => const [_ps, _pc, _ds],
      _ds => const [_ps, _pc, _hc],
      _dc => const [_ps, _pc, _hc],
      _ => const [_ps, _pc, _hc],
    };
    return [for (final t in Tense.values) if (t == tense || others.contains(t)) t.meaning];
  }

  static Iterable<(String, Part)> _marked(String text) sync* {
    for (final m in RegExp(r'\[([^\]]*)\]|[^\[]+').allMatches(text)) {
      yield m[1] != null ? (m[1]!, Part.cue) : (m[0]!, Part.plain);
    }
  }

  /// The sentence in pieces. [fill] replaces the verb of a statement.
  List<(String, Part)> parts([String? fill]) {
    final mid = [if (cell.mid.isNotEmpty) ...[(cell.mid, Part.cue), (' ', Part.plain)]];
    final statement = fill != null || shape == Shape.statement;
    final rest = [(' ', Part.plain), ..._marked(statement ? cell.rest : cell.other ?? cell.rest)];
    if (statement) return [('${who.label} ', Part.plain), ...mid, (fill ?? answer, Part.verb), ...rest, ('.', Part.plain)];
    final asking = shape == Shape.question;
    final (aux, main) = _pair(tense, asking: asking);
    if (asking) {
      return [
        ('${aux[0].toUpperCase()}${aux.substring(1)}', Part.verb),
        (' ${who.asked} ', Part.plain),
        ...mid, (main, Part.verb), ...rest, ('?', Part.plain),
      ];
    }
    return [
      ('${who.label} ', Part.plain),
      (aux == 'am' ? 'am not' : "${aux}n't", Part.verb), (' ', Part.plain),
      ...mid, (main, Part.verb), ...rest, ('.', Part.plain),
    ];
  }

  static const blank = '______';
  String text([String? fill]) => parts(fill).map((p) => p.$1).join();

  /// How the exam prints it.
  String get exercise => '${text(blank)} (${verb.base})';

  /// Why this form, in Arabic.
  String get why => [
    'الدليل ${en(cue)}: $meaning.',
    if (verb.state) '${en(verb.base)} هنا فعل حالة، فلا يأتي في زمن مستمر.',
    'الزمن: ${tense.arabic}.',
  ].join('\n');
}

/// A new question on the same idea, of the kinds the exams ask.
class TenseChallenge {
  /// What to open in the experiment afterwards.
  final Sentence setup;
  final String prompt, explanation;

  /// The English line under the question, if any.
  final String? line;
  final List<String> options;
  final int answer;
  const TenseChallenge._(this.setup, this.prompt, this.line, this.options, this.answer, this.explanation);

  /// [turn] goes round the kinds of question, so no two in a row are alike.
  factory TenseChallenge.make(int turn, Random r) =>
      [_complete, _meaning, _state, _cue, _correct, _shape][turn % 6](r);

  static T _pick<T>(Random r, List<T> from) => from[r.nextInt(from.length)];
  static final _actions = [for (final v in verbs) if (!v.state) v];
  static final _states = [for (final v in verbs) if (v.state) v];

  static TenseChallenge _build(Random r, Sentence s, String prompt, String? line, String right, List<String> wrong, [String? why]) {
    final options = [right, ...wrong]..shuffle(r);
    return TenseChallenge._(s, prompt, line, options, options.indexOf(right), why ?? s.why);
  }

  static Sentence _any(Random r, List<Verb> from) {
    final v = _pick(r, from);
    return Sentence(v, _pick(r, v.tenses), who: _pick(r, Who.values));
  }

  static TenseChallenge _complete(Random r) {
    final s = _any(r, _actions);
    return _build(r, s, 'اختر الصيغة الصحيحة للفعل:', s.exercise, s.answer, s.wrongForms);
  }

  static TenseChallenge _state(Random r) {
    final s = _any(r, _states);
    return _build(r, s, 'اختر الصيغة الصحيحة للفعل:', s.exercise, s.answer, s.wrongForms);
  }

  static TenseChallenge _meaning(Random r) {
    final s = _any(r, _actions);
    final others = [for (final t in s.verb.tenses) if (t != s.tense) t]..shuffle(r);
    return _build(
      r, s,
      'أيّ الجمل الآتية تدل على ${s.meaning}؟',
      null,
      s.text(),
      [for (final t in others.take(3)) s.copy(asked: t).text()],
    );
  }

  /// Which words of time go with the verb.
  static TenseChallenge _cue(Random r) {
    const fits = {
      _pc: [_ds, _hc, _dc],
      _hs: [_ds, _pc, _dc],
      _hc: [_ds, _pc, _dc],
      _ds: [_pc, _hs, _hc],
      _dc: [_pc, _hs, _hc],
    };
    final v = _pick(r, [for (final v in _actions) if (v.cells.length == 7) v]);
    final s = Sentence(v, _pick(r, fits.keys.toList()), who: _pick(r, Who.values));
    return _build(
      r, s,
      'أيّ عبارة زمنية تكمل الجملة؟',
      s.text().replaceFirst(s.cue, Sentence.blank),
      s.cue,
      [for (final t in fits[s.tense]!) v.cell(t).cue],
    );
  }

  static TenseChallenge _correct(Random r) {
    final s = _any(r, r.nextBool() ? _states : _actions);
    final [shown, ...others] = s.wrongForms;
    // Never right, whatever the sentence.
    final broken = 'did ${s.verb.ing}';
    return _build(
      r, s,
      'في الجملة خطأ في الفعل ${en(shown)}، فما صوابه؟',
      s.text(shown),
      s.answer,
      [...others, broken],
    );
  }

  /// The negative or the question of a simple tense, where the verb goes back
  /// to its base.
  static TenseChallenge _shape(Random r) {
    final past = r.nextBool(), asking = r.nextBool();
    final v = _pick(r, [for (final v in verbs) if (v.base != 'have' && v.cells[past ? _ds : _ps]!.other == null) v]);
    final s = Sentence(v, past ? _ds : _ps, shape: asking ? Shape.question : Shape.negative);
    final right = s.text(), main = past ? v.past : v.s;
    String swap(String aux, String verb) {
      final own = past ? 'did' : 'does';
      return right
          .replaceFirst(asking ? '${own[0].toUpperCase()}${own.substring(1)} ' : "${own}n't ", '$aux ')
          .replaceFirst(RegExp('\\b${v.base}\\b'), verb);
    }

    return _build(
      r, s,
      asking ? 'ما صيغة السؤال الصحيحة من هذه الجملة؟' : 'ما النفي الصحيح لهذه الجملة؟',
      s.copy(shape: Shape.statement).text(),
      right,
      asking
          ? [swap(past ? 'Did' : 'Does', main), swap(past ? 'Was' : 'Is', v.base), swap(past ? 'Does' : 'Do', main)]
          : [swap(past ? "didn't" : "doesn't", main), swap(past ? "wasn't" : "isn't", v.base), swap('not', main)],
      '${asking ? 'نسأل عن' : 'ننفي'} ${s.tense.arabic} بالفعل المساعد ${en(past ? 'did' : 'does')}، '
      'ويعود الفعل بعده إلى أصله: ${en(v.base)} وليس ${en(main)}.',
    );
  }
}
