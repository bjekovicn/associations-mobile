/// Decides whether a finished game ends with an interstitial (shown when the
/// group leaves the results screen, never when a game starts).
class InterstitialSchedule {
  /// No interstitial after the first [gamesWithoutAd] games on a device.
  final int gamesWithoutAd;

  /// After that, an interstitial every [gamesBetweenAds] games.
  final int gamesBetweenAds;

  /// At least this long between two interstitials.
  final Duration minGap;

  const InterstitialSchedule({
    required this.gamesWithoutAd,
    required this.gamesBetweenAds,
    this.minGap = Duration.zero,
  });

  /// [gamesPlayed] counts the game that just ended (1 for the first game).
  /// [lastShownAt] is the previous interstitial, if any.
  bool isDue(int gamesPlayed, {DateTime? lastShownAt, DateTime? now}) {
    if (gamesPlayed <= gamesWithoutAd || gamesBetweenAds < 1) {
      return false;
    }
    if ((gamesPlayed - gamesWithoutAd) % gamesBetweenAds != 0) {
      return false;
    }
    if (lastShownAt == null) {
      return true;
    }
    return (now ?? DateTime.now()).difference(lastShownAt) >= minGap;
  }
}
