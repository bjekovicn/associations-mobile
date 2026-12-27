import 'dart:async';

import 'package:associations/app/ads/domain/entities/ad_paid_entity.dart';
import 'package:associations/app/ads/domain/entities/reward_result.dart';
import 'package:associations/app/ads/domain/repositories/ads_repository.dart';
import 'package:associations/app/associations/domain/logic/change_language.dart';
import 'package:associations/app/settings/domain/repositories/settings_repository.dart';
import 'package:associations/core/error_handling/failure.dart';
import 'package:associations/ui/shared/state/settings/settings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeSettingsRepository implements SettingsRepository {
  @override
  bool get useTilt => false;

  @override
  bool get useSound => true;

  @override
  bool get showDescription => true;

  @override
  String get language => 'sr';

  @override
  Stream<String> get languageChanges => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAdsRepository implements AdsRepository {
  @override
  bool get rewardedReady => false;

  @override
  DateTime? get lastRewardedAt => null;

  @override
  Future<bool> prepareRewarded() async => false;

  @override
  Future<RewardResult> showRewarded({required String place}) async =>
      RewardResult.unavailable;

  final StreamController<void> controller = StreamController<void>.broadcast();
  bool privacy = false;
  int privacyOpened = 0;

  @override
  Stream<void> get changes => controller.stream;

  @override
  Stream<AdPaidEntity> get paid => const Stream.empty();

  @override
  bool get privacyOptionsRequired => privacy;

  @override
  Future<Either<Failure, Unit>> showPrivacyOptions() async {
    privacyOpened++;
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> initialize() async => right(unit);

  @override
  Future<bool> showInterstitialIfReady() async => false;

  @override
  bool get enabled => true;

  @override
  DateTime? get lastInterstitialAt => null;
}

class _FakeChangeLanguage implements ChangeLanguage {
  @override
  Future<void> call(String language) async {}
}

void main() {
  late _FakeAdsRepository ads;
  late SettingsCubit cubit;

  setUp(() {
    ads = _FakeAdsRepository();
    cubit = SettingsCubit(
      _FakeSettingsRepository(),
      ads,
      _FakeChangeLanguage(),
    );
  });

  tearDown(() => cubit.close());

  test('ad privacy appears once consent says it is required', () async {
    expect(cubit.state.adPrivacy, isFalse);

    ads.privacy = true;
    ads.controller.add(null);
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.adPrivacy, isTrue);
  });

  test('showAdPrivacy opens the consent form', () async {
    await cubit.showAdPrivacy();

    expect(ads.privacyOpened, 1);
  });
}
