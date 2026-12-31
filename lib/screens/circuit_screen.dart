import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../celebrate.dart';
import '../circuit.dart';
import '../collision.dart' show approx, number;
import '../math_text.dart';
import '../models.dart';
import '../ui.dart';
import 'lab_parts.dart';
import 'units_screen.dart';

const _blue = Color(0xFF1565C0), _orange = Color(0xFFD84315);
const _steps = ['خمّن', 'شغّل', 'قارن', 'تحدَّ نفسك'];

const _ways = ['نحو a', 'نحو b', 'لا يمر تيار'];
const _most = ['الأيسر', 'الأوسط', 'الأيمن', 'أكثر من فرع بالتساوي'];
const _poles = ['أقل من قوتها الدافعة', 'يساويها', 'أكبر منها'];

const _ready = {
  'بطارية واحدة': Circuit([CircuitBranch(e: 12, r: 1, load: 2), CircuitBranch(load: 4), CircuitBranch(load: 12)]),
  'بطاريتان': Circuit([CircuitBranch(e: 18, r: 1, load: 2), CircuitBranch(load: 4), CircuitBranch(e: 16, r: 1, load: 3)]),
  'شحن بطارية': Circuit([CircuitBranch(e: 24, r: 1, load: 2), CircuitBranch(load: 12), CircuitBranch(e: 6, r: 1, load: 1)]),
};

/// Circuits of up to two loops: the student sets the batteries, resistors and
/// switches, guesses the currents, watches them and the potential round a loop,
/// compares Kirchhoff's working with the guess, then answers a new question.
class CircuitScreen extends StatefulWidget {
  /// The circuit of the question it was opened from, and where it comes from.
  final Circuit? preset;
  final String? note;
  final Random? random;
  const CircuitScreen({super.key, this.preset, this.note, this.random});
  @override
  State<CircuitScreen> createState() => _CircuitScreenState();
}

