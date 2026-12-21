import 'dart:async';
import 'package:injectable/injectable.dart';
import '/app/analytics/domain/entities/analytics_event_entity.dart';
import '/app/analytics/domain/repositories/analytics_repository.dart';
import '/app/reminder/domain/repositories/reminder_repository.dart';

/// Logs `app_open_source` once per start (`icon` or `reminder`) and again for
/// every reminder tapped while the app is running, so we know whether
/// reminders bring players back.
@lazySingleton
class LogAppOpenSource {
  final ReminderRepository _reminders;
  final AnalyticsRepository _analytics;
  StreamSubscription<void>? _subscription;

  LogAppOpenSource(this._reminders, this._analytics);

  /// Starts listening; a second call does nothing.
  Future<void> start() async {
    if (_subscription != null) {
      return;
    }
    _subscription = _reminders.opened.listen(
      (_) => _analytics.log(AnalyticsEventEntity.appOpenSource('reminder')),
    );
    final fromReminder = await _reminders.launchedFromReminder();
    _analytics.log(
      AnalyticsEventEntity.appOpenSource(fromReminder ? 'reminder' : 'icon'),
    );
  }
}
