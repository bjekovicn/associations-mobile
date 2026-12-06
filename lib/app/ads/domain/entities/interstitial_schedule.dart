/// Decides whether a game starts with an interstitial.
class InterstitialSchedule {
  /// No interstitial in the first [gamesWithoutAd] games on a device.
  final int gamesWithoutAd;

  /// After that, an interstitial every [gamesBetweenAds] games.
  final int gamesBetweenAds;

  const InterstitialSchedule({
    required this.gamesWithoutAd,
    required this.gamesBetweenAds,
  });

  /// [gamesPlayed] counts the game that is starting (1 for the first game).
  bool isDue(int gamesPlayed) {
    if (gamesPlayed <= gamesWithoutAd || gamesBetweenAds < 1) {
      return false;
    }
    return (gamesPlayed - gamesWithoutAd) % gamesBetweenAds == 0;
  }
}
