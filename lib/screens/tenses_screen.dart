import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../celebrate.dart';
import '../models.dart';
import '../tenses.dart';
import '../ui.dart';
import 'lab_parts.dart';
import 'units_screen.dart';

/// English tenses: the student changes the tense of a sentence and watches the
/// verb, the words of time and the timeline change with it.
class TensesScreen extends StatefulWidget {
  /// Set up like the question it was opened from: [from] is the sentence of
  /// the question itself.
  final Sentence? preset;
  final String? from, note;
  final Random? random;
  const TensesScreen({super.key, this.preset, this.from, this.note, this.random});
  @override
  State<TensesScreen> createState() => _TensesScreenState();
}

enum _Step {
  guess('خمّن'),
  run('شغّل'),
  compare('قارن'),
  challenge('تحدَّ نفسك');

  final String label;
  const _Step(this.label);
}

class _TensesScreenState extends State<TensesScreen> {
  late final _random = widget.random ?? Random();
  _Step _step = _Step.guess;

  /// The sentence guessed about, always a statement.
  late Sentence _s = widget.preset ?? Sentence(verbs.first, Tense.perfectContinuous);
  String? _meaning, _form;

  /// The sentence on screen while trying, and those tried, newest first.
  late Sentence _live = _s;
  final _tried = <Sentence>[];

  TenseChallenge? _challenge;
  int _turn = 0;
  int? _chosen;

  /// Two tenses have been tried, so there is something to compare.
  bool get _seen => {for (final s in _tried) s.asked}.length > 1;
  bool get _guessed => _meaning != null && _form != null;

  void _set(Sentence s) => setState(() {
    _s = _live = s;
    _meaning = _form = null;
    _tried.clear();
    _step = _Step.guess;
  });

  void _try(Sentence s) => setState(() {
    _live = s;
    _tried
      ..removeWhere(s.same)
      ..insert(0, s);
  });

  void _go(_Step step) {
    setState(() => _step = step);
    if (step == _Step.run && _tried.isEmpty) _try(_s);
    if (step == _Step.challenge && _challenge == null) _newChallenge();
  }

  void _newChallenge() => setState(() {
    _challenge = TenseChallenge.make(_turn++, _random);
    _chosen = null;
  });

  bool _open(_Step s) => switch (s) {
    _Step.guess || _Step.challenge => true,
    _Step.run => _guessed,
    _Step.compare => _seen,
  };

