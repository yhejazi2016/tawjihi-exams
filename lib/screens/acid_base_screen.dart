import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../acid_base.dart';
import '../celebrate.dart';
import '../collision.dart' show number;
import '../math_text.dart';
import '../models.dart';
import '../regions.dart';
import '../store.dart';
import '../ui.dart';
import 'lab_parts.dart';
import 'units_screen.dart';

/// Ideas of `data/topics.json` the experiment teaches, most related first.
const acidBaseTopics = {'chemistry-titration', 'chemistry-buffer', 'chemistry-salts', 'chemistry-ph'};

enum Indicator {
  universal('الكاشف العام'),
  phenolphthalein('فينولفثالين');

  final String label;
  const Indicator(this.label);

  /// The colour of the solution. Universal indicator goes round the usual
  /// chart; phenolphthalein turns pink between pH 8.2 and 10.
  Color at(double pH) {
    if (this == phenolphthalein) {
      return Color.lerp(const Color(0x33B3D4E8), const Color(0xCCEC2F92), ((pH - 8.2) / 1.8).clamp(0, 1))!;
    }
    const stops = [
      (0.0, Color(0xFFD32F2F)), (3.0, Color(0xFFF57C00)), (5.0, Color(0xFFFBC02D)), (7.0, Color(0xFF43A047)),
      (9.0, Color(0xFF00897B)), (11.0, Color(0xFF1E5FBF)), (14.0, Color(0xFF6A1B9A)),
    ];
    final x = pH.clamp(0.0, 14.0);
    for (var i = 1; i < stops.length; i++) {
      final (from, a) = stops[i - 1];
      final (to, b) = stops[i];
      if (x <= to) return Color.lerp(a, b, (x - from) / (to - from))!.withValues(alpha: .85);
    }
    return stops.last.$2;
  }

  /// What the student would say they see.
  String name(double pH) => this == phenolphthalein
      ? (pH < 8.2 ? 'عديم اللون' : pH < 10 ? 'زهري فاتح' : 'زهري')
      : pH < 2 ? 'أحمر' : pH < 4 ? 'برتقالي' : pH < 6 ? 'أصفر' : pH < 8 ? 'أخضر' : pH < 10 ? 'أخضر مزرق' : pH < 12.5 ? 'أزرق' : 'بنفسجي';
}

const _sides = ['حمضي', 'متعادل', 'قاعدي'];
const _changes = ['يقل', 'يبقى كما هو', 'يزيد'];
const _amounts = ['أقل من 1', '1 أو أكثر'];

const _steps = ['خمّن', 'شغّل', 'قارن', 'تحدَّ نفسك'];

/// Acids and bases: the student fills a beaker, chooses what to drip into it
/// and guesses, watches the pH move, compares the working with the guess, then
/// answers a new question.
class AcidBaseScreen extends StatefulWidget {
  /// The solutions of the question it was opened from, and where they come from.
  final Mix? preset;
  final Indicator indicator;
  final String? note;
  final Random? random;
  const AcidBaseScreen({super.key, this.preset, this.indicator = Indicator.universal, this.note, this.random});

  AcidBaseScreen.fromJson(Map<String, dynamic> lab, {super.key})
      : preset = Mix.fromJson(lab),
        indicator = lab['indicator'] == null ? Indicator.universal : Indicator.values.byName(lab['indicator']),
        note = lab['note'] as String?,
        random = null;

  @override
  State<AcidBaseScreen> createState() => _AcidBaseScreenState();
}

