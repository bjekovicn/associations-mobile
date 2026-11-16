import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:injectable/injectable.dart';

import '/core/config/app_config.dart';
import '/app/ads/domain/repositories/ads_repository.dart';

@LazySingleton(as: AdsRepository)
class AdMobAdsRepository implements AdsRepository {
  final AppConfig _config;

  AdMobAdsRepository(this._config);

  @override
  Future<void> showInterstitial() {
    final completer = Completer<void>();

    void complete() {
      if (!completer.isCompleted) {
        completer.complete();
      }
    }

    InterstitialAd.load(
      adUnitId: _config.interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdFailedToLoad: (_) => complete(),
        onAdLoaded: (InterstitialAd ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              complete();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              complete();
            },
          );

          ad.show();
        },
      ),
    );

    return completer.future;
  }
}
