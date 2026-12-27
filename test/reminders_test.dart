import 'dart:async';

import 'package:associations/app/analytics/domain/events/analytics_event.dart';
import 'package:associations/app/analytics/domain/repositories/analytics_repository.dart';
import 'package:associations/app/policy/domain/entities/interstitial_policy_entity.dart';
import 'package:associations/app/policy/domain/entities/reminder_policy_entity.dart';
import 'package:associations/app/policy/domain/repositories/policy_repository.dart';
import 'package:associations/app/reminder/domain/logic/log_app_open_source.dart';
import 'package:associations/app/reminder/domain/logic/plan_reminders.dart';
import 'package:associations/app/reminder/domain/logic/reminder_schedule.dart';
import 'package:associations/app/reminder/domain/repositories/reminder_repository.dart';
import 'package:associations/app/settings/domain/repositories/settings_repository.dart';
import 'package:associations/app/stats/domain/repositories/stats_repository.dart';
import 'package:associations/core/error_handling/failure.dart';
import 'package:associations/ui/shared/state/reminder/reminder_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeReminders implements ReminderRepository {
  final StreamController<void> taps = StreamController<void>.broadcast();
  bool on = true;
  bool asked = false;
  bool fromReminder = false;
  int permissionRequests = 0;
  int cancels = 0;
  List<DateTime>? planned;
  String? language;

  @override
  Stream<void> get opened => taps.stream;

  @override
  Future<bool> launchedFromReminder() async => fromReminder;

  @override
  bool get enabled => on;

  @override
  Future<void> setEnabled(bool value) async => on = value;

  @override
  bool get permissionAsked => asked;

  @override
  Future<bool> requestPermission() async {
    asked = true;
    permissionRequests++;
    return true;
  }

  @override
  Future<Either<Failure, Unit>> schedule({
    required List<DateTime> times,
    required String language,
  }) async {
    planned = times;
    this.language = language;
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> cancelAll() async {
    cancels++;
    planned = null;
    return right(unit);
  }
}

class _FakePolicy implements PolicyRepository {
  @override
  bool get categoryLocksOn => throw UnimplementedError();

  @override
  ReminderPolicyEntity reminder = const ReminderPolicyEntity(
    firstAfterDays: 3,
    growthPercent: 140,
    hour: 18,
    enabled: true,
  );

  @override
  InterstitialPolicyEntity get interstitial => throw UnimplementedError();

  @override
  bool get otherGameCardOn => throw UnimplementedError();

  @override
  Future<void> initialize() async {}
}

class _FakeSettings implements SettingsRepository {
  @override
  String get language => 'sr';

  @override
  Stream<String> get languageChanges => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStats implements StatsRepository {
  @override
  int gamesPlayed = 0;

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
  group('ReminderSchedule', () {
    test('3, 7, 14, then ×1.4, with no limit within two years', () {
      const schedule =
          ReminderSchedule(firstAfterDays: 3, growthPercent: 140, hour: 18);

      expect(schedule.days, [
        3, 7, 14, 20, 28, 39, 55, 77, 108, 151, 211, 295, 413, 578, //
      ]);
    });

    test('later and later, and from the third on every gap grows', () {
      for (final d in [2, 3, 5, 7]) {
        for (final g in [125, 140, 200]) {
          final days =
              ReminderSchedule(firstAfterDays: d, growthPercent: g, hour: 18)
                  .days;
          for (var i = 1; i < days.length; i++) {
            expect(days[i], greaterThan(days[i - 1]));
          }
          for (var i = 4; i < days.length; i++) {
            expect(days[i] - days[i - 1],
                greaterThanOrEqualTo(days[i - 1] - days[i - 2] - 1),
                reason: 'd=$d g=$g $days');
          }
        }
      }
    });

    test('reminders are at the local hour, counted from the visit', () {
      const schedule =
          ReminderSchedule(firstAfterDays: 3, growthPercent: 140, hour: 18);

      final times = schedule.timesFrom(DateTime(2026, 12, 9, 22, 30));

      expect(times.first, DateTime(2026, 12, 12, 18));
      expect(times[2], DateTime(2026, 12, 23, 18));
      expect(times.every((t) => t.hour == 18), isTrue);
    });
  });

  group('PlanReminders', () {
    late _FakeReminders reminders;
    late _FakePolicy policy;
    late PlanReminders plan;

    setUp(() {
      reminders = _FakeReminders();
      policy = _FakePolicy();
      plan = PlanReminders(policy, reminders, _FakeSettings());
    });

    test('a visit plans every reminder again from today', () async {
      await plan(now: DateTime(2026, 12, 9, 12));

      expect(reminders.planned!.first, DateTime(2026, 12, 12, 18));
      expect(reminders.planned!.length, 14);
      expect(reminders.language, 'sr');
    });

    test('switched off by the player or by Remote Config: none', () async {
      reminders.on = false;
      await plan();
      reminders.on = true;
      policy.reminder = const ReminderPolicyEntity(
        firstAfterDays: 3,
        growthPercent: 140,
        hour: 18,
        enabled: false,
      );
      await plan();

      expect(reminders.cancels, 2);
      expect(reminders.planned, isNull);
    });
  });

  group('ReminderCubit', () {
    late _FakeReminders reminders;
    late _FakeStats stats;
    late _FakeAnalytics analytics;
    late ReminderCubit cubit;

    setUp(() {
      reminders = _FakeReminders();
      final settings = _FakeSettings();
      stats = _FakeStats();
      analytics = _FakeAnalytics();
      cubit = ReminderCubit(
        reminders,
        settings,
        stats,
        PlanReminders(_FakePolicy(), reminders, settings),
        analytics,
      );
    });

    tearDown(() => cubit.close());

    test('asks for permission once, after the third game', () async {
      for (final games in [1, 2, 3, 5]) {
        stats.gamesPlayed = games;
        await cubit.afterGame();
      }

      expect(reminders.permissionRequests, 1);
      expect(analytics.events.single.name, 'notification_permission');
    });

    test('never on a game that shows the review prompt', () async {
      stats.gamesPlayed = 4;
      await cubit.afterGame();

      expect(reminders.permissionRequests, 0);
    });

    test('the switch in the settings plans or cancels', () async {
      await cubit.setEnabled(false);
      expect(cubit.state.enabled, isFalse);
      expect(reminders.cancels, 1);

      await cubit.setEnabled(true);
      expect(cubit.state.enabled, isTrue);
      expect(reminders.permissionRequests, 1);
      expect(reminders.planned, isNotEmpty);
    });
  });

  group('LogAppOpenSource', () {
    test('icon at start, reminder for a tap while running', () async {
      final reminders = _FakeReminders();
      final analytics = _FakeAnalytics();
      final log = LogAppOpenSource(reminders, analytics);

      await log.start();
      reminders.taps.add(null);
      await Future<void>.delayed(Duration.zero);

      expect(
        analytics.events.map((e) => e.params['source']),
        ['icon', 'reminder'],
      );
    });

    test('reminder when the app was started from one', () async {
      final reminders = _FakeReminders()..fromReminder = true;
      final analytics = _FakeAnalytics();

      await LogAppOpenSource(reminders, analytics).start();

      expect(analytics.events.single.params['source'], 'reminder');
    });
  });
}
