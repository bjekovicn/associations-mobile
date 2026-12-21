/// When reminders are sent, as set in Remote Config (or the defaults in code).
class ReminderPolicyEntity {
  /// `d` in the reminder formula: days without playing before the first one.
  final int firstAfterDays;

  /// Each later reminder is this many percent of the gap before (140 = ×1.4).
  final int growthPercent;

  /// Local hour of every reminder.
  final int hour;

  /// All reminders on or off for everyone (the player's own switch is separate).
  final bool enabled;

  const ReminderPolicyEntity({
    required this.firstAfterDays,
    required this.growthPercent,
    required this.hour,
    required this.enabled,
  });
}
