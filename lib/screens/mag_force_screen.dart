import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../celebrate.dart';
import '../mag_force.dart';
import '../math_text.dart';
import '../models.dart';
import '../ui.dart';
import 'lab_parts.dart';
import 'units_screen.dart';

const _blue = Color(0xFF1565C0), _orange = Color(0xFFD84315), _grey = Color(0xFF757575);
const _steps = ['خمّن', 'شغّل', 'قارن', 'تحدَّ نفسك'];

const _noForce = 'لا توجد قوة';
const _paths = ['خط مستقيم', 'دائرة'];
const _changes = ['يقل', 'يبقى كما هو', 'يزيد'];
const _upDown = ['نحو الأعلى', 'نحو الأسفل'];
const _stronger = ['المغناطيسية أكبر', 'متساويتان', 'الكهربائية أكبر'];
const _bends = ['ينحرف نحو الأعلى', 'يكمل مستقيماً', 'ينحرف نحو الأسفل'];

/// The magnetic force: the student chooses a particle, its velocity and the
/// field, guesses the force and the path, watches them, compares the working
/// with the guess, then answers a new question. Its second part adds an
/// electric field, which makes the book's velocity selector.
class MagForceScreen extends StatefulWidget {
  /// The run of the question it was opened from, and where its numbers come from.
  final MagRun? preset;
  final String? note;
  final Random? random;
  const MagForceScreen({super.key, this.preset, this.note, this.random});
  @override
  State<MagForceScreen> createState() => _MagForceScreenState();
}

class _MagForceScreenState extends State<MagForceScreen> with SingleTickerProviderStateMixin {
  static const _field = MagRun(particle: Particle.proton, v: 2e6, b: .2);
  static const _selector = MagRun(particle: Particle.proton, v: 3e6, b: .2, e: 4e5);

