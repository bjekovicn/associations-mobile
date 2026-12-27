import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:injectable/injectable.dart';

import '/app/ads/domain/entities/ad_paid_entity.dart';
import '/app/ads/domain/entities/reward_result.dart';
import '/app/ads/domain/repositories/ads_repository.dart';
import '/core/config/app_config.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

/// AdMob. Consent first (UMP), then the SDK; one interstitial and one rewarded
/// ad are kept loaded so the player does not wait for the network.
@LazySingleton(as: AdsRepository)
class AdsRepositoryImpl implements AdsRepository {
  final AppConfig _config;

  AdsRepositoryImpl(this._config);

  /// A failed load is tried again after this long, at most [_maxRetries]
  /// times in a row.
  static const Duration _retryAfter = Duration(seconds: 45);
  static const int _maxRetries = 4;

  /// AdMob does not show an interstitial loaded more than an hour ago, so an
  /// older one is thrown away and loaded again.
  static const Duration _maxAge = Duration(minutes: 55);

  final StreamController<void> _changes = StreamController<void>.broadcast();
  final StreamController<AdPaidEntity> _paid =
      StreamController<AdPaidEntity>.broadcast();
  bool _enabled = false;
  bool _privacy = false;
  InterstitialAd? _interstitial;
  DateTime? _loadedAt;
  bool _loading = false;
  int _retries = 0;
  DateTime? _lastInterstitialAt;

  /// The player waits for a rewarded ad at most this long.
  static const Duration _rewardedWait = Duration(seconds: 15);

  Future<Either<Failure, Unit>>? _starting;
  RewardedAd? _rewarded;
  DateTime? _rewardedLoadedAt;
  Completer<bool>? _rewardedLoading;
  int _rewardedRetries = 0;
  DateTime? _lastRewardedAt;

  @override
  bool get enabled => _enabled;

  @override
  DateTime? get lastInterstitialAt => _lastInterstitialAt;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Stream<AdPaidEntity> get paid => _paid.stream;

  @override
  bool get privacyOptionsRequired => _privacy;

  @override
  Future<Either<Failure, Unit>> initialize() =>
      _starting ??= _start().whenComplete(() => _starting = null);