  /// Past questions: those tied to the experiment first, then the topic.
  Future<void> _practise() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final items = await loadSubjectItems((await loadCatalog()).subject('english')!);
      bool tied(PracticeItem i) => i.question.lab?['kind'] == 'tense';
      final order = [
        ...practiceOrder([...items.where(tied)]),
        ...practiceOrder([...items.where((i) => !tied(i) && i.question.topic == 'english-tenses')]),
      ];
      if (mounted) startPractice(context, 'الأزمنة', order.take(sessionSize).toList());
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('تعذّر تحميل الأسئلة')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // The sentence stays in sight while the tense changes, if there is room.
    final media = MediaQuery.of(context);
    final pinned = media.size.height >= 700 && media.textScaler.scale(10) <= 12;
    final sentence = _step == _Step.challenge
        ? const SizedBox.shrink()
        : _SentenceCard(_step == _Step.run ? _live : _s, solved: _step != _Step.guess);
    Widget narrow(Widget child) =>
        Center(heightFactor: 1, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: child));
    return Scaffold(
      appBar: AppBar(title: const Text('المختبر: الأزمنة')),
      body: Column(children: [
        narrow(LabSteps(
          [for (final s in _Step.values) s.label],
          _step.index,
          open: (i) => _open(_Step.values[i]),
          go: (i) => _go(_Step.values[i]),
        )),
        if (pinned) narrow(sentence),
        Expanded(
          child: narrow(ListView(
            key: ValueKey(_step),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (!pinned) sentence,
              ...switch (_step) {
                _Step.guess => _guessPanel(context),
                _Step.run => _runPanel(context),
                _Step.compare => _comparePanel(context),
                _Step.challenge => _challengePanel(context),
              },
            ],
          )),
        ),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 12), child: narrow(_next())),
      ),
    );
  }

  Widget _next() {
    Widget button(String text, VoidCallback? onPressed) => SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(padding: const EdgeInsets.all(14)),
        onPressed: onPressed,
        child: Text(text, textAlign: TextAlign.center),
      ),
    );
    return switch (_step) {
      _Step.guess when !_guessed => button('أكمل تخمينيك لتظهر الجملة', null),
      _Step.guess => button('أظهر الجملة', () => _go(_Step.run)),
      _Step.run when !_seen => button('بدّل الزمن لتقارن', null),
      _Step.run => button('قارن بتخمينك', () => _go(_Step.compare)),
      _Step.compare => button('تحدَّ نفسك بسؤال جديد', () => _go(_Step.challenge)),
      // Where the experiment leads: the questions of past ministry papers.
      _Step.challenge => button(_practiseLabel, _practise),
    };
  }

  static const _practiseLabel = 'حلّ أسئلة الأزمنة في الامتحانات السابقة';

  /// The tense, the subject, the shape and the verb. While guessing, the tense
  /// is named only by what the student picks here.
  List<Widget> _controls(BuildContext context, Sentence s, ValueChanged<Sentence> onChanged, {required bool shapes}) {
    final small = Theme.of(context).textTheme.bodySmall;
    List<Widget> group(String title, List<Widget> chips) => [
      const SizedBox(height: 8),
      Text(title, style: small),
      Wrap(spacing: 8, children: chips),
    ];
    return [
      ...group('الزمن', [
        for (final t in s.verb.tenses)
          ChoiceChip(
            key: ValueKey('tense-${t.id}'),
            label: Text(t.arabic),
            selected: shapes && t == s.asked,
            onSelected: (_) => onChanged(s.copy(asked: t)),
          ),
      ]),
      ...group('الفاعل', [
        for (final w in s.verb.people)
          ChoiceChip(
            key: ValueKey('who-${w.name}'),
            label: Text(w.label),
            selected: w == s.who,
            onSelected: (_) => onChanged(s.copy(who: w)),
          ),
      ]),
      if (shapes)
        ...group('شكل الجملة', [
          for (final x in Shape.values)
            ChoiceChip(
              key: ValueKey('shape-${x.name}'),
              label: Text(x.label),
              selected: x == s.shape,
              onSelected: (_) => onChanged(s.copy(shape: x)),
            ),
        ]),
      for (final state in [false, true])
        ...group(state ? 'أفعال حالة (stative verbs)' : 'أفعال حركة', [
          for (final v in verbs)
            if (v.state == state)
              ChoiceChip(
                key: ValueKey('verb-${v.id}'),
                label: Text(_verbLabel(v)),
                selected: v == s.verb,
                onSelected: (_) => onChanged(s.copy(verb: v)),
              ),
        ]),
    ];
  }

  static String _verbLabel(Verb v) => switch (v.id) {
    'think-about' => 'think about',
    'have-lunch' => 'have lunch',
    'look-out' => 'look out',
    'have-own' => en('have (own)'),
    'look-seem' => en('look (seem)'),
    _ => v.base,
  };

  // 1. Guess what the sentence says about time, and the form of the verb.

  List<Widget> _guessPanel(BuildContext context) {
    final theme = Theme.of(context);
    final preset = widget.preset;
    return [
      if (preset != null)
        LabNote(
          'التجربة مضبوطة على سؤالك',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (widget.from != null) _English(widget.from!),
            if (widget.note != null) Text(codeProse(widget.note!), style: const TextStyle(height: 1.6)),
            if (!_s.same(preset))
              TextButton.icon(
                onPressed: () => _set(preset),
                icon: const Icon(Icons.restart_alt),
                label: const Text('أعد جملة السؤال'),
              ),
          ]),
        ),
      Text('ماذا تتوقع؟', style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      const Text('اقرأ الكلمات الملوّنة. علامَ تدل الجملة؟'),
      Wrap(spacing: 8, children: [
        for (final (i, m) in _s.meanings.indexed)
          ChoiceChip(
            key: ValueKey('meaning-$i'),
            label: Text(m),
            selected: _meaning == m,
            onSelected: (_) => setState(() => _meaning = m),
          ),
      ]),
      const SizedBox(height: 12),
      Text('ما الصيغة الصحيحة للفعل ${en(_s.verb.base)}؟'),
      Wrap(spacing: 8, children: [
        for (final f in _s.choices)
          ChoiceChip(
            key: ValueKey('form-$f'),
            label: Text(f, style: const TextStyle(fontSize: 16)),
            selected: _form == f,
            onSelected: (_) => setState(() => _form = f),
          ),
      ]),
      const Divider(height: 28),
      Text('أو اختر جملة أخرى', style: theme.textTheme.titleMedium),
      ..._controls(context, _s, _set, shapes: false),
    ];
  }

  // 2. Change the tense, and watch.

  List<Widget> _runPanel(BuildContext context) {
    final theme = Theme.of(context);
    final s = _live, tenses = s.verb.tenses;
    final other = tenses.contains(s.asked.rival) ? s.asked.rival : tenses[(tenses.indexOf(s.asked) + 1) % tenses.length];
    return [
      SizedBox(
        width: double.infinity,
        child: FilledButton.tonalIcon(
          key: const ValueKey('swap'),
          onPressed: () => _try(s.copy(asked: other)),
          icon: const Icon(Icons.swap_horiz),
          label: Text('حوّل الجملة إلى ${other.arabic}', textAlign: TextAlign.center),
        ),
      ),
      const SizedBox(height: 8),
      LabNote(
        s.refused ? '${en(s.verb.base)} لا يأتي في ${s.asked.arabic}' : s.tense.arabic,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s.why, style: const TextStyle(height: 1.7)),
          _English(s.tense.pattern),
        ]),
      ),
      ..._controls(context, s, _try, shapes: true),
      if (_tried.length > 1) ...[
        const Divider(height: 28),
        Text('ما جرّبته', style: theme.textTheme.titleMedium),
        for (final t in _tried.take(6))
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: _English(t.text()),
            subtitle: Text(t.tense.arabic),
            onTap: () => _try(t),
          ),
      ],
    ];
  }

  // 3. Compare with the guess, and every tense with the others.

  List<Widget> _comparePanel(BuildContext context) {
    final theme = Theme.of(context), scheme = theme.colorScheme;
    Widget result(String title, String right, String? guess) => ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        guess == right ? Icons.check_circle : Icons.cancel,
        color: guess == right ? Colors.green : Colors.red,
        semanticLabel: guess == right ? 'تخمين صحيح' : 'تخمين غير صحيح',
      ),
      title: Text('$title: ${codeProse(right)}'),
      subtitle: guess == right ? null : Text('خمّنت: ${codeProse(guess!)}'),
    );
    return [
      if (_guessed) ...[
        Text('تخمينك وما ظهر', style: theme.textTheme.titleMedium),
        result('المعنى', _s.meaning, _meaning),
        result('الفعل', _s.answer, _form),
        const Divider(height: 24),
      ],
      Text('لماذا؟', style: theme.textTheme.titleMedium),
      Text(_s.why, style: const TextStyle(height: 1.8, fontSize: 16)),
      _English(_s.tense.pattern),
      const Divider(height: 24),
      Text('الفعل نفسه في كل زمن', style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      for (final t in _s.verb.tenses)
        if (!_s.copy(asked: t).refused)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              border: Border.all(color: t == _s.tense ? scheme.primary : scheme.outlineVariant, width: t == _s.tense ? 2 : 1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${t.arabic}: ${_s.copy(asked: t).meaning}', style: theme.textTheme.bodySmall),
              _Rich(_s.copy(asked: t), solved: true, style: const TextStyle(fontSize: 16, height: 1.5), align: TextAlign.left),
            ]),
          ),
      Text('تصريف الفعل: ${en('${_s.verb.base}, ${_s.verb.past}, ${_s.verb.participle}')}'),
      const SizedBox(height: 12),
      const LabNote(
        'الخلاصة',
        text: 'ابحث أولاً عن الكلمة التي تدل على الوقت، ثم اختر الزمن، ثم اكتب صيغة الفعل المناسبة للفاعل.',
      ),
      const SizedBox(height: 8),
      _signalsCard(context),
      const SizedBox(height: 8),
      _statesCard(context),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: _practise,
        icon: const Icon(Icons.history_edu),
        label: const Text(_practiseLabel, textAlign: TextAlign.center),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => _set(_s),
        icon: const Icon(Icons.tune),
        label: const Text('جرّب جملة أخرى'),
      ),
    ];
  }

  Widget _card(String title, List<Widget> children) => Card(
    child: ExpansionTile(
      title: Text(title),
      shape: const Border(),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      expandedAlignment: AlignmentDirectional.centerStart,
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );

  Widget _signalsCard(BuildContext context) => _card('كلمات تدلك على الزمن', [
    for (final t in Tense.values) ...[
      const SizedBox(height: 8),
      Text('${t.arabic} ${en('(${t.english})')}', style: Theme.of(context).textTheme.titleSmall),
      _English(t.pattern),
      _English(t.signals),
    ],
    const SizedBox(height: 12),
    Text(
      'مع أفعال مثل ${en('live, work, study')} قد يصح التام البسيط والتام المستمر معاً بعد ${en('since')} و${en('for')}.',
      style: const TextStyle(height: 1.7),
    ),
  ]);

  /// The book's own reminder, with its three verbs of two meanings.
  Widget _statesCard(BuildContext context) => _card('أفعال الحالة في كتابك', [
    const Text('لا تأتي عادة في زمن مستمر:', style: TextStyle(height: 1.7)),
    const _English('like, love, hate, prefer, want, seem, know, believe, remember, suppose, agree, mean, realise, recognise, understand'),
    const SizedBox(height: 8),
    const Text('ولثلاثة منها معنى آخر يأتي مستمراً:', style: TextStyle(height: 1.7)),
    for (final (a, b) in const [
      ('They have three bedrooms. (= own)', 'He is having a shower.'),
      ('She looks tired. (= seems)', 'She is looking in the mirror.'),
      ('I think it is cool. (= opinion)', 'I am thinking about buying one.'),
    ]) ...[
      const SizedBox(height: 8),
      _English('$a\n$b'),
    ],
  ]);

  // 4. A new question.

  List<Widget> _challengePanel(BuildContext context) {
    final theme = Theme.of(context);
    final q = _challenge!;
    final answered = _chosen != null;
    return [
      Text('سؤال تدريبي من التطبيق، وليس سؤالاً وزارياً', style: theme.textTheme.bodySmall),
      const SizedBox(height: 8),
      Text(q.prompt, style: theme.textTheme.titleMedium?.copyWith(height: 1.9)),
      if (q.line != null) ...[const SizedBox(height: 8), _English(q.line!)],
      const SizedBox(height: 16),
      for (final (o, text) in q.options.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: OutlinedButton(
            key: ValueKey('option-$o'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.all(14),
              alignment: AlignmentDirectional.centerStart,
              disabledForegroundColor: theme.colorScheme.onSurface,
              foregroundColor: theme.colorScheme.onSurface,
              backgroundColor: !answered
                  ? null
                  : o == q.answer
                  ? Colors.green.withValues(alpha: .14)
                  : o == _chosen
                  ? Colors.red.withValues(alpha: .12)
                  : null,
            ),
            onPressed: answered
                ? null
                : () {
                    setState(() => _chosen = o);
                    if (o == q.answer) celebrate(context);
                  },
            child: Row(children: [
              Expanded(child: _English(text)),
              if (answered && o == q.answer) const Icon(Icons.check, color: Colors.green, semanticLabel: 'الصحيحة'),
              if (answered && o == _chosen && o != q.answer)
                const Icon(Icons.close, color: Colors.red, semanticLabel: 'إجابتك'),
            ]),
          ),
        ),
      if (answered) ...[
        LabVerdict(_chosen == q.answer, _chosen == q.answer ? 'إجابة صحيحة' : 'إجابة خاطئة'),
        const SizedBox(height: 4),
        const Text('الحل:', style: TextStyle(height: 1.8, fontSize: 16)),
        _English(q.setup.text()),
        Text(q.explanation, style: const TextStyle(height: 1.8, fontSize: 16)),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _set(q.setup.copy(shape: Shape.statement)),
          icon: const Icon(Icons.science_outlined),
          label: const Text('جرّب هذه الجملة في التجربة'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _newChallenge,
          icon: const Icon(Icons.refresh),
          label: const Text('سؤال تدريبي آخر'),
        ),
      ],
    ];
  }
}