/// The beakers to choose from, each with what can go into it.
final _beakers = <(String, Mix, List<Substance>)>[
  (
    'حمض قوي HCl',
    const Mix(solution: Substance.hcl, c: .1, ml: 25, added: Substance.naoh, addC: .1, addMl: 50),
    const [Substance.naoh, Substance.hcl],
  ),
  (
    'قاعدة قوية NaOH',
    const Mix(solution: Substance.naoh, c: .1, ml: 25, added: Substance.hcl, addC: .1, addMl: 50),
    const [Substance.hcl, Substance.naoh],
  ),
  (
    'ماء مقطر',
    const Mix(solution: Substance.water, ml: 50, added: Substance.hcl, addC: .1, addMl: 10),
    const [Substance.hcl, Substance.naoh, Substance.acetate, Substance.ammonium, Substance.nacl],
  ),
  (
    'حمض ضعيف CH₃COOH',
    const Mix(solution: Substance.acetic, c: .1, ml: 50, added: Substance.acetate, addMol: .005),
    const [Substance.acetate, Substance.naoh],
  ),
  (
    'قاعدة ضعيفة NH₃',
    const Mix(solution: Substance.ammonia, c: .1, ml: 50, added: Substance.ammonium, addMol: .005),
    const [Substance.ammonium, Substance.hcl],
  ),
  (
    'محلول منظم CH₃COOH / CH₃COONa',
    const Mix(
      solution: Substance.acetic, c: .1, ml: 50, salt: Substance.acetate, saltC: .1,
      added: Substance.hcl, addC: .1, addMl: 10,
    ),
    const [Substance.hcl, Substance.naoh],
  ),
];

