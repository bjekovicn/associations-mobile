import 'dart:async';

import 'package:associations/app/ads/domain/entities/ad_paid_entity.dart';
import 'package:associations/app/ads/domain/entities/reward_result.dart';
import 'package:associations/app/ads/domain/logic/interstitial_schedule.dart';
import 'package:associations/app/ads/domain/logic/show_interstitial_after_game.dart';
import 'package:associations/app/ads/domain/repositories/ads_repository.dart';
import 'package:associations/app/analytics/domain/events/analytics_event.dart';
import 'package:associations/app/analytics/domain/repositories/analytics_repository.dart';
import 'package:associations/app/policy/domain/entities/interstitial_policy_entity.dart';
import 'package:associations/app/policy/domain/entities/reminder_policy_entity.dart';
import 'package:associations/app/policy/domain/repositories/policy_repository.dart';
import 'package:associations/app/stats/domain/repositories/stats_repository.dart';
import 'package:associations/core/error_handling/failure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeAds implements AdsRepository {
  @override
  bool get rewardedReady => false;

  @override
  DateTime? get lastRewardedAt => lastRewarded;

  @override
  Future<bool> prepareRewarded() async => false;

  @override
  Future<RewardResult> showRewarded({required String place}) async =>
      RewardResult.unavailable;

  bool ready = true;
  bool on = true;
  int shown = 0;
  DateTime? last;
  DateTime? lastRewarded;

  @override
  bool get enabled => on;

  @override
  DateTime? get lastInterstitialAt => last;

  @override
  Future<bool> showInterstitialIfReady() async {
    if (!ready) {
      return false;
    }
    shown++;
    last = DateTime(2026, 12, 9, 20);
    return true;
  }

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Stream<AdPaidEntity> get paid => const Stream.empty();

  @override
  bool get privacyOptionsRequired => false;

  @override
  Future<Either<Failure, Unit>> initialize() async => right(unit);

  @override
  Future<Either<Failure, Unit>> showPrivacyOptions() async => right(unit);
}

class _FakePolicy implements PolicyRepository {
  @override
  bool get categoryLocksOn => throw UnimplementedError();

  @override
  bool get otherGameCardOn => throw UnimplementedError();

  @override
  InterstitialPolicyEntity interstitial = const InterstitialPolicyEntity(
    firstAfterGames: 1,
    everyGames: 1,
    minGap: Duration(seconds: 120),
  );

  @override
  ReminderPolicyEntity get reminder => throw UnimplementedError();

  @override
  Future<void> initialize() async {}
}

class _FakeStats implements StatsRepository {
  @override
  int gamesPlayed = 1;

  @override
  Future<void> setGamesPlayed(int value) async => gamesPlayed = value;
}

class _FakeAnalytics implements AnalyticsRepository {
  final List<AnalyticsEvent> events = [];

  @override
  void log(AnalyticsEvent event) => events.add(event);

  @override
  void setUserProperty(String name, String value) {}
}

void main() {
  group('InterstitialSchedule', () {
    test('no interstitial after the first game, then after every game', () {
      const schedule =
          InterstitialSchedule(gamesWithoutAd: 1, gamesBetweenAds: 1);

      expect(schedule.isDue(1), isFalse);
      expect([2, 3, 4, 5].every(schedule.isDue), isTrue);
    });

    test('every n-th game after the games without an ad', () {
      const schedule =
          InterstitialSchedule(gamesWithoutAd: 2, gamesBetweenAds: 3);

      final due = [
        for (var game = 1; game <= 10; game++)
          if (schedule.isDue(game)) game,
      ];

      expect(due, [5, 8]);
    });

    test('never due when the interval is not positive', () {
      const schedule =
          InterstitialSchedule(gamesWithoutAd: 0, gamesBetweenAds: 0);

      expect(schedule.isDue(5), isFalse);
    });

    test('waits for the minimum gap after the last interstitial', () {
      const schedule = InterstitialSchedule(
        gamesWithoutAd: 1,
        gamesBetweenAds: 1,
        minGap: Duration(seconds: 120),
      );
      final last = DateTime(2026, 12, 9, 20);

      expect(
        schedule.isDue(3,
            lastShownAt: last, now: last.add(const Duration(seconds: 90))),
        isFalse,
      );
      expect(
        schedule.isDue(3,
            lastShownAt: last, now: last.add(const Duration(seconds: 120))),
        isTrue,
      );
    });
  });

  group('ShowInterstitialAfterGame', () {
    late _FakeAds ads;
    late _FakeStats stats;
    late _FakeAnalytics analytics;
    late ShowInterstitialAfterGame show;

    setUp(() {
      ads = _FakeAds();
      stats = _FakeStats();
      analytics = _FakeAnalytics();
      show = ShowInterstitialAfterGame(ads, _FakePolicy(), stats, analytics);
    });

    List<Object?> results() =>
        analytics.events.map((e) => e.params['result']).toList();

    test('no ad after the first game, one after the second', () async {
      await show();
      stats.gamesPlayed = 2;
      await show();

      expect(ads.shown, 1);
      expect(results(), ['not_due', 'shown']);
    });

    test('a short game right after an ad gets none (120 s gap)', () async {
      stats.gamesPlayed = 3;
      ads.last = DateTime(2026, 12, 9, 20);

      await show(now: DateTime(2026, 12, 9, 20, 1));

      expect(ads.shown, 0);
      expect(results(), ['not_due']);
    });

    test('no interstitial right after a rewarded ad', () async {
      stats.gamesPlayed = 3;
      ads.last = DateTime(2026, 12, 9, 19);
      ads.lastRewarded = DateTime(2026, 12, 9, 20);

      await show(now: DateTime(2026, 12, 9, 20, 1));
      await show(now: DateTime(2026, 12, 9, 20, 2));

      expect(results(), ['not_due', 'shown']);
    });

    test('logs not_ready when no ad is loaded, off without consent', () async {
      stats.gamesPlayed = 2;
      ads.ready = false;
      await show();
      ads.on = false;
      await show();

      expect(results(), ['not_ready', 'off']);
    });
  });
}