/// English on lines of its own, left to right.
class _English extends StatelessWidget {
  final String text;
  const _English(this.text);

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Text(
      text,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.left,
      style: const TextStyle(fontSize: 16, height: 1.5),
    ),
  );
}

Color _cueColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? Colors.orange.shade300 : Colors.deepOrange.shade800;

/// The sentence with its verb and its words of time in colour.
class _Rich extends StatelessWidget {
  final Sentence sentence;
  final bool solved;
  final TextStyle? style;
  final TextAlign align;
  const _Rich(this.sentence, {super.key, required this.solved, this.style, this.align = TextAlign.center});

  @override
  Widget build(BuildContext context) {
    final colors = {Part.verb: Theme.of(context).colorScheme.primary, Part.cue: _cueColor(context)};
    return SizedBox(
      width: double.infinity,
      child: Text.rich(
        TextSpan(children: [
          for (final (text, part) in sentence.parts(solved ? null : Sentence.blank))
            TextSpan(
              text: text,
              style: part == Part.plain ? null : TextStyle(color: colors[part], fontWeight: FontWeight.bold),
            ),
          if (!solved) TextSpan(text: ' (${sentence.verb.base})'),
        ]),
        textDirection: TextDirection.ltr,
        textAlign: align,
        style: style,
      ),
    );
  }
}

