import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../celebrate.dart';
import '../genetics.dart';
import '../models.dart';
import '../ui.dart';
import 'lab_parts.dart';
import 'units_screen.dart';

const geneticsTopics = {'biology-mendel', 'biology-nonmendel', 'biology-sex', 'biology-linkage'};
const _steps = ['خمّن', 'شغّل', 'قارن', 'تحدَّ نفسك'];
const _fromFather = Color(0xFF1565C0), _fromMother = Color(0xFFAD1457);

/// One tint for each thing that can be seen in the offspring.
const _tints = [
  Color(0xFF7E57C2), Color(0xFFFFB300), Color(0xFF26A69A), Color(0xFFEC407A), Color(0xFF42A5F5), //
  Color(0xFF9CCC65), Color(0xFF8D6E63), Color(0xFFFF7043), Color(0xFF78909C),
];

/// The colours that the looks name, so that a red flower has a red dot.
const _colours = {
  'أرجواني': Color(0xFF8E24AA), 'أبيض': Colors.white, 'أصفر': Color(0xFFFDD835), 'أخضر': Color(0xFF43A047), //
  'أحمر': Color(0xFFE53935), 'زهري': Color(0xFFF48FB1), 'أسود': Color(0xFF212121), 'رمادي': Color(0xFF9E9E9E),
  'بني': Color(0xFF795548), 'برتقالي': Color(0xFFFB8C00), 'رزي': Color(0xFF90A4AE), 'قرميدي': Color(0xFFBF5B3C),
  'كريمي': Color(0xFFFFECB3),
};

/// Genetics: the student chooses a pattern of inheritance and the parents,
/// guesses the gametes and the offspring, watches the table of the cross fill,
/// compares the ratios with the guess, then answers a new question.
class GeneticsScreen extends StatefulWidget {
  /// The cross of the question it was opened from, and what was assumed.
  final Cross? preset;
  final String? note;
  final Random? random;
  const GeneticsScreen({super.key, this.preset, this.note, this.random});
  @override
  State<GeneticsScreen> createState() => _GeneticsScreenState();
}

