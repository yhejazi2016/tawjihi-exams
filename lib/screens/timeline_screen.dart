import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../celebrate.dart';
import '../models.dart';
import '../timeline.dart';
import '../ui.dart';
import 'lab_parts.dart';
import 'units_screen.dart';

/// History on a timeline: the student puts five events in order, then moves
/// through the years and sees what led to what.
class TimelineScreen extends StatefulWidget {
  /// Set up on the event of the question it was opened from.
  final Line? line;
  final Event? about;
  final String? note;
  final Random? random;
  const TimelineScreen({super.key, this.line, this.about, this.note, this.random});

  TimelineScreen.fromJson(Map<String, dynamic> lab, {Key? key})
    : this(
        key: key,
        line: lineOf(lab['line'] as String),
        about: lineOf(lab['line'] as String).event(lab['event'] as String),
        note: lab['note'] as String?,
      );

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

enum _Step {
  guess('خمّن'),
  run('شغّل'),
  compare('قارن'),
  challenge('تحدَّ نفسك');

  final String label;
  const _Step(this.label);
}

class _TimelineScreenState extends State<TimelineScreen> {
  late final _random = widget.random ?? Random();
  _Step _step = _Step.guess;
  late Round _round = Round.make(widget.line ?? timelines.first, _random, about: widget.about);

  /// The events in the order the student touched them.
  final _order = <Event>[];
  String? _year;

  /// The event on screen while trying, and how far the student has gone.
  int _at = 0, _reached = -1;

  TimelineChallenge? _challenge;
  int _turn = 0;
  int? _chosen;

  Line get _line => _round.line;
  bool get _guessed => _order.length == _round.events.length && _year != null;
  bool get _seen => _reached == _round.events.length - 1;

  void _new(Line line, {Event? about}) => setState(() {
    if (line != _line) {
      _challenge = null;
      _turn = 0;
    }
    _round = Round.make(line, _random, about: about);
    _order.clear();
    _year = null;
    _at = 0;
    _reached = -1;
    _step = _Step.guess;
  });

  void _move(int to) => setState(() {
    _at = to;
    _reached = max(_reached, to);
  });

  void _go(_Step step) {
    setState(() => _step = step);
    if (step == _Step.run && _reached < 0) _move(0);
    if (step == _Step.challenge && _challenge == null) _newChallenge();
  }

  void _newChallenge() => setState(() {
    _challenge = TimelineChallenge.make(_line, _turn++, _random);
    _chosen = null;
  });

  bool _open(_Step s) => switch (s) {
    _Step.guess || _Step.challenge => true,
    _Step.run => _guessed,
    _Step.compare => _guessed && _seen,
  };

