import 'package:injectable/injectable.dart';

import '/app/ads/domain/entities/reward_result.dart';
import '/app/ads/domain/repositories/ads_repository.dart';
import '/app/analytics/domain/events/analytics_event.dart';
import '/app/analytics/domain/repositories/analytics_repository.dart';
import '/app/associations/domain/entities/category_entity.dart';
import '/app/settings/domain/repositories/settings_repository.dart';
import '/app/unlocks/domain/repositories/unlocks_repository.dart';
import '/app/unlocks/domain/unlocks_limits.dart';

/// Opens a locked category for a day in return for a rewarded ad. There is no
/// other way to open one: without an ad it stays locked.
@lazySingleton
class UnlockCategory {
  static const String place = 'unlock_category';

  final AdsRepository _ads;
  final UnlocksRepository _unlocks;
  final SettingsRepository _settings;
  final AnalyticsRepository _analytics;

  UnlockCategory(this._ads, this._unlocks, this._settings, this._analytics);

  /// The offer is on the screen.
  void offered() {
    _analytics.log(
      AnalyticsEvent.rewardOffer(place: place, ready: _ads.rewardedReady),
    );
  }

  /// The player accepted: true when an ad is loaded and can be shown.
  Future<bool> prepare() {
    _analytics.log(
      AnalyticsEvent.rewardTap(place: place, ready: _ads.rewardedReady),
    );
    return _ads.prepareRewarded();
  }

  /// Shows the ad and opens [category] only when the reward was earned.
  Future<RewardResult> show(CategoryEntity category, {DateTime? now}) async {
    final language = _settings.language;
    final result = await _ads.showRewarded(place: place);
    if (result != RewardResult.unavailable) {
      _analytics.log(
        AnalyticsEvent.rewardDone(
          place: place,
          earned: result == RewardResult.earned,
        ),
      );
    }
    if (result == RewardResult.earned) {
      await _unlocks.unlock(
        category.id,
        language: language,
        until: (now ?? DateTime.now()).add(UnlocksLimits.unlockDuration),
      );
    }
    return result;
  }
}
