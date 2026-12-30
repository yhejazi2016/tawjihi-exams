import 'package:material_ui/material_ui.dart';

import '../daily_goal.dart';
import '../store.dart';
import '../models.dart';

/// Home card: today's progress towards the goal and the days-in-a-row
/// counter. Tapping it changes the goal.
class DailyGoalCard extends StatefulWidget {
  const DailyGoalCard({super.key});
  @override
  State<DailyGoalCard> createState() => _DailyGoalCardState();
}

class _DailyGoalCardState extends State<DailyGoalCard> {
  /// The app may be reopened on a new day without being restarted.
  late final _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _pickTarget() async {
    final current = Store.instance.dailyGoal.target;
    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('كم سؤالاً تريد أن تحل كل يوم؟', style: Theme.of(c).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final n in DailyGoal.options)
              ListTile(
                title: Text(questionsCount(n)),
                trailing: n == current ? Icon(Icons.check, color: Theme.of(c).colorScheme.primary) : null,
                selected: n == current,
                onTap: () => Navigator.pop(c, n),
              ),
          ]),
        ),
      ),
    );
    if (picked != null) await Store.instance.setDailyTarget(picked);
  }

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: Store.instance, builder: (context, _) => _card(context));

  Widget _card(BuildContext context) {
    final goal = Store.instance.dailyGoal;
    final now = DateTime.now();
    final done = goal.isDone(now);
    final streak = goal.streak(now);
    final answered = goal.answered(now);
    final left = goal.remaining(now);
    final theme = Theme.of(context);
    final color = done ? Colors.green.shade700 : theme.colorScheme.primary;

    final message = done
        ? 'أحسنت، أنجزت هدف اليوم'
        : streak > 0
            ? 'بقي ${questionsCount(left)} لتحافظ على أيامك المتتالية'
            : 'بقي ${questionsCount(left)} لتحقق هدف اليوم';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _pickTarget,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(done ? Icons.check_circle : Icons.flag_outlined, color: color),
              const SizedBox(width: 8),
              Expanded(child: Text('هدف اليوم', style: theme.textTheme.titleMedium)),
              Icon(Icons.local_fire_department,
                  color: streak > 0 ? Colors.orange.shade800 : theme.colorScheme.outline),
              const SizedBox(width: 4),
              Text(streak > 0 ? daysCount(streak) : 'ابدأ اليوم',
                  semanticsLabel: streak > 0 ? 'أيام متتالية: ${daysCount(streak)}' : null,
                  style: theme.textTheme.titleSmall),
            ]),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: done ? 1 : answered / goal.target,
              minHeight: 8,
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: Text(message, style: theme.textTheme.bodyMedium)),
              const SizedBox(width: 8),
              Text('$answered من ${goal.target}', style: theme.textTheme.bodyMedium),
            ]),
            if (goal.best > 1 && goal.best > streak)
              Text('أطول سلسلة لك: ${daysCount(goal.best)}', style: theme.textTheme.bodySmall),
          ]),
        ),
      ),
    );
  }
}
