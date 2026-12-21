/// How often interstitials come, as set in Remote Config (or the defaults in code).
class InterstitialPolicyEntity {
  /// No interstitial after the first this many games on a device.
  final int firstAfterGames;

  /// After that, an interstitial every this many games.
  final int everyGames;

  /// At least this long between two interstitials.
  final Duration minGap;

  const InterstitialPolicyEntity({
    required this.firstAfterGames,
    required this.everyGames,
    required this.minGap,
  });
}