  /// Past questions: those tied to this line first, then the rest of its topic.
  Future<void> _practise() async {
    final messenger = ScaffoldMessenger.of(context), line = _line;
    try {
      final items = await loadSubjectItems((await loadCatalog()).subject('history')!);
      bool tied(PracticeItem i) => i.question.lab?['line'] == line.id;
      final order = [
        ...practiceOrder([...items.where(tied)]),
        ...practiceOrder([...items.where((i) => !tied(i) && i.question.topic == line.topic)]),
      ];
      if (mounted) startPractice(context, line.title, order.take(sessionSize).toList());
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('تعذّر تحميل الأسئلة')));
    }
  }

  String get _practiseLabel => 'حلّ أسئلة «${_line.title}» في الامتحانات السابقة';

  @override
  Widget build(BuildContext context) {
    // The line stays in sight while the years move, if there is room.
    final media = MediaQuery.of(context);
    final pinned = media.size.height >= 700 && media.textScaler.scale(10) <= 12;
    final card = switch (_step) {
      _Step.run => _LineCard(_round, reached: _reached, at: _at),
      _Step.compare => _LineCard(_round, reached: _reached),
      _ => const SizedBox.shrink(),
    };
    Widget narrow(Widget child) =>
        Center(heightFactor: 1, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: child));
    return Scaffold(
      appBar: AppBar(title: const Text('المختبر: الخط الزمني')),
      body: Column(children: [
        narrow(LabSteps(
          [for (final s in _Step.values) s.label],
          _step.index,
          open: (i) => _open(_Step.values[i]),
          go: (i) => _go(_Step.values[i]),
        )),
        if (pinned) narrow(card),
        Expanded(
          child: narrow(ListView(
            key: ValueKey(_step),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (!pinned) card,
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
      _Step.guess when _order.length < _round.events.length => button('رتّب الأحداث الخمسة أولاً', null),
      _Step.guess when _year == null => button('اختر السنة لتشغّل الخط الزمني', null),
      _Step.guess => button('شغّل الخط الزمني', () => _go(_Step.run)),
      _Step.run when !_seen => button('الحدث التالي', () => _move(_at + 1)),
      _Step.run => button('قارن بتخمينك', () => _go(_Step.compare)),
      _Step.compare => button('تحدَّ نفسك بسؤال جديد', () => _go(_Step.challenge)),
      // Where the experiment leads: the questions of past ministry papers.
      _Step.challenge => button(_practiseLabel, _practise),
    };
  }

  // 1. Put the events in order, and guess a year.

  List<Widget> _guessPanel(BuildContext context) {
    final theme = Theme.of(context), scheme = theme.colorScheme;
    return [
      if (widget.about != null)
        LabNote(
          'التجربة مضبوطة على سؤالك',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (_round.dated == widget.about) Text('بين هذه الأحداث: ${widget.about!.label}', style: const TextStyle(height: 1.6)),
            if (widget.note != null) Text(widget.note!, style: const TextStyle(height: 1.6)),
            if (_round.dated != widget.about)
              TextButton.icon(
                onPressed: () => _new(widget.line!, about: widget.about),
                icon: const Icon(Icons.restart_alt),
                label: const Text('أعد حدث السؤال'),
              ),
          ]),
        ),
      Text(_line.title, style: theme.textTheme.titleLarge),
      const Text('رتّب الأحداث: المس الأقدم أولاً، ثم الذي بعده، حتى الأحدث.', style: TextStyle(height: 1.7)),
      const SizedBox(height: 8),
      for (final e in _round.shown)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: MergeSemantics(
            child: ListTile(
              key: ValueKey('event-${e.id}'),
              shape: RoundedRectangleBorder(
                side: BorderSide(color: _order.contains(e) ? scheme.primary : scheme.outlineVariant),
                borderRadius: BorderRadius.circular(10),
              ),
              leading: CircleAvatar(
                radius: 15,
                backgroundColor: _order.contains(e) ? scheme.primary : scheme.surfaceContainerHighest,
                foregroundColor: scheme.onPrimary,
                child: _order.contains(e) ? Text('${_order.indexOf(e) + 1}') : null,
              ),
              title: Text(e.label),
              // A second touch takes the event back, and those after it move up.
              onTap: () => setState(() => _order.contains(e) ? _order.remove(e) : _order.add(e)),
            ),
          ),
        ),
      if (_order.isNotEmpty)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => setState(_order.clear),
            icon: const Icon(Icons.undo),
            label: const Text('امسح الترتيب'),
          ),
        ),
      const SizedBox(height: 8),
      Text('متى كان هذا الحدث: ${_round.dated.label}؟', style: const TextStyle(fontSize: 16, height: 1.6)),
      Wrap(spacing: 8, children: [
        for (final y in _round.years)
          ChoiceChip(
            key: ValueKey('year-$y'),
            label: Text(y),
            selected: _year == y,
            onSelected: (_) => setState(() => _year = y),
          ),
      ]),
      const Divider(height: 28),
      Text('أو اختر درساً آخر', style: theme.textTheme.titleMedium),
      Wrap(spacing: 8, children: [
        for (final l in timelines)
          ChoiceChip(
            key: ValueKey('line-${l.id}'),
            label: Text(l.title),
            selected: l == _line,
            onSelected: (_) => _new(l),
          ),
      ]),
    ];
  }

  // 2. Move through the years.

  List<Widget> _runPanel(BuildContext context) {
    final theme = Theme.of(context), events = _round.events, e = events[_at];
    return [
      // Oldest on the left, as the line above and the book draw it.
      Directionality(textDirection: TextDirection.ltr, child: Row(children: [
        IconButton(
          key: const ValueKey('back'),
          tooltip: 'الحدث السابق',
          onPressed: _at == 0 ? null : () => _move(_at - 1),
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Slider(
            value: _at.toDouble(),
            max: events.length - 1,
            divisions: events.length - 1,
            semanticFormatterCallback: (v) => '${events[v.round()].label}، ${events[v.round()].when}',
            onChanged: (v) => _move(v.round()),
          ),
        ),
        IconButton(
          key: const ValueKey('forward'),
          tooltip: 'الحدث التالي',
          onPressed: _at == events.length - 1 ? null : () => _move(_at + 1),
          icon: const Icon(Icons.chevron_right),
        ),
      ])),
      _EventCard(_line, e, onOpen: (x) => _move(events.indexOf(x)), within: events),
      const SizedBox(height: 12),
      Text('ما مرّ حتى الآن', style: theme.textTheme.titleMedium),
      for (var i = 0; i <= _reached; i++)
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          selected: i == _at,
          leading: const Icon(Icons.circle, size: 12),
          title: Text('${events[i].when}: ${events[i].label}'),
          subtitle: i == 0 ? null : Text(gap(events[i - 1], events[i])),
          onTap: () => _move(i),
        ),
    ];
  }

  // 3. Compare with the guess, and read the whole lesson.

  List<Widget> _comparePanel(BuildContext context) {
    final theme = Theme.of(context);
    Widget result(bool right, String title, String? guess) => ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        right ? Icons.check_circle : Icons.cancel,
        color: right ? Colors.green : Colors.red,
        semanticLabel: right ? 'تخمين صحيح' : 'تخمين غير صحيح',
      ),
      title: Text(title),
      subtitle: right || guess == null ? null : Text(guess),
    );
    final right = _round.right(_order), dated = _round.dated;
    return [
      Text(
        right == _round.events.length ? 'ترتيبك صحيح كله' : 'أصبت في $right من ${_round.events.length} مواضع',
        style: theme.textTheme.titleMedium,
      ),
      for (final (i, e) in _round.events.indexed)
        result(_order[i] == e, '${i + 1}. ${e.label}، ${e.when}', 'وضعته في المرتبة ${_order.indexOf(e) + 1}'),
      const Divider(height: 24),
      Text('السنة', style: theme.textTheme.titleMedium),
      result(_year == dated.when, '${dated.label}: ${dated.when}', 'خمّنت: $_year'),
      const SizedBox(height: 12),
      const LabNote(
        'الخلاصة',
        text: 'لا تحفظ السنوات منفصلة. اربط كل حدث بما مهّد له وبما نتج عنه، فيدلّك السبب على الترتيب.',
      ),
      const SizedBox(height: 8),
      Card(
        child: ExpansionTile(
          title: Text('كل أحداث «${_line.title}» في التجربة'),
          shape: const Border(),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            for (final e in _line.events)
              Padding(padding: const EdgeInsets.only(top: 12), child: _EventText(_line, e)),
          ],
        ),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: _practise,
        icon: const Icon(Icons.history_edu),
        label: Text(_practiseLabel, textAlign: TextAlign.center),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => _new(_line),
        icon: const Icon(Icons.shuffle),
        label: const Text('رتّب أحداثاً أخرى'),
      ),
    ];
  }

  // 4. A new question.

  List<Widget> _challengePanel(BuildContext context) {
    final theme = Theme.of(context);
    final q = _challenge!;
    final answered = _chosen != null;
    return [
      Text('${_line.title}: سؤال تدريبي من التطبيق، وليس سؤالاً وزارياً', style: theme.textTheme.bodySmall),
      const SizedBox(height: 8),
      Text(q.prompt, style: theme.textTheme.titleMedium?.copyWith(height: 1.9)),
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
              Expanded(child: Text(text, style: const TextStyle(height: 1.6))),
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
        for (final e in q.events) Text('${e.date}: ${e.label}', style: const TextStyle(height: 1.8, fontSize: 16)),
        if (q.why != null) Text(q.why!, style: const TextStyle(height: 1.8, fontSize: 16)),
        for (final e in q.events)
          if (e.caution != null) Text(e.caution!, style: const TextStyle(height: 1.8)),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _newChallenge,
          icon: const Icon(Icons.refresh),
          label: const Text('سؤال تدريبي آخر'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _new(_line),
          icon: const Icon(Icons.timeline),
          label: const Text('عد إلى الخط الزمني'),
        ),
      ],
    ];
  }
}

