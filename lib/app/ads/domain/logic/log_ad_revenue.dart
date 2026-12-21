import 'dart:async';
import 'package:injectable/injectable.dart';
import '/app/ads/domain/repositories/ads_repository.dart';
import '/app/analytics/domain/entities/analytics_event_entity.dart';
import '/app/analytics/domain/repositories/analytics_repository.dart';

/// Logs the revenue of every ad impression as `ad_paid`.
@lazySingleton
class LogAdRevenue {
  final AdsRepository _ads;
  final AnalyticsRepository _analytics;
  StreamSubscription<void>? _subscription;

  LogAdRevenue(this._ads, this._analytics);

  /// Starts listening; a second call does nothing.
  void start() {
    _subscription ??= _ads.paid.listen(
      (paid) => _analytics.log(AnalyticsEventEntity.adPaid(
        format: paid.format,
        place: paid.place,
        valueMicros: paid.valueMicros,
        currency: paid.currency,
        precision: paid.precision,
      )),
    );
  }
}
