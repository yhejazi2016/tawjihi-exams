import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../celebrate.dart';
import '../math_text.dart';
import '../models.dart';
import '../secant.dart';
import '../ui.dart';
import 'lab_parts.dart';
import 'secant_plot.dart';
import 'units_screen.dart';

/// From the secant to the tangent: the student moves ب towards أ and watches
/// the average rate of change become the derivative.
class SecantScreen extends StatefulWidget {
  /// The literary book gives the limit "for information only" and has no
  /// tangent equations, so the experiment leaves them out.
  final bool literary;

  /// The numbers of the question it was opened from, and where they come from.
  final Secant? preset;
  final String? note;
  final Random? random;
  const SecantScreen({super.key, required this.literary, this.preset, this.note, this.random});
  @override
  State<SecantScreen> createState() => _SecantScreenState();
}

enum _Step {
  guess('خمّن'),
  run('شغّل'),
  compare('قارن'),
  challenge('تحدَّ نفسك');

  final String label;
  const _Step(this.label);
}

const _signs = ['سالب', 'صفر', 'موجب'];
const _changes = ['يقل', 'يبقى كما هو', 'يزيد'];
const _guessed = [
  (r'متوسط التغير بين $أ$ و $ب$', _signs),
  (r'ميل القاطع عندما تقترب $ب$ من $أ$', _changes),
  (r'ميل المماس عند $أ$', _signs),
];

/// How near ب comes to أ. It never lands on it: Δس would be zero.
const _nearest = .01;

class _SecantScreenState extends State<SecantScreen> with SingleTickerProviderStateMixin {
  late final _random = widget.random ?? Random();
  late final AnimationController _move = AnimationController(vsync: this, duration: const Duration(milliseconds: 3500))
    ..addListener(() => _setH(_moveFrom.sign * _moveFrom.abs() * pow(_nearest / _moveFrom.abs(), _move.value)));
  double _moveFrom = 1;

  late Secant _s = widget.preset ?? samples.first.start;
  late double _h = _s.dx;
  _Step _step = _Step.guess;

  /// ب has come close enough to أ for the tangent to appear.
  bool _seen = false;
  bool _zoom = false;
  final _guess = <int?>[null, null, null];

  SecantChallenge? _challenge;
  int _turn = 0;
  int? _chosen;

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  late PlotView _view = PlotView.of(_s);

  /// Where ب may go: on the same piece of the curve, inside the picture.
  (double, double) get _range {
    final (lo, hi) = _s.curve.around(_s.x1);
    final gap = _s.curve.over == 0 ? 0 : .2;
    return (max(_view.x0, lo + gap), min(_view.x1, hi - gap));
  }

  void _set(Secant s) {
    _move.stop();
    setState(() {
      _s = s;
      _h = s.dx;
      _view = PlotView.of(s);
      _guess.fillRange(0, 3, null);
      _seen = _zoom = false;
      _step = _Step.guess;
    });
  }

  void _setH(double h) {
    final (lo, hi) = _range;
    h = h.clamp(lo - _s.x1, hi - _s.x1);
    if (h.abs() < _nearest) h = h < 0 ? -_nearest : _nearest;
    // At the very end of a curve there is only one side.
    if (_s.x1 + h < lo || _s.x1 + h > hi) h = -h;
    setState(() {
      _h = h;
      if (h.abs() <= .1 + 1e-9) _seen = true;
    });
  }

  void _go(_Step step) {
    _move.stop();
    setState(() => _step = step);
    if (step == _Step.guess) setState(() => _h = _s.dx);
    if (step == _Step.challenge && _challenge == null) _newChallenge();
  }

  void _newChallenge() => setState(() {
    _challenge = SecantChallenge.make(_turn++, _random, literary: widget.literary);
    _chosen = null;
  });

  bool _open(_Step s) => switch (s) {
    _Step.guess || _Step.challenge => true,
    _Step.run => _seen || !_guess.contains(null),
    _Step.compare => _seen,
  };

  List<int> get _actual {
    int sign(double x) => x.abs() < 1e-9 ? 1 : x.sign.toInt() + 1;
    return [sign(_s.rate), sign(_s.tangent - _s.rate), sign(_s.tangent)];
  }

