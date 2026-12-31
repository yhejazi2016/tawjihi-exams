import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../celebrate.dart';
import '../collision.dart';
import '../math_text.dart';
import '../ui.dart';
import 'units_screen.dart';

const _blue = Color(0xFF1565C0), _orange = Color(0xFFD84315);

/// The collisions experiment. The student sets it up and guesses, runs it,
/// compares the numbers with the guess, then answers a new question.
class CollisionScreen extends StatefulWidget {
  /// The numbers of the question it was opened from, and where they come from.
  final Collision? preset;
  final String? note;
  final Random? random;
  const CollisionScreen({super.key, this.preset, this.note, this.random});
  @override
  State<CollisionScreen> createState() => _CollisionScreenState();
}

enum _Step {
  guess('خمّن'),
  run('شغّل'),
  compare('قارن'),
  challenge('تحدَّ نفسك');

  final String label;
  const _Step(this.label);
}

const _directions = ['تتحرك يساراً', 'تتوقف', 'تتحرك يميناً'];
const _changes = ['يقل', 'يبقى كما هو', 'يزيد'];
const _energyChanges = ['تقل', 'تبقى كما هي', 'تزيد'];

class _CollisionScreenState extends State<CollisionScreen> with SingleTickerProviderStateMixin {
  static const _start = Collision(m1: 2, v1: 4, m2: 1, v2: -2, kind: CollisionKind.elastic);
  static const _normal = Duration(milliseconds: 3200), _slow = Duration(milliseconds: 9000);

