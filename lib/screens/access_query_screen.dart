import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../access.dart';
import '../celebrate.dart';
import 'lab_parts.dart';

const _steps = ['خمّن', 'شغّل', 'قارن', 'تحدَّ نفسك'];

/// The SELECT and UPDATE exercises. The student fills the design grid as in
/// Access and guesses which records it picks, runs it, sees why each record
/// was picked, then writes a query from a sentence.
class AccessQueryScreen extends StatefulWidget {
  final bool update;

  /// The table and query of the question it was opened from.
  final GridQuery? preset;
  final String? note;
  final Random? random;
  const AccessQueryScreen({super.key, required this.update, this.preset, this.note, this.random});
  @override
  State<AccessQueryScreen> createState() => _AccessQueryScreenState();
}

class _AccessQueryScreenState extends State<AccessQueryScreen> {
  late final _starts = startQueries(update: widget.update);
  late GridQuery _query = (widget.preset ?? _starts.first).copy();

  /// Changes when the grid is filled from outside, so its cells start again.
  int _filled = 0;
  int _step = 0;

  /// Records the student expects, by index; [_none] when they expect nothing.
  final _guess = <int>{};
  bool _none = false;

  /// The run; an update waits for the student to confirm it.
  QueryResult? _result;
  bool _confirmed = false, _refused = false;

  late final _tasks = shuffledTasks(update: widget.update, random: widget.random);
  int _task = 0;
  late GridQuery _answer = _blank();
  String? _wrong;
  bool _checked = false, _solved = false, _revealed = false;

  /// The grid cell being typed in, for the row of signs above the keyboard.
  final _cell = ValueNotifier<_Cell?>(null);

  bool get _update => widget.update;
  bool get _seen => _result != null && (!_update || _confirmed);

  @override
  void dispose() {
    _cell.dispose();
    super.dispose();
  }

  GridQuery _blank() => GridQuery(_tasks[_task % _tasks.length].solution.table, update: _update);

  void _reset() {
    _guess.clear();
    _none = false;
    _result = null;
    _confirmed = _refused = false;
  }

  void _load(GridQuery q) => setState(() {
    _query = q.copy();
    _filled++;
    _step = 0;
    _reset();
  });

  bool _open(int step) => switch (step) {
    1 => _result != null || (_query.error == null && (_guess.isNotEmpty || _none)),
    2 => _seen,
    _ => true,
  };

  void _go(int step) {
    FocusScope.of(context).unfocus();
    setState(() {
      _step = step;
      if (step == 1) _result ??= _query.run();
    });
  }

  void _check() {
    FocusScope.of(context).unfocus();
    final wrong = _tasks[_task % _tasks.length].check(_answer);
    setState(() {
      _checked = true;
      _wrong = wrong;
      _solved = wrong == null;
    });
    if (wrong == null && !_revealed) celebrate(context);
  }

  void _nextTask() => setState(() {
    _task++;
    _answer = _blank();
    _wrong = null;
    _checked = _solved = _revealed = false;
  });

  Future<void> _practise() => practiseAccess(
    context,
    _update ? 'استعلام التحديث' : 'استعلام الاختيار',
    kinds: {_update ? 'access-update' : 'access-select'},
    topic: 'it-sql',
  );

