import 'package:injectable/injectable.dart';
import '/app/ads/domain/logic/interstitial_schedule.dart';
import '/app/ads/domain/repositories/ads_repository.dart';
import '/app/analytics/domain/events/analytics_event.dart';
import '/app/analytics/domain/repositories/analytics_repository.dart';
import '/app/policy/domain/repositories/policy_repository.dart';
import '/app/stats/domain/repositories/stats_repository.dart';

/// The one interstitial placement: when the group leaves the results screen
/// of a finished game. Logs every chance as `inter_result`.
@lazySingleton
class ShowInterstitialAfterGame {
  final AdsRepository _ads;
  final PolicyRepository _policy;
  final StatsRepository _stats;
  final AnalyticsRepository _analytics;

  ShowInterstitialAfterGame(
    this._ads,
    this._policy,
    this._stats,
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
      _stats.gamesPlayed,
      lastShownAt: _lastAdAt,
      now: now,
    );
    if (!due) {
      return _result('not_due');
    }
    final shown = await _ads.showInterstitialIfReady();
    _result(shown ? 'shown' : 'not_ready');
  }

  /// The last ad of any kind: an interstitial never comes right after a
  /// rewarded ad.
  DateTime? get _lastAdAt {
    final interstitial = _ads.lastInterstitialAt;
    final rewarded = _ads.lastRewardedAt;
    if (interstitial == null || rewarded == null) {
      return interstitial ?? rewarded;
    }
    return rewarded.isAfter(interstitial) ? rewarded : interstitial;
  }

  void _result(String result) {
    _analytics.log(AnalyticsEvent.interResult(result));
  }
}