/// An event in words: its date, what happened, what led to it, and the page.
class _EventText extends StatelessWidget {
  final Line line;
  final Event event;
  const _EventText(this.line, this.event);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), cause = line.causeOf(event);
    return SizedBox(
      width: double.infinity,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${event.date}: ${event.label}', style: theme.textTheme.titleSmall),
        Text(event.about, style: const TextStyle(height: 1.7)),
        if (cause != null) Text('مهّد له: ${cause.label} (${cause.when}). ${event.why}', style: const TextStyle(height: 1.7)),
        if (event.caution != null) Text(event.caution!, style: TextStyle(height: 1.7, color: _accent(context))),
        Text(event.source, style: theme.textTheme.bodySmall),
      ]),
    );
  }
}

Color _accent(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? Colors.orange.shade300 : Colors.deepOrange.shade800;

/// The event the slider stands on, with the events it is tied to.
class _EventCard extends StatelessWidget {
  final Line line;
  final Event event;
  final ValueChanged<Event> onOpen;

  /// The events the slider can reach.
  final List<Event> within;
  const _EventCard(this.line, this.event, {required this.onOpen, required this.within});

  @override
  Widget build(BuildContext context) {
    final cause = line.causeOf(event);
    final ties = [
      if (cause != null && within.contains(cause)) ('مهّد له', cause, Icons.undo),
      for (final r in line.resultsOf(event)) if (within.contains(r)) ('مهّد لـ', r, Icons.redo),
    ];
    Widget chip(String title, Event e, IconData icon) => ActionChip(
      key: ValueKey('to-${e.id}'),
      avatar: Icon(icon, size: 18),
      label: Text('$title: ${e.label}، ${e.when}'),
      onPressed: () => onOpen(e),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _EventText(line, event),
          if (ties.isNotEmpty) const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final (title, e, icon) in ties) chip(title, e, icon)]),
        ]),
      ),
    );
  }
}