  @override
  Widget build(BuildContext context) {
    Widget narrow(Widget child) =>
        Center(heightFactor: 1, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: child));
    return Scaffold(
      appBar: AppBar(title: Text('المختبر: ${_update ? 'استعلام التحديث' : 'استعلام الاختيار'}')),
      body: Column(children: [
        narrow(LabSteps(_steps, _step, open: _open, go: _go)),
        Expanded(
          child: narrow(ListView(
            key: ValueKey((_step, _task)),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: switch (_step) {
              0 => _guessPanel(context),
              1 => _runPanel(context),
              2 => _comparePanel(context),
              _ => _taskPanel(context),
            },
          )),
        ),
        _Signs(_cell),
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
      0 when _query.error != null => button('صحّح الاستعلام أولاً', null),
      0 when !_open(1) => button('حدّد السجلات التي تتوقعها أولاً', null),
      0 => button('شغّل الاستعلام', () => _go(1)),
      1 => button('قارن بتخمينك', _seen ? () => _go(2) : null),
      2 => button(_update ? 'تحدَّ نفسك: اكتب استعلام تحديث' : 'تحدَّ نفسك: اكتب استعلاماً', () => _go(3)),
      _ => button('حلّ أسئلة الاستعلامات في الامتحانات السابقة', _practise),
    };
  }

  // 1. Fill the grid and guess.

  List<Widget> _guessPanel(BuildContext context) {
    final theme = Theme.of(context);
    final preset = widget.preset, error = _query.error;
    return [
      if (preset != null)
        LabNote(
          'التجربة مضبوطة على سؤالك',
          text: widget.note,
          child: TextButton.icon(
            onPressed: () => _load(preset),
            icon: const Icon(Icons.restart_alt),
            label: const Text('أعد استعلام السؤال'),
          ),
        )
      else
        Wrap(spacing: 8, children: [
          for (final q in _starts)
            ChoiceChip(
              label: Text(q.table.name, textDirection: TextDirection.ltr),
              selected: q.table == _query.table,
              onSelected: (_) => _load(q),
            ),
        ]),
      const SizedBox(height: 8),
      Text('شبكة تصميم الاستعلام', style: theme.textTheme.titleMedium),
      Text(
        _update
            ? 'اكتب القيمة الجديدة في «تحديث إلى»، والشرط في «المعايير». غيّرهما كما تشاء.'
            : 'اكتب الشرط في «المعايير»، واختر الفرز والحقول الظاهرة. غيّرها كما تشاء.',
        style: theme.textTheme.bodySmall,
      ),
      const SizedBox(height: 8),
      _Grid(key: ValueKey(_filled), query: _query, cell: _cell, onChanged: () => setState(_reset)),
      if (error != null)
        LabVerdict(false, error)
      else if (_query.unknownValue case final hint?)
        LabVerdict(false, hint),
      const Divider(height: 32),
      Text(
        _update ? 'أي السجلات ستتغيّر؟' : 'أي السجلات ستظهر؟',
        style: theme.textTheme.titleMedium,
      ),
      Text('اضغط على كل سجل تتوقعه.', style: theme.textTheme.bodySmall),
      const SizedBox(height: 8),
      _Records(
        table: _query.table,
        selected: _guess,
        onTap: (i) => setState(() {
          _guess.contains(i) ? _guess.remove(i) : _guess.add(i);
          _none = false;
          _result = null;
          _confirmed = _refused = false;
        }),
      ),
      const SizedBox(height: 8),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: FilterChip(
          label: const Text('لا أتوقع أي سجل'),
          selected: _none,
          onSelected: (v) => setState(() {
            _reset();
            _none = v;
          }),
        ),
      ),
    ];
  }

  // 2. Run it.

