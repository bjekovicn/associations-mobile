import 'dart:async';

import 'package:associations/app/ads/domain/entities/ad_paid_entity.dart';
import 'package:associations/app/ads/domain/entities/reward_result.dart';
import 'package:associations/app/ads/domain/logic/log_ad_revenue.dart';
import 'package:associations/app/ads/domain/repositories/ads_repository.dart';
import 'package:associations/app/analytics/domain/events/analytics_event.dart';
import 'package:associations/app/analytics/domain/repositories/analytics_repository.dart';
import 'package:associations/core/error_handling/failure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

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

  final StreamController<AdPaidEntity> controller =
      StreamController<AdPaidEntity>.broadcast();

  @override
  Stream<AdPaidEntity> get paid => controller.stream;

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  bool get privacyOptionsRequired => false;

  @override
  Future<Either<Failure, Unit>> initialize() async => right(unit);

  @override
  Future<bool> showInterstitialIfReady() async => false;

  @override
  bool get enabled => true;

  @override
  DateTime? get lastInterstitialAt => null;

  @override
  Future<Either<Failure, Unit>> showPrivacyOptions() async => right(unit);
}

class _FakeAnalyticsRepository implements AnalyticsRepository {
  final List<AnalyticsEvent> events = [];

  @override
  void log(AnalyticsEvent event) => events.add(event);

  @override
  void setUserProperty(String name, String value) {}
}

void main() {
  const paid = AdPaidEntity(
    format: 'interstitial',
    place: 'game_start',
    valueMicros: 1250,
    currency: 'EUR',
    precision: 'precise',
  );

  test('ad_paid carries format, place, value, currency and precision', () {
    final event = AnalyticsEvent.adPaid(
      format: paid.format,
      place: paid.place,
      valueMicros: paid.valueMicros,
      currency: paid.currency,
      precision: paid.precision,
    );

    expect(event.name, 'ad_paid');
    expect(event.params, {
      'format': 'interstitial',
      'place': 'game_start',
      'value_micros': 1250,
      'currency': 'EUR',
      'precision': 'precise',
    });
  });

  test('every paid ad is logged once, also after a second start', () async {
    final ads = _FakeAdsRepository();
    final analytics = _FakeAnalyticsRepository();
    final logAdRevenue = LogAdRevenue(ads, analytics);

    logAdRevenue.start();
    logAdRevenue.start();
    ads.controller.add(paid);
    ads.controller.add(paid);
    await Future<void>.delayed(Duration.zero);

    expect(analytics.events.map((e) => e.name), ['ad_paid', 'ad_paid']);
    expect(analytics.events.first.params, {
      'format': 'interstitial',
      'place': 'game_start',
      'value_micros': 1250,
      'currency': 'EUR',
      'precision': 'precise',
    });
  });
}