/// The sentence in large letters, and once it is solved its timeline.
class _SentenceCard extends StatelessWidget {
  final Sentence sentence;
  final bool solved;
  const _SentenceCard(this.sentence, {required this.solved});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), s = sentence;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          _Rich(s, key: const ValueKey('sentence'), solved: solved, style: theme.textTheme.titleLarge?.copyWith(height: 1.5)),
          const SizedBox(height: 8),
          if (solved) _Timeline(s),
          Semantics(
            liveRegion: true,
            child: Text(
              solved ? '${s.tense.arabic}: ${s.meaning}' : 'ما الفعل المناسب مكان الفراغ؟',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
          ),
        ]),
      ),
    );
  }
}

/// Past to future from left to right, as the book draws it.
class _Timeline extends StatelessWidget {
  final Sentence sentence;
  const _Timeline(this.sentence);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), small = theme.textTheme.bodySmall;
    final other = _TimelinePainter.otherEvent(sentence) != null;
    Widget key(Color c, String text, {TextDirection? direction}) => Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.circle, size: 10, color: c),
      const SizedBox(width: 4),
      Text(text, style: small, textDirection: direction),
    ]);
    return ExcludeSemantics(
      child: Column(children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(children: [
            SizedBox(
              height: 36,
              width: double.infinity,
              child: CustomPaint(
                painter: _TimelinePainter(
                  sentence,
                  line: theme.colorScheme.outline,
                  action: theme.colorScheme.primary,
                  other: _cueColor(context),
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: Stack(children: [
                Align(alignment: const Alignment(-1, 0), heightFactor: 1, child: Text('الماضي', style: small)),
                Align(alignment: const Alignment(_TimelinePainter.now * 2 - 1, 0), heightFactor: 1, child: Text('الآن', style: small)),
              ]),
            ),
          ]),
        ),
        Wrap(spacing: 16, children: [
          key(theme.colorScheme.primary, sentence.verb.base, direction: TextDirection.ltr),
          if (other) key(_cueColor(context), 'الحدث الآخر'),
        ]),
        const SizedBox(height: 4),
      ]),
    );
  }
}