  List<Widget> _runPanel(BuildContext context) {
    final theme = Theme.of(context);
    final r = _result!, records = r.records;
    if (!_update) {
      return [
        Text('نتيجة الاستعلام: ${recordsCount(records.length)}', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        _Records(table: r.table, columns: r.shown, order: records),
        const SizedBox(height: 16),
        const Text(
          'هذه النتيجة جدول مؤقت للعرض. الجدول الأصلي بقي كما هو.',
          style: TextStyle(height: 1.6),
        ),
      ];
    }
    if (_confirmed) {
      return [
        Text('الجدول بعد التحديث', style: theme.textTheme.titleMedium),
        Text('القيمة القديمة مشطوبة، وتحتها القيمة الجديدة.', style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        _Records(table: r.table, after: r),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => setState(() => _confirmed = false),
          icon: const Icon(Icons.restart_alt),
          label: const Text('أعد الجدول كما كان'),
        ),
        const SizedBox(height: 8),
        const Text('الإعادة متاحة في المختبر فقط. لا يمكن التراجع عن التحديث في Access.', style: TextStyle(height: 1.6)),
      ];
    }
    return [
      Card(
        color: theme.colorScheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.warning_amber_rounded),
              const SizedBox(width: 8),
              Expanded(child: Text('رسالة تأكيد', style: theme.textTheme.titleSmall)),
            ]),
            const SizedBox(height: 6),
            Text(
              '${records.isEmpty ? 'لن يتغيّر أي سجل' : 'سيُحدَّث ${recordsCount(records.length)}'}. '
              'بعد الضغط على «نعم» لا يمكن التراجع عن التغيير. هل تريد المتابعة؟',
              style: const TextStyle(height: 1.6),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              FilledButton(
                onPressed: () => setState(() {
                  _confirmed = true;
                  _refused = false;
                }),
                child: const Text('نعم'),
              ),
              OutlinedButton(onPressed: () => setState(() => _refused = true), child: const Text('لا')),
            ]),
          ]),
        ),
      ),
      if (_refused)
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text('ضغطت «لا»، فلم يتغيّر شيء في الجدول. اضغط «نعم» لترى أثر التحديث.', style: TextStyle(height: 1.6)),
        ),
      const SizedBox(height: 12),
      Text('الجدول قبل التحديث', style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      _Records(table: r.table),
    ];
  }

  // 3. Why each record was picked.

  List<Widget> _comparePanel(BuildContext context) {
    final theme = Theme.of(context);
    final r = _result!, rows = r.table.rows;
    final right = [for (var i = 0; i < rows.length; i++) if (r.matches(rows[i]) == _guess.contains(i)) i].length;
    final picked = _update ? 'تغيّر' : 'ظهر', left = _update ? 'لم يتغيّر' : 'لم يظهر';
    return [
      Text('أصبت في $right من ${recordsCount(rows.length)}', style: theme.textTheme.titleMedium),
      if (r.conditions.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            _update ? 'لم تكتب معياراً، فتغيّرت كل السجلات.' : 'لم تكتب معياراً، فظهرت كل السجلات.',
            style: const TextStyle(height: 1.6),
          ),
        ),
      for (final (i, row) in rows.indexed) ...[
        const Divider(height: 20),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(
            r.matches(row) == _guess.contains(i) ? Icons.check_circle : Icons.cancel,
            color: r.matches(row) == _guess.contains(i) ? Colors.green : Colors.red,
            semanticLabel: r.matches(row) == _guess.contains(i) ? 'تخمين صحيح' : 'تخمين غير صحيح',
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                codeProse('${cellText(row[min(1, row.length - 1)])}: ${r.matches(row) ? picked : left}'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              for (final (n, conditions) in r.conditions.indexed) ...[
                if (n > 0) Text('أو', style: theme.textTheme.bodySmall),
                for (final (f, any) in conditions)
                  for (final (k, all) in any.indexed) ...[
                    if (k > 0) Text('أو', style: theme.textTheme.bodySmall),
                    for (final c in all) _Reason(r.table.fields[f], row[f], c),
                  ],
              ],
              if (_update && r.matches(row))
                for (final (f, u) in r.updates)
                  if (u.computed)
                    CodeText('${r.table.fields[f]}: ${cellText(row[f])} → ${cellText(u.of(row))}', align: TextAlign.right),
            ]),
          ),
        ]),
      ],
      const Divider(height: 24),
      Text('الاستعلام نفسه بلغة SQL', style: theme.textTheme.titleMedium),
      const SizedBox(height: 4),
      CodeText(r.sql),
      const SizedBox(height: 12),
      LabNote('الخلاصة', text: _summary(r)),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: _practise,
        icon: const Icon(Icons.history_edu),
        label: const Text('حلّ أسئلة الاستعلامات في الامتحانات السابقة'),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => _load(_query),
        icon: const Icon(Icons.tune),
        label: const Text('غيّر الاستعلام وجرّب من جديد'),
      ),
    ];
  }

  String _summary(QueryResult r) => [
    _update
        ? 'استعلام التحديث يغيّر القيم في الجدول نفسه، للسجلات التي تحقق المعيار فقط. ومن دون معيار يغيّر كل السجلات.'
        : 'استعلام الاختيار يعرض السجلات التي تحقق المعيار، ولا يغيّر الجدول.',
    if (r.conditions.length > 1) 'المعيار في سطر «أو» يكفي وحده ليُختار السجل.',
    if (r.conditions.any((c) => c.length > 1)) 'المعايير المكتوبة في سطر واحد يجب أن تتحقق معاً.',
    if (!_update && r.conditions.any((row) => row.any((c) => !r.shown.contains(c.$1))))
      'الحقل غير الظاهر يبقى معياره فعّالاً.',
  ].join(' ');

  // 4. A query from a sentence.

  List<Widget> _taskPanel(BuildContext context) {
    final theme = Theme.of(context);
    final task = _tasks[_task % _tasks.length];
    final valid = _checked && _answer.error == null;
    return [
      Text('سؤال تدريبي من التطبيق، وليس سؤالاً وزارياً', style: theme.textTheme.bodySmall),
      const SizedBox(height: 8),
      Text(codeProse(task.text), style: theme.textTheme.titleMedium?.copyWith(height: 1.7)),
      const SizedBox(height: 12),
      _Grid(
        key: ValueKey(('task', _task)),
        query: _answer,
        cell: _cell,
        onChanged: () => setState(() {
          _checked = _solved = false;
          _wrong = null;
        }),
      ),
      const SizedBox(height: 12),
      FilledButton.tonalIcon(
        onPressed: _solved ? null : _check,
        icon: const Icon(Icons.play_arrow),
        label: const Text('شغّل وتحقّق'),
      ),
      if (_checked) LabVerdict(_solved, _solved ? 'استعلام صحيح' : _wrong!),
      if (_checked && !_solved && !_revealed)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(onPressed: () => setState(() => _revealed = true), child: const Text('أظهر الحل')),
        ),
      if (_solved || _revealed) ...[
        const SizedBox(height: 8),
        LabNote('الحل', child: CodeText(task.solution.run().sql)),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _nextTask,
          icon: const Icon(Icons.refresh),
          label: const Text('سؤال تدريبي آخر'),
        ),
      ],
      const SizedBox(height: 16),
      Text(
        !valid ? 'الجدول' : _update ? 'الجدول بعد استعلامك' : 'نتيجة استعلامك',
        style: theme.textTheme.titleMedium,
      ),
      const SizedBox(height: 8),
      if (!valid)
        _Records(table: _answer.table)
      else if (_update)
        _Records(table: _answer.table, after: _answer.run())
      else
        _Records(table: _answer.table, columns: _answer.run().shown, order: _answer.run().records),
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