  late final _random = widget.random ?? Random();
  late final _time = AnimationController(vsync: this, duration: const Duration(milliseconds: 4500))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) setState(() => _seen = true);
    });
  late MagRun _run = widget.preset ?? _field;

  /// The numbers the sliders are built around, so that each stop is a simple
  /// multiple of them.
  late MagRun _base = _run;
  int _step = 0;

  /// The run has been watched to its end since the last change.
  bool _seen = false;

  /// The last run watched before this one: its path stays, to compare with.
  MagRun? _previous;

  final _guess = <int?>[null, null, null];

  MagChallenge? _challenge;
  int _turn = 0;
  int? _chosen;

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  void _set(MagRun run, {bool rebase = false}) => setState(() {
    if (_seen) _previous = _run;
    if (rebase) _base = run;
    _run = run;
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
    _challenge = MagChallenge.make(_turn++, _random);
    _chosen = null;
  });

  /// The previous run, when its circle can be drawn beside this one.
  MagRun? get _ghost {
    final p = _previous;
    if (p == null || !p.circles || !_run.circles) return null;
    final ratio = p.radius / _run.radius, turns = _run.period / p.period;
    final same = (ratio - 1).abs() < 1e-9 && p.vDir == _run.vDir && p.forceDir == _run.forceDir;
    return same || ratio > 20 || ratio < .05 || turns > 20 ? null : p;
  }

  /// The questions tied to the experiment first, then the rest of the topic.
  Future<void> _practise() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final subject = (await loadCatalog()).subject('physics')!;
      final items = [
        for (final i in await loadSubjectItems(subject))
          if (i.question.topic == 'physics-mag-force') i,
      ];
      bool tied(PracticeItem i) => i.question.lab?['kind'] == 'mag-force';
      final order = [
        ...practiceOrder([...items.where(tied)]),
        ...practiceOrder([...items.where((i) => !tied(i))]),
      ];
      if (mounted) startPractice(context, 'القوة المغناطيسية', order.take(sessionSize).toList());
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('تعذّر تحميل الأسئلة')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // The scene stays in sight while the numbers change, if there is room.
    final pinned = MediaQuery.sizeOf(context).height >= 600;
    final scene = _step == 3 ? const SizedBox.shrink() : _scene(context);
    Widget narrow(Widget child) =>
        Center(heightFactor: 1, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: child));
    return Scaffold(
      appBar: AppBar(title: const Text('المختبر: القوة المغناطيسية')),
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
        label: '${_run.particle.name} يتحرك ${_run.vDir.toward} في مجال مغناطيسي يتجه ${_run.bDir.toward}'
            '${_run.selector ? '، بين لوحين: الموجب في الأعلى والسالب في الأسفل' : ''}',
        child: Container(
          height: 210,
          width: double.infinity,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: CustomPaint(
            painter: _ScenePainter(
              _run, _ghost, _time, _step != 0, theme.colorScheme.onSurface,
              theme.colorScheme.surfaceContainerLow, theme.textTheme.bodyMedium!,
              dark: theme.brightness == Brightness.dark,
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
      0 => button('أطلق الجسيم', () => _go(1)),
      1 => button('قارن بتخمينك', _seen ? () => _go(2) : null),
      2 => button('تحدَّ نفسك بسؤال جديد', () => _go(3)),
      _ => button('حلّ أسئلة القوة المغناطيسية السابقة', _practise),
    };
  }

  // 1. Set it up and guess.

  List<Widget> _guessPanel(BuildContext context) {
    final theme = Theme.of(context);
    final preset = widget.preset, run = _run;
    final known = [Particle.proton, Particle.electron, Particle.alpha, if (!run.selector) Particle.neutron];
    final own = [
      if (!known.contains(run.particle)) run.particle,
      if (preset != null && preset.particle != run.particle && !known.contains(preset.particle)) preset.particle,
    ];
    return [
      if (preset != null)
        LabNote(
          'التجربة مضبوطة على سؤالك',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (widget.note != null) Text(bidiProse(widget.note!), style: const TextStyle(height: 1.6)),
            if (!identical(run, preset))
              TextButton.icon(
                onPressed: () => _set(preset, rebase: true),
                icon: const Icon(Icons.restart_alt),
                label: const Text('أعد أرقام السؤال'),
              ),
          ]),
        ),
      const SizedBox(height: 8),
      _chips('المجال', [
        ('مغناطيسي فقط', !run.selector, () => _set(_field, rebase: true)),
        ('مغناطيسي وكهربائي (منتقي السرعات)', run.selector, () => _set(_selector, rebase: true)),
      ]),
      _chips('الجسيم', [
        for (final p in [...own, ...known]) (p.name, p == run.particle, () => _set(run.copyWith(particle: p))),
      ]),
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          bidiProse(run.q == 0
              ? 'شحنته صفر، وكتلته ${sci(run.particle.m)} kg. نهمل وزنه.'
              : 'شحنته ${sci(run.q)} C، وكتلته ${sci(run.particle.m)} kg. نهمل وزنه.'),
          style: theme.textTheme.bodySmall,
        ),
      ),
      const SizedBox(height: 8),
      _Stops('v', 'السرعة', 'm/s', run.v, _base.v, (v) => _set(run.copyWith(v: v))),
      _Stops('B', 'المجال المغناطيسي', 'T', run.b, _base.b, (b) => _set(run.copyWith(b: b))),
      if (run.selector)
        _Stops('E', 'المجال الكهربائي', 'V/m', run.e!, _base.e ?? run.e!, (e) => _set(run.copyWith(e: e))),
      if (run.selector)
        Text(
          'كما في الكتاب: الجسيم يدخل نحو اليمين، والمجال الكهربائي نحو الأسفل، والمغناطيسي بعيداً عن الناظر.',
          style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
        )
      else ...[
        _chips('اتجاه السرعة', [
          for (final d in [Dir.right, Dir.left, Dir.up, Dir.down])
            (d.toward, d == run.vDir, () => _set(run.copyWith(vDir: d))),
        ]),
        _chips('اتجاه المجال المغناطيسي', [
          for (final d in [Dir.into, Dir.out, Dir.right, Dir.left, Dir.up, Dir.down])
            (
              d == Dir.into ? '× ${d.toward}' : d == Dir.out ? '• ${d.toward}' : d.toward,
              d == run.bDir,
              () => _set(run.copyWith(bDir: d)),
            ),
        ]),
      ],
      const Divider(height: 32),
      Text('ماذا تتوقع؟', style: theme.textTheme.titleMedium),
      for (final (i, (title, options)) in _questions.indexed)
        _chips(title, [
          for (final (o, text) in options.indexed) (text, _guess[i] == o, () => setState(() => _guess[i] = o)),
        ]),
    ];
  }

  List<(String, List<String>)> get _questions => _run.selector
      ? const [
          ('اتجاه القوة المغناطيسية عند الدخول', _upDown),
          ('أي القوتين أكبر؟', _stronger),
          ('مسار الجسيم بين اللوحين', _bends),
        ]
      : [
          ('اتجاه القوة المغناطيسية لحظة الدخول', [for (final d in Dir.all) d.toward, _noForce]),
          ('شكل المسار', _paths),
          ('مقدار السرعة داخل المجال', _changes),
        ];

  List<int> get _actual => _run.selector
      ? [_run.forceDir == Dir.up ? 0 : 1, 1 - _run.winner, 1 - _run.bend]
      : [_run.force == 0 ? Dir.all.length : Dir.all.indexOf(_run.forceDir), _run.circles ? 1 : 0, 1];

  Widget _chips(String title, List<(String, bool, VoidCallback)> options) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title),
      Wrap(spacing: 8, children: [
        for (final (text, selected, onTap) in options)
          ChoiceChip(key: ValueKey('$title: $text'), label: Text(text), selected: selected, onSelected: (_) => onTap()),
      ]),
    ]),
  );

  // 2. Run it.

  List<Widget> _runPanel(BuildContext context) {
    final theme = Theme.of(context), run = _run;
    return [
      AnimatedBuilder(
        animation: _time,
        builder: (context, _) => Column(children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Slider(
              value: _time.value,
              semanticFormatterCallback: (v) => 'أكمل الجسيم ${(v * 100).round()}٪ من مساره',
              onChanged: (v) {
                _time.value = v; // Stops the run, so the student holds the moment.
                if (v == 1) setState(() => _seen = true);
              },
            ),
          ),
          Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
            OutlinedButton.icon(
              onPressed: () => _time.forward(from: 0),
              icon: const Icon(Icons.replay),
              label: const Text('أعد التشغيل'),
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
                label: const Text('أكمل'),
              ),
          ]),
        ]),
      ),
      const SizedBox(height: 16),
      _legend(theme),
      const SizedBox(height: 12),
      Text(
        run.selector
            ? 'السهمان على الجسيم هما القوتان المغناطيسية والكهربائية لحظة الدخول، وطول كل منهما يدل على مقدارها. الرسم للتوضيح، وأبعاده ليست حقيقية.'
            : run.circles
            ? 'راقب السهمين: القوة عمودية على السرعة دائماً، وتتجه نحو مركز الدائرة. الحركة مبطأة كثيراً: الدورة الحقيقية تستغرق زمناً قصيراً جداً.'
            : 'لا تؤثر قوة مغناطيسية في الجسيم، فيكمل في خط مستقيم بالسرعة نفسها.',
        style: const TextStyle(height: 1.6),
      ),
      if (run.circles && run.bDir.z == 0)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            bidiProse('الدائرة هنا عمودية على الصفحة، فرسمناها مائلة لتراها. المحور z نحو الناظر.'),
            style: const TextStyle(height: 1.6),
          ),
        ),
      if (_ghost != null)
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text(
            'الدائرة المتقطعة مسار تجربتك السابقة بالمقياس نفسه. انتبه: أي الجسيمين ينهي دورته أولاً؟',
            style: TextStyle(height: 1.6),
          ),
        ),
    ];
  }

  Widget _legend(ThemeData theme) => Wrap(spacing: 16, runSpacing: 4, alignment: WrapAlignment.center, children: [
    for (final (name, color) in [
      ('السرعة', _blue),
      if (_run.force > 0) ('القوة المغناطيسية', _orange),
      if (_run.selector) ('القوة الكهربائية', _electric),
    ])
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.square_rounded, size: 14, color: color),
        Flexible(child: Text(' $name', style: theme.textTheme.bodySmall)),
      ]),
  ]);

  // 3. Compare the working with the guess.

  List<Widget> _comparePanel(BuildContext context) {
    final theme = Theme.of(context), run = _run;
    final actual = _actual;
    Widget title(String text) =>
        Padding(padding: const EdgeInsets.only(top: 16), child: Text(text, style: theme.textTheme.titleMedium));
    Widget prose(String text) =>
        Padding(padding: const EdgeInsets.only(top: 6), child: Text(bidiProse(text), style: const TextStyle(height: 1.6)));
    final q = sci(run.q.abs()), m = sci(run.particle.m), v = sci(run.v), b = sci(run.b);
    return [
      if (!_guess.contains(null)) ...[
        Text('تخمينك وما حدث', style: theme.textTheme.titleMedium),
        for (final (i, (name, options)) in _questions.indexed)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              _guess[i] == actual[i] ? Icons.check_circle : Icons.cancel,
              color: _guess[i] == actual[i] ? Colors.green : Colors.red,
              semanticLabel: _guess[i] == actual[i] ? 'تخمين صحيح' : 'تخمين غير صحيح',
            ),
            title: Text('${name.replaceAll('؟', '')}: ${options[actual[i]]}'),
            subtitle: _guess[i] == actual[i] ? null : Text('خمّنت: ${options[_guess[i]!]}'),
          ),
        const Divider(height: 16),
      ],
      title('اتجاه القوة المغناطيسية'),
      prose(handRule(run)),
      title('مقدار القوة المغناطيسية'),
      const CodeText('F = q v B sin θ'),
      if (run.q == 0)
        const CodeText('F = 0')
      else ...[
        CodeText('F = $q × $v × $b × sin ${run.sin == 1 ? '90°' : '${run.vDir == run.bDir ? 0 : 180}°'}'),
        CodeText('F ${run.force == 0 ? '= 0' : '${sciEq(run.force)} N'}'),
      ],
      if (run.selector) ...[
        title('القوة الكهربائية'),
        prose('اتجاهها ${run.electricDir.toward}، لأن المجال الكهربائي نحو الأسفل والشحنة ${run.q > 0 ? 'موجبة' : 'سالبة'}.'),
        CodeText('F = q E = $q × ${sci(run.e!)} ${sciEq(run.electricForce)} N'),
        title('السرعة التي تمر دون انحراف'),
        const CodeText('q v B = q E'),
        CodeText('v = E / B = ${sci(run.e!)} / $b ${sciEq(run.passSpeed)} m/s'),
        prose(selectorReason(run)),
      ],
      if (run.circles) ...[
        title('نصف قطر المسار'),
        prose('القوة المغناطيسية هي القوة المركزية:'),
        const CodeText('q v B = m v² / r'),
        const CodeText('r = m v / (q B)'),
        CodeText('r = $m × $v / ($q × $b)'),
        CodeText('r ${sciEq(run.radius)} m'),
        title('الزمن الدوري والتردد الزاوي'),
        CodeText('T = 2π m / (q B) ${sciEq(run.period)} s'),
        CodeText('ω = v / r = q B / m ${sciEq(run.omega)} rad/s'),
      ],
      if (!run.selector) ...[
        title('الطاقة الحركية'),
        prose(run.force == 0
            ? 'لا قوة تؤثر في الجسيم، فلا تتغير سرعته ولا طاقته الحركية.'
            : 'القوة عمودية على السرعة، فلا تبذل شغلاً: يتغير اتجاه السرعة، ويبقى مقدارها كما هو، فتبقى الطاقة الحركية ثابتة.'),
        CodeText('K = ½ m v² ${sciEq(run.kinetic)} J'),
      ],
      if (run.circles && _previous != null && _previous!.circles) ..._beside(theme, _previous!),
      const SizedBox(height: 16),
      LabNote('الخلاصة', child: Text(_lesson, style: const TextStyle(height: 1.6))),
      if (run.circles) ...[
        title('ماذا لو؟'),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          OutlinedButton(onPressed: () => _set(run.copyWith(v: run.v * 2)), child: const Text('ضاعف السرعة')),
          OutlinedButton(onPressed: () => _set(run.copyWith(b: run.b * 2)), child: const Text('ضاعف المجال')),
          OutlinedButton(onPressed: () => _set(run.copyWith(bDir: -run.bDir)), child: const Text('اعكس المجال')),
        ]),
      ],
      const SizedBox(height: 16),
      OutlinedButton.icon(
        onPressed: _practise,
        icon: const Icon(Icons.history_edu),
        label: const Text('حلّ أسئلة القوة المغناطيسية السابقة'),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => _set(run),
        icon: const Icon(Icons.tune),
        label: const Text('غيّر الأرقام وجرّب من جديد'),
      ),
    ];
  }

  /// This circle and the one watched before it.
  List<Widget> _beside(ThemeData theme, MagRun before) {
    final run = _run;
    bool same(double a, double b) => (a / b - 1).abs() < 1e-9;
    final particle = before.particle == run.particle, v = same(before.v, run.v), b = same(before.b, run.b);
    if (particle && v && b) return const [];
    TableRow row(String name, String was, String now, {bool head = false}) => TableRow(children: [
      for (final (i, text) in [name, was, now].indexed)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Text(
            text,
            textDirection: i == 0 || head ? null : TextDirection.ltr,
            textAlign: i == 0 ? TextAlign.start : TextAlign.center,
            style: TextStyle(fontWeight: head || i > 0 ? FontWeight.w600 : null),
          ),
        ),
    ]);
    return [
      const Divider(height: 32),
      Text('هذه التجربة والتي قبلها', style: theme.textTheme.titleMedium),
      Table(
        border: TableBorder(horizontalInside: BorderSide(color: theme.colorScheme.outlineVariant)),
        columnWidths: const {0: FlexColumnWidth(1.1)},
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          row('', 'السابقة', 'الآن', head: true),
          if (!particle) row('الجسيم', before.particle.name, run.particle.name, head: true),
          row('السرعة', '${sci(before.v)} m/s', '${sci(run.v)} m/s'),
          row('المجال', '${sci(before.b)} T', '${sci(run.b)} T'),
          row('نصف القطر', '${sci(before.radius)} m', '${sci(run.radius)} m'),
          row('الزمن الدوري', '${sci(before.period)} s', '${sci(run.period)} s'),
        ],
      ),
      if (particle && !v && b)
        const Text(
          'تغيّرت السرعة وحدها: تغيّر نصف القطر بالنسبة نفسها، وبقي الزمن الدوري كما هو.',
          style: TextStyle(height: 1.6),
        ),
      if (particle && v && !b)
        const Text(
          'تغيّر المجال وحده: نصف القطر والزمن الدوري يتناسبان معه عكسياً.',
          style: TextStyle(height: 1.6),
        ),
    ];
  }

  String get _lesson => _run.selector
      ? 'منتقي السرعات يمرر الجسيمات المشحونة التي سرعتها E / B فقط، مهما كانت شحنتها أو كتلتها. الأسرع ينحرف باتجاه القوة المغناطيسية، والأبطأ باتجاه القوة الكهربائية.'
            .replaceFirst('E / B', '\u202AE / B\u202C')
      : _run.circles
      ? 'الشحنة التي تدخل عمودياً على مجال مغناطيسي منتظم تتحرك في دائرة: يتغير اتجاه سرعتها وزخمها، ولا يتغير مقدار سرعتها ولا طاقتها الحركية.'
      : _run.q == 0
      ? 'المجال المغناطيسي لا يؤثر إلا في جسيم مشحون ومتحرك.'
      : 'الشحنة التي تتحرك موازية لخطوط المجال المغناطيسي أو بعكسها لا تتأثر بقوة مغناطيسية.';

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
            color: _chosen == q.answer
                ? (dark ? Colors.green.shade300 : Colors.green.shade800)
                : (dark ? Colors.red.shade300 : Colors.red.shade800),
          ),
        ),
        for (final line in q.explanation.split('\n'))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: line.contains(RegExp('[\u0600-\u06FF]'))
                ? Text(bidiProse(line), style: const TextStyle(height: 1.6))
                : CodeText(line),
          ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _set(q.run, rebase: true),
          icon: const Icon(Icons.science_outlined),
          label: const Text('شاهد هذا السؤال في التجربة'),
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