class _CircuitScreenState extends State<CircuitScreen> with SingleTickerProviderStateMixin {
  late final _random = widget.random ?? Random();
  late final _time = AnimationController(vsync: this, duration: const Duration(seconds: 7))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) setState(() => _seen = true);
    });
  late Circuit _circuit = widget.preset ?? _ready['بطاريتان']!;
  int _step = 0;

  /// The branch whose parts are being changed, and the loop being walked.
  int _branch = 0, _loop = 0;

  /// The circuit has been watched to the end since the last change.
  bool _seen = false;

  /// The last circuit watched before this one, to compare with.
  Circuit? _previous;

  final _guess = <int?>[null, null, null];

  CircuitChallenge? _challenge;
  int _turn = 0;
  int? _chosen;

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  void _set(Circuit circuit) => setState(() {
    if (_seen) _previous = _circuit;
    _circuit = circuit;
    _guess.fillRange(0, 3, null);
    _seen = false;
    _step = 0;
    _loop = 0;
    _time.value = 0;
  });

  void _edit(int i, CircuitBranch b) => _set(_circuit.change(i, b));

  bool _open(int step) => switch (step) {
    1 => _seen || (_circuit.problem == null && !_guess.contains(null)),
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
    _challenge = CircuitChallenge.make(_turn++, _random);
    _chosen = null;
  });

  /// The branch the first guess is about: the last battery when there are more
  /// than one, since it may be charging; otherwise the middle one.
  int get _asked {
    final live = [for (final i in _circuit.batteries) if (!_circuit.branches[i].open) i];
    return live.length > 1 ? live.last : 1;
  }

  /// The battery the third guess is about.
  int get _source => _circuit.batteries.lastWhere(
    (i) => !_circuit.branches[i].open,
    orElse: () => _circuit.batteries.last,
  );

  /// The questions tied to the experiment first, then the rest of the topic.
  Future<void> _practise() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final subject = (await loadCatalog()).subject('physics')!;
      final items = [
        for (final i in await loadSubjectItems(subject))
          if (i.question.topic == 'physics-circuits') i,
      ];
      bool tied(PracticeItem i) => i.question.lab?['kind'] == 'circuit';
      final order = [
        ...practiceOrder([...items.where(tied)]),
        ...practiceOrder([...items.where((i) => !tied(i))]),
      ];
      if (mounted) startPractice(context, 'الدارات وكيرتشوف', order.take(sessionSize).toList());
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('تعذّر تحميل الأسئلة')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // The circuit stays in sight while its parts change, if there is room.
    final pinned = MediaQuery.sizeOf(context).height >= 640;
    final scene = _step == 3
        ? _scene(context, _challenge!.circuit, reveal: false)
        : _scene(context, _circuit, reveal: _step != 0);
    Widget narrow(Widget child) =>
        Center(heightFactor: 1, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: child));
    return Scaffold(
      appBar: AppBar(title: const Text('المختبر: الدارات وكيرتشوف')),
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

  Widget _scene(BuildContext context, Circuit circuit, {required bool reveal}) {
    final theme = Theme.of(context);
    final loops = circuit.problem == null ? circuit.loops : const <(int, int)>[];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Semantics(
        label: _describe(circuit),
        child: Container(
          height: 244,
          width: double.infinity,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: CustomPaint(
            painter: _ScenePainter(
              circuit, _time,
              reveal: reveal && circuit.problem == null,
              loop: reveal && _step == 1 && loops.isNotEmpty ? loops[_loop] : null,
              picked: _step == 0 ? _branch : null,
              ink: theme.colorScheme.onSurface,
              accent: theme.colorScheme.primary,
              style: theme.textTheme.bodyMedium!,
              dark: theme.brightness == Brightness.dark,
            ),
          ),
        ),
      ),
    );
  }

  String _describe(Circuit circuit) => [
    'دارة من ثلاثة فروع بين النقطة a في الأعلى والنقطة b في الأسفل',
    for (final (i, b) in circuit.branches.indexed)
      [
        'الفرع ${Circuit.names[i]}',
        if (b.e != 0) 'بطارية ${number(b.e.abs())} فولت قطبها الموجب ${b.e > 0 ? 'نحو a' : 'نحو b'}',
        if (b.e != 0) 'مقاومتها الداخلية ${number(b.r)} أوم',
        'مقاومة ${number(b.load)} أوم',
        if (b.open) 'مفتاحه مفتوح',
      ].join('، '),
  ].join('. ');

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
      0 when _circuit.problem != null => button('عدّل الدارة لتشغّلها', null),
      0 when _guess.contains(null) => button('أكمل تخميناتك الثلاثة لتشغّل الدارة', null),
      0 => button('شغّل الدارة', () => _go(1)),
      1 => button('قارن بتخمينك', _seen ? () => _go(2) : null),
      2 => button('تحدَّ نفسك بسؤال جديد', () => _go(3)),
      _ => button('حلّ أسئلة الدارات السابقة', _practise),
    };
  }

  // 1. Set it up and guess.

  List<Widget> _guessPanel(BuildContext context) {
    final theme = Theme.of(context);
    final preset = widget.preset, circuit = _circuit, b = circuit.branches[_branch];
    final name = Circuit.names[_branch];
    return [
      if (preset != null)
        LabNote(
          'التجربة مضبوطة على سؤالك',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (widget.note != null) Text(bidiProse(widget.note!), style: const TextStyle(height: 1.6)),
            if (!identical(circuit, preset))
              TextButton.icon(
                onPressed: () => _set(preset),
                icon: const Icon(Icons.restart_alt),
                label: const Text('أعد دارة السؤال'),
              ),
          ]),
        ),
      _chips('دارات جاهزة', [
        for (final MapEntry(:key, :value) in _ready.entries) (key, identical(value, circuit), () => _set(value)),
      ]),
      _chips('اختر فرعاً لتغيّره', [
        for (final (i, n) in Circuit.names.indexed) (n, i == _branch, () => setState(() => _branch = i)),
      ]),
      const SizedBox(height: 8),
      _Stops(
        'ε', 'بطارية الفرع $name', 'V', b.e.abs(), const [0, 2, 4, 5, 6, 8, 9, 10, 12, 14, 15, 16, 18, 20, 24, 30, 36, 40],
        (e) => _edit(_branch, b.copyWith(e: b.e < 0 ? -e : e, r: e == 0 ? 0 : b.r)),
        none: 'بلا بطارية',
      ),
      if (b.e != 0) ...[
        _Stops(
          'r', 'مقاومتها الداخلية', 'Ω', b.r, const [0, .2, .5, 1, 1.5, 2, 3],
          (r) => _edit(_branch, b.copyWith(r: r)),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: () => _edit(_branch, b.copyWith(e: -b.e)),
            icon: const Icon(Icons.swap_vert),
            label: Text('اقلب البطارية (قطبها الموجب ${b.e > 0 ? 'نحو a' : 'نحو b'})'),
          ),
        ),
      ],
      _Stops(
        'R', 'مقاومة الفرع $name', 'Ω', b.load, const [0, 1, 2, 3, 4, 5, 6, 8, 9, 10, 12, 15, 18, 20, 24, 30],
        (load) => _edit(_branch, b.copyWith(load: load)),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('مفتاح الفرع $name'),
        subtitle: Text(b.open ? 'مفتوح، لا يمر تيار' : 'مغلق'),
        value: !b.open,
        onChanged: (on) => _edit(_branch, b.copyWith(open: !on)),
      ),
      const Divider(height: 32),
      if (circuit.problem case final problem?)
        LabVerdict(false, problem)
      else ...[
        Text('ماذا تتوقع؟', style: theme.textTheme.titleMedium),
        for (final (i, (title, options)) in _questions.indexed)
          _chips(title, [
            for (final (o, text) in options.indexed) (text, _guess[i] == o, () => setState(() => _guess[i] = o)),
          ]),
      ],
    ];
  }

  List<(String, List<String>)> get _questions => [
    ('اتجاه التيار في الفرع ${Circuit.names[_asked]}', _ways),
    ('الفرع الذي يمر فيه أكبر تيار', _most),
    ('فرق الجهد بين قطبي بطارية الفرع ${Circuit.names[_source]}', _poles),
  ];

  List<int> get _actual {
    final i = _circuit.current(_asked), sizes = [for (final c in _circuit.currents) c.abs()], top = sizes.reduce(max);
    final most = [for (final (k, s) in sizes.indexed) if ((s - top).abs() < 1e-9) k];
    final gap = _circuit.terminal(_source) - _circuit.branches[_source].e.abs();
    return [
      i == 0 ? 2 : i > 0 ? 0 : 1,
      most.length > 1 ? 3 : most.single,
      gap.abs() < 1e-9 ? 1 : gap < 0 ? 0 : 2,
    ];
  }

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
    final theme = Theme.of(context), circuit = _circuit, loops = circuit.loops;
    return [
      AnimatedBuilder(
        animation: _time,
        builder: (context, _) => Column(children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Slider(
              value: _time.value,
              semanticFormatterCallback: (v) => 'قطعت ${(v * 100).round()}٪ من الجولة',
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
      const SizedBox(height: 12),
      if (loops.isEmpty)
        Text(
          bidiProse('لا توجد حلقة مغلقة، فلا يمر تيار. فرق الجهد بين a و b يساوي ${number(circuit.vab)} V.'),
          style: const TextStyle(height: 1.6),
        )
      else ...[
        Text('مخطط الجهد حول الحلقة', style: theme.textTheme.titleMedium),
        if (loops.length > 1)
          _chips('الحلقة التي نسير فيها', [
            for (final (k, (i, j)) in loops.indexed)
              ('${Circuit.names[i]} و${Circuit.names[j]}', k == _loop, () {
                setState(() => _loop = k);
                _time.forward(from: 0);
              }),
          ]),
        const SizedBox(height: 8),
        Semantics(
          label: 'مخطط الجهد حول الحلقة: يبدأ من صفر عند b ويعود إليه',
          child: SizedBox(
            height: 170,
            width: double.infinity,
            child: CustomPaint(
              painter: _GraphPainter(
                circuit.walk(loops[_loop]), _time, theme.colorScheme.onSurface, theme.textTheme.bodySmall!,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'النقطة البرتقالية تسير من b صاعدة في الفرع الأول، ثم تنزل في الثاني. راقب الجهد: يرتفع أو ينخفض عند البطارية، ويتغير عند كل مقاومة، ثم يعود إلى الصفر.',
          style: TextStyle(height: 1.6),
        ),
        const SizedBox(height: 8),
        const Text(
          'النقاط الزرقاء هي التيار، وكلما زاد التيار أسرعت. سرعتها في الرسم للتوضيح فقط.',
          style: TextStyle(height: 1.6),
        ),
      ],
    ];
  }

  // 3. Compare the working with the guess.

  List<Widget> _comparePanel(BuildContext context) {
    final theme = Theme.of(context), circuit = _circuit, loops = circuit.loops;
    final actual = _actual, assumed = circuit.assumed, closed = circuit.closed;
    Widget title(String text) =>
        Padding(padding: const EdgeInsets.only(top: 16), child: Text(text, style: theme.textTheme.titleMedium));
    Widget prose(String text) =>
        Padding(padding: const EdgeInsets.only(top: 6), child: Text(bidiProse(text), style: const TextStyle(height: 1.6)));
    final reversed = [for (final i in closed) if (circuit.current(i) * assumed[i] < 0) i];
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
            title: Text('$name: ${options[actual[i]]}'),
            subtitle: _guess[i] == actual[i] ? null : Text('خمّنت: ${options[_guess[i]!]}'),
          ),
        const Divider(height: 16),
      ],
      if (loops.isEmpty)
        prose('لا توجد حلقة مغلقة، فالتيار صفر في كل الفروع، وفرق الجهد بين قطبي البطارية يساوي قوتها الدافعة.')
      else ...[
        title('نفترض اتجاهات التيارات'),
        for (final i in closed) prose('${symbol(i)} في الفرع ${Circuit.names[i]} ${toward(assumed[i].toDouble())}'),
        title('القانون الأول لكيرتشوف عند a'),
        prose('مجموع التيارات الداخلة يساوي مجموع الخارجة:'),
        CodeText(circuit.junction),
        title('القانون الثاني لكيرتشوف'),
        prose('مجموع تغيرات الجهد حول أي حلقة مغلقة يساوي صفراً. نبدأ من b ونصعد في الفرع الأول ثم ننزل في الثاني:'),
        for (final loop in loops.length > 1 ? [loops.first, loops.last] : loops) ...[
          prose('الحلقة ${Circuit.names[loop.$1]} و${Circuit.names[loop.$2]}:'),
          CodeText(circuit.equation(loop)),
        ],
        title('حل المعادلات'),
        for (final i in closed) CodeText('${symbol(i)} ${approx(circuit.current(i) * assumed[i])} A'),
        if (reversed.isNotEmpty)
          prose('الإشارة السالبة تعني أن التيار بعكس الاتجاه الذي افترضناه: ${[for (final i in reversed) 'تيار الفرع ${Circuit.names[i]} ${toward(circuit.current(i))}'].join('، و')}.'),
      ],
      title('فرق الجهد بين a و b'),
      if (loops.isNotEmpty) ..._across(prose),
      CodeText('Vab ${approx(circuit.vab)} V'),
      title('فرق الجهد بين قطبي البطارية'),
      for (final i in circuit.batteries) ...[
        prose('بطارية الفرع ${Circuit.names[i]}: ${circuit.current(i) == 0 ? 'لا يمر فيها تيار، ففرق الجهد يساوي ε.' : circuit.charged(i) ? 'التيار يدخل من قطبها الموجب، فهي تُشحن.' : 'التيار يخرج من قطبها الموجب، فهي تعطي الدارة طاقة.'}'),
        if (circuit.current(i) != 0)
          CodeText(
            'V = ε ${circuit.charged(i) ? '+' : '−'} I r = ${number(circuit.branches[i].e.abs())} '
            '${circuit.charged(i) ? '+' : '−'} ${number(circuit.current(i).abs())} × ${number(circuit.branches[i].r)} '
            '${approx(circuit.terminal(i))} V',
          ),
      ],
      if (loops.isNotEmpty) ...[
        title('القدرة الداخلة والمستنفدة'),
        prose('الداخلة من البطاريات التي يسري تيارها مع قوتها الدافعة، والمستنفدة في المقاومات وفي شحن البطاريات:'),
        CodeText('ΣIε ${approx(circuit.powerIn)} W'),
        CodeText('ΣI²R${circuit.batteries.any(circuit.charged) ? ' + ΣIε' : ''} ${approx(circuit.powerOut)} W'),
        prose('القدرتان متساويتان، وهذا هو قانون حفظ الطاقة.'),
      ],
      if (_previous case final before?) ..._beside(theme, before),
      const SizedBox(height: 16),
      LabNote('الخلاصة', child: Text(_lesson, style: const TextStyle(height: 1.6))),
      ..._whatIf(title),
      const SizedBox(height: 16),
      OutlinedButton.icon(
        onPressed: _practise,
        icon: const Icon(Icons.history_edu),
        label: const Text('حلّ أسئلة الدارات السابقة'),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => _set(circuit),
        icon: const Icon(Icons.tune),
        label: const Text('غيّر الدارة وجرّب من جديد'),
      ),
    ];
  }

  /// V_ab along the simplest closed branch: one without a battery if any.
  List<Widget> _across(Widget Function(String) prose) {
    final circuit = _circuit, closed = circuit.closed;
    final i = closed.firstWhere((i) => circuit.branches[i].e == 0, orElse: () => closed.first);
    final b = circuit.branches[i], c = circuit.current(i), size = number(c.abs());
    return [
      prose('من الفرع ${Circuit.names[i]}، وتياره $size A${c == 0 ? '' : ' ${toward(c)}'}:'),
      if (b.e == 0)
        CodeText('Vab = I R = ${c > 0 ? '−' : ''}$size × ${number(b.total)}')
      else
        CodeText(
          'Vab = ${number(b.e)}${b.total == 0 || c == 0 ? '' : ' ${c > 0 ? '−' : '+'} $size × ${number(b.total)}'}',
        ),
    ];
  }

  List<Widget> _whatIf(Widget Function(String) title) {
    final circuit = _circuit, last = _source, middle = circuit.branches[1], right = circuit.branches[2];
    final options = [
      ('اقلب بطارية الفرع ${Circuit.names[last]}', circuit.change(last, circuit.branches[last].copyWith(e: -circuit.branches[last].e))),
      if (middle.load > 0) ('ضاعف مقاومة الفرع الأوسط', circuit.change(1, middle.copyWith(load: middle.load * 2))),
      ('${right.open ? 'أغلق' : 'افتح'} مفتاح الفرع الأيمن', circuit.change(2, right.copyWith(open: !right.open))),
    ];
    return [
      title('ماذا لو؟'),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final (text, changed) in options)
          if (changed.problem == null) OutlinedButton(onPressed: () => _set(changed), child: Text(text)),
      ]),
    ];
  }

  /// This circuit and the one watched before it.
  List<Widget> _beside(ThemeData theme, Circuit before) {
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
    String amps(double c) => '${number(c.abs())} A${c == 0 ? '' : c > 0 ? ' ↑' : ' ↓'}';
    return [
      const Divider(height: 32),
      Text('هذه الدارة والتي قبلها', style: theme.textTheme.titleMedium),
      Table(
        border: TableBorder(horizontalInside: BorderSide(color: theme.colorScheme.outlineVariant)),
        columnWidths: const {0: FlexColumnWidth(1.4)},
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          row('', 'السابقة', 'الآن', head: true),
          for (final (i, name) in Circuit.names.indexed)
            row('تيار $name', amps(before.current(i)), amps(_circuit.current(i))),
          row('الجهد بين a و b', '${number(before.vab)} V', '${number(_circuit.vab)} V'),
        ],
      ),
    ];
  }

  String get _lesson => _circuit.loops.isEmpty
      ? 'في الدارة المفتوحة لا يمر تيار، ففرق الجهد بين قطبي البطارية يساوي قوتها الدافعة الكهربائية.'
      : _circuit.batteries.any(_circuit.charged)
      ? 'البطارية التي يدخل التيار من قطبها الموجب تُشحن، وفرق الجهد بين قطبيها أكبر من قوتها الدافعة إن كانت لها مقاومة داخلية.'
      : 'التيار يتوزع عند نقطة التفرع ولا يضيع منه شيء، والجهد يعود إلى قيمته بعد دورة كاملة. بهذين القانونين تُحل أي دارة.';

  // 4. A new question.

  List<Widget> _challengePanel(BuildContext context) {
    final theme = Theme.of(context);
    final q = _challenge!;
    final answered = _chosen != null;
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
        LabVerdict(_chosen == q.answer, _chosen == q.answer ? 'إجابة صحيحة' : 'إجابة خاطئة'),
        for (final line in q.explanation.split('\n'))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: line.contains(RegExp('[\u0600-\u06FF]'))
                ? Text(bidiProse(line), style: const TextStyle(height: 1.6))
                : CodeText(line),
          ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _set(q.solved),
          icon: const Icon(Icons.science_outlined),
          label: const Text('شاهد هذه الدارة في التجربة'),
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

/// One quantity, moved between the values used in the book and the papers.
class _Stops extends StatelessWidget {
  final String symbol, name, unit;
  final double value;
  final List<double> usual;
  final ValueChanged<double> onChanged;

  /// What a zero means, when it is more than a number.
  final String? none;
  const _Stops(this.symbol, this.name, this.unit, this.value, this.usual, this.onChanged, {this.none});

  @override
  Widget build(BuildContext context) {
    final stops = {...usual, value}.toList()..sort();
    final at = stops.indexOf(value);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 4),
      Text(
        value == 0 && none != null ? '$name: $none' : bidiProse('$name: $symbol = ${number(value)} $unit'),
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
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
              semanticFormatterCallback: (i) => '$name ${number(stops[i.round()])}',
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

void _write(Canvas canvas, String text, Offset at, TextStyle style, {double align = .5}) {
  final p = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)..layout();
  p.paint(canvas, at - Offset(p.width * align, p.height / 2));
}

/// The three branches. Labels of the outer branches stand outside them and the
/// middle one's to its right, so that they never meet on a small phone.
class _ScenePainter extends CustomPainter {
  final Circuit circuit;
  final Animation<double> time;

  /// False while the student guesses: the picture must not give the answer.
  final bool reveal;
  final (int, int)? loop;
  final int? picked;
  final Color ink, accent;
  final TextStyle style;
  final bool dark;
  _ScenePainter(
    this.circuit, this.time, {
    required this.reveal, required this.loop, required this.picked,
    required this.ink, required this.accent, required this.style, required this.dark,
  }) : super(repaint: time);

  static const _top = 34.0, _bottom = 220.0;

  @override
  void paint(Canvas canvas, Size size) {
    final gap = min(120.0, (size.width - 140) / 2), mid = size.width / 2;
    final xs = [mid - gap, mid, mid + gap];
    double y(double f) => _bottom + (_top - _bottom) * f;
    final blue = dark ? const Color(0xFF90CAF9) : _blue, orange = dark ? const Color(0xFFFFAB91) : _orange;
    final wire = Paint()..color = ink..strokeWidth = 1.8..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    final label = style.copyWith(color: ink, fontSize: 13, fontWeight: FontWeight.w600, height: 1.1);

    if (picked case final i?) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(xs[i] - 18, _top + 5, xs[i] + 18, _bottom - 5), const Radius.circular(10)),
        Paint()..color = accent.withValues(alpha: .13),
      );
    }
    if (loop case (final i, final j)) {
      canvas.drawRect(
        Rect.fromLTRB(xs[i], _top, xs[j], _bottom),
        Paint()..color = orange.withValues(alpha: .10),
      );
    }

    canvas.drawLine(Offset(xs[0], _top), Offset(xs[2], _top), wire);
    canvas.drawLine(Offset(xs[0], _bottom), Offset(xs[2], _bottom), wire);
    for (final (i, b) in circuit.branches.indexed) {
      final x = xs[i], side = i == 0 ? -1.0 : 1.0;
      void line(double from, double to) => canvas.drawLine(Offset(x, y(from)), Offset(x, y(to)), wire);
      void note(String text, double f, double away) =>
          _write(canvas, text, Offset(x + side * away, y(f)), label, align: side < 0 ? 1 : 0);
      void resistor(double from, double to, double half) {
        final path = Path()..moveTo(x, y(from));
        for (var k = 0; k < 6; k++) {
          path.lineTo(x + (k.isEven ? half : -half), y(from + (to - from) * (k + .5) / 6));
        }
        canvas.drawPath(path..lineTo(x, y(to)), wire..strokeJoin = StrokeJoin.round);
      }

      line(0, Place.switchLow);
      if (b.open) {
        canvas.drawLine(Offset(x, y(Place.switchLow)), Offset(x + 14, y(Place.switchHigh) + 3), wire);
      } else {
        line(Place.switchLow, Place.switchHigh);
      }
      for (final f in [Place.switchLow, Place.switchHigh]) {
        canvas.drawCircle(Offset(x, y(f)), 2.6, Paint()..color = ink);
      }
      line(Place.switchHigh, Place.plates.$1);
      if (b.e == 0) {
        line(Place.plates.$1, Place.inner.$1);
      } else {
        for (final (f, plus) in [(Place.plates.$1, b.e < 0), (Place.plates.$2, b.e > 0)]) {
          canvas.drawLine(
            Offset(x - (plus ? 14 : 7), y(f)), Offset(x + (plus ? 14 : 7), y(f)),
            Paint()..color = ink..strokeWidth = plus ? 1.8 : 4,
          );
        }
        line(Place.plates.$2, Place.inner.$1);
        note('${number(b.e.abs())} V', .30, 19);
      }
      if (b.r > 0) {
        resistor(Place.inner.$1, Place.inner.$2, 5);
        note('r=${number(b.r)} Ω', .43, 19);
      } else {
        line(Place.inner.$1, Place.inner.$2);
      }
      line(Place.inner.$2, Place.load.$1);
      if (b.load > 0) {
        resistor(Place.load.$1, Place.load.$2, 8);
        note('${number(b.load)} Ω', .66, 14);
      } else {
        line(Place.load.$1, Place.load.$2);
      }
      line(Place.load.$2, 1);
    }
    for (final (name, at) in [('a', _top), ('b', _bottom)]) {
      canvas.drawCircle(Offset(mid, at), 4, Paint()..color = ink);
      _write(canvas, name, Offset(mid, at + (at == _top ? -15 : 13)), label.copyWith(fontSize: 15));
    }
    if (!reveal) return;

    _write(canvas, 'Vab ${approx(circuit.vab)} V', Offset(mid + 16, _top - 15), label.copyWith(color: orange), align: 0);
    final biggest = circuit.currents.map((c) => c.abs()).reduce(max);
    for (final (i, c) in circuit.currents.indexed) {
      if (c == 0) continue;
      final x = xs[i], up = c > 0, side = i == 0 ? -1.0 : 1.0, dot = Paint()..color = blue;
      // The charges: a share of the way that follows the current.
      final moved = time.value * 5 * c / biggest;
      for (var k = 0; k < 6; k++) {
        canvas.drawCircle(Offset(x, y((k / 6 + moved) % 1)), 3.2, dot);
      }
      final at = y(.88);
      canvas.drawPath(
        Path()..addPolygon([
          Offset(x - 7, at + (up ? 5 : -5)), Offset(x + 7, at + (up ? 5 : -5)), Offset(x, at + (up ? -7 : 7)),
        ], true),
        dot,
      );
      _write(
        canvas, '${number(c.abs())} A', Offset(x + side * 12, at), label.copyWith(color: blue),
        align: side < 0 ? 1 : 0,
      );
    }
    if (loop case (final i, final j)) {
      final s = time.value * Circuit.loopLength;
      final at = s < 1
          ? Offset(xs[i], y(s))
          : s < 1 + Place.rail
          ? Offset(xs[i] + (xs[j] - xs[i]) * (s - 1) / Place.rail, _top)
          : s < 2 + Place.rail
          ? Offset(xs[j], y(2 + Place.rail - s))
          : Offset(xs[j] + (xs[i] - xs[j]) * (s - 2 - Place.rail) / Place.rail, _bottom);
      canvas.drawCircle(at, 7, Paint()..color = orange);
      canvas.drawCircle(at, 7, wire..strokeWidth = 1);
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) => true;
}