/// One comparison with the record's own value in it: `90 >= 50`.
class _Reason extends StatelessWidget {
  final String field;
  final Object? value;
  final Comparison comparison;
  const _Reason(this.field, this.value, this.comparison);

  @override
  Widget build(BuildContext context) {
    final met = comparison.test(value);
    return Row(children: [
      Icon(met ? Icons.check : Icons.close, size: 18, semanticLabel: met ? 'يتحقق' : 'لا يتحقق'),
      const SizedBox(width: 6),
      Expanded(
        child: value == null
            ? Text(codeProse('$field فارغ'))
            : Text(
                // Marks around Arabic values keep the sign between them.
                '\u200e${literal(value!)}\u200e ${comparison.op} \u200e${literal(comparison.value)}\u200e',
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.right,
              ),
      ),
    ]);
  }
}

class _Cell {
  final TextEditingController controller;
  final VoidCallback changed;
  final List<String> signs;
  _Cell(this.controller, this.changed, this.signs);

  void insert(String sign) {
    final v = controller.value, s = v.selection;
    final start = s.isValid ? s.start : v.text.length, end = s.isValid ? s.end : v.text.length;
    controller.value = TextEditingValue(
      text: v.text.replaceRange(start, end, sign),
      selection: TextSelection.collapsed(offset: start + sign.length),
    );
    changed();
  }
}

