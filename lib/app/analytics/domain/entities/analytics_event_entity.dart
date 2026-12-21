/// One analytics event: a name and its parameters (strings and numbers only).
class AnalyticsEventEntity {
  final String name;
  final Map<String, Object> params;

  const AnalyticsEventEntity(this.name, [this.params = const {}]);

  /// Our own revenue event. Never named `ad_impression`: the AdMob link logs
  /// that one, and the revenue would be counted twice.
  factory AnalyticsEventEntity.adPaid({
    required String format,
    required String place,
    required int valueMicros,
    required String currency,
    required String precision,
  }) =>
      AnalyticsEventEntity('ad_paid', {
        'format': format,
        'place': place,
        'value_micros': valueMicros,
        'currency': currency,
        'precision': precision,
      });

  /// A game starts. [gameN] counts it (1 for the first game on this phone).
  factory AnalyticsEventEntity.gameStart({
    required int gameN,
    required int seconds,
    required int categories,
  }) =>
      AnalyticsEventEntity('game_start', {
        'game_n': gameN,
        'seconds': seconds,
        'categories': categories,
      });

  /// A game ran to the end of its time.
  factory AnalyticsEventEntity.gameEnd({
    required int gameN,
    required int durationS,
    required int correct,
    required int incorrect,
  }) =>
      AnalyticsEventEntity('game_end', {
        'game_n': gameN,
        'duration_s': durationS,
        'correct': correct,
        'incorrect': incorrect,
      });

  /// Every chance to show an interstitial: `shown`, `not_due`, `not_ready` or `off`.
  factory AnalyticsEventEntity.interResult(String result) =>
      AnalyticsEventEntity('inter_result', {'result': result});

  /// Where the app was opened from: `icon` or `reminder`.
  factory AnalyticsEventEntity.appOpenSource(String source) =>
      AnalyticsEventEntity('app_open_source', {'source': source});

  /// The answer to the notification permission request (1 = granted).
  factory AnalyticsEventEntity.notificationPermission(
          {required bool granted}) =>
      AnalyticsEventEntity(
          'notification_permission', {'granted': granted ? 1 : 0});

  /// User property value for the number of games played on this phone.
  static String gamesBucket(int games) {
    if (games <= 5) {
      return '1-5';
    }
    if (games <= 20) {
      return '6-20';
    }
    if (games <= 100) {
      return '21-100';
    }
    return '100+';
  }
}
