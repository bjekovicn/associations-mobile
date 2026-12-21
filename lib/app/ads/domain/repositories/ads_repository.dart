import 'package:fpdart/fpdart.dart';

import '/app/ads/domain/entities/ad_paid_entity.dart';
import '/core/error_handling/failure.dart';

abstract class AdsRepository {
  /// Asks for consent first (UMP, required in the EU), then starts the ads SDK
  /// and loads one interstitial in advance. Without consent no ads are shown.
  Future<Either<Failure, Unit>> initialize();

  /// Fires when [privacyOptionsRequired] may have changed.
  Stream<void> get changes;

  /// Revenue of every shown ad (AdMob `onPaidEvent`).
  Stream<AdPaidEntity> get paid;

  /// False when ads cannot be shown at all (no consent, SDK not started).
  bool get enabled;

  /// Shows the interstitial that was loaded in advance. Completes when the ad
  /// is dismissed, or right away if no ad is ready, so the game never waits
  /// for the network. A new ad is loaded in the background either way.
  /// Returns true when an ad was shown.
  Future<bool> showInterstitialIfReady();

  /// When the last interstitial was shown in this session, if any.
  DateTime? get lastInterstitialAt;

  /// True when AdMob requires an "Ad privacy" entry in the settings (EU).
  bool get privacyOptionsRequired;

  /// Opens the consent form again so the player can change their choice.
  Future<Either<Failure, Unit>> showPrivacyOptions();
}