  late final _random = widget.random ?? Random();
  late final _time = AnimationController(vsync: this, duration: _normal)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) setState(() => _seen = true);
    });
  late Collision _c = widget.preset ?? _start;
  _Step _step = _Step.guess;

  /// The run has been watched to its end since the last change.
  bool _seen = false;

  /// Guesses: the first ball's direction, total momentum, total kinetic energy.
  final _guess = <int?>[null, null, null];

  CollisionChallenge? _challenge;
  int _turn = 0;
  int? _chosen;

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  void _set(Collision c) => setState(() {
    _c = c;
    _guess.fillRange(0, 3, null);
    _seen = false;
    _step = _Step.guess;
    _time.value = 0;
  });

  void _go(_Step step) {
    setState(() => _step = step);
    if (step == _Step.guess) _time.value = 0;
    if (step == _Step.run && !_seen) _time.forward(from: 0);
    if (step == _Step.compare) _time.value = 1;
    if (step == _Step.challenge && _challenge == null) _newChallenge();
  }

  void _newChallenge() => setState(() {
    _challenge = CollisionChallenge.make(_turn++, _random);
    _chosen = null;
  });

  bool _open(_Step s) => switch (s) {
    _Step.guess || _Step.challenge => true,
    _Step.run => _c.happens && (_seen || !_guess.contains(null)),
    _Step.compare => _seen,
  };

  Future<void> _practise() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final subject = (await loadCatalog()).subject('physics')!;
      final items = [
        for (final i in await loadSubjectItems(subject))
          if (i.question.topic == 'physics-collisions') i,
      ];
      if (mounted) startPractice(context, 'التصادمات', practiceOrder(items));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('تعذّر تحميل الأسئلة')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // The scene stays in sight while the numbers change, if there is room.
    final pinned = MediaQuery.sizeOf(context).height >= 600;
    final scene = _step == _Step.challenge ? const SizedBox.shrink() : _scene(context);
    Widget narrow(Widget child) =>
        Center(heightFactor: 1, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: child));
    return Scaffold(
      appBar: AppBar(title: const Text('المختبر: التصادمات')),
      body: Column(children: [
        narrow(_steps(context)),
        if (pinned) narrow(scene),
        Expanded(
          child: narrow(ListView(
            key: ValueKey(_step),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (!pinned) scene,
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

  Widget _steps(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Row(children: [
        for (final s in _Step.values)
          Expanded(
            child: Semantics(
              button: true,
              selected: s == _step,
              child: InkWell(
                onTap: _open(s) ? () => _go(s) : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: s == _step ? scheme.primary : scheme.outlineVariant, width: s == _step ? 3 : 1),
                    ),
                  ),
                  child: Text(
                    '${s.index + 1}. ${s.label}',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: s == _step ? scheme.primary : _open(s) ? scheme.onSurface : scheme.outline,
                      fontWeight: s == _step ? FontWeight.bold : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }

  Widget _scene(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Semantics(
      label: 'كرتان على سطح أملس. الأولى ${number(_c.m1)} كغم والثانية ${number(_c.m2)} كغم',
      child: Container(
        height: 164,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: CustomPaint(
          painter: _ScenePainter(_c, _time, Theme.of(context).colorScheme.onSurface, Theme.of(context).textTheme.bodyMedium!),
        ),
      ),
    ),
  );

  Widget _next() {
    final style = FilledButton.styleFrom(padding: const EdgeInsets.all(14));
    Widget button(String text, VoidCallback? onPressed) =>
        SizedBox(width: double.infinity, child: FilledButton(style: style, onPressed: onPressed, child: Text(text)));
    return switch (_step) {
      _Step.guess when !_c.happens => button('لا يحدث تصادم بهذه السرعات', null),
      _Step.guess when _guess.contains(null) => button('أكمل تخميناتك الثلاثة لتشغّل التجربة', null),
      _Step.guess => button('شغّل التصادم', () => _go(_Step.run)),
      _Step.run => button('قارن بتخمينك', _seen ? () => _go(_Step.compare) : null),
      _Step.compare => button('تحدَّ نفسك بسؤال جديد', () => _go(_Step.challenge)),
      // Where the experiment leads: the questions of past ministry papers.
      _Step.challenge => button('حلّ أسئلة التصادمات في الامتحانات السابقة', _practise),
    };
  }

  // 1. Set it up and guess.

  List<Widget> _guessPanel(BuildContext context) {
    final theme = Theme.of(context);
    final preset = widget.preset;
    return [
      if (preset != null)
        Card(
          color: theme.colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('التجربة مضبوطة على سؤالك', style: theme.textTheme.titleSmall),
              if (widget.note != null) Text(bidiProse(widget.note!), style: const TextStyle(height: 1.6)),
              if (!identical(_c, preset))
                TextButton.icon(
                  onPressed: () => _set(preset),
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('أعد أرقام السؤال'),
                ),
            ]),
          ),
        ),
      const SizedBox(height: 8),
      _ball('الكرة 1', _blue, [
        _mass('m₁', _c.m1, (v) => _set(_c.copyWith(m1: v))),
        _speed('v₁', _c.v1, preset?.v1, (v) => _set(_c.copyWith(v1: v))),
      ]),
      _ball('الكرة 2', _orange, [
        _mass('m₂', _c.m2, (v) => _set(_c.copyWith(m2: v))),
        _speed('v₂', _c.v2, preset?.v2, (v) => _set(_c.copyWith(v2: v))),
      ]),
      Text('السرعة الموجبة نحو اليمين، والسالبة نحو اليسار.', style: theme.textTheme.bodySmall),
      const SizedBox(height: 12),
      Text('نوع التصادم', style: theme.textTheme.titleSmall),
      const SizedBox(height: 6),
      SegmentedButton<CollisionKind>(
        showSelectedIcon: false,
        segments: [for (final k in CollisionKind.values) ButtonSegment(value: k, label: Text(k.label, maxLines: 1))],
        selected: {_c.kind},
        onSelectionChanged: (s) => _set(_c.copyWith(kind: s.single, bounce: Collision.defaultBounce)),
      ),
      const SizedBox(height: 6),
      Text(switch (_c.kind) {
        CollisionKind.elastic => 'مثل كرتين من الفولاذ ترتدّ إحداهما عن الأخرى.',
        CollisionKind.inelastic when _c.bounce == Collision.defaultBounce =>
          'مثل معظم تصادمات الحياة اليومية. تفترض التجربة أن الكرتين تبتعدان بنصف سرعة اقترابهما.',
        CollisionKind.inelastic => 'تبتعد الكرتان بنسبة من سرعة اقترابهما محسوبة من معطيات السؤال.',
        CollisionKind.sticky => 'مثل كرتين من المعجون تلتحمان وتتحركان معاً.',
      }, style: theme.textTheme.bodySmall),
      const Divider(height: 32),
      if (!_c.happens)
        const Text('الكرة 1 لن تلحق بالكرة 2. اجعل v₁ أكبر من v₂ ليحدث التصادم.', style: TextStyle(height: 1.6))
      else ...[
        Text('ماذا تتوقع بعد التصادم؟', style: theme.textTheme.titleMedium),
        _question(0, 'الكرة 1', _directions),
        _question(1, 'الزخم الكلي للكرتين', _changes),
        _question(2, 'الطاقة الحركية الكلية', _energyChanges),
      ],
    ];
  }

  Widget _ball(String name, Color color, List<Widget> controls) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(name, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
      ...controls,
    ]),
  );

  Widget _mass(String symbol, double value, ValueChanged<double> onChanged) =>
      _Control(name: 'الكتلة', symbol: symbol, unit: 'kg', value: value, min: .5, max: 5, perUnit: 10, onChanged: onChanged);

  /// Wide enough for the question's own speed.
  Widget _speed(String symbol, double value, double? preset, ValueChanged<double> onChanged) {
    final top = max(10.0, (preset ?? 0).abs().ceilToDouble());
    return _Control(
      name: 'السرعة', symbol: symbol, unit: 'm/s', value: value, min: -top, max: top, perUnit: 2, onChanged: onChanged,
    );
  }

  Widget _question(int i, String title, List<String> options) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title),
      Wrap(spacing: 8, children: [
        for (final (o, text) in options.indexed)
          ChoiceChip(
            label: Text(text),
            selected: _guess[i] == o,
            onSelected: (_) => setState(() => _guess[i] = o),
          ),
      ]),
    ]),
  );

  // 2. Run it.

  List<Widget> _runPanel(BuildContext context) => [
    AnimatedBuilder(
      animation: _time,
      builder: (context, _) => Column(children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Slider(
            value: _time.value,
            semanticFormatterCallback: (v) => v < .5 ? 'قبل التصادم' : 'بعد التصادم',
            onChanged: (v) {
              _time.value = v; // Stops the run, so the student holds the moment.
              if (v == 1) setState(() => _seen = true);
            },
          ),
        ),
        Text(
          (_time.value - .5).abs() < .01 ? 'لحظة التصادم' : _time.value < .5 ? 'قبل التصادم' : 'بعد التصادم',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
          OutlinedButton.icon(
            onPressed: () => _play(_normal),
            icon: const Icon(Icons.replay),
            label: const Text('أعد التشغيل'),
          ),
          OutlinedButton.icon(
            onPressed: () => _play(_slow),
            icon: const Icon(Icons.slow_motion_video),
            label: const Text('بالحركة البطيئة'),
          ),
          if (_time.isAnimating)
            OutlinedButton.icon(
              onPressed: () => setState(_time.stop),
              icon: const Icon(Icons.pause),
              label: const Text('إيقاف مؤقت'),
            ),
        ]),
      ]),
    ),
    const SizedBox(height: 16),
    const Text(
      'راقب الأسهم: طول السهم يدل على مقدار السرعة، واتجاهه على اتجاه الحركة. اسحب المؤشر لترى أي لحظة.',
      textAlign: TextAlign.center,
      style: TextStyle(height: 1.6),
    ),
  ];

  void _play(Duration duration) {
    _time.duration = duration;
    _time.forward(from: 0);
  }

  // 3. Compare the numbers with the guess.

  List<Widget> _comparePanel(BuildContext context) {
    final theme = Theme.of(context);
    final c = _c;
    final actual = [c.v1f.sign.toInt() + 1, 1, c.kind == CollisionKind.elastic ? 1 : 0];
    String p(double a, double b) => '${number(c.m1)} × ${factor(a)} + ${number(c.m2)} × ${factor(b)}';
    return [
      if (!_guess.contains(null)) ...[
        Text('تخمينك وما حدث', style: theme.textTheme.titleMedium),
        for (final (i, (title, options)) in [
          ('الكرة 1', _directions),
          ('الزخم الكلي', _changes),
          ('الطاقة الحركية الكلية', _energyChanges),
        ].indexed)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              _guess[i] == actual[i] ? Icons.check_circle : Icons.cancel,
              color: _guess[i] == actual[i] ? Colors.green : Colors.red,
              semanticLabel: _guess[i] == actual[i] ? 'تخمين صحيح' : 'تخمين غير صحيح',
            ),
            title: Text('$title: ${options[actual[i]]}'),
            subtitle: _guess[i] == actual[i] ? null : Text('خمّنت: ${options[_guess[i]!]}'),
          ),
        const Divider(height: 24),
      ],
      Text('الزخم الكلي', style: theme.textTheme.titleMedium),
      _Formula('قبل', '${p(c.v1, c.v2)} ${approx(c.pBefore)} kg.m/s'),
      _Formula('بعد', '${p(c.v1f, c.v2f)} ${approx(c.pAfter)} kg.m/s'),
      const SizedBox(height: 12),
      const Text('التغير في زخم كل كرة'),
      _Formula('الكرة 1', 'ΔP₁ ${approx(-c.impulse)} kg.m/s'),
      _Formula('الكرة 2', 'ΔP₂ ${approx(c.impulse)} kg.m/s'),
      const SizedBox(height: 4),
      const Text(
        'التغيران متساويان مقداراً ومتعاكسان اتجاهاً، ولذلك يبقى مجموع الزخم كما هو.',
        style: TextStyle(height: 1.6),
      ),
      const Divider(height: 24),
      Text('الطاقة الحركية الكلية', style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      _EnergyBar('قبل', c.k1, c.k2, c.kBefore),
      _EnergyBar('بعد', c.k1f, c.k2f, c.kBefore),
      Row(children: [
        for (final (name, color) in [('الكرة 1', _blue), ('الكرة 2', _orange)]) ...[
          Icon(Icons.square_rounded, size: 14, color: color),
          Text(' $name', style: theme.textTheme.bodySmall),
          const SizedBox(width: 16),
        ],
      ]),
      const SizedBox(height: 16),
      Card(
        color: theme.colorScheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('الخلاصة', style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              bidiProse(switch (c.kind) {
                CollisionKind.elastic => 'في التصادم المرن يُحفظ الزخم الكلي وتُحفظ الطاقة الحركية الكلية معاً.',
                CollisionKind.inelastic =>
                  'في التصادم غير المرن يُحفظ الزخم الكلي، وتنقص الطاقة الحركية. ضاع هنا ${number(c.lost)} J تحوّلت إلى حرارة وصوت وتشوّه.',
                CollisionKind.sticky =>
                  'في التصادم عديم المرونة يلتحم الجسمان ولهما سرعة واحدة. يُحفظ الزخم الكلي، وتنقص الطاقة الحركية. ضاع هنا ${number(c.lost)} J تحوّلت إلى حرارة وصوت وتشوّه.',
              }),
              style: const TextStyle(height: 1.6),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: _practise,
        icon: const Icon(Icons.history_edu),
        label: const Text('حلّ أسئلة التصادمات في الامتحانات السابقة'),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => _set(_c),
        icon: const Icon(Icons.tune),
        label: const Text('غيّر الأرقام وجرّب من جديد'),
      ),
    ];
  }

  // 4. A new question.

  List<Widget> _challengePanel(BuildContext context) {
    final theme = Theme.of(context);
    final q = _challenge!;
    final answered = _chosen != null;
    return [
      Text('سؤال تدريبي من التطبيق، وليس سؤالاً وزارياً', style: theme.textTheme.bodySmall),
      const SizedBox(height: 8),
      MathText(q.text, style: theme.textTheme.titleMedium?.copyWith(height: 1.7)),
      const SizedBox(height: 16),
      for (final (o, text) in q.options.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: OutlinedButton(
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
              Expanded(child: Text(bidi(text), style: const TextStyle(fontSize: 16))),
              if (answered && o == q.answer) const Icon(Icons.check, color: Colors.green, semanticLabel: 'الصحيحة'),
              if (answered && o == _chosen && o != q.answer)
                const Icon(Icons.close, color: Colors.red, semanticLabel: 'إجابتك'),
            ]),
          ),
        ),
      if (answered) ...[
        const SizedBox(height: 8),
        Text(
          _chosen == q.answer ? 'إجابة صحيحة' : 'إجابة خاطئة',
          style: theme.textTheme.titleMedium?.copyWith(
            color: _chosen == q.answer ? Colors.green.shade800 : Colors.red.shade800,
          ),
        ),
        const SizedBox(height: 4),
        MathText('الحل: ${q.explanation}', plain: bidiProse, style: const TextStyle(height: 1.7)),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _set(q.collision),
          icon: const Icon(Icons.science_outlined),
          label: const Text('جرّب أرقام هذا السؤال'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _newChallenge,
          icon: const Icon(Icons.refresh),
          label: const Text('سؤال تدريبي آخر'),
        ),
      ],
      if (widget.preset != null) ...[
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.undo),
          label: const Text('عُد إلى سؤالك'),
        ),
      ],
    ];
  }
}