  Future<Either<Failure, Unit>> _start() async {
    if (_enabled) {
      return right(unit);
    }
    try {
      final consent = Completer<void>();
      void done() {
        if (!consent.isCompleted) {
          consent.complete();
        }
      }

      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () => ConsentForm.loadAndShowConsentFormIfRequired((_) => done()),
        (_) => done(),
      );
      await consent.future;
      _privacy = await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
      _changes.add(null);
      // only the SDK's own answer counts, never a cached flag
      if (!await ConsentInformation.instance.canRequestAds()) {
        return right(unit);
      }
      await _enable();
      return right(unit);
    } catch (e) {
      return left(FailureMapper.fromException(e));
    }
  }

  Future<void> _enable() async {
    await MobileAds.instance.initialize();
    _enabled = true;
    _load();
    unawaited(_loadRewarded());
  }

  void _load() {
    if (!_enabled || _interstitial != null || _loading) {
      return;
    }
    _loading = true;
    InterstitialAd.load(
      adUnitId: _config.interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          // the interstitial is shown when the group leaves the results screen
          ad.onPaidEvent = (_, valueMicros, precision, currency) => _paid.add(
                AdPaidEntity(
                  format: 'interstitial',
                  place: 'game_end',
                  valueMicros: valueMicros.round(),
                  currency: currency,
                  precision: precision.name,
                ),
              );
          _loading = false;
          _retries = 0;
          _interstitial = ad;
          _loadedAt = DateTime.now();
        },
        onAdFailedToLoad: (_) {
          _loading = false;
          _retries++;
          if (_retries <= _maxRetries) {
            Future<void>.delayed(_retryAfter, _load);
          }
        },
      ),
    );
  }

  bool get _expired => _isOld(_loadedAt);

  static bool _isOld(DateTime? loadedAt) {
    return loadedAt == null || DateTime.now().difference(loadedAt) > _maxAge;
  }

  @override
  Future<bool> showInterstitialIfReady() async {
    if (!_enabled) {
      return false;
    }
    final ad = _interstitial;
    if (ad != null && _expired) {
      ad.dispose();
      _interstitial = null;
    }
    final ready = _interstitial;
    if (ready == null) {
      _retries = 0;
      _load();
      return false;
    }
    _interstitial = null;
    _loadedAt = null;
    _lastInterstitialAt = DateTime.now();
    final closed = Completer<void>();
    void done(InterstitialAd shown) {
      shown.dispose();
      if (!closed.isCompleted) {
        closed.complete();
      }
    }

    ready.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: done,
      onAdFailedToShowFullScreenContent: (shown, _) => done(shown),
    );
    await ready.show();
    await closed.future;
    _load();
    return true;
  }

  @override
  bool get rewardedReady => _rewarded != null && !_isOld(_rewardedLoadedAt);

  @override
  DateTime? get lastRewardedAt => _lastRewardedAt;

  /// True when an ad is loaded. A second call waits for the same load.
  Future<bool> _loadRewarded() {
    if (!_enabled) {
      return Future.value(false);
    }
    if (rewardedReady) {
      return Future.value(true);
    }
    final running = _rewardedLoading;
    if (running != null) {
      return running.future;
    }
    _rewarded?.dispose();
    _rewarded = null;
    final loading = Completer<bool>();
    _rewardedLoading = loading;
    RewardedAd.load(
      adUnitId: _config.rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewarded = ad;
          _rewardedLoadedAt = DateTime.now();
          _rewardedRetries = 0;
          _rewardedLoading = null;
          loading.complete(true);
        },
        onAdFailedToLoad: (_) {
          _rewardedLoading = null;
          loading.complete(false);
          _rewardedRetries++;
          if (_rewardedRetries <= _maxRetries) {
            Future<void>.delayed(_retryAfter, _loadRewarded);
          }
        },
      ),
    );
    return loading.future;
  }

  @override
  Future<bool> prepareRewarded() async {
    if (!_enabled) {
      // the app may have been started offline: ask for consent and start again
      await initialize();
    }
    _rewardedRetries = 0;
    return _loadRewarded().timeout(_rewardedWait, onTimeout: () => false);
  }

  @override
  Future<RewardResult> showRewarded({required String place}) async {
    final ad = _rewarded;
    if (ad == null || !rewardedReady) {
      return RewardResult.unavailable;
    }
    _rewarded = null;
    _rewardedLoadedAt = null;
    ad.onPaidEvent = (_, valueMicros, precision, currency) => _paid.add(
          AdPaidEntity(
            format: 'rewarded',
            place: place,
            valueMicros: valueMicros.round(),
            currency: currency,
            precision: precision.name,
          ),
        );
    var earned = false;
    final closed = Completer<RewardResult>();
    void done(RewardedAd shown, RewardResult result) {
      shown.dispose();
      if (!closed.isCompleted) {
        closed.complete(result);
      }
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (shown) => done(
        shown,
        earned ? RewardResult.earned : RewardResult.closedEarly,
      ),
      onAdFailedToShowFullScreenContent: (shown, _) =>
          done(shown, RewardResult.unavailable),
    );
    await ad.show(onUserEarnedReward: (_, __) => earned = true);
    final result = await closed.future;
    if (result != RewardResult.unavailable) {
      _lastRewardedAt = DateTime.now();
    }
    unawaited(_loadRewarded());
    return result;
  }

  @override
  Future<Either<Failure, Unit>> showPrivacyOptions() async {
    try {
      final closed = Completer<void>();
      await ConsentForm.showPrivacyOptionsForm((_) {
        if (!closed.isCompleted) {
          closed.complete();
        }
      });
      await closed.future;
      // a player who gave consent only now can see ads from now on
      if (!_enabled && await ConsentInformation.instance.canRequestAds()) {
        await _enable();
      }
      return right(unit);
    } catch (e) {
      return left(FailureMapper.fromException(e));
    }
  }
}