/// Signs that are hard to find on a phone's Arabic keyboard.
class _Signs extends StatelessWidget {
  final ValueNotifier<_Cell?> cell;
  const _Signs(this.cell);

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: cell,
    builder: (context, cell, _) => cell == null
        ? const SizedBox.shrink()
        : TextFieldTapRegion(
            child: Material(
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              child: SizedBox(
                width: double.infinity,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Row(children: [
                      for (final s in cell.signs)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: ActionChip(label: Text(s.trim()), onPressed: () => cell.insert(s)),
                        ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
  );
}

/// The design grid with Access's own rows, one column for each field.
class _Grid extends StatefulWidget {
  final GridQuery query;
  final ValueNotifier<_Cell?> cell;
  final VoidCallback onChanged;
  const _Grid({super.key, required this.query, required this.cell, required this.onChanged});
  @override
  State<_Grid> createState() => _GridState();
}

class _GridState extends State<_Grid> {
  GridQuery get _q => widget.query;
  late final _rows = [if (_q.update) ('تحديث إلى', _q.to), ('المعايير', _q.criteria), ('أو', _q.or)];
  late final _controllers = [
    for (final (_, values) in _rows) [for (final v in values) TextEditingController(text: v)],
  ];
  late final _focus = [
    for (final (r, (name, values)) in _rows.indexed)
      [
        for (var f = 0; f < values.length; f++) FocusNode()..addListener(() => _focused(r, f, name == 'تحديث إلى')),
      ],
  ];

  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    // Start with what is already typed in sight, not only the first fields.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final fields = _q.table.fields.length;
      final last = [for (var f = 0; f < fields; f++) if (_rows.any((r) => r.$2[f].isNotEmpty)) f].lastOrNull;
      if (last == null) return;
      final position = _scroll.position;
      final column = (position.maxScrollExtent + position.viewportDimension) / fields;
      _scroll.jumpTo(((last + 1) * column - position.viewportDimension).clamp(0, position.maxScrollExtent));
    });
  }

  void _focused(int r, int f, bool to) {
    final c = _controllers[r][f];
    if (_focus[r][f].hasFocus) {
      final field = _q.table.fields[f], text = _q.table.isText(f);
      widget.cell.value = _Cell(c, () => _typed(r, f), [
        if (to && !text) ...['[$field]', '*', '/', '+', '-'],
        if (!to) ...['>', '>=', '<', '<=', '=', '<>', ' And ', ' Or '],
        if (text) '"',
      ]);
    } else if (widget.cell.value?.controller == c) {
      widget.cell.value = null;
    }
  }

  void _typed(int r, int f) {
    _rows[r].$2[f] = _controllers[r][f].text;
    widget.onChanged();
  }

  @override
  void dispose() {
    final cell = widget.cell, mine = _controllers.expand((c) => c).toSet();
    // After this frame, because the tree is locked while it is taken down.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        if (mine.contains(cell.value?.controller)) cell.value = null;
      } catch (_) {} // The whole screen is gone.
    });
    _scroll.dispose();
    for (final n in _focus.expand((f) => f)) {
      n.dispose();
    }
    for (final c in mine) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final height = 40 * max(1.0, scale).toDouble(), width = 112 * max(1.0, scale).toDouble();
    final line = BorderSide(color: scheme.outlineVariant);
    Widget box(Widget child, {bool head = false, double? w}) => Container(
      width: w ?? width,
      height: height,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: head ? scheme.surfaceContainerHighest : null,
        border: BorderDirectional(bottom: line, end: line),
      ),
      child: child,
    );
    Widget label(String text) => box(
      SizedBox(width: double.infinity, child: Text(text, maxLines: 1, style: const TextStyle(fontSize: 13))),
      head: true,
      w: 78 * max(1.0, scale).toDouble(),
    );
    Widget name(String text) => FittedBox(fit: BoxFit.scaleDown, child: Text(text, textDirection: TextDirection.ltr));
    final fields = _q.table.fields;
    return Container(
      decoration: BoxDecoration(border: Border.all(color: scheme.outlineVariant), borderRadius: BorderRadius.circular(8)),
      clipBehavior: Clip.antiAlias,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Column(children: [
          label('الحقل'),
          label('الجدول'),
          if (!_q.update) ...[label('فرز'), label('إظهار')],
          for (final (name, _) in _rows) label(name),
        ]),
        Expanded(
          child: SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final (f, field) in fields.indexed)
                Column(children: [
                  box(DefaultTextStyle.merge(style: const TextStyle(fontWeight: FontWeight.bold), child: name(field)), head: true),
                  box(name(_q.table.name)),
                  if (!_q.update) ...[
                    box(DropdownButtonHideUnderline(
                      child: DropdownButton<SortOrder?>(
                        key: ValueKey('sort-$field'),
                        value: _q.sort[f],
                        isExpanded: true,
                        isDense: true,
                        style: TextStyle(fontSize: 13, color: scheme.onSurface, fontFamily: DefaultTextStyle.of(context).style.fontFamily),
                        items: const [
                          DropdownMenuItem(child: Text('بلا فرز')),
                          DropdownMenuItem(value: SortOrder.ascending, child: Text('تصاعدي')),
                          DropdownMenuItem(value: SortOrder.descending, child: Text('تنازلي')),
                        ],
                        onChanged: (v) {
                          _q.sort[f] = v;
                          widget.onChanged();
                        },
                      ),
                    )),
                    box(Checkbox(
                      key: ValueKey('show-$field'),
                      value: _q.show[f],
                      semanticLabel: 'إظهار $field',
                      onChanged: (v) {
                        _q.show[f] = v!;
                        widget.onChanged();
                      },
                    )),
                  ],
                  for (final (r, (rowName, _)) in _rows.indexed)
                    box(Semantics(
                      label: '$rowName $field',
                      child: TextField(
                        key: ValueKey('$rowName-$field'),
                        controller: _controllers[r][f],
                        focusNode: _focus[r][f],
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.left,
                        autocorrect: false,
                        enableSuggestions: false,
                        smartQuotesType: SmartQuotesType.disabled,
                        smartDashesType: SmartDashesType.disabled,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [LengthLimitingTextInputFormatter(60)],
                        style: const TextStyle(fontSize: 14),
                        decoration: const InputDecoration.collapsed(hintText: ''),
                        onChanged: (_) => _typed(r, f),
                      ),
                    )),
                ]),
            ]),
          ),
        ),
      ]),
    );
  }
}

