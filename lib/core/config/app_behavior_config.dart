enum ReviewFlow {
  /// Own star dialog: 1-3 stars send feedback, 4-5 go to the store.
  customDialog,

  /// Native prompt once, then the store listing on every later prompt.
  nativeStore,

  /// Google's in-app rating sheet on every prompt, no gating: whatever the
  /// player rates goes to Google Play as given. The store listing opens
  /// only when the sheet is not available on the device.
  inAppRating,
}

class AppBehaviorConfig {
  static const int tiltThresholdNext = 37;
  static const int tiltThresholdAnswer = 42;
  static const int tapDelayMs = 1100;
  static const int tiltDelayMs = 800;
  static const int tiltDebouncedMs = 800;

  /// Interstitials (Remote Config defaults, see PolicyRepositoryImpl).
  /// Shown when the group leaves the results screen, never when a game starts.
  /// No interstitial after the first this many games on a device.
  static const int gamesBeforeAd = 1;

  /// After that, an interstitial every this many games.
  static const int gamesBetweenAds = 1;

  /// At least this long between two interstitials.
  static const Duration adMinGap = Duration(seconds: 120);
  static const int gamesBeforeReviewPrompt = 2;
  static const ReviewFlow reviewFlow = ReviewFlow.inAppRating;

  /// Reminders for players who stay away (Remote Config defaults, see
  /// PolicyRepositoryImpl): after 3, 7, 14 days, then ×1.4 each time.
  static const int reminderFirstAfterDays = 3;
  static const int reminderGrowthPercent = 140;
  static const int reminderHour = 18;
  static const bool remindersOn = true;

  /// The card on the home screen that recommends Train Switcher (Remote
  /// Config default, see PolicyRepositoryImpl).
  static const bool otherGameCardOn = true;

  /// Some categories are opened with a rewarded ad (Remote Config default,
  /// see PolicyRepositoryImpl). Off opens every category for everyone.
  static const bool categoryLocksOn = true;

  /// Notification permission is asked when the player returns home after
  /// this many games (not on a game that shows the review prompt).
  static const int gamesBeforeReminderPrompt = 3;
  static const List<int> gameTimes = [60, 80, 100, 120, 140, 160, 180];
}