class _AcidBaseScreenState extends State<AcidBaseScreen> with SingleTickerProviderStateMixin {
  late final _random = widget.random ?? Random();
  late final _time = AnimationController(vsync: this, duration: const Duration(milliseconds: 5000))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) setState(() => _seen = true);
    });
  late Mix _mix = widget.preset ?? _beakers.first.$2;
  late Indicator _indicator = widget.indicator;
  late _Curve _curve = _Curve(_mix);
  int _step = 0;

  /// The run has been watched to its end since the last change.
  bool _seen = false;

  /// Guesses: which way the pH goes, by how much, and the effect at the end.
  final _guess = <int?>[null, null, null];

  AcidBaseChallenge? _challenge;
  int _turn = 0;
  int? _chosen;

  bool get _gaza => Store.instance.region == Region.gaza;

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  void _set(Mix mix) => setState(() {
    _mix = mix;
    _curve = _Curve(mix);
    _guess.fillRange(0, 3, null);
    _seen = false;
    _step = 0;
    _time.value = 0;
  });

  bool _open(int step) => switch (step) {
    1 => _seen || !_guess.contains(null),
    2 => _seen,
    _ => true,
  };

  void _go(int step) {
    setState(() => _step = step);
    if (step == 0) _time.value = 0;
    if (step == 1 && !_seen) _time.forward(from: 0);
    if (step == 2) _time.value = 1;
    if (step == 3 && _challenge == null) _newChallenge();
  }

  void _newChallenge() => setState(() {
    _challenge = AcidBaseChallenge.make(_turn++, _random, full: !_gaza);
    _chosen = null;
  });

  /// Questions tied to the experiment first, then the rest of its topics. What
  /// the Gaza packets leave out of the unit comes last for Gaza students.
  Future<void> _practise() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final subject = (await loadCatalog()).subject('chemistry')!;
      final items = [
        for (final i in await loadSubjectItems(subject))
          if (acidBaseTopics.contains(i.question.topic)) i,
      ];
      int rank(PracticeItem i) {
        final lab = i.question.lab;
        if (_gaza && lab?['gaza'] == false) return 2;
        return lab?['kind'] == 'acid-base' ? 0 : 1;
      }

      final order = [
        for (var r = 0; r < 3; r++) ...practiceOrder([for (final i in items) if (rank(i) == r) i]),
      ];
      if (mounted) startPractice(context, 'الحموض والقواعد', order.take(sessionSize).toList());
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('تعذّر تحميل الأسئلة')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // The beaker stays in sight while the amounts change, if there is room.
    final pinned = MediaQuery.sizeOf(context).height >= 600;
    final scene = _step == 3 ? const SizedBox.shrink() : _scene(context);
    Widget narrow(Widget child) =>
        Center(heightFactor: 1, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: child));
    return Scaffold(
      appBar: AppBar(title: const Text('المختبر: الحموض والقواعد')),
      body: Column(children: [
        narrow(LabSteps(_steps, _step, open: _open, go: _go)),
        if (pinned) narrow(scene),
        Expanded(
          child: narrow(ListView(
            key: ValueKey(_step),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (!pinned) scene,
              ...switch (_step) {
                0 => _guessPanel(context),
                1 => _runPanel(context),
                2 => _comparePanel(context),
                _ => _challengePanel(context),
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

  Widget _scene(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Semantics(
        label: 'كأس فيها ${_mix.solution.formula}، ومقياس للرقم الهيدروجيني، ومنحنى تغيّره',
        child: Container(
          height: 190,
          width: double.infinity,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: CustomPaint(
            painter: _ScenePainter(
              _mix, _curve, _time, _indicator, theme.colorScheme.onSurface, theme.colorScheme.primary,
              theme.textTheme.bodyMedium!,
            ),
          ),
        ),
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
      0 when _guess.contains(null) => button('أكمل تخميناتك الثلاثة لتشغّل التجربة', null),
      0 => button('ابدأ الإضافة', () => _go(1)),
      1 => button('قارن بتخمينك', _seen ? () => _go(2) : null),
      2 => button('تحدَّ نفسك بسؤال جديد', () => _go(3)),
      _ => button('حلّ أسئلة الحموض والقواعد السابقة', _practise),
    };
  }

  // 1. Fill the beaker and guess.

  List<Widget> _guessPanel(BuildContext context) {
    final theme = Theme.of(context);
    final preset = widget.preset, mix = _mix;
    final beaker = _beakers.indexWhere(
      (b) => b.$2.solution == mix.solution && (b.$2.salt == null) == (mix.salt == null),
    );
    final choices = beaker < 0 ? [mix.added] : _beakers[beaker].$3;
    return [
      if (preset != null)
        LabNote(
          'التجربة مضبوطة على سؤالك',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (widget.note != null) Text(bidiProse(widget.note!), style: const TextStyle(height: 1.6)),
            if (!identical(mix, preset))
              TextButton.icon(
                onPressed: () => _set(preset),
                icon: const Icon(Icons.restart_alt),
                label: const Text('أعد محاليل السؤال'),
              ),
          ]),
        ),
      const SizedBox(height: 8),
      Text('في الكأس', style: theme.textTheme.titleMedium),
      const SizedBox(height: 4),
      Wrap(spacing: 8, runSpacing: 8, children: [
        if (beaker < 0) ChoiceChip(label: _label(_beakerName(mix)), selected: true, onSelected: (_) {}),
        for (final (i, b) in _beakers.indexed)
          ChoiceChip(label: _label(b.$1), selected: i == beaker, onSelected: (_) => _set(b.$2)),
      ]),
      if (mix.solution.nature != Nature.water)
        _Amount('C', 'التركيز', 'mol/L', mix.c, _concentrations, (v) => _set(mix.copyWith(c: v))),
      if (mix.salt != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            bidiProse('وفيها ${mix.salt!.formula} بتركيز ${sci(mix.saltC)} مول/لتر'),
            style: theme.textTheme.bodySmall,
          ),
        ),
      _Amount('V', 'الحجم', 'mL', mix.ml, _volumes, (v) => _set(mix.copyWith(ml: v))),
      const SizedBox(height: 8),
      Text('نضيف إليها', style: theme.textTheme.titleMedium),
      const SizedBox(height: 4),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final s in choices)
          ChoiceChip(
            label: _label(switch (s.nature) {
              Nature.strongAcid => 'الحمض القوي ${s.formula}',
              Nature.strongBase => 'القاعدة القوية ${s.formula}',
              _ => 'ملح ${s.formula}',
            }),
            selected: s == mix.added,
            onSelected: (_) => _set(Mix(
              solution: mix.solution, c: mix.c, ml: mix.ml, salt: mix.salt, saltC: mix.saltC,
              added: s,
              addC: s.nature.isSalt ? 0 : .1,
              addMl: s.nature.isSalt ? 0 : 50,
              addMol: s.nature.isSalt ? .005 : null,
            )),
          ),
      ]),
      if (mix.addMol != null) ...[
        _Amount('n', 'عدد المولات', 'mol', mix.addMol!, _moles, (v) => _set(mix.copyWith(addMol: v))),
        Text('نُهمل تغيّر الحجم عند هذه الإضافة.', style: theme.textTheme.bodySmall),
      ] else ...[
        _Amount('C', 'تركيز المضاف', 'mol/L', mix.addC, _concentrations, (v) => _set(mix.copyWith(addC: v))),
        _Amount('V', 'حجم المضاف', 'mL', mix.addMl, _volumes, (v) => _set(mix.copyWith(addMl: v))),
      ],
      const SizedBox(height: 8),
      _indicatorChoice(),
      const Divider(height: 32),
      Text('ماذا تتوقع بعد الإضافة كلها؟', style: theme.textTheme.titleMedium),
      _question(0, 'الرقم الهيدروجيني pH', _changes),
      _question(1, 'مقدار التغيّر في pH', _amounts),
      _question(2, 'تأثير المحلول في النهاية', _sides),
    ];
  }

  /// A chip fades a label taller than its line, and small digits make it so.
  static Widget _label(String text) =>
      Text(bidiProse(text), overflow: TextOverflow.visible, style: const TextStyle(height: 1.7));

  static String _beakerName(Mix m) => m.salt == null ? m.solution.formula : '${m.solution.formula} / ${m.salt!.formula}';

  Widget _indicatorChoice() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('الكاشف في الكأس', style: Theme.of(context).textTheme.titleSmall),
    Wrap(spacing: 8, runSpacing: 8, children: [
      for (final i in Indicator.values)
        ChoiceChip(
          label: Text(i.label),
          selected: i == _indicator,
          onSelected: (_) => setState(() => _indicator = i),
        ),
    ]),
  ]);

  Widget _question(int i, String title, List<String> options) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(bidiProse(title)),
      Wrap(spacing: 8, runSpacing: 8, children: [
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

  List<Widget> _runPanel(BuildContext context) {
    final theme = Theme.of(context);
    return [
      AnimatedBuilder(
        animation: _time,
        builder: (context, _) {
          final m = _mix.at(_time.value);
          return Column(children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Slider(
                value: _time.value,
                semanticFormatterCallback: (v) => 'الرقم الهيدروجيني ${number(_mix.at(v).pH)}',
                onChanged: (v) {
                  _time.value = v; // Stops the run, so the student holds the moment.
                  if (v == 1) setState(() => _seen = true);
                },
              ),
            ),
            Text(
              bidiProse('المحلول ${_sides[m.side + 1]}، ولونه مع ${_indicator.label}: ${_indicator.name(m.pH)}'),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _Ions(m),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
              OutlinedButton.icon(
                onPressed: () => _time.forward(from: 0),
                icon: const Icon(Icons.replay),
                label: const Text('أعد الإضافة'),
              ),
              if (_time.isAnimating)
                OutlinedButton.icon(
                  onPressed: () => setState(_time.stop),
                  icon: const Icon(Icons.pause),
                  label: const Text('إيقاف مؤقت'),
                )
              else if (_time.value < 1)
                OutlinedButton.icon(
                  onPressed: () => _time.forward(),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('أكمل الإضافة'),
                ),
            ]),
          ]);
        },
      ),
      const SizedBox(height: 16),
      _indicatorChoice(),
      const SizedBox(height: 12),
      const Text(
        'راقب المنحنى ولون المحلول. اسحب المؤشر لترى الرقم الهيدروجيني عند أي كمية مضافة.',
        style: TextStyle(height: 1.6),
      ),
    ];
  }

  // 3. Compare the working with the guess.

  List<Widget> _comparePanel(BuildContext context) {
    final theme = Theme.of(context);
    final b = _mix.before, a = _mix.after, change = a.pH - b.pH;
    final actual = [
      change.abs() < .005 ? 1 : change < 0 ? 0 : 2,
      change.abs() < 1 ? 0 : 1,
      a.side + 1,
    ];
    final neutral = _mix.neutralMl;
    return [
      if (!_guess.contains(null)) ...[
        Text('تخمينك وما حدث', style: theme.textTheme.titleMedium),
        for (final (i, (title, options)) in [
          ('الرقم الهيدروجيني', _changes),
          ('مقدار تغيّره', _amounts),
          ('تأثير المحلول', _sides),
        ].indexed)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              _guess[i] == actual[i] ? Icons.check_circle : Icons.cancel,
              color: _guess[i] == actual[i] ? Colors.green : Colors.red,
              semanticLabel: _guess[i] == actual[i] ? 'تخمين صحيح' : 'تخمين غير صحيح',
            ),
            title: Text(bidiProse('$title: ${options[actual[i]]}')),
            subtitle: _guess[i] == actual[i] ? null : Text('خمّنت: ${options[_guess[i]!]}'),
          ),
        const Divider(height: 24),
      ],
      Text('قبل الإضافة', style: theme.textTheme.titleMedium),
      ..._working(_mix.linesBefore),
      if (neutral != null && !_mix.isNeutralised) ...[
        const SizedBox(height: 16),
        Text('حجم التعادل التام', style: theme.textTheme.titleMedium),
        ..._working([
          (
            text: 'يتعادل المحلول تماماً عندما يتساوى عدد مولات H₃O⁺ مع عدد مولات OH⁻، أي بعد إضافة هذا الحجم من ${_mix.added.formula}:',
            formula: false,
          ),
          (
            text: 'V = ${sci(_mix.solutionMol * _mix.solution.each)} / ${sci(_mix.addC * _mix.added.each)} ≈ ${sci(neutral / 1000)} L'
                .replaceFirst('≈', _exact(neutral) ? '=' : '≈'),
            formula: true,
          ),
          (text: 'V ${_exact(neutral) ? '=' : '≈'} ${number(neutral)} mL', formula: true),
        ]),
      ],
      const SizedBox(height: 16),
      Text('بعد الإضافة كلها', style: theme.textTheme.titleMedium),
      if (_gaza && _mix.beyondGaza)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.info_outline, size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: 6),
            const Expanded(
              child: Text(
                'هذا الحساب للفهم فقط. رزمة غزة تكتفي بمفهوم المحلول المنظم ومكوناته، وبحسابات التعادل التام بين حمض قوي وقاعدة قوية.',
                style: TextStyle(height: 1.6),
              ),
            ),
          ]),
        ),
      ..._working(_mix.linesAfter),
      const SizedBox(height: 16),
      LabNote('الخلاصة', child: Text(bidiProse(_mix.lesson), style: const TextStyle(height: 1.6))),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: _practise,
        icon: const Icon(Icons.history_edu),
        label: const Text('حلّ أسئلة الحموض والقواعد السابقة'),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => _set(_mix.copyWith()),
        icon: const Icon(Icons.tune),
        label: const Text('غيّر المحاليل وجرّب من جديد'),
      ),
    ];
  }

  static bool _exact(double ml) => (ml * 10 - (ml * 10).round()).abs() < 1e-6;

  List<Widget> _working(List<Line> lines) => [
    for (final l in lines)
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: l.formula ? CodeText(l.text) : Text(bidiProse(l.text), style: const TextStyle(height: 1.6)),
      ),
  ];

  // 4. A new question.

  List<Widget> _challengePanel(BuildContext context) {
    final theme = Theme.of(context);
    final q = _challenge!;
    final answered = _chosen != null, dark = theme.brightness == Brightness.dark;
    return [
      Text('سؤال تدريبي من التطبيق، وليس سؤالاً وزارياً', style: theme.textTheme.bodySmall),
      const SizedBox(height: 8),
      MathText(q.text, plain: bidiProse, style: theme.textTheme.titleMedium?.copyWith(height: 1.7)),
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
              Expanded(child: Text(bidiProse(text), style: const TextStyle(fontSize: 16))),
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
            color: _chosen == q.answer
                ? (dark ? Colors.green.shade300 : Colors.green.shade800)
                : (dark ? Colors.red.shade300 : Colors.red.shade800),
          ),
        ),
        const SizedBox(height: 4),
        ..._working([
          for (final l in q.explanation.split('\n')) (text: l, formula: textDirectionOf(l) == TextDirection.ltr),
        ]),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _set(q.mix),
          icon: const Icon(Icons.science_outlined),
          label: const Text('جرّب محاليل هذا السؤال'),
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