/// A table of records. With [onTap] they can be picked; with [after] the
/// changed values show the old one struck out and the new one under it.
class _Records extends StatelessWidget {
  final AccessTable table;
  final List<int>? columns, order;
  final Set<int>? selected;
  final ValueChanged<int>? onTap;
  final QueryResult? after;
  const _Records({required this.table, this.columns, this.order, this.selected, this.onTap, this.after});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fields = columns ?? [for (var i = 0; i < table.fields.length; i++) i];
    final rows = order ?? [for (var i = 0; i < table.rows.length; i++) i];
    const pick = 40.0;
    Widget cell(Widget child) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
        child: Center(child: child),
      ),
    );
    Widget row(int i) {
      final record = table.rows[i], next = after?.updated(record);
      final chosen = selected?.contains(i) ?? false;
      final changed = after?.matches(record) ?? false;
      final line = Container(
        decoration: BoxDecoration(
          color: chosen || changed ? scheme.primaryContainer.withValues(alpha: .5) : null,
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Row(children: [
          if (onTap != null)
            SizedBox(
              width: pick,
              child: Icon(chosen ? Icons.check_box : Icons.check_box_outline_blank, color: chosen ? scheme.primary : scheme.outline),
            ),
          for (final f in fields)
            cell(
              next == null || compareValues(record[f], next[f]) == 0
                  ? Text(cellText(record[f]), textAlign: TextAlign.center)
                  : Column(children: [
                      Text(
                        cellText(record[f]),
                        semanticsLabel: 'كانت ${cellText(record[f])}',
                        style: TextStyle(decoration: TextDecoration.lineThrough, color: scheme.onSurfaceVariant, fontSize: 12),
                      ),
                      Text(cellText(next[f]), style: const TextStyle(fontWeight: FontWeight.bold)),
                    ]),
            ),
        ]),
      );
      return onTap == null
          ? line
          : Semantics(checked: chosen, child: InkWell(onTap: () => onTap!(i), child: line));
    }

    return Container(
      decoration: BoxDecoration(border: Border.all(color: scheme.outlineVariant), borderRadius: BorderRadius.circular(8)),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: max<double>(box.maxWidth, fields.length * 72 + (onTap == null ? 0 : pick)),
            child: Column(children: [
              ColoredBox(
                color: scheme.surfaceContainerHighest,
                child: Row(children: [
                  if (onTap != null) const SizedBox(width: pick),
                  for (final f in fields)
                    cell(FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(table.fields[f], textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.bold)),
                    )),
                ]),
              ),
              if (rows.isEmpty)
                const Padding(padding: EdgeInsets.all(16), child: Text('لا يوجد سجل يحقق المعيار')),
              for (final i in rows) row(i),
            ]),
          ),
        ),
      ),
    );
  }
}
