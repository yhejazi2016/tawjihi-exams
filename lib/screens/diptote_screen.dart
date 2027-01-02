import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../celebrate.dart';
import '../diptote.dart';
import '../models.dart';
import '../ui.dart';
import 'lab_parts.dart';
import 'units_screen.dart';

/// Nouns without tanween (الممنوع من الصرف): the student swaps the noun of a
/// sentence and watches the sign of its last letter change.
class DiptoteScreen extends StatefulWidget {
  /// The word of the question it was opened from, and where it comes from.
  final Phrase? preset;
  final String? note;
  final Random? random;
  const DiptoteScreen({super.key, this.preset, this.note, this.random});
  @override
  State<DiptoteScreen> createState() => _DiptoteScreenState();
}

enum _Step {
  guess('خمّن'),
  run('شغّل'),
  compare('قارن'),
  challenge('تحدَّ نفسك');

  final String label;
  const _Step(this.label);
}

class _DiptoteScreenState extends State<DiptoteScreen> {
  late final _random = widget.random ?? Random();
  _Step _step = _Step.guess;

  /// The sentence guessed about.
  late Phrase _p = widget.preset ?? Phrase(nouns.first, Case.jarr);
  Mark? _mark;
  String? _reason;

  /// The sentence on screen while trying, and those tried, newest first.
  late Phrase _live = _p;
  final _tried = <Phrase>[];

  DiptoteChallenge? _challenge;
  int _turn = 0;
  int? _chosen;

  /// Both kinds of noun have been tried.
  bool get _seen => _tried.any((p) => p.noun.diptote) && _tried.any((p) => !p.noun.diptote);
  bool get _guessed => _mark != null && _reason != null;

  void _set(Phrase p) => setState(() {
    _p = _live = p;
    _mark = _reason = null;
    _tried.clear();
    _step = _Step.guess;
  });

  void _try(Phrase p) => setState(() {
    _live = p;
    _tried
      ..removeWhere(p.same)
      ..insert(0, p);
  });

  void _go(_Step step) {
    setState(() => _step = step);
    if (step == _Step.run && _tried.isEmpty) _try(_p);
    if (step == _Step.challenge && _challenge == null) _newChallenge();
  }

  void _newChallenge() => setState(() {
    _challenge = DiptoteChallenge.make(_turn++, _random);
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
      final items = await loadSubjectItems((await loadCatalog()).subject('arabic')!);
      bool tied(PracticeItem i) => i.question.lab?['kind'] == 'diptote';
      final order = [
        ...practiceOrder([...items.where(tied)]),
        ...practiceOrder([...items.where((i) => !tied(i) && i.question.topic == 'arabic-diptotes')]),
      ];
      if (mounted) startPractice(context, 'الممنوع من الصرف', order.take(sessionSize).toList());
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('تعذّر تحميل الأسئلة')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // The sentence stays in sight while the word changes, if there is room.
    final pinned = MediaQuery.sizeOf(context).height >= 600;
    final sentence = _step == _Step.challenge
        ? const SizedBox.shrink()
        : _Sentence(_step == _Step.run ? _live : _p, solved: _step != _Step.guess);
    Widget narrow(Widget child) =>
        Center(heightFactor: 1, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: child));
    return Scaffold(
      appBar: AppBar(title: const Text('المختبر: الممنوع من الصرف')),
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
      _Step.guess when !_guessed => button('أكمل تخمينيك لتظهر العلامة', null),
      _Step.guess => button('أظهر العلامة', () => _go(_Step.run)),
      _Step.run when !_seen => button('بدّل الكلمة لتقارن', null),
      _Step.run => button('قارن بتخمينك', () => _go(_Step.compare)),
      _Step.compare => button('تحدَّ نفسك بسؤال جديد', () => _go(_Step.challenge)),
      // Where the experiment leads: the questions of past ministry papers.
      _Step.challenge => button(_practiseLabel, _practise),
    };
  }

  static const _practiseLabel = 'حلّ أسئلة الممنوع من الصرف في الامتحانات السابقة';

