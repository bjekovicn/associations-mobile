abstract class AdsRepository {
  /// Loads and shows an interstitial ad. Completes when the ad is dismissed,
  /// or immediately if it fails to load or to show.
  Future<void> showInterstitial();
}