/// One quantity, moved between simple multiples of [base]: doubling it, the
/// usual question in the papers, is a couple of taps.
class _Stops extends StatelessWidget {
  final String symbol, name, unit;
  final double value, base;
  final ValueChanged<double> onChanged;
  const _Stops(this.symbol, this.name, this.unit, this.value, this.base, this.onChanged);

  @override
  Widget build(BuildContext context) {
    bool same(double a, double b) => (a / b - 1).abs() < 1e-9;
    final stops = [for (final f in [.25, .5, .75, 1.0, 1.5, 2.0, 3.0, 4.0]) f * base];
    if (!stops.any((s) => same(s, value))) stops.add(value);
    stops.sort();
    final at = stops.indexWhere((s) => same(s, value));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 4),
      Text(bidiProse('$name: $symbol = ${sci(value)} $unit'), style: const TextStyle(fontWeight: FontWeight.w600)),
      Directionality(
        textDirection: TextDirection.ltr,
        child: Row(children: [
          IconButton(
            tooltip: 'أنقص $name',
            visualDensity: VisualDensity.compact,
            onPressed: at > 0 ? () => onChanged(stops[at - 1]) : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Expanded(
            child: Slider(
              value: at.toDouble(),
              max: stops.length - 1,
              divisions: stops.length - 1,
              semanticFormatterCallback: (i) => '$name ${sci(stops[i.round()])}',
              onChanged: (i) {
                if (i.round() != at) onChanged(stops[i.round()]);
              },
            ),
          ),
          IconButton(
            tooltip: 'زِد $name',
            visualDensity: VisualDensity.compact,
            onPressed: at < stops.length - 1 ? () => onChanged(stops[at + 1]) : null,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ]),
      ),
    ]);
  }
}