class _GeneticsScreenState extends State<GeneticsScreen> with SingleTickerProviderStateMixin {
  late final _random = widget.random ?? Random();
  late final _time = AnimationController(vsync: this, duration: const Duration(milliseconds: 3500))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) setState(() => _seen = true);
    });
  late Cross _cross = widget.preset ?? scenarios.first.cross;

  /// The example it is on; null for a question's own cross.
  late Scenario? _scenario = widget.preset == null ? scenarios.first : null;
  int _step = 0;

  /// The table has been watched to its end since the last change.
  bool _seen = false;
  final _guess = <String?>[null, null, null];

  int _born = 0;
  Map<String, int>? _sample;

  GeneticsChallenge? _challenge;
  int _turn = 0;
  int? _chosen;

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  void _set(Cross cross) => setState(() {
    _cross = cross;
    _guess.fillRange(0, 3, null);
    _seen = false;
    _sample = null;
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
    if (step == 1 && !_seen) _time.forward(from: 0);
    if (step == 3 && _challenge == null) _newChallenge();
  }

  void _newChallenge() => setState(() {
    _challenge = GeneticsChallenge.make(_turn++, _random);
    _chosen = null;
  });

  /// The questions tied to the experiment first, then the rest of its topics.
  Future<void> _practise() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final subject = (await loadCatalog()).subject('biology')!;
      final items = [
        for (final i in await loadSubjectItems(subject))
          if (geneticsTopics.contains(i.question.topic)) i,
      ];
      bool tied(PracticeItem i) => i.question.lab?['kind'] == 'genetics';
      final order = [
        ...practiceOrder([...items.where(tied)]),
        ...practiceOrder([...items.where((i) => !tied(i))]),
      ];
      if (mounted) startPractice(context, 'الوراثة', order.take(sessionSize).toList());
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('تعذّر تحميل الأسئلة')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // The parents stay in sight while the student chooses, if there is room.
    final pinned = MediaQuery.sizeOf(context).height >= 600;
    final scene = _step == 3 ? const SizedBox.shrink() : _Parents(_cross);
    Widget narrow(Widget child) =>
        Center(heightFactor: 1, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: child));
    return Scaffold(
      appBar: AppBar(title: const Text('المختبر: الوراثة')),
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
      0 => button('املأ جدول التزاوج', () => _go(1)),
      1 => button('قارن بتخمينك', _seen ? () => _go(2) : null),
      2 => button('تحدَّ نفسك بسؤال جديد', () => _go(3)),
      _ => button('حلّ أسئلة الوراثة السابقة', _practise),
    };
  }

  // 1. Choose the parents and guess.

  List<Widget> _guessPanel(BuildContext context) {
    final theme = Theme.of(context), cross = _cross, preset = widget.preset;
    return [
      if (preset != null)
        LabNote(
          'التجربة مضبوطة على سؤالك',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (widget.note != null) Text(bidiProse(widget.note!), style: const TextStyle(height: 1.6)),
            if (!identical(cross, preset))
              TextButton.icon(
                onPressed: () {
                  _scenario = null;
                  _set(preset);
                },
                icon: const Icon(Icons.restart_alt),
                label: const Text('أعد أبوَي السؤال'),
              ),
          ]),
        ),
      _chips('نمط الوراثة', [
        for (final s in scenarios)
          (
            s.title,
            s == _scenario,
            () {
              _scenario = s;
              _set(s.cross);
            },
          ),
      ]),
      if (_scenario != null)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text('المثال: ${bidiProse(_scenario!.source)}', style: theme.textTheme.bodySmall),
        ),
      for (final male in [true, false]) ..._parent(male),
      if (cross.linked) ...[
        const SizedBox(height: 12),
        Text(bidiProse('نسبة العبور بين الجينين: ${_number(cross.crossing!)}%')),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Slider(
            value: cross.crossing!,
            max: 45,
            divisions: 45,
            semanticFormatterCallback: (v) => 'نسبة العبور ${v.round()}٪',
            onChanged: (v) {
              if (v.roundToDouble() != cross.crossing) _set(cross.copyWith(crossing: v.roundToDouble()));
            },
          ),
        ),
      ],
      const Divider(height: 32),
      Text('ماذا تتوقع؟', style: theme.textTheme.titleMedium),
      for (final (i, (title, options)) in _questions.indexed)
        _chips(title, [for (final o in options) (o, _guess[i] == o, () => setState(() => _guess[i] = o))]),
    ];
  }

  static String _number(double x) => x == x.roundToDouble() ? '${x.round()}' : '$x';

  /// The traits of one parent, as genotypes with what they look like.
  List<Widget> _parent(bool male) {
    final cross = _cross, own = male ? cross.father : cross.mother;
    final who = male ? cross.who.father : cross.who.mother;
    void put(List<List<int>> genes) => _set(male ? cross.copyWith(father: genes) : cross.copyWith(mother: genes));
    List<List<int>> swap(int i, List<int> genes) => [for (final (k, g) in own.indexed) k == i ? genes : g];
    bool mixed(int i) => own[i].length == 2 && own[i][0] != own[i][1];
    return [
      for (final (i, t) in cross.traits.indexed)
        _chips('$who: ${t.name}', [
          for (final g in cross.choices(i, male: male))
            (
              '${t.write(g)} ${t.look(g, male: male)}',
              t.plain(g) == t.plain(own[i]),
              () => put(swap(i, g)),
            ),
        ]),
      if (cross.linked && mixed(0) && mixed(1))
        _chips('$who: أي الأليلين معاً على الكروموسوم نفسه؟', [
          for (final second in [const [0, 1], const [1, 0]])
            () {
              final genes = [const [0, 1], second, ...own.skip(2)];
              final c = male ? cross.copyWith(father: genes) : cross.copyWith(mother: genes);
              final text = male ? c.fatherGenes : c.motherGenes;
              return (text, text == (male ? cross.fatherGenes : cross.motherGenes), () => _set(c));
            }(),
        ]),
    ];
  }

  List<(String, List<String>)> get _questions {
    final cross = _cross, n = cross.traits.length;
    final share = cross.targetShare;
    final r = ((cross.crossing ?? 0) * 10).round();
    final pool = <Share>{
      share,
      Share(0, 1),
      Share(1, 4),
      Share(1, 2),
      if (cross.linked) ...[Share(r, 2000), Share(1000 - r, 2000), Share(3, 4)] else if (n == 1) ...[
        Share(3, 4),
        Share(1, 1),
      ] else if (n == 2) ...[
        Share(1, 16), Share(1, 8), Share(3, 16), Share(3, 8), Share(9, 16), //
      ] else ...[Share(1, 64), Share(1, 32), Share(1, 16), Share(1, 8)],
      if (cross.hasLethal) ...[Share(1, 3), Share(2, 3)],
    }.toList()..sort((a, b) => a.value.compareTo(b.value));
    return [
      (
        'كم نوعاً من الغاميتات ينتج ${cross.who.father}؟',
        [for (final k in {1, 2, 4, if (n > 2) 8, cross.fromFather.length}.toList()..sort()) '$k'],
      ),
      (
        'كم طرازاً شكلياً يظهر في النسل، دون النظر إلى الجنس؟',
        [for (final k in {1, 2, 3, 4, if (n > 1) 6, if (n > 2) 8, cross.kindsOfLooks}.toList()..sort()) '$k'],
      ),
      ('ما احتمال ظهور: ${cross.target.label}؟', [for (final s in pool) cross.show(s)]),
    ];
  }

  List<String> get _actual => ['${_cross.fromFather.length}', '${_cross.kindsOfLooks}', _cross.show(_cross.targetShare)];

  Widget _chips(String title, List<(String, bool, VoidCallback)> options) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(bidiProse(title)),
      Wrap(spacing: 8, children: [
        for (final (text, selected, onTap) in options)
          ChoiceChip(
            key: ValueKey('$title: $text'),
            label: Text(bidiProse(text)),
            selected: selected,
            onSelected: (_) => onTap(),
          ),
      ]),
    ]),
  );

  // 2. Fill the table.

  List<Widget> _runPanel(BuildContext context) {
    final theme = Theme.of(context), cross = _cross;
    return [
      Text(
        'كل خانة فرد محتمل: أخذ غاميتاً من ${cross.who.father} (أزرق) وغاميتاً من ${cross.who.mother} (وردي).',
        style: const TextStyle(height: 1.6),
      ),
      const SizedBox(height: 8),
      AnimatedBuilder(
        animation: _time,
        builder: (context, _) => Column(children: [
          _Square(cross, _time.value),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Slider(
              value: _time.value,
              semanticFormatterCallback: (v) => 'امتلأ ${(v * 100).round()}٪ من الجدول',
              onChanged: (v) {
                _time.value = v; // Stops the run, so the student holds the moment.
                if (v == 1) setState(() => _seen = true);
              },
            ),
          ),
        ]),
      ),
      if (cross.linked && cross.crossing! > 0)
        const Text(
          'خانات الجدول هنا غير متساوية: الغاميتات الناتجة عن العبور أقل عدداً، ونسبتها مكتوبة تحتها.',
          style: TextStyle(height: 1.6),
        ),
      if (_seen) ...[
        const Divider(height: 32),
        Text('والآن: أنجب نسلاً حقيقياً', style: theme.textTheme.titleMedium),
        const Text(
          'الجدول يعطي الاحتمال، والواقع فيه صدفة. جرّب عدداً قليلاً ثم كثيراً، وقارن النسبتين.',
          style: TextStyle(height: 1.6),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          for (final n in const [4, 40, 400])
            OutlinedButton(
              onPressed: () => setState(() {
                _born = n;
                _sample = cross.sample(n, _random);
              }),
              child: Text(n == 400 ? '400 فرد' : '$n${n == 4 ? ' أفراد' : ' فرداً'}'),
            ),
        ]),
        if (_sample != null) _results(theme, sample: _sample),
      ],
    ];
  }

  /// Every phenotype with its share, and how many of the sample came out so.
  Widget _results(ThemeData theme, {Map<String, int>? sample}) {
    final cross = _cross;
    TableRow row(List<Widget> cells) => TableRow(children: [
      for (final c in cells) Padding(padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4), child: c),
    ]);
    final fractions = (cross.crossing ?? 0) == 0;
    Text head(String s) => Text(s, style: theme.textTheme.labelMedium);
    Widget cell(String s) => Text(bidi(s), style: const TextStyle(fontWeight: FontWeight.w600));
    return Table(
      border: TableBorder(horizontalInside: BorderSide(color: theme.colorScheme.outlineVariant)),
      columnWidths: const {0: FlexColumnWidth(2)},
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        row([
          head('الطراز الشكلي'),
          head('الاحتمال'),
          if (sample != null) head('ما ظهر من $_born') else if (fractions) head('النسبة'),
        ]),
        for (final e in cross.phenotypes.entries)
          row([
            Text(bidiProse(e.key)),
            cell(sample != null ? e.value.percent : cross.show(e.value)),
            if (sample != null)
              cell('${sample[e.key]} (${Share(sample[e.key]!, _born).percent})')
            else if (fractions)
              cell(e.value.percent),
          ]),
      ],
    );
  }

  // 3. Compare the working with the guess.

  List<Widget> _comparePanel(BuildContext context) {
    final theme = Theme.of(context), cross = _cross, actual = _actual;
    Widget title(String text) =>
        Padding(padding: const EdgeInsets.only(top: 16), child: Text(text, style: theme.textTheme.titleMedium));
    Widget prose(String text) =>
        Padding(padding: const EdgeInsets.only(top: 6), child: Text(bidiProse(text), style: const TextStyle(height: 1.6)));
    final simple = !cross.linked && !cross.sexLinked;
    final factors = cross.factors;
    final buttons = [
      if (cross.next != null) ('زاوِج أفراد الجيل الأول معاً', cross.next!),
      if (simple && cross.traits.every((t) => t.rule == Rule.complete && t.dies.isEmpty) &&
          cross.mother.any((g) => g.contains(0)))
        ('لقّحه تلقيحاً تجريبياً مع فرد متنحٍّ', cross.copyWith(mother: [for (final _ in cross.traits) const [1, 1]])),
      if (cross.linked && cross.crossing! > 0) ('امنع العبور', cross.copyWith(crossing: 0)),
    ];
    return [
      if (!_guess.contains(null)) ...[
        Text('تخمينك وما حدث', style: theme.textTheme.titleMedium),
        for (final (i, (name, _)) in _questions.indexed)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              _guess[i] == actual[i] ? Icons.check_circle : Icons.cancel,
              color: _guess[i] == actual[i] ? Colors.green : Colors.red,
              semanticLabel: _guess[i] == actual[i] ? 'تخمين صحيح' : 'تخمين غير صحيح',
            ),
            title: Text(bidiProse('$name ${actual[i]}')),
            subtitle: _guess[i] == actual[i] ? null : Text(bidiProse('خمّنت: ${_guess[i]}')),
          ),
        const Divider(height: 16),
      ],
      title('غاميتات الأبوين'),
      for (final (who, genes, gametes) in [
        (cross.who.father, cross.fatherGenes, cross.fromFather),
        (cross.who.mother, cross.motherGenes, cross.fromMother),
      ])
        prose('$who \u202A$genes\u202C ينتج: ${gametes.map((g) => '\u202A${cross.writeGamete(g)}\u202C').join('، ')}'),
      if (simple)
        prose('عدد أنواع الغاميتات: 2 مرفوعة إلى عدد الصفات غير النقية، وهو '
            '${cross.father.where((g) => g[0] != g[1]).length} عند ${cross.who.father}، و${cross.mother.where((g) => g[0] != g[1]).length} عند ${cross.who.mother}.'),
      if (cross.linked)
        prose(
          cross.crossing == 0
              ? 'الجينان على كروموسوم واحد ولم يحدث عبور، فينتقلان معاً كوحدة واحدة.'
              : 'الجينان على كروموسوم واحد. نسبة العبور ${_number(cross.crossing!)}%، فالمسافة بينهما ${_number(cross.crossing!)} وحدة خريطة، ونسبة الارتباط ${_number(((1000 - cross.crossing! * 10).round()) / 10)}%.',
        ),
      title('نسب النسل'),
      _results(theme),
      if (cross.hasLethal) prose('النسب بين الأفراد الحية فقط.'),
      title('كيف نحسب احتمال: ${cross.target.label}؟'),
      for (final (name, share) in factors) prose('احتمال ($name): ${cross.show(share)}'),
      if (factors.length > 1) prose('بقانون الضرب: ${factors.map((f) => cross.show(f.$2)).join(' × ')} = ${cross.show(cross.targetShare)}'),
      title('لماذا؟'),
      for (final t in cross.traits)
        prose('${t.name} (${t.rule.title}${t.on == null ? '' : '، ومرتبطة بالجنس'}): ${reason(t)}'),
      const SizedBox(height: 16),
      LabNote('الخلاصة', child: Text(bidiProse(_lesson), style: const TextStyle(height: 1.6))),
      if (buttons.isNotEmpty) ...[
        title('ماذا لو؟'),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (text, next) in buttons) OutlinedButton(onPressed: () => _set(next), child: Text(text)),
        ]),
      ],
      const SizedBox(height: 16),
      OutlinedButton.icon(
        onPressed: _practise,
        icon: const Icon(Icons.history_edu),
        label: const Text('حلّ أسئلة الوراثة السابقة'),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => _set(cross),
        icon: const Icon(Icons.tune),
        label: const Text('غيّر الأبوين وجرّب من جديد'),
      ),
    ];
  }

  String get _lesson {
    final c = _cross;
    if (c.linked) {
      return 'الجينات المرتبطة لا تتوزع توزيعاً مستقلاً. إذا ظهر طرازان بأعداد كبيرة وطرازان بأعداد قليلة، فالقليلان ناتجان عن العبور.';
    }
    if (c.sexLinked) {
      return c.zw
          ? 'إذا اختلفت نسب الذكور عن الإناث في الطيور، فابحث عن جين على Z. الأنثى ZW تُظهر الأليل الوحيد الذي أخذته من أبيها.'
          : 'إذا اختلفت نسب الذكور عن الإناث، فابحث عن جين على X. الابن الذكر يأخذ X من أمه، فلا يرث منها الصفة إلا إذا حملتها.';
    }
    if (c.influenced) return 'الصفة المتأثرة بالجنس جينها على كروموسوم جسمي: الطراز الجيني نفسه غير النقي يظهر بشكلين مختلفين في الذكر والأنثى.';
    if (c.hasLethal) return 'النسبة 2 إلى 1 في النسل علامة على جين قاتل: ربع الأفراد مات، فاختل توزيع 1 إلى 2 إلى 1.';
    if (c.traits.any((t) => t.rule == Rule.multiple)) {
      return 'فصيلة الدم O لا تظهر إلا إذا أعطى كل من الأبوين الأليل i. وفصيلة AB لا يمكن أن يكون أحد أبنائها O.';
    }
    if (c.traits.length > 1) return 'ادرس كل صفة وحدها، ثم اضرب الاحتمالات. هذه الطريقة أسرع من جدول كبير.';
    return switch (c.traits.single.rule) {
      Rule.complete => 'الصفة المتنحية لا تظهر إلا في الفرد النقي. فإذا ظهرت في النسل فكل من الأبوين يحمل أليلها.',
      Rule.incomplete => 'في السيادة غير التامة لكل طراز جيني شكل خاص به، فلا نحتاج إلى تلقيح تجريبي لنعرف الطراز الجيني.',
      _ => 'في السيادة المشتركة يظهر تأثير الأليلين معاً، لا صفة وسطية بينهما.',
    };
  }

  // 4. A new question.

  List<Widget> _challengePanel(BuildContext context) {
    final theme = Theme.of(context);
    final q = _challenge!;
    final answered = _chosen != null, dark = theme.brightness == Brightness.dark;
    return [
      Text('سؤال تدريبي من التطبيق، وليس سؤالاً وزارياً', style: theme.textTheme.bodySmall),
      const SizedBox(height: 8),
      Text(bidiProse(q.text), style: theme.textTheme.titleMedium?.copyWith(height: 1.7)),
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
          onPressed: () {
            _scenario = null;
            _set(q.cross);
          },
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

/// A small dot of the colour that a look names.
Widget _dot(String look, {double size = 12}) {
  final colour = _colours.entries.where((e) => look.split(' ').contains(e.key)).firstOrNull?.value;
  if (colour == null) return const SizedBox.shrink();
  return Container(
    width: size,
    height: size,
    margin: const EdgeInsetsDirectional.only(end: 4),
    decoration: BoxDecoration(color: colour, shape: BoxShape.circle, border: Border.all(color: Colors.grey)),
  );
}

/// The two parents: how they look, their genotype, and its chromosomes.
class _Parents extends StatelessWidget {
  final Cross cross;
  const _Parents(this.cross);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget card(bool male) {
      final genes = male ? cross.father : cross.mother;
      final looks = [for (final (i, t) in cross.traits.indexed) t.look(genes[i], male: male)];
      return Expanded(
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (cross.who != Who.plant)
                Icon(male ? Icons.male : Icons.female, size: 18, color: male ? _fromFather : _fromMother),
              Flexible(child: Text(male ? cross.who.father : cross.who.mother, style: theme.textTheme.titleSmall)),
            ]),
            const SizedBox(height: 4),
            SizedBox(
              height: 62,
              width: double.infinity,
              child: ExcludeSemantics(
                child: CustomPaint(
                  painter: _Chromosomes(cross, genes, theme.textTheme.labelMedium!, theme.colorScheme.outline),
                ),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                male ? cross.fatherGenes : cross.motherGenes,
                textDirection: TextDirection.ltr,
                style: theme.textTheme.titleMedium,
              ),
            ),
            for (final l in looks)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  _dot(l),
                  Text(bidiProse(l), style: theme.textTheme.bodySmall),
                ]),
              ),
          ]),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        card(true),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 50, 6, 0),
          child: Text('×', style: theme.textTheme.titleLarge, semanticsLabel: 'مع'),
        ),
        card(false),
      ]),
    );
  }
}

