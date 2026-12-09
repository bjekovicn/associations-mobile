import '/app/analytics/domain/entities/analytics_event.dart';

abstract class AnalyticsRepository {
  /// Sends [event] in the background. Never throws and never waits, so the
  /// game is never slowed down or broken by analytics.
  void log(AnalyticsEvent event);
}