/// One number: a slider for speed and buttons for precision. Laid out left to
/// right like the track, so moving right makes the ball go right.
class _Control extends StatelessWidget {
  final String name, symbol, unit;
  final double value, min, max;

  /// Steps in one unit: 10 is a step of 0.1.
  final int perUnit;
  final ValueChanged<double> onChanged;
  const _Control({
    required this.name,
    required this.symbol,
    required this.unit,
    required this.value,
    required this.min,
    required this.max,
    required this.perUnit,
    required this.onChanged,
  });

  void _to(double v) {
    final next = ((v * perUnit).round() / perUnit).clamp(min, max);
    if (next != value) onChanged(next);
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Row(children: [
      SizedBox(
        width: 104,
        child: Text('$symbol = ${number(value)} $unit', style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
      IconButton(
        tooltip: 'أنقص $name',
        visualDensity: VisualDensity.compact,
        onPressed: value > min ? () => _to(value - 1 / perUnit) : null,
        icon: const Icon(Icons.remove_circle_outline),
      ),
      Expanded(
        child: Slider(
          value: value,
          min: min,
          max: max,
          semanticFormatterCallback: (v) => '$name ${number(v)}',
          onChanged: _to,
        ),
      ),
      IconButton(
        tooltip: 'زِد $name',
        visualDensity: VisualDensity.compact,
        onPressed: value < max ? () => _to(value + 1 / perUnit) : null,
        icon: const Icon(Icons.add_circle_outline),
      ),
    ]),
  );
}

class _Formula extends StatelessWidget {
  final String label, formula;
  const _Formula(this.label, this.formula);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 60, child: Text(label)),
      Expanded(
        child: Text(
          formula,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.right,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    ]),
  );
}