class _TimelinePainter extends CustomPainter {
  static const now = .74;
  final Sentence sentence;
  final Color line, action, other;
  const _TimelinePainter(this.sentence, {required this.line, required this.action, required this.other});

  /// Where the other event of the sentence falls.
  static double? otherEvent(Sentence s) => switch (s.asked) {
    Tense.pastContinuous => .38,
    Tense.pastPerfect => .52,
    _ => null,
  };

  /// Separate times, or one stretch of time.
  (List<double>, (double, double)?) get _shape {
    final state = sentence.verb.state;
    return switch (sentence.tense) {
      Tense.presentSimple => state ? (const [], (.3, .96)) : (const [.1, .26, .42, .58, .74, .9], null),
      Tense.presentContinuous => (const [], (.62, .86)),
      Tense.perfectSimple => state ? (const [], (.24, now)) : (const [.2, .36, .52], null),
      Tense.perfectContinuous => (const [], (.24, now)),
      Tense.pastSimple => state ? (const [], (.2, .54)) : (const [.36], null),
      Tense.pastContinuous => (const [], (.2, .56)),
      Tense.pastPerfect => state ? (const [], (.16, .52)) : (const [.26], null),
    };
  }

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    Offset at(double x) => Offset(x * size.width, y);
    final axis = Paint()
      ..color = line
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(at(.01), at(.99), axis);
    canvas.drawLine(at(.99), at(.99) + const Offset(-7, -5), axis);
    canvas.drawLine(at(.99), at(.99) + const Offset(-7, 5), axis);
    final (dots, band) = _shape;
    final fill = Paint()..color = action;
    if (band != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(band.$1 * size.width, y - 6, band.$2 * size.width, y + 6), const Radius.circular(6)),
        fill,
      );
    }
    for (final x in dots) {
      canvas.drawCircle(at(x), 7, fill);
    }
    // What is done up to now reaches the present by its result.
    if (sentence.tense == Tense.perfectSimple && !sentence.verb.state) {
      final link = Paint()
        ..color = action
        ..strokeWidth = 2;
      for (var x = .56; x < now - .02; x += .04) {
        canvas.drawLine(at(x) + const Offset(0, -7), at(x + .02) + const Offset(0, -7), link);
      }
    }
    canvas.drawLine(at(now) + Offset(0, -y), at(now) + Offset(0, y), axis);
    final event = otherEvent(sentence);
    if (event != null) canvas.drawCircle(at(event), 7, Paint()..color = other);
  }

  @override
  bool shouldRepaint(_TimelinePainter old) => !old.sentence.same(sentence) || old.action != action || old.line != line;
}
