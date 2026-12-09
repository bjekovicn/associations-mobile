import 'package:injectable/injectable.dart';
import '/app/policy/domain/repositories/policy_repository.dart';
import '/app/reminder/domain/entities/reminder_schedule.dart';
import '/app/reminder/domain/repositories/reminder_repository.dart';
import '/app/settings/domain/repositories/settings_repository.dart';

/// Plans every reminder again from today. Called on every visit, so a player
/// who keeps coming back never gets one.
@lazySingleton
class PlanReminders {
  final PolicyRepository _policy;
  final ReminderRepository _reminders;
  final SettingsRepository _settings;

  PlanReminders(this._policy, this._reminders, this._settings);

  Future<void> call({DateTime? now}) async {
    final policy = _policy.reminder;
    if (!policy.enabled || !_reminders.enabled) {
      await _reminders.cancelAll();
      return;
    }
    final schedule = ReminderSchedule(
      firstAfterDays: policy.firstAfterDays,
      growthPercent: policy.growthPercent,
      hour: policy.hour,
    );
    await _reminders.schedule(
      times: schedule.timesFrom(now ?? DateTime.now()),
      language: _settings.language,
    );
  }
}