/// The potential met on the way round a loop, drawn as the walker passes.
class _GraphPainter extends CustomPainter {
  final List<(double, double)> points;
  final Animation<double> time;
  final Color ink;
  final TextStyle style;
  _GraphPainter(this.points, this.time, this.ink, this.style) : super(repaint: time);

  @override
  void paint(Canvas canvas, Size size) {
    const left = 46.0, right = 12.0, edge = 14.0;
    final low = points.map((p) => p.$2).reduce(min), high = points.map((p) => p.$2).reduce(max);
    final span = high - low < 1e-9 ? 1.0 : high - low;
    double x(double s) => left + (size.width - left - right) * s / Circuit.loopLength;
    double y(double v) => size.height - edge - (size.height - 2 * edge) * (v - low) / span;
    final text = style.copyWith(color: ink);
    final faint = Paint()..color = ink.withValues(alpha: .18);
    // The levels of the graph, leaving out those too close to read.
    final marked = <double>[];
    for (final v in [0.0, high, low, for (final p in points) p.$2]) {
      if (marked.any((m) => (y(m) - y(v)).abs() < 15)) continue;
      marked.add(v);
      canvas.drawLine(Offset(left, y(v)), Offset(size.width - right, y(v)), faint);
      _write(canvas, '${number(v)} V', Offset(left - 5, y(v)), text, align: 1);
    }
    canvas.drawLine(const Offset(left, 4), Offset(left, size.height - 4), Paint()..color = ink);
    canvas.drawLine(
      Offset(left, y(0)), Offset(size.width - right, y(0)), Paint()..color = ink.withValues(alpha: .6),
    );

    final now = time.value * Circuit.loopLength;
    final path = Path()..moveTo(x(0), y(0));
    var last = points.first, end = Offset(x(0), y(0));
    for (final p in points.skip(1)) {
      if (p.$1 <= now) {
        end = Offset(x(p.$1), y(p.$2));
        path.lineTo(end.dx, end.dy);
        last = p;
        continue;
      }
      final share = (now - last.$1) / (p.$1 - last.$1);
      end = Offset(x(now), y(last.$2 + (p.$2 - last.$2) * share));
      path.lineTo(end.dx, end.dy);
      break;
    }
    canvas.drawPath(
      path,
      Paint()..color = _orange..strokeWidth = 2.5..style = PaintingStyle.stroke..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(end, 5, Paint()..color = _orange);
  }

  @override
  bool shouldRepaint(_GraphPainter old) => true;
}