const _electric = Color(0xFF2E7D32);

/// The field, the particle and its path. A field across the page is drawn with
/// × or •; one along the page with lines, and the page is then seen at a
/// slant, so that a path towards the viewer shows.
class _ScenePainter extends CustomPainter {
  final MagRun run;
  final MagRun? ghost;
  final Animation<double> time;

  /// False while the student guesses: the picture must not give the answer.
  final bool reveal;
  final Color ink, paper;
  final TextStyle style;
  final bool dark;
  _ScenePainter(this.run, this.ghost, this.time, this.reveal, this.ink, this.paper, this.style, {required this.dark})
    : super(repaint: time);

  Color _tint(Color c) => dark ? Color.lerp(c, Colors.white, .4)! : c;

  static Offset _flat(double x, double y, double z) => Offset(x - .55 * z, -(y - .4 * z));
  static Offset _of(Dir d) => _flat(d.x.toDouble(), d.y.toDouble(), d.z.toDouble());

  @override
  void paint(Canvas canvas, Size size) => run.selector ? _plates(canvas, size) : _fieldOnly(canvas, size);

  void _fieldOnly(Canvas canvas, Size size) {
    _fieldMarks(canvas, Offset.zero & size);
    if (run.bDir.z == 0) _axes(canvas, size);
    final middle = size.center(Offset.zero);
    if (!reveal) {
      _arrow(canvas, middle, _of(run.vDir) * 48, _blue, 'v');
      _particle(canvas, middle);
      return;
    }
    if (!run.circles) {
      final way = _of(run.vDir), length = (run.vDir.x != 0 ? size.width : size.height) * .62;
      final from = middle - way * (length / 2), at = from + way * (length * time.value);
      canvas.drawLine(from, at, _line(_tint(_grey), 2.5));
      _arrow(canvas, at, way * 36, _blue, 'v');
      _particle(canvas, at);
      return;
    }
    final g = ghost;
    List<Offset> turn(MagRun r) => [for (var i = 0; i <= 90; i++) _point(r, i / 90)];
    final mine = turn(run), old = g == null ? const <Offset>[] : turn(g);
    var box = Rect.fromPoints(mine.first, mine.first);
    for (final p in [...mine, ...old]) {
      box = box.expandToInclude(Rect.fromPoints(p, p));
    }
    // Room around the path for the arrows and their names.
    final scale = min((size.width - 110) / box.width, (size.height - 76) / box.height);
    Offset place(Offset p) => middle + (p - box.center) * scale;

    if (g != null) {
      final path = Path()..addPolygon([for (final p in old) place(p)], false);
      for (final part in path.computeMetrics()) {
        for (var d = 0.0; d < part.length; d += 9) {
          canvas.drawPath(part.extractPath(d, d + 5), _line(_tint(_grey).withValues(alpha: .8), 1.5));
        }
      }
      // It keeps its own period, so the student sees who finishes first.
      final turns = time.value * run.period / g.period;
      canvas.drawCircle(place(_point(g, turns >= 1 ? 1 : turns)), 5, Paint()..color = _tint(_grey));
    }

    final t = time.value, shown = (t * 90).floor();
    canvas.drawPath(
      Path()..addPolygon([for (final p in mine.take(shown + 1)) place(p), place(_point(run, t))], false),
      _line(_tint(_grey), 2.5),
    );
    final a = 2 * pi * t, v = _of(run.vDir), f = _of(run.forceDir), at = place(_point(run, t));
    _arrow(canvas, at, (v * cos(a) + f * sin(a)) * 36, _blue, 'v');
    _arrow(canvas, at, (f * cos(a) - v * sin(a)) * 36, _orange, 'F');
    _particle(canvas, at);
  }