  /// The noun, its case and its form.
  List<Widget> _controls(BuildContext context, Phrase p, ValueChanged<Phrase> onChanged) {
    final small = Theme.of(context).textTheme.bodySmall;
    // The question's word and its partner come first in their list.
    final own = widget.preset?.noun;
    final words = [
      for (final n in nouns)
        if (n.group == p.noun.group && (n == own || n == p.noun || n == p.paired.noun)) n,
      for (final n in nouns)
        if (n.group == p.noun.group && !n.extra) n,
    ];
    return [
      Wrap(spacing: 8, children: [
        for (final g in Group.values)
          ChoiceChip(
            key: ValueKey('group-${g.name}'),
            label: Text(g.label),
            selected: g == p.noun.group,
            onSelected: (_) {
              if (g != p.noun.group) onChanged(p.copy(noun: nouns.firstWhere((n) => n.group == g)));
            },
          ),
      ]),
      const SizedBox(height: 8),
      Text('الكلمة', style: small),
      Wrap(spacing: 8, children: [
        for (final n in {...words})
          ChoiceChip(
            key: ValueKey('word-${n.plain}'),
            label: Text(n.text, style: const TextStyle(fontSize: 16)),
            selected: n == p.noun,
            onSelected: (_) => onChanged(p.copy(noun: n)),
          ),
      ]),
      const SizedBox(height: 8),
      Text('موقعها من الإعراب', style: small),
      Wrap(spacing: 8, children: [
        for (final c in Case.values)
          ChoiceChip(
            key: ValueKey('case-${c.name}'),
            label: Text(c.label),
            selected: c == p.place,
            onSelected: (_) => onChanged(p.copy(place: c)),
          ),
      ]),
      if (p.noun.forms.length > 1) ...[
        const SizedBox(height: 8),
        Text('حالتها', style: small),
        Wrap(spacing: 8, children: [
          for (final f in p.noun.forms)
            ChoiceChip(
              key: ValueKey('form-${f.name}'),
              label: Text(f.label),
              selected: f == p.form,
              onSelected: (_) => onChanged(p.copy(form: f)),
            ),
        ]),
      ],
    ];
  }

  // 1. Choose the word, and guess.

  List<Widget> _guessPanel(BuildContext context) {
    final theme = Theme.of(context);
    final preset = widget.preset;
    return [
      if (preset != null)
        LabNote(
          'التجربة مضبوطة على سؤالك',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (widget.note != null) Text(widget.note!, style: const TextStyle(height: 1.6)),
            if (!_p.same(preset))
              TextButton.icon(
                onPressed: () => _set(preset),
                icon: const Icon(Icons.restart_alt),
                label: const Text('أعد كلمة السؤال'),
              ),
          ]),
        ),
      Text('ماذا تتوقع؟', style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      Text('ما علامة آخر الكلمة «${_p.bareWord}»؟'),
      Wrap(spacing: 8, children: [
        for (final m in _p.choices)
          ChoiceChip(
            key: ValueKey('mark-${m.name}'),
            label: Text(m.label),
            selected: _mark == m,
            onSelected: (_) => setState(() => _mark = m),
          ),
      ]),
      const SizedBox(height: 12),
      const Text('هل هي ممنوعة من الصرف هنا؟ ولماذا؟'),
      Wrap(spacing: 8, children: [
        for (final (i, r) in _p.reasons.indexed)
          ChoiceChip(
            key: ValueKey('reason-$i'),
            label: Text(r),
            selected: _reason == r,
            onSelected: (_) => setState(() => _reason = r),
          ),
      ]),
      const Divider(height: 28),
      Text('أو اختر كلمة أخرى', style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      ..._controls(context, _p, _set),
    ];
  }

  // 2. Swap the word, and watch.