/// The line itself, oldest on the left as the book draws its own.
class _LineCard extends StatelessWidget {
  final Round round;
  final int reached;
  final int? at;
  const _LineCard(this.round, {required this.reached, this.at});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), scheme = theme.colorScheme, events = round.events;
    final e = at == null ? null : events[at!];
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          if (e != null)
            Semantics(
              liveRegion: true,
              child: Column(children: [
                Text(e.when, key: const ValueKey('year'), style: theme.textTheme.headlineSmall?.copyWith(color: scheme.primary)),
                Text(e.label, textAlign: TextAlign.center, style: theme.textTheme.titleSmall),
              ]),
            ),
          ExcludeSemantics(
            child: SizedBox(
              height: 44,
              width: double.infinity,
              child: CustomPaint(
                painter: _LinePainter(
                  round,
                  reached: reached,
                  at: at,
                  line: scheme.outline,
                  dot: scheme.primary,
                  link: _accent(context),
                  hole: scheme.surface,
                ),
              ),
            ),
          ),
          Row(textDirection: TextDirection.ltr, children: [
            Text('الأقدم', style: theme.textTheme.bodySmall),
            const Spacer(),
            Text('الأحدث', style: theme.textTheme.bodySmall),
          ]),
        ]),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  final Round round;
  final int reached;
  final int? at;
  final Color line, dot, link, hole;
  const _LinePainter(this.round,
      {required this.reached, required this.at, required this.line, required this.dot, required this.link, required this.hole});

  /// Half by the years and half by the order, so that events of one year do
  /// not fall on each other.
  List<double> get _places {
    final events = round.events, first = events.first.year, span = max(1, events.last.year - first);
    return [
      for (final (i, e) in events.indexed) .05 + .87 * (.5 * (e.year - first) / span + .5 * i / (events.length - 1)),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height - 12, places = _places, events = round.events;
    Offset spot(int i) => Offset(places[i] * size.width, y);
    final axis = Paint()
      ..color = line
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(2, y), Offset(size.width - 2, y), axis);
    canvas.drawLine(Offset(size.width - 2, y), Offset(size.width - 9, y - 5), axis);
    canvas.drawLine(Offset(size.width - 2, y), Offset(size.width - 9, y + 5), axis);
    // An arc from an event to the one it led to.
    final arc = Paint()
      ..color = link
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var i = 0; i <= reached; i++) {
      final from = events.indexWhere((e) => e.id == events[i].because);
      if (from < 0) continue;
      final a = spot(from), b = spot(i);
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, y - 9)
          ..quadraticBezierTo((a.dx + b.dx) / 2, y - 42, b.dx, y - 9),
        arc,
      );
    }
    for (var i = 0; i < events.length; i++) {
      canvas.drawCircle(spot(i), i == at ? 9 : 6, Paint()..color = i <= reached ? dot : line);
      if (i > reached || i == at) canvas.drawCircle(spot(i), 4, Paint()..color = hole);
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.round != round || old.reached != reached || old.at != at || old.dot != dot;
}