  /// The derivative by the rule, unless the branch has not studied that rule.
  bool get _hasRule =>
      !widget.literary || _s.curve.root == 0 || (_s.curve.inner == 1 && _s.curve.offset == 0);

  /// Past questions: those tied to the experiment first, then the topic.
  Future<void> _practise() async {
    final messenger = ScaffoldMessenger.of(context);
    final (id, title, topics) = widget.literary
        ? ('mathlit', 'متوسط التغير والمشتقة', {'mathlit-rate'})
        : ('math', 'متوسط التغير والمماس', {'math-rate', 'math-tangent'});
    try {
      final items = await loadSubjectItems((await loadCatalog()).subject(id)!);
      bool tied(PracticeItem i) => i.question.lab?['kind'] == 'secant';
      final order = [
        ...practiceOrder([...items.where(tied)]),
        ...practiceOrder([...items.where((i) => !tied(i) && topics.contains(i.question.topic))]),
      ];
      if (mounted) startPractice(context, title, order.take(sessionSize).toList());
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('تعذّر تحميل الأسئلة')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // The curve stays in sight while ب moves, if there is room.
    final pinned = MediaQuery.sizeOf(context).height >= 600;
    final plot = _step == _Step.challenge ? const SizedBox.shrink() : _plot(context);
    Widget narrow(Widget child) =>
        Center(heightFactor: 1, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: child));
    return Scaffold(
      appBar: AppBar(title: const Text('المختبر: من القاطع إلى المماس')),
      body: Column(children: [
        narrow(LabSteps(
          [for (final s in _Step.values) s.label],
          _step.index,
          open: (i) => _open(_Step.values[i]),
          go: (i) => _go(_Step.values[i]),
        )),
        if (pinned) narrow(plot),
        Expanded(
          child: narrow(ListView(
            key: ValueKey(_step),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (!pinned) plot,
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

  Widget _plot(BuildContext context) {
    final running = _step == _Step.run;
    final s = _s.to(_s.x1 + _h);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: SecantPlot(
        s,
        view: running && _zoom ? PlotView.near(s) : _view,
        height: (MediaQuery.sizeOf(context).height * .36).clamp(200, 340),
        secant: _step != _Step.guess,
        tangent: _step != _Step.guess && _seen,
        onDrag: running && !_zoom
            ? (x) {
                _move.stop();
                _setH(((x - _s.x1) * 100).round() / 100);
              }
            : null,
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
      _Step.guess when _guess.contains(null) => button('أكمل تخميناتك الثلاثة لتشغّل التجربة', null),
      _Step.guess => button('ارسم القاطع وابدأ', () => _go(_Step.run)),
      _Step.run when !_seen => button('قرّب ب من أ حتى يظهر المماس', null),
      _Step.run => button('قارن بتخمينك', () => _go(_Step.compare)),
      _Step.compare => button('تحدَّ نفسك بسؤال جديد', () => _go(_Step.challenge)),
      // Where the experiment leads: the questions of past ministry papers.
      _Step.challenge => button(_practiseLabel, _practise),
    };
  }

  String get _practiseLabel => widget.literary
      ? 'حلّ أسئلة متوسط التغير في الامتحانات السابقة'
      : 'حلّ أسئلة متوسط التغير والمماس في الامتحانات السابقة';

  // 1. Choose the curve and the points, and guess.

  List<Widget> _guessPanel(BuildContext context) {
    final theme = Theme.of(context);
    final preset = widget.preset;
    final sample = samples.where((p) => identical(p.start.curve, _s.curve)).firstOrNull;
    final (lo, hi) = _s.curve.around(_s.x1);
    final edge = _s.curve.isPolynomial ? 0 : .5;
    // A question's own points are always within reach.
    final least = min(max(sample?.min ?? -5, lo + edge), min(_s.x1, _s.x2)).toDouble();
    final most = max(min((sample?.max ?? 5) + 1, hi - edge), max(_s.x1, _s.x2)).toDouble();
    return [
      if (preset != null)
        LabNote(
          'التجربة مضبوطة على سؤالك',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (widget.note != null) MathText(widget.note!, style: const TextStyle(height: 1.6)),
            if (!identical(_s, preset))
              TextButton.icon(
                onPressed: () => _set(preset),
                icon: const Icon(Icons.restart_alt),
                label: const Text('أعد أرقام السؤال'),
              ),
          ]),
        ),
      const SizedBox(height: 10),
      MathText('\$ق(س) = ${_s.curve.formula}\$', style: theme.textTheme.titleLarge),
      const SizedBox(height: 8),
      Text('اختر اقتراناً آخر', style: theme.textTheme.bodySmall),
      Wrap(spacing: 8, children: [
        for (final p in samples)
          ChoiceChip(
            label: MathText('\$${p.start.curve.formula}\$'),
            selected: p == sample,
            onSelected: (_) => _set(p.start),
          ),
      ]),
      const SizedBox(height: 12),
      _PointControl(
        name: 'أ', symbol: 'س_١', color: PlotColors.a(context), value: _s.x1, min: least, max: most, avoid: _s.x2,
        onChanged: (x) => _set(Secant(_s.curve, x, _s.x2)),
      ),
      _PointControl(
        name: 'ب', symbol: 'س_٢', color: PlotColors.b(context), value: _s.x2, min: least, max: most, avoid: _s.x1,
        onChanged: (x) => _set(Secant(_s.curve, _s.x1, x)),
      ),
      const Divider(height: 28),
      Text('ماذا تتوقع؟', style: theme.textTheme.titleMedium),
      const SizedBox(height: 4),
      const MathText(
        r'القاطع مستقيم يمر بالنقطتين $أ$ و $ب$ ، والمماس يلامس المنحنى عند $أ$.',
        style: TextStyle(height: 1.6),
      ),
      for (final (i, (title, options)) in _guessed.indexed)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            MathText(title),
            Wrap(spacing: 8, children: [
              for (final (o, text) in options.indexed)
                ChoiceChip(
                  key: ValueKey('guess-$i-$o'),
                  label: Text(text),
                  selected: _guess[i] == o,
                  onSelected: (_) => setState(() => _guess[i] = o),
                ),
            ]),
          ]),
        ),
    ];
  }

  // 2. Move ب towards أ.

  List<Widget> _runPanel(BuildContext context) {
    final theme = Theme.of(context);
    final s = _s.to(_s.x1 + _h);
    final (lo, hi) = _range;
    final next = [1.0, .5, .1, _nearest].where((v) => v < _h.abs() - 1e-9).firstOrNull;
    return [
      Row(children: [
        MathText(r'حرّك $ب$', style: TextStyle(color: PlotColors.b(context), fontWeight: FontWeight.bold)),
        Expanded(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Slider(
              value: s.x2.clamp(lo, hi),
              min: lo,
              max: hi,
              activeColor: PlotColors.b(context),
              semanticFormatterCallback: (v) => 'ب عند ${decimal(v, 2)}',
              onChanged: (x) {
                _move.stop();
                _setH(((x - _s.x1) * 100).round() / 100);
              },
            ),
          ),
        ),
      ]),
      Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
        OutlinedButton.icon(
          onPressed: next == null
              ? null
              : () {
                  _move.stop();
                  _setH(_h.sign * next);
                },
          icon: const Icon(Icons.compress),
          label: const Text('أقرب'),
        ),
        OutlinedButton.icon(
          onPressed: next == null
              ? null
              : () {
                  _moveFrom = _h;
                  _move.forward(from: 0);
                },
          icon: const Icon(Icons.play_arrow),
          label: const Text('قرّبها ببطء'),
        ),
        OutlinedButton.icon(
          onPressed: () {
            _move.stop();
            _setH(_s.dx);
          },
          icon: const Icon(Icons.replay),
          label: const Text('أعدها'),
        ),
        FilterChip(
          avatar: _zoom ? null : const Icon(Icons.zoom_in),
          label: const MathText(r'كبّر حول $أ$'),
          selected: _zoom,
          onSelected: (v) => setState(() => _zoom = v),
        ),
      ]),
      const SizedBox(height: 12),
      MathText('\$Δس = س_٢ − س_١ ${equalsDecimal(s.dx)}\$', style: theme.textTheme.titleMedium),
      const SizedBox(height: 4),
      MathText('\$Δص = ق(س_٢) − ق(س_١) ${equalsDecimal(s.dy)}\$', style: theme.textTheme.titleMedium),
      const SizedBox(height: 4),
      MathText(
        'متوسط التغير \$= \\frac{Δص}{Δس} ${equalsDecimal(s.rate)}\$',
        key: const ValueKey('rate'),
        style: theme.textTheme.titleLarge?.copyWith(color: PlotColors.b(context), fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 12),
      if (!_seen)
        const MathText(
          r'متوسط التغير هو ميل القاطع. اسحب $ب$ على المنحنى نحو $أ$ ، وراقب العدد: إلى ماذا يقترب؟',
          style: TextStyle(height: 1.6),
        )
      else
        LabNote(
          'ظهر المماس',
          child: MathText(
            'الخط المتقطع هو المماس عند \$أ\$ ، وميله \$${equals(s.tangent)}\$\n'
            '${_s.curve.isLine ? 'المنحنى هنا مستقيم، فالقاطع والمماس ينطبقان عليه.' : r'جرّب الجهة الأخرى من $أ$ : هل يقترب الميل من العدد نفسه؟'}',
            style: const TextStyle(height: 1.6),
          ),
        ),
    ];
  }

