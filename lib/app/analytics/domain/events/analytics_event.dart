/// One analytics event: a name and its parameters (strings and numbers only).
class AnalyticsEvent {
  final String name;
  final Map<String, Object> params;

  const AnalyticsEvent(this.name, [this.params = const {}]);

  /// Our own revenue event. Never named `ad_impression`: the AdMob link logs
  /// that one, and the revenue would be counted twice.
  factory AnalyticsEvent.adPaid({
    required String format,
    required String place,
    required int valueMicros,
    required String currency,
    required String precision,
  }) =>
      AnalyticsEvent('ad_paid', {
        'format': format,
        'place': place,
        'value_micros': valueMicros,
        'currency': currency,
        'precision': precision,
      });

  /// A game starts. [gameN] counts it (1 for the first game on this phone).
  factory AnalyticsEvent.gameStart({
    required int gameN,
    required int seconds,
    required int categories,
  }) =>
      AnalyticsEvent('game_start', {
        'game_n': gameN,
        'seconds': seconds,
        'categories': categories,
      });

  /// A game ran to the end of its time.
  factory AnalyticsEvent.gameEnd({
    required int gameN,
    required int durationS,
    required int correct,
    required int incorrect,
  }) =>
      AnalyticsEvent('game_end', {
        'game_n': gameN,
        'duration_s': durationS,
        'correct': correct,
        'incorrect': incorrect,
      });

  /// Every chance to show an interstitial: `shown`, `not_due`, `not_ready` or `off`.
  factory AnalyticsEvent.interResult(String result) =>
      AnalyticsEvent('inter_result', {'result': result});

  /// A rewarded offer is on the screen. [ready]: its ad is already loaded.
  factory AnalyticsEvent.rewardOffer({
    required String place,
    required bool ready,
  }) =>
      AnalyticsEvent('reward_offer', {'place': place, 'ready': ready ? 1 : 0});

  /// The player accepted a rewarded offer.
  factory AnalyticsEvent.rewardTap({
    required String place,
    required bool ready,
  }) =>
      AnalyticsEvent('reward_tap', {'place': place, 'ready': ready ? 1 : 0});

  /// A rewarded ad was closed. [earned]: it was watched to the end.
  factory AnalyticsEvent.rewardDone({
    required String place,
    required bool earned,
  }) =>
      AnalyticsEvent('reward_done', {'place': place, 'earned': earned ? 1 : 0});

  /// Where the app was opened from: `icon` or `reminder`.
  factory AnalyticsEvent.appOpenSource(String source) =>
      AnalyticsEvent('app_open_source', {'source': source});

  /// The answer to the notification permission request (1 = granted).
  factory AnalyticsEvent.notificationPermission(
          {required bool granted}) =>
      AnalyticsEvent(
          'notification_permission', {'granted': granted ? 1 : 0});

  /// The card of our other game was on the home screen when the app opened.
  factory AnalyticsEvent.otherGameShown() =>
      const AnalyticsEvent('other_game_shown');

  /// The player tapped the card, which opens Google Play.
  factory AnalyticsEvent.otherGameOpen() =>
      const AnalyticsEvent('other_game_open');

  /// The player closed the card for good.
  factory AnalyticsEvent.otherGameClose() =>
      const AnalyticsEvent('other_game_close');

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
