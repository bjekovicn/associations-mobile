/// When reminders come: after `d` days without playing, and the gap keeps
/// growing, with no limit on the count (exponential backoff). The first three
/// double (d, 2d + 1, 4d + 2); every later one is `g` times the one before,
/// rounded. d = 3, g = 1.4 gives 3, 7, 14, 20, 28, 39, 55, 77, 108, 151 …
class ReminderSchedule {
  /// Reminders are planned this far ahead; every visit plans again from that day.
  static const int horizonDays = 730;

  final int firstAfterDays;

  /// `g` × 100, for example 140 for 1.4.
  final int growthPercent;

  final int hour;

  const ReminderSchedule({
    required this.firstAfterDays,
    required this.growthPercent,
    required this.hour,
  });

  /// Days without playing of every reminder within [horizonDays].
  List<int> get days {
    final days = <int>[];
    if (firstAfterDays < 1) {
      return days;
    }
    var day = firstAfterDays;
    while (day <= horizonDays) {
      days.add(day);
      day = _next(days.length, day);
    }
    return days;
  }

  int _next(int count, int day) {
    if (count == 1) {
      return 2 * day + 1;
    }
    if (count == 2) {
      return 2 * day;
    }
    final grown = (day * growthPercent + 50) ~/ 100;
    // always later than the previous one, even with a tiny factor
    return grown > day ? grown : day + 1;
  }

  /// The local time of every reminder, counted from the visit at [now].
  List<DateTime> timesFrom(DateTime now) {
    return [
      for (final day in days)
        DateTime(now.year, now.month, now.day + day, hour),
    ];
  }
}
