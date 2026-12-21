import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '/app/analytics/domain/entities/analytics_event_entity.dart';
import '/app/analytics/domain/repositories/analytics_repository.dart';
import '/app/reminder/domain/repositories/reminder_repository.dart';
import '/app/reminder/domain/logic/plan_reminders.dart';
import '/app/settings/domain/repositories/settings_repository.dart';
import '/app/stats/domain/repositories/stats_repository.dart';
import '/core/config/app_behavior_config.dart';
import '/ui/shared/state/reminder/reminder_state.dart';

/// Reminders for players who stay away: planned again on every visit, asked
/// for permission once after the first games, switched in the settings.
@injectable
class ReminderCubit extends Cubit<ReminderState> {
  final ReminderRepository _reminders;
  final SettingsRepository _settings;
  final StatsRepository _stats;
  final PlanReminders _plan;
  final AnalyticsRepository _analytics;
  late final StreamSubscription<String> _languageSubscription;

  ReminderCubit(
    this._reminders,
    this._settings,
    this._stats,
    this._plan,
    this._analytics,
  ) : super(ReminderState(enabled: _reminders.enabled)) {
    // the texts are in the player's language
    _languageSubscription = _settings.languageChanges.listen((_) => _plan());
  }

  /// The app was opened or came back to the foreground: every planned
  /// reminder moves to count from today.
  Future<void> onVisit() => _plan();

  /// The group left the results screen. Asks for the notification permission
  /// once, after a few games, and never on a game with the review prompt.
  Future<void> afterGame() async {
    if (!_reminders.enabled || _reminders.permissionAsked) {
      return;
    }
    final games = _stats.gamesPlayed;
    if (games < AppBehaviorConfig.gamesBeforeReminderPrompt) {
      return;
    }
    if (games % AppBehaviorConfig.gamesBeforeReviewPrompt == 0) {
      return;
    }
    await _askPermission();
  }

  Future<void> setEnabled(bool value) async {
    await _reminders.setEnabled(value);
    emit(ReminderState(enabled: value));
    if (value && !_reminders.permissionAsked) {
      await _askPermission();
    }
    await _plan();
  }

  Future<void> _askPermission() async {
    final granted = await _reminders.requestPermission();
    _analytics
        .log(AnalyticsEventEntity.notificationPermission(granted: granted));
  }

  @override
  Future<void> close() {
    _languageSubscription.cancel();
    return super.close();
  }
}