  static Offset _point(MagRun r, double t) {
    final (x, y, z) = r.at(t);
    return _flat(x, y, z);
  }

  void _plates(Canvas canvas, Size size) {
    const left = 58.0, top = 14.0, thick = 18.0;
    final right = size.width - 24, bottom = size.height - top;
    final gap = Rect.fromLTRB(left, top + thick, right, bottom - thick);
    _fieldMarks(canvas, gap);
    for (final (y, sign, color) in [(top, '+', _red), (bottom - thick, '−', _blue)]) {
      canvas.drawRRect(
        RRect.fromLTRBR(left, y, right, y + thick, const Radius.circular(4)),
        Paint()..color = _tint(color).withValues(alpha: .25),
      );
      for (var x = left + 16; x < right - 6; x += 32) {
        _text(canvas, sign, Offset(x, y + thick / 2), _tint(color), 15);
      }
    }
    for (var x = left + 40; x < right; x += 64) {
      _arrow(canvas, Offset(x, gap.top + 4), Offset(0, gap.height - 10), _electric.withValues(alpha: .45), '', width: 1.5);
    }
    _text(canvas, 'E', Offset(left + 52, gap.bottom - 14), _tint(_electric), 13);

    final entry = Offset(left, gap.center.dy);
    if (!reveal) {
      final at = entry - const Offset(38, 0);
      _arrow(canvas, at, const Offset(40, 0), _blue, 'v');
      _particle(canvas, at);
      return;
    }
    // Two units of the exact path span the plates; its height is stretched to fit.
    final across = gap.width / 2, half = gap.height / 2 - 9;
    const tall = 95.0;
    Offset point(double a) {
      final (x, y) = run.between(a);
      return entry + Offset(x * across, -y * tall);
    }

    var end = 0.0;
    var hit = false;
    while (end < 7 && point(end).dx < right && !hit) {
      end += .01;
      hit = (point(end).dy - entry.dy).abs() >= half;
    }
    const wait = .18;
    final t = time.value, start = entry - const Offset(38, 0);
    final inside = t < wait ? 0.0 : (t - wait) / (1 - wait) * end;
    final at = t < wait ? Offset.lerp(start, entry, t / wait)! : point(inside);
    canvas.drawPath(
      Path()..addPolygon([start, if (t >= wait) for (var a = 0.0; a < inside; a += .02) point(a), at], false),
      _line(_tint(_grey), 2.5),
    );
    if (t < wait) {
      _arrow(canvas, at, const Offset(36, 0), _blue, 'v');
    }
    // The two forces at the entrance, to the same scale.
    final strongest = max(run.force, run.electricForce);
    _arrow(canvas, entry, _of(run.forceDir) * (46 * run.force / strongest), _orange, 'F', sub: 'B');
    _arrow(canvas, entry, _of(run.electricDir) * (46 * run.electricForce / strongest), _electric, 'F', sub: 'E');
    if (t == 1 && hit) canvas.drawCircle(at, 16, Paint()..color = const Color(0xFFFFB300).withValues(alpha: .45));
    _particle(canvas, at);
  }

