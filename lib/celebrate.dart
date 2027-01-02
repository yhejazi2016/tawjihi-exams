import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'store.dart';

/// Motivational feedback: confetti, a light vibration and a short phrase
/// when the student gets a question right. Nothing here blocks touches, and
/// all movement is skipped when the device asks for reduced motion.

const _gold = Color(0xFFFFB300);
const _colors = [Color(0xFF1E6FE0), _gold, Color(0xFFFFD966), Color(0xFF43A047), Color(0xFFEC407A)];

bool _reducedMotion(BuildContext context) => MediaQuery.disableAnimationsOf(context);

/// Correct answers in a row that deserve a bigger celebration: 3, then every 5.
bool isStreakMilestone(int streak) => streak == 3 || (streak > 0 && streak % 5 == 0);

/// "3 إجابات", "11 إجابة": the noun form follows the Arabic count.
String streakLabel(int n) => switch (n) {
      1 => 'إجابة صحيحة',
      2 => 'إجابتان صحيحتان متتاليتان',
      >= 3 && <= 10 => '$n إجابات صحيحة متتالية',
      _ => '$n إجابة صحيحة متتالية',
    };

const _praise = ['أحسنت!', 'رائع!', 'ممتاز!', 'إجابة موفقة!', 'عمل جميل!', 'بارك الله فيك!'];
const _comfort = [
  'لا بأس، الخطأ خطوة في طريق الإتقان.',
  'قريباً ستتقن هذا السؤال، الحل أمامك.',
  'كل خطأ تراجعه الآن درجة تكسبها في الامتحان.',
];

/// [turn] rotates the phrases, so two questions in a row never share one.
String praise(int turn) => _praise[turn % _praise.length];
String comfort(int turn) => _comfort[turn % _comfort.length];

/// Vibrates and throws confetti from [origin] (global position), or from the
/// upper middle of the screen when it is null.
void celebrate(BuildContext context, {Offset? origin, bool big = false}) {
  big ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact();
  if (_reducedMotion(context)) return;
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Confetti(origin: origin, count: big ? 70 : 22, reach: big ? 1 : .55, onDone: () => entry.remove()),
  );
  overlay.insert(entry);
}

class _Confetti extends StatefulWidget {
  final Offset? origin;
  final int count;
  final double reach;
  final VoidCallback onDone;
  const _Confetti({required this.origin, required this.count, required this.reach, required this.onDone});
  @override
  State<_Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<_Confetti> with SingleTickerProviderStateMixin {
  late final _pieces = [for (var i = 0; i < widget.count; i++) _Piece(Random(), widget.reach)];
  late final _time = AnimationController(vsync: this, duration: Duration(milliseconds: widget.reach == 1 ? 1800 : 1000));

  @override
  void initState() {
    super.initState();
    _time.forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ExcludeSemantics(
          child: RepaintBoundary(
            child: CustomPaint(size: Size.infinite, painter: _ConfettiPainter(_pieces, _time, widget.origin)),
          ),
        ),
      );
}

class _Piece {
  final double vx, vy, size, spin;
  final Color color;
  final bool round;
  _Piece(Random r, double reach)
      : vx = (r.nextDouble() * 2 - 1) * 330 * reach,
        vy = -(180 + r.nextDouble() * 420) * reach,
        size = 6 + r.nextDouble() * 5,
        spin = (r.nextDouble() * 2 - 1) * 10,
        color = _colors[r.nextInt(_colors.length)],
        round = r.nextInt(3) == 0;
}

class _ConfettiPainter extends CustomPainter {
  final List<_Piece> pieces;
  final AnimationController time;
  final Offset? origin;
  _ConfettiPainter(this.pieces, this.time, this.origin) : super(repaint: time);

  @override
  void paint(Canvas canvas, Size size) {
    final from = origin ?? Offset(size.width / 2, size.height * .35);
    final t = time.value * time.duration!.inMilliseconds / 1000;
    final fade = ((1 - time.value) / .35).clamp(0.0, 1.0);
    for (final p in pieces) {
      canvas
        ..save()
        ..translate(from.dx + p.vx * t, from.dy + p.vy * t + 420 * t * t)
        ..rotate(p.spin * t);
      final paint = Paint()..color = p.color.withValues(alpha: fade);
      if (p.round) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * .6), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}

/// Grows its child into place with a small bounce.
class PopIn extends StatelessWidget {
  final Widget child;
  const PopIn({super.key, required this.child});

  @override
  Widget build(BuildContext context) => _reducedMotion(context)
      ? child
      : TweenAnimationBuilder<double>(
          tween: Tween(begin: .6, end: 1),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutBack,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: child,
        );
}

/// Counts up to [value], for scores.
class CountUp extends StatelessWidget {
  final double value;
  final Widget Function(double value) builder;
  const CountUp({super.key, required this.value, required this.builder});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value),
        duration: _reducedMotion(context) ? Duration.zero : const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (_, v, _) => builder(v),
      );
}

/// The line above the "next question" button: praise and the current streak
/// after a right answer, a kind word after a wrong one.
class CheerLine extends StatelessWidget {
  final bool correct;
  final int streak;
  final int turn;
  const CheerLine({super.key, required this.correct, required this.streak, required this.turn});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.titleMedium;
    if (!correct) {
      return Semantics(
        liveRegion: true,
        child: Text(comfort(turn), textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
      );
    }
    return Semantics(
      liveRegion: true,
      child: PopIn(
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(praise(turn), style: style?.copyWith(color: Colors.green.shade800, fontWeight: FontWeight.bold)),
            if (streak >= 2) StreakBadge(streakLabel(streak)),
          ],
        ),
      ),
    );
  }
}

class StreakBadge extends StatelessWidget {
  final String text;
  final IconData icon;
  const StreakBadge(this.text, {super.key, this.icon = Icons.local_fire_department});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(color: _gold.withValues(alpha: .18), borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 20, color: Colors.deepOrange),
          const SizedBox(width: 6),
          Flexible(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      );
}

/// Shown once under an exam result: celebrates a high score, or beating the
/// student's own best in this exam whatever the score is.
class ResultCheer extends StatefulWidget {
  final Attempt attempt;
  const ResultCheer({super.key, required this.attempt});
  @override
  State<ResultCheer> createState() => _ResultCheerState();
}

class _ResultCheerState extends State<ResultCheer> {
  /// Best percentage before this attempt, or null on the first try.
  late final double? _before = Store.instance.attempts
      .where((a) => a.examId == widget.attempt.examId && a.pending == 0 && !identical(a, widget.attempt))
      .fold<double?>(null, (best, a) => best == null ? a.percent : max(best, a.percent));

  bool get _newBest => _before != null && widget.attempt.percent > _before;

  @override
  void initState() {
    super.initState();
    if (widget.attempt.percent < 80 && !_newBest) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) celebrate(context, big: true);
    });
  }

  @override
  Widget build(BuildContext context) => !_newBest
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Center(
            child: PopIn(
              child: StreakBadge('أفضل نتيجة لك! السابقة كانت ${_before!.round()}%', icon: Icons.emoji_events),
            ),
          ),
        );
}
