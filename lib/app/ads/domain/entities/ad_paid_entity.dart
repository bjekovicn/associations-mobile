/// Revenue of one ad impression, as AdMob reports it in `onPaidEvent`.
class AdPaidEntity {
  /// Ad format, for example `interstitial`.
  final String format;

  /// Where in the app the ad was shown, for example `game_start`.
  final String place;

  /// Revenue in millionths of [currency].
  final int valueMicros;

  /// ISO 4217 currency code.
  final String currency;

  /// How exact the value is: `unknown`, `estimated`, `publisherProvided` or `precise`.
  final String precision;

  const AdPaidEntity({
    required this.format,
    required this.place,
    required this.valueMicros,
    required this.currency,
    required this.precision,
  });
}
