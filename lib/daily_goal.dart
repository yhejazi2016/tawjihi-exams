/// The student's daily goal: how many questions to answer each day, how many
/// were answered today, and how many days in a row the goal was reached.
///
/// Days are whole calendar days on the device, stored as a day number so that
/// daylight-saving changes cannot break the count.
class DailyGoal {
  static const options = [5, 10, 20, 30];
  static const defaultTarget = 10;

  int target;
  int _day; // the day [_count] belongs to
  int _count;
  int _lastDone; // the last day the goal was reached
  int _streak; // days in a row, ending on [_lastDone]
  int best;

  DailyGoal({this.target = defaultTarget})
      : _day = 0,
        _count = 0,
        _lastDone = 0,
        _streak = 0,
        best = 0;

  static int _dayNumber(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

  /// Questions answered on the day of [now].
  int answered(DateTime now) => _day == _dayNumber(now) ? _count : 0;

  int remaining(DateTime now) => (target - answered(now)).clamp(0, target);

  /// Whether the goal was reached today. It stays reached if the student
  /// raises the target afterwards. A last day of "tomorrow" means the student
  /// travelled west across midnight, and that day still counts.
  bool isDone(DateTime now) {
    final gap = _dayNumber(now) - _lastDone;
    return gap == 0 || gap == -1;
  }

  /// Days in a row. Today does not break the streak until it is over.
  int streak(DateTime now) => isDone(now) || _dayNumber(now) - _lastDone == 1 ? _streak : 0;

  void add(int questions, DateTime now) {
    if (questions <= 0) return;
    _count = answered(now) + questions;
    _day = _dayNumber(now);
    _check(now);
  }

  void setTarget(int value, DateTime now) {
    target = value;
    _check(now);
  }

  void _check(DateTime now) {
    if (answered(now) < target || isDone(now)) return;
    _streak = streak(now) + 1;
    _lastDone = _dayNumber(now);
    if (_streak > best) best = _streak;
  }

  Map<String, dynamic> toJson() => {
        'target': target,
        'day': _day,
        'count': _count,
        'lastDone': _lastDone,
        'streak': _streak,
        'best': best,
      };

  DailyGoal.fromJson(Map<String, dynamic> j)
      : target = j['target'] ?? defaultTarget,
        _day = j['day'] ?? 0,
        _count = j['count'] ?? 0,
        _lastDone = j['lastDone'] ?? 0,
        _streak = j['streak'] ?? 0,
        best = j['best'] ?? 0;
}

/// "يومان", "3 أيام", "15 يوماً": Arabic counts take a different noun form.
String daysCount(int n) => switch (n) {
      1 => 'يوم واحد',
      2 => 'يومان',
      _ => switch (n % 100) {
          >= 3 && <= 10 => '$n أيام',
          >= 11 => '$n يوماً',
          _ => '$n يوم',
        },
    };
