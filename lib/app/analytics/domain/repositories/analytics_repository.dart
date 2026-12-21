import '/app/analytics/domain/entities/analytics_event_entity.dart';

abstract class AnalyticsRepository {
  /// Sends [event] in the background. Never throws and never waits, so the
  /// game is never slowed down or broken by analytics.
  void log(AnalyticsEventEntity event);

  /// Sets a user property for segments (for example `games_bucket`), the same way.
  void setUserProperty(String name, String value);
}