  static const _red = Color(0xFFC62828);

  void _fieldMarks(Canvas canvas, Rect area) {
    final color = ink.withValues(alpha: .28);
    final b = run.bDir;
    if (b.z != 0) {
      const gap = 34.0;
      final paint = _line(color, 1.5);
      for (var x = area.left + gap / 2; x < area.right; x += gap) {
        for (var y = area.top + gap / 2; y < area.bottom; y += gap) {
          if (b.z > 0) {
            canvas.drawCircle(Offset(x, y), 2.6, Paint()..color = color);
          } else {
            canvas
              ..drawLine(Offset(x - 4, y - 4), Offset(x + 4, y + 4), paint)
              ..drawLine(Offset(x - 4, y + 4), Offset(x + 4, y - 4), paint);
          }
        }
      }
    } else {
      final way = _of(b), flat = b.x != 0;
      for (var s = 21.0; s < (flat ? area.height : area.width); s += 42) {
        final middle = flat ? Offset(area.center.dx, s) : Offset(s, area.center.dy);
        final length = (flat ? area.width : area.height) - 20;
        _arrow(canvas, middle - way * (length / 2), way * length, color, '', width: 1.5);
      }
    }
    // On a patch of its own, clear of the marks.
    final name = Offset(area.right - 15, area.top + 15);
    canvas.drawCircle(name, 12, Paint()..color = paper);
    _text(canvas, 'B', name, ink, 15);
  }