const _concentrations = [.001, .01, .05, .1, .15, .2, .25, .3, .4, .5, 1.0];
const _volumes = [10.0, 20.0, 25.0, 30.0, 40.0, 50.0, 60.0, 80.0, 100.0, 150.0, 200.0, 300.0];
const _moles = [.001, .002, .005, .01, .02, .05, .1, .2];

/// One amount out of a list of round values, plus the value a question gave.
class _Amount extends StatelessWidget {
  final String symbol, name, unit;
  final double value;
  final List<double> values;
  final ValueChanged<double> onChanged;
  const _Amount(this.symbol, this.name, this.unit, this.value, this.values, this.onChanged);

  @override
  Widget build(BuildContext context) {
    final list = {...values, value}.toList()..sort();
    final at = list.indexOf(value);
    void to(int i) {
      if (i != at) onChanged(list[i]);
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(children: [
        SizedBox(
          width: 128,
          child: Text('$symbol = ${sci(value)} $unit', style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        IconButton(
          tooltip: 'أنقص $name',
          visualDensity: VisualDensity.compact,
          onPressed: at > 0 ? () => to(at - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Expanded(
          child: Slider(
            value: at.toDouble(),
            max: list.length - 1,
            divisions: list.length - 1,
            semanticFormatterCallback: (v) => '$name ${sci(list[v.round()])}',
            onChanged: (v) => to(v.round()),
          ),
        ),
        IconButton(
          tooltip: 'زِد $name',
          visualDensity: VisualDensity.compact,
          onPressed: at < list.length - 1 ? () => to(at + 1) : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ]),
    );
  }
}

/// Both ions against each other: one grows as the other shrinks. The bars are
/// logarithmic, as the pH is.
class _Ions extends StatelessWidget {
  final Moment m;
  const _Ions(this.m);

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Column(children: [
      for (final (name, value, share, color) in [
        ('[H₃O⁺]', m.h, 1 - m.pH / 14, const Color(0xFFD32F2F)),
        ('[OH⁻]', m.oh, m.pH / 14, const Color(0xFF1E5FBF)),
      ])
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(children: [
            SizedBox(width: 64, child: Text(name, style: const TextStyle(fontWeight: FontWeight.w600))),
            Expanded(
              child: LinearProgressIndicator(
                value: share.clamp(0.0, 1.0),
                minHeight: 12,
                color: color,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(width: 136, child: Text('${sci(value)} mol/L')),
          ]),
        ),
    ]),
  );
}

/// The pH along the whole addition, worked out once per set-up.
class _Curve {
  final List<(double, double)> points;
  _Curve(Mix mix) : points = [for (final t in _times(mix)) (t, mix.at(t).pH)];

  static List<double> _times(Mix mix) {
    // Extra points where a component runs out, because the pH jumps there.
    final end = mix.at(1), start = mix.at(0);
    final jumps = [
      for (final level in [0.0, start.pair])
        if ((end.base - start.base).abs() > 0) (level - start.base) / (end.base - start.base),
    ];
    return [
      for (var i = 0; i <= 160; i++) i / 160,
      for (final j in jumps)
        for (final d in const [-3e-3, -1e-3, -3e-4, -1e-4, -1e-5, 0.0, 1e-5, 1e-4, 3e-4, 1e-3, 3e-3])
          if (j + d > 0 && j + d < 1) j + d,
    ]..sort();
  }
}

/// The beaker with its dropper on the left, the pH curve on the right.
class _ScenePainter extends CustomPainter {
  final Mix mix;
  final _Curve curve;
  final Animation<double> time;
  final Indicator indicator;
  final Color ink, accent;
  final TextStyle style;
  _ScenePainter(this.mix, this.curve, this.time, this.indicator, this.ink, this.accent, this.style) : super(repaint: time);

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value, m = mix.at(t);
    _beaker(canvas, Rect.fromLTWH(12, 0, min(130.0, size.width * .36), size.height), t, m);
    final left = min(130.0, size.width * .36) + 44;
    _graph(canvas, Rect.fromLTRB(left, 34, size.width - 16, size.height - 34), t, m);
    _text(canvas, 'pH ${pHText(m.pH)}', Offset((left + size.width - 16) / 2, 6), 18, accent);
  }

  void _beaker(Canvas canvas, Rect area, double t, Moment m) {
    final line = Paint()
      ..color = ink.withValues(alpha: .6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final glass = Rect.fromLTRB(area.left + 8, 74, area.right - 8, area.bottom - 26);
    // The beaker always holds everything, so the level tells the volume.
    final share = (mix.ml + mix.addMl * t) / (mix.ml + mix.addMl);
    final top = glass.bottom - glass.height * .86 * share;
    final liquid = RRect.fromRectAndCorners(
      Rect.fromLTRB(glass.left, top, glass.right, glass.bottom),
      bottomLeft: const Radius.circular(10), bottomRight: const Radius.circular(10),
    );
    canvas
      ..drawRRect(liquid, Paint()..color = indicator.at(m.pH))
      ..drawPath(
        Path()
          ..moveTo(glass.left - 4, glass.top)
          ..lineTo(glass.left, glass.top + 4)
          ..lineTo(glass.left, glass.bottom - 10)
          ..quadraticBezierTo(glass.left, glass.bottom, glass.left + 10, glass.bottom)
          ..lineTo(glass.right - 10, glass.bottom)
          ..quadraticBezierTo(glass.right, glass.bottom, glass.right, glass.bottom - 10)
          ..lineTo(glass.right, glass.top + 4)
          ..lineTo(glass.right + 4, glass.top),
        line,
      );
    _text(canvas, _name(mix), Offset(area.center.dx, glass.bottom + 5), 12, ink, width: area.width + 16);

    // The dropper, or a spoon's worth of salt.
    final x = area.center.dx;
    final tube = Rect.fromLTRB(x - 7, 24, x + 7, 54);
    canvas.drawRect(tube, line);
    if (t < 1) {
      final gone = (tube.height - 2) * t;
      canvas.drawRect(
        Rect.fromLTRB(tube.left + 1, tube.top + 1 + gone, tube.right - 1, tube.bottom - 1),
        Paint()..color = accent.withValues(alpha: .35),
      );
    }
    canvas.drawLine(Offset(x, 54), Offset(x, 62), line);
    if (t > 0 && t < 1) {
      final fall = (t * 24) % 1, y = 64 + (top - 68) * fall;
      final drop = Paint()..color = accent;
      mix.added.nature.isSalt
          ? canvas.drawRect(Rect.fromCenter(center: Offset(x, y), width: 5, height: 5), drop)
          : canvas.drawCircle(Offset(x, y), 3.2, drop);
    }
    _text(canvas, mix.added.formula, Offset(x, 5), 12, accent, width: area.width + 16);
  }

  static String _name(Mix m) => m.salt == null ? m.solution.formula : '${m.solution.formula} / ${m.salt!.formula}';

  void _graph(Canvas canvas, Rect r, double t, Moment m) {
    Offset at(double t, double pH) => Offset(r.left + r.width * t, r.bottom - r.height * pH.clamp(0.0, 14.0) / 14);
    final axis = Paint()
      ..color = ink.withValues(alpha: .5)
      ..strokeWidth = 1.2;
    canvas
      ..drawLine(r.bottomLeft, r.topLeft, axis)
      ..drawLine(r.bottomLeft, r.bottomRight, axis);
    for (final pH in [0, 7, 14]) {
      final y = at(0, pH.toDouble()).dy;
      _text(canvas, '$pH', Offset(r.left - 12, y - 7), 11, ink);
      if (pH == 7) {
        for (var x = r.left; x < r.right; x += 8) {
          canvas.drawLine(Offset(x, y), Offset(min(x + 4, r.right), y), axis..color = ink.withValues(alpha: .3));
        }
      }
    }
    final path = Path();
    for (final (i, (x, pH)) in curve.points.indexed) {
      if (x > t) break;
      final p = at(x, pH);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    final now = at(t, m.pH);
    path.lineTo(now.dx, now.dy);
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawCircle(now, 5, Paint()..color = accent);
    final amount = mix.addMol == null ? '${number(mix.addMl * t)} mL' : '${sci(mix.addMol! * t)} mol';
    _text(canvas, '${mix.added.formula}: $amount', Offset(r.center.dx, r.bottom + 8), 12, ink, width: r.width + 40);
  }

  /// Centred on [at], shrunk to [width] when longer.
  void _text(Canvas canvas, String text, Offset at, double size, Color color, {double? width}) {
    TextPainter layout(double size) => TextPainter(
      text: TextSpan(text: text, style: style.copyWith(color: color, fontSize: size, fontWeight: FontWeight.bold, height: 1.1)),
      textDirection: TextDirection.ltr,
    )..layout();
    var p = layout(size);
    if (width != null && p.width > width) p = layout(size * width / p.width);
    p.paint(canvas, at - Offset(p.width / 2, 0));
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.mix != mix || old.indicator != indicator || old.ink != ink || old.accent != accent;
}