/// The two balls' kinetic energy, against the total before the collision.
class _EnergyBar extends StatelessWidget {
  final String label;
  final double k1, k2, full;
  const _EnergyBar(this.label, this.k1, this.k2, this.full);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(children: [
      SizedBox(width: 44, child: Text(label)),
      Expanded(
        child: Container(
          height: 22,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(6),
          ),
          child: LayoutBuilder(
            builder: (context, box) => Row(children: [
              for (final (k, color) in [(k1, _blue), (k2, _orange)])
                Container(width: full == 0 ? 0 : box.maxWidth * (k / full).clamp(0, 1) * .9999, color: color),
            ]),
          ),
        ),
      ),
      SizedBox(
        width: 84,
        child: Text(
          '${number(k1 + k2)} J',
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    ]),
  );
}

/// Two balls on a smooth floor. The collision is at the middle of the time and
/// of the picture; speeds are scaled so that everything stays in it.
class _ScenePainter extends CustomPainter {
  final Collision c;
  final Animation<double> time;
  final Color ink;
  final TextStyle style;
  _ScenePainter(this.c, this.time, this.ink, this.style) : super(repaint: time);

  static double _radius(double m) => 9 + 12 * pow(m, 1 / 3).toDouble();

  @override
  void paint(Canvas canvas, Size size) {
    final floor = size.height - 26;
    final r1 = _radius(c.m1), r2 = _radius(c.m2);
    final after = time.value > .5;
    final v1 = after ? c.v1f : c.v1, v2 = after ? c.v2f : c.v2;
    final fastest = [c.v1, c.v2, c.v1f, c.v2f, 1.0].map((v) => v.abs()).reduce(max);
    // Room beside the balls on each side of the meeting point.
    final reach = max(20.0, size.width / 2 - 2 * max(r1, r2) - 8);
    final moved = (time.value * 2 - 1) * reach / fastest;
    final x1 = size.width / 2 - r1 + v1 * moved, x2 = size.width / 2 + r2 + v2 * moved;

    final line = Paint()
      ..color = ink.withValues(alpha: .5)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(0, floor), Offset(size.width, floor), line);

