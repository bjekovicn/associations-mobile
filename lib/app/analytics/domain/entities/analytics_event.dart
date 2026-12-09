import '/app/ads/domain/entities/ad_paid.dart';

/// One analytics event: a name and its parameters (strings and numbers only).
class AnalyticsEvent {
  final String name;
  final Map<String, Object> params;

  const AnalyticsEvent(this.name, [this.params = const {}]);

  /// Our own revenue event. Never named `ad_impression`: the AdMob link logs
  /// that one, and the revenue would be counted twice.
  factory AnalyticsEvent.adPaid(AdPaid paid) => AnalyticsEvent('ad_paid', {
        'format': paid.format,
        'place': paid.place,
        'value_micros': paid.valueMicros,
        'currency': paid.currency,
        'precision': paid.precision,
      });
}