/// Each pair of chromosomes with its genes: linked genes are on one pair, and
/// Y and W are short and carry none.
class _Chromosomes extends CustomPainter {
  final Cross cross;
  final List<List<int>> genes;
  final TextStyle style;
  final Color line;
  const _Chromosomes(this.cross, this.genes, this.style, this.line);

  @override
  void paint(Canvas canvas, Size size) {
    final blocks = cross.blocks;
    final gap = min(72.0, size.width / blocks.length);
    var x = size.width / 2 - gap * (blocks.length - 1) / 2;
    void write(String s, Offset at) {
      final p = TextPainter(
        text: TextSpan(text: s, style: style.copyWith(fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr,
      )..layout();
      p.paint(canvas, at - Offset(p.width / 2, p.height / 2));
    }

    for (final block in blocks) {
      final on = cross.traits[block.first].on;
      for (var h = 0; h < 2; h++) {
        final side = h == 0 ? -1 : 1, absent = h >= genes[block.first].length;
        final box = Rect.fromLTWH(x + side * 7 - 5, 0, 10, absent ? size.height * .5 : size.height);
        canvas.drawRRect(
          RRect.fromRectAndRadius(box, const Radius.circular(5)),
          Paint()..color = absent ? line : (h == 0 ? const Color(0xFF90CAF9) : const Color(0xFFFFCC80)),
        );
        if (absent) {
          write(on == 'X' ? 'Y' : 'W', Offset(x + side * 22, size.height * .25));
          continue;
        }
        for (final (k, i) in block.indexed) {
          final y = size.height * (block.length == 1 ? .5 : .28 + .44 * k);
          canvas.drawRect(Rect.fromLTWH(box.left, y - 3, 10, 6), Paint()..color = _tints[i * 2]);
          write(cross.traits[i].alleles[genes[i][h]], Offset(x + side * 22, y));
        }
      }
      x += gap;
    }
  }

  @override
  bool shouldRepaint(_Chromosomes old) => old.cross != cross || old.genes != genes || old.style != style;
}

/// The Punnett square, filled up to [filled] of its cells.
class _Square extends StatelessWidget {
  final Cross cross;
  final double filled;
  const _Square(this.cross, this.filled);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), dark = theme.brightness == Brightness.dark;
    // The parent with more kinds of gametes takes the rows, which can scroll.
    final fathers = cross.fromFather, mothers = cross.fromMother;
    final fatherDown = fathers.length >= mothers.length;
    final down = fatherDown ? fathers : mothers, across = fatherDown ? mothers : fathers;
    final kinds = [for (final k in {for (final c in cross.children) if (!cross.dies(c)) cross.looks(c).join('، ')}) k];
    Color tint(List<String> looks) =>
        _tints[max(0, kinds.indexOf(looks.join('، '))) % _tints.length].withValues(alpha: dark ? .35 : .22);

    Widget gamete(Gamete g, List<Gamete> of, bool father) {
      final uneven = of.any((x) => x.weight != of.first.weight);
      final total = of.fold(0, (s, x) => s + x.weight);
      return Padding(
        padding: const EdgeInsets.all(4),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(
            cross.writeGamete(g),
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: father ? (dark ? Colors.blue.shade200 : _fromFather) : (dark ? Colors.pink.shade200 : _fromMother),
            ),
          ),
          if (uneven) Text(bidi(Share(g.weight, total).percent), style: theme.textTheme.labelSmall),
        ]),
      );
    }

    Widget cell(Child c, bool shown) {
      if (!shown) return const SizedBox(height: 52);
      final dead = cross.dies(c);
      final split = cross.influenced && c.male == null;
      final males = cross.looks(Child(c.genes, c.male ?? true, 1)), females = cross.looks(Child(c.genes, c.male ?? false, 1));
      final same = !split || males.join() == females.join();
      final small = theme.textTheme.labelSmall;
      return Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        decoration: BoxDecoration(
          color: dead ? theme.colorScheme.surfaceContainerHighest : null,
          gradient: dead ? null : LinearGradient(colors: [tint(males), tint(same ? males : females)]),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(
            cross.phased(c),
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          if (dead)
            Text('يموت ✕', style: small)
          else if (!same) ...[
            Text('ذكر: ${males.join('، ')}', textAlign: TextAlign.center, style: small),
            Text('أنثى: ${females.join('، ')}', textAlign: TextAlign.center, style: small),
          ] else ...[
            if (c.male != null) Text(c.male! ? 'ذكر' : 'أنثى', style: small),
            for (final l in males)
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _dot(l, size: 9),
                Flexible(child: Text(bidiProse(l), textAlign: TextAlign.center, style: small)),
              ]),
          ],
        ]),
      );
    }

    final count = (filled * down.length * across.length).floor();
    final table = Table(
      border: TableBorder.all(color: theme.colorScheme.outlineVariant, borderRadius: BorderRadius.circular(8)),
      columnWidths: const {0: FlexColumnWidth(.8)},
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(children: [const SizedBox(), for (final g in across) gamete(g, across, !fatherDown)]),
        for (final (r, d) in down.indexed)
          TableRow(children: [
            gamete(d, down, fatherDown),
            for (final (k, a) in across.indexed)
              TableCell(
                verticalAlignment: TableCellVerticalAlignment.intrinsicHeight,
                child: cell(cross.join(fatherDown ? d : a, fatherDown ? a : d), r * across.length + k < count),
              ),
          ]),
      ],
    );
    return LayoutBuilder(builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final width = max(box.maxWidth, (across.length + .8) * 68 * max(1, scale));
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(width: width, child: table),
      );
    });
  }
}