    if (c.happens && after && c.kind == CollisionKind.sticky) {
      canvas.drawLine(
        Offset(x1, floor - r1),
        Offset(x2, floor - r2),
        Paint()
          ..color = ink.withValues(alpha: .6)
          ..strokeWidth = min(r1, r2),
      );
    }
    _ball(canvas, Offset(x1, floor - r1), r1, _blue, '1');
    _ball(canvas, Offset(x2, floor - r2), r2, _orange, '2');
    _text(canvas, size, '${number(c.m1)} kg', x1, floor + 5, _blue);
    _text(canvas, size, '${number(c.m2)} kg', x2, floor + 5, _orange);
    // One row each, so the labels never meet.
    _arrow(canvas, size, 'v₁', v1, fastest, x1, 6, _blue);
    _arrow(canvas, size, 'v₂', v2, fastest, x2, 36, _orange);

    final flash = 1 - (time.value - .5).abs() / .04;
    if (flash > 0) {
      canvas.drawCircle(
        Offset(size.width / 2, floor - min(r1, r2)),
        10 + 16 * flash,
        Paint()..color = const Color(0xFFFFB300).withValues(alpha: .55 * flash),
      );
    }
  }

  void _ball(Canvas canvas, Offset at, double r, Color color, String name) {
    canvas
      ..drawCircle(at, r, Paint()..color = color)
      ..drawCircle(at + Offset(-r * .3, -r * .35), r * .22, Paint()..color = Colors.white.withValues(alpha: .5));
    final t = _layout(name, Colors.white, 15);
    t.paint(canvas, at - Offset(t.width / 2, t.height / 2));
  }

  void _arrow(Canvas canvas, Size size, String name, double v, double fastest, double x, double top, Color color) {
    _text(canvas, size, '$name = ${number(v)} m/s', x, top, color);
    if (v == 0) return;
    final length = max(12.0, 56 * v.abs() / fastest) * v.sign;
    final middle = x.clamp(length.abs() / 2 + 6, size.width - length.abs() / 2 - 6);
    final y = top + 21, from = Offset(middle - length / 2, y), to = Offset(middle + length / 2, y);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(from, to, paint)
      ..drawLine(to, to + Offset(-6 * v.sign, -5), paint)
      ..drawLine(to, to + Offset(-6 * v.sign, 5), paint);
  }

  TextPainter _layout(String text, Color color, double size) => TextPainter(
    text: TextSpan(text: text, style: style.copyWith(color: color, fontSize: size, fontWeight: FontWeight.bold, height: 1.1)),
    textDirection: TextDirection.ltr,
  )..layout();

  /// Centred on [x], but never cut by the edge.
  void _text(Canvas canvas, Size size, String text, double x, double y, Color color) {
    final t = _layout(text, color, 13);
    t.paint(canvas, Offset((x - t.width / 2).clamp(4, max(4, size.width - t.width - 4)), y));
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.c != c || old.ink != ink;
}