  List<Widget> _runPanel(BuildContext context) {
    final theme = Theme.of(context);
    final p = _live, other = p.paired;
    return [
      SizedBox(
        width: double.infinity,
        child: FilledButton.tonalIcon(
          key: const ValueKey('swap'),
          onPressed: () => _try(other),
          icon: const Icon(Icons.swap_horiz),
          label: Text('ضع «${other.bareWord}» مكان «${p.bareWord}»'),
        ),
      ),
      const SizedBox(height: 8),
      LabNote(
        p.noun.diptote
            ? p.restricted
                  ? 'ممنوعة من الصرف: ${p.noun.reason!.label}'
                  : 'صُرفت هنا لأنها ${p.form == NounForm.al ? 'معرّفة بأل' : 'مضافة'}'
            : 'مصروفة',
        child: Text(
          p.noun.diptote && !p.restricted
              ? 'أصلها ممنوع من الصرف (${p.noun.reason!.label})، لكن ${p.form == NounForm.al ? 'أل' : 'الإضافة'} تعيد إليها الكسرة في الجر. ولا تنوين مع ${p.form == NounForm.al ? 'أل' : 'الإضافة'} في أي اسم.'
              : p.noun.why,
          style: const TextStyle(height: 1.6),
        ),
      ),
      const SizedBox(height: 12),
      ..._controls(context, p, _try),
      if (_tried.length > 1) ...[
        const Divider(height: 28),
        Text('ما جرّبته', style: theme.textTheme.titleMedium),
        for (final t in _tried.take(6))
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(t.sentence(), style: const TextStyle(fontSize: 17)),
            subtitle: Text('${t.markLabel} · ${t.noun.diptote ? t.restricted ? 'ممنوعة من الصرف' : t.reason : 'مصروفة'}'),
            onTap: () => _try(t),
          ),
      ],
    ];
  }

  // 3. Compare with the guess, and with the rule.

  List<Widget> _comparePanel(BuildContext context) {
    final theme = Theme.of(context);
    const line = TextStyle(height: 1.8, fontSize: 16);
    Widget result(String title, String right, String? guess) => ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        guess == right ? Icons.check_circle : Icons.cancel,
        color: guess == right ? Colors.green : Colors.red,
        semanticLabel: guess == right ? 'تخمين صحيح' : 'تخمين غير صحيح',
      ),
      title: Text('$title: $right'),
      subtitle: guess == right ? null : Text('خمّنت: $guess'),
    );
    return [
      if (_guessed) ...[
        Text('تخمينك وما ظهر', style: theme.textTheme.titleMedium),
        result('العلامة', _p.mark.label, _mark!.label),
        result('السبب', _p.reason, _reason),
        const Divider(height: 24),
      ],
      Text('الإعراب', style: theme.textTheme.titleMedium),
      Text('${_p.word()}: ${_p.parsing}', style: line),
      const Divider(height: 24),
      Text('كلمتان في الموقع نفسه', style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      _table(context),
      const SizedBox(height: 12),
      const LabNote(
        'الخلاصة',
        text: 'الممنوع من الصرف لا يُنوَّن، ويُجر بالفتحة عوضاً عن الكسرة. ويُصرف إذا عُرّف بأل أو أُضيف، فيُجر بالكسرة.',
      ),
      const SizedBox(height: 8),
      _reasonsCard(context),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: _practise,
        icon: const Icon(Icons.history_edu),
        label: const Text(_practiseLabel, textAlign: TextAlign.center),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => _set(_p),
        icon: const Icon(Icons.tune),
        label: const Text('جرّب كلمة أخرى'),
      ),
    ];
  }

  /// The word beside its partner, in every case and form it has.
  Widget _table(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final a = _p.noun, b = _p.paired.noun;
    Widget cell(String text, {bool head = false, bool mark = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: head ? null : 17,
          height: 1.5,
          fontWeight: head || mark ? FontWeight.bold : null,
          color: mark ? scheme.primary : null,
        ),
      ),
    );
    return Table(
      border: TableBorder.all(color: scheme.outlineVariant, borderRadius: BorderRadius.circular(8)),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: BoxDecoration(color: scheme.surfaceContainerHigh),
          children: [
            cell('الموقع', head: true),
            for (final n in [a, b]) cell(n.diptote ? 'ممنوعة من الصرف' : 'مصروفة', head: true),
          ],
        ),
        for (final f in a.forms.where(b.forms.contains))
          for (final c in Case.values)
            TableRow(children: [
              cell(switch (f) { NounForm.bare => c.label, NounForm.al => '${c.label} مع أل', NounForm.idafa => '${c.label} مع الإضافة' }, head: true),
              for (final n in [a, b])
                cell(
                  '${Phrase(n, c, f).word()}${f == NounForm.idafa ? ' ${n.owner}' : ''}',
                  mark: Phrase(n, c, f).restricted && c == Case.jarr,
                ),
            ]),
      ],
    );
  }

  Widget _reasonsCard(BuildContext context) {
    final theme = Theme.of(context);
    Widget list(String title, Iterable<Reason> reasons) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: theme.textTheme.titleSmall),
        for (final r in reasons)
          Text(
            '• ${r.label}: ${nouns.where((n) => n.reason == r && n.also.isEmpty || n.reason == r && !n.extra).take(3).map((n) => n.text).join('، ')}',
            style: TextStyle(height: 1.7, fontWeight: r == _p.noun.reason ? FontWeight.bold : null),
          ),
      ]),
    );
    return Card(
      child: ExpansionTile(
        title: const Text('أسباب المنع من الصرف في كتابك'),
        shape: const Border(),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedAlignment: AlignmentDirectional.centerStart,
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          list('لسببين', Reason.values.where((r) => r.causes == 2)),
          list('لسبب واحد', Reason.values.where((r) => r.causes == 1)),
        ],
      ),
    );
  }

  // 4. A new question.

  List<Widget> _challengePanel(BuildContext context) {
    final theme = Theme.of(context);
    final q = _challenge!;
    final answered = _chosen != null;
    return [
      Text('سؤال تدريبي من التطبيق، وليس سؤالاً وزارياً', style: theme.textTheme.bodySmall),
      const SizedBox(height: 8),
      Text(q.text, style: theme.textTheme.titleMedium?.copyWith(height: 1.9)),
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
              Expanded(child: Text(text, style: const TextStyle(fontSize: 19, height: 1.6))),
              if (answered && o == q.answer) const Icon(Icons.check, color: Colors.green, semanticLabel: 'الصحيحة'),
              if (answered && o == _chosen && o != q.answer)
                const Icon(Icons.close, color: Colors.red, semanticLabel: 'إجابتك'),
            ]),
          ),
        ),
      if (answered) ...[
        LabVerdict(_chosen == q.answer, _chosen == q.answer ? 'إجابة صحيحة' : 'إجابة خاطئة'),
        const SizedBox(height: 4),
        Text('الحل:\n${q.explanation}', style: const TextStyle(height: 1.8, fontSize: 16)),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _set(q.setup),
          icon: const Icon(Icons.science_outlined),
          label: const Text('جرّب هذه الكلمة في التجربة'),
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

/// The sentence in large letters with the noun marked, and the name of the
/// sign under it. Before the guess the last letter is bare.
class _Sentence extends StatelessWidget {
  final Phrase phrase;
  final bool solved;
  const _Sentence(this.phrase, {required this.solved});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), scheme = theme.colorScheme;
    final p = phrase;
    // The odd sign of the lesson, a fatha in place of a kasra, stands out.
    final odd = theme.brightness == Brightness.dark ? Colors.orange.shade300 : Colors.deepOrange.shade800;
    final color = solved && p.restricted && p.place == Case.jarr ? odd : scheme.primary;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Text.rich(
            key: const ValueKey('sentence'),
            TextSpan(children: [
              TextSpan(text: p.before),
              TextSpan(
                text: solved ? p.word() : p.bareWord,
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
              TextSpan(text: p.after),
            ]),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(height: 1.8),
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              solved ? '${p.place.label}: ${p.markLabel}' : 'ما علامة آخر الكلمة الملوّنة؟',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(color: solved ? color : null),
            ),
          ),
        ]),
      ),
    );
  }
}
