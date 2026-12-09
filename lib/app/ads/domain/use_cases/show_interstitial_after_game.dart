import 'package:injectable/injectable.dart';
import '/app/ads/domain/entities/interstitial_schedule.dart';
import '/app/ads/domain/repositories/ads_repository.dart';
import '/app/analytics/domain/entities/analytics_event.dart';
import '/app/analytics/domain/repositories/analytics_repository.dart';
import '/app/policy/domain/repositories/policy_repository.dart';
import '/app/settings/domain/repositories/settings_repository.dart';

/// The one interstitial placement: when the group leaves the results screen
/// of a finished game. Logs every chance as `inter_result`.
@lazySingleton
class ShowInterstitialAfterGame {
  final AdsRepository _ads;
  final PolicyRepository _policy;
  final SettingsRepository _settings;
  final AnalyticsRepository _analytics;

  ShowInterstitialAfterGame(
    this._ads,
    this._policy,
    this._settings,
    this._analytics,
  );

  /// Completes when the ad is closed, or right away when none is shown.
  Future<void> call({DateTime? now}) async {
    if (!_ads.enabled) {
      return _result('off');
    }
    final policy = _policy.interstitial;
    final schedule = InterstitialSchedule(
      gamesWithoutAd: policy.firstAfterGames,
      gamesBetweenAds: policy.everyGames,
      minGap: policy.minGap,
    );
    final due = schedule.isDue(
      _settings.gamesPlayed,
      lastShownAt: _ads.lastInterstitialAt,
      now: now,
    );
    if (!due) {
      return _result('not_due');
    }
    final shown = await _ads.showInterstitialIfReady();
    _result(shown ? 'shown' : 'not_ready');
  }

  void _result(String result) {
    _analytics.log(AnalyticsEvent.interResult(result));
  }
}
