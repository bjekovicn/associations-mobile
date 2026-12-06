enum ReviewFlow {
  customDialog,
  nativeStore,
}

class AppBehaviorConfig {
  static const int tiltThresholdNext = 37;
  static const int tiltThresholdAnswer = 42;
  static const int tapDelayMs = 1100;
  static const int tiltDelayMs = 800;
  static const int tiltDebouncedMs = 800;

  /// No interstitial in the first this many games on a device.
  static const int gamesBeforeAd = 1;

  /// After that, an interstitial every this many games.
  static const int gamesBetweenAds = 1;
  static const int gamesBeforeReviewPrompt = 2;
  static const ReviewFlow reviewFlow = ReviewFlow.customDialog;
  static const List<int> gameTimes = [60, 80, 100, 120, 140, 160, 180];
}