  /// Which way x, y and z go in the slanted picture.
  void _axes(Canvas canvas, Size size) {
    final at = Offset(34, size.height - 30);
    for (final (d, name) in [(Dir.right, 'x'), (Dir.up, 'y'), (Dir.out, 'z')]) {
      _arrow(canvas, at, _of(d) * 20, ink.withValues(alpha: .7), name, width: 1.5);
    }
  }

  void _particle(Canvas canvas, Offset at) {
    final q = run.q;
    canvas.drawCircle(at, 10, Paint()..color = q > 0 ? _red : q < 0 ? _blue : _grey);
    _text(canvas, q > 0 ? '+' : q < 0 ? '−' : '0', at, Colors.white, 15);
  }

  Paint _line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  void _arrow(Canvas canvas, Offset from, Offset by, Color color, String name, {double width = 3, String sub = ''}) {
    final length = by.distance;
    if (length < 1) return;
    final paint = _line(name.isEmpty ? color : _tint(color), width), to = from + by, back = by / length * (width * 2.2);
    canvas.drawLine(from, to, paint);
    for (final turn in [.6, -.6]) {
      canvas.drawLine(
        to, to - Offset(back.dx * cos(turn) - back.dy * sin(turn), back.dx * sin(turn) + back.dy * cos(turn)), paint,
      );
    }
    if (name.isNotEmpty) _text(canvas, name, to + by / length * 11, paint.color, 14, sub: sub);
  }

  void _text(Canvas canvas, String text, Offset middle, Color color, double size, {String sub = ''}) {
    final t = TextPainter(
      text: TextSpan(
        text: text,
        children: [if (sub.isNotEmpty) TextSpan(text: sub, style: TextStyle(fontSize: size * .7))],
        style: style.copyWith(color: color, fontSize: size, fontWeight: FontWeight.bold, height: 1.1),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    t.paint(canvas, middle - Offset(t.width / 2, t.height / 2));
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.run != run || old.ghost != ghost || old.reveal != reveal || old.ink != ink || old.dark != dark;
}