  // 3. Compare with the guess, and with the rule.

  List<Widget> _comparePanel(BuildContext context) {
    final theme = Theme.of(context);
    final s = _s, actual = _actual;
    const line = TextStyle(height: 1.8, fontSize: 16);
    return [
      if (!_guess.contains(null)) ...[
        Text('تخمينك وما حدث', style: theme.textTheme.titleMedium),
        for (final (i, (title, options)) in _guessed.indexed)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              _guess[i] == actual[i] ? Icons.check_circle : Icons.cancel,
              color: _guess[i] == actual[i] ? Colors.green : Colors.red,
              semanticLabel: _guess[i] == actual[i] ? 'تخمين صحيح' : 'تخمين غير صحيح',
            ),
            title: MathText('$title: ${options[actual[i]]}'),
            subtitle: _guess[i] == actual[i] ? null : Text('خمّنت: ${options[_guess[i]!]}'),
          ),
        const Divider(height: 24),
      ],
      MathText(r'متوسط التغير بين $أ$ و $ب$', style: theme.textTheme.titleMedium),
      const SizedBox(height: 4),
      MathText('\$${s.working}\$', style: line),
      const Divider(height: 24),
      MathText(r'كلما اقتربت $ب$ من $أ$', style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      _table(context),
      const Divider(height: 24),
      MathText(r'المشتقة عند $أ$', style: theme.textTheme.titleMedium),
      const SizedBox(height: 4),
      if (_hasRule) ...[
        MathText('\$ق′(س) = ${s.curve.derivative}\$', style: line),
        MathText('\$ق′(${exact(s.x1)}) ${equals(s.tangent)}\$', style: line),
      ] else
        MathText('العدد الذي يقترب منه الميل \$${equals(s.tangent)}\$', style: line),
      if (!widget.literary) ...[
        if (s.curve.isPolynomial) ...[
          const SizedBox(height: 8),
          MathText(
            'ومن التعريف، متوسط التغير من \$${exact(s.x1)}\$ إلى \$${exact(s.x1)} + هـ\$ يساوي:\n'
            '\$${s.rateInH}\$\n'
            'وعندما تقترب \$هـ\$ من الصفر يبقى \$${exact(s.tangent)}\$',
            style: line,
          ),
        ],
        const SizedBox(height: 8),
        MathText('معادلة المماس: \$${s.tangentLine}\$', style: line),
        MathText(
          s.tangent.abs() < 1e-9
              ? 'المماس أفقي، فالعمودي عليه رأسي: \$س = ${exact(s.x1)}\$'
              : 'ميل العمودي على المماس \$= \\frac{−١}{ق′(${exact(s.x1)})} ${equals(-1 / s.tangent)}\$',
          style: line,
        ),
      ],
      const SizedBox(height: 16),
      LabNote(
        'الخلاصة',
        child: MathText(
          s.curve.isLine
              ? 'منحنى الاقتران الخطي مستقيم، فمتوسط التغير بين أي نقطتين عليه يساوي ميله، ويساوي مشتقته عند كل نقطة.'
              : r'متوسط التغير هو ميل القاطع. عندما تقترب $ب$ من $أ$ تقترب $Δس$ و $Δص$ من الصفر، أما ناتج قسمتهما فيقترب من ميل المماس، وهو المشتقة عند $أ$.',
          style: const TextStyle(height: 1.6),
        ),
      ),
      if (widget.literary) ...[
        const SizedBox(height: 8),
        const LabNote(
          'المطلوب منك في الأدبي والشرعي',
          child: MathText(
            r'حساب متوسط التغير وميل القاطع، وإيجاد المشتقة بالقواعد. أما تعريف المشتقة بالنهاية فمكتوب في كتابك أنه «للعلم فقط».',
            style: TextStyle(height: 1.6),
          ),
        ),
      ],
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: _practise,
        icon: const Icon(Icons.history_edu),
        label: Text(_practiseLabel, textAlign: TextAlign.center),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => _set(_s),
        icon: const Icon(Icons.tune),
        label: const Text('غيّر الاقتران أو النقطتين'),
      ),
    ];
  }

  /// The slope from both sides, nearer and nearer.
  Widget _table(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (lo, hi) = _s.curve.around(_s.x1);
    Widget cell(String text, {bool head = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: MathText(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(fontWeight: head ? FontWeight.bold : null),
      ),
    );
    String rate(double h) {
      final x = _s.x1 + h;
      if (!_s.curve.joins(_s.x1, x) || x <= lo || x >= hi) return '—';
      return '\$${decimal(_s.to(x).rate)}\$';
    }

    return Table(
      border: TableBorder.all(color: scheme.outlineVariant, borderRadius: BorderRadius.circular(8)),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: BoxDecoration(color: scheme.surfaceContainerHigh),
          children: [
            cell(r'المسافة $|Δس|$', head: true),
            cell(r'الميل و $ب$ يمين $أ$', head: true),
            cell(r'الميل و $ب$ يسار $أ$', head: true),
          ],
        ),
        for (final h in const [1.0, .5, .1, .01])
          TableRow(children: [cell('\$${decimal(h)}\$'), cell(rate(h)), cell(rate(-h))]),
      ],
    );
  }

  // 4. A new question.

  List<Widget> _challengePanel(BuildContext context) {
    final theme = Theme.of(context);
    final q = _challenge!;
    final answered = _chosen != null;
    final dark = theme.brightness == Brightness.dark;
    return [
      Text('سؤال تدريبي من التطبيق، وليس سؤالاً وزارياً', style: theme.textTheme.bodySmall),
      const SizedBox(height: 8),
      MathText(q.text, style: theme.textTheme.titleMedium?.copyWith(height: 1.9)),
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
              Expanded(child: MathText(text, style: const TextStyle(fontSize: 16))),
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
        MathText('الحل:\n${q.explanation}', style: const TextStyle(height: 1.8)),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _set(q.setup),
          icon: const Icon(Icons.show_chart),
          label: const Text('شاهد هذا السؤال على الرسم'),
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

/// Where a point stands on the curve, in half steps.
class _PointControl extends StatelessWidget {
  final String name, symbol;
  final Color color;
  final double value, min, max;

  /// The other point's place: two points make a secant only when apart.
  final double avoid;
  final ValueChanged<double> onChanged;
  const _PointControl({
    required this.name,
    required this.symbol,
    required this.color,
    required this.value,
    required this.min,
    required this.max,
    required this.avoid,
    required this.onChanged,
  });

  void _to(double v) {
    var next = (v * 2).round() / 2;
    if (next == avoid) next += next > value ? .5 : -.5;
    if (next < min || next > max || next == value || next == avoid) return;
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Row(children: [
      SizedBox(
        width: 88,
        child: MathText('\$$symbol = ${exact(value)}\$', style: TextStyle(fontWeight: FontWeight.w600, color: color)),
      ),
      IconButton(
        tooltip: 'حرّك $name يساراً',
        visualDensity: VisualDensity.compact,
        onPressed: value > min ? () => _to(value - .5) : null,
        icon: const Icon(Icons.remove_circle_outline),
      ),
      Expanded(
        child: Slider(
          value: value,
          min: min,
          max: max,
          activeColor: color,
          semanticFormatterCallback: (v) => 'النقطة $name عند ${decimal(v, 2)}',
          onChanged: _to,
        ),
      ),
      IconButton(
        tooltip: 'حرّك $name يميناً',
        visualDensity: VisualDensity.compact,
        onPressed: value < max ? () => _to(value + .5) : null,
        icon: const Icon(Icons.add_circle_outline),
      ),
    ]),
  );
}
