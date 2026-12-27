import 'dart:async';
import 'dart:developer' as developer;
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:injectable/injectable.dart';
import '/app/policy/domain/entities/interstitial_policy_entity.dart';
import '/app/policy/domain/entities/reminder_policy_entity.dart';
import '/app/policy/domain/repositories/policy_repository.dart';
import '/core/config/app_behavior_config.dart';

@LazySingleton(as: PolicyRepository)
class PolicyRepositoryImpl implements PolicyRepository {
  /// Key → (default, lowest, highest). The defaults are [AppBehaviorConfig].
  /// A value outside the range is clamped, so a console typo cannot ruin the game.
  static final Map<String, (int, int, int)> params = {
    'inter_first_after_games': (AppBehaviorConfig.gamesBeforeAd, 1, 10),
    'inter_every_games': (AppBehaviorConfig.gamesBetweenAds, 1, 4),
    'inter_min_gap_s': (AppBehaviorConfig.adMinGap.inSeconds, 60, 600),
    'reminder_first_after_days': (
      AppBehaviorConfig.reminderFirstAfterDays,
      2,
      7
    ),
    'reminder_growth_pct': (AppBehaviorConfig.reminderGrowthPercent, 125, 200),
    'reminder_hour': (AppBehaviorConfig.reminderHour, 10, 21),
    'reminders_on': (AppBehaviorConfig.remindersOn ? 1 : 0, 0, 1),
    'other_game_card_on': (AppBehaviorConfig.otherGameCardOn ? 1 : 0, 0, 1),
    'category_locks_on': (AppBehaviorConfig.categoryLocksOn ? 1 : 0, 0, 1),
  };

  InterstitialPolicyEntity _interstitial = buildInterstitial(_defaults);
  ReminderPolicyEntity _reminder = buildReminder(_defaults);
  bool _otherGameCardOn = buildOtherGameCardOn(_defaults);
  bool _categoryLocksOn = buildCategoryLocksOn(_defaults);

  @override
  InterstitialPolicyEntity get interstitial => _interstitial;

  @override
  ReminderPolicyEntity get reminder => _reminder;

  @override
  bool get otherGameCardOn => _otherGameCardOn;

  @override
  bool get categoryLocksOn => _categoryLocksOn;

  static int _defaults(String key) => params[key]!.$1;

  static int Function(String key) _clamped(int Function(String key) read) {
    return (key) {
      final (_, lowest, highest) = params[key]!;
      return read(key).clamp(lowest, highest);
    };
  }

  static InterstitialPolicyEntity buildInterstitial(
      int Function(String key) read) {
    final value = _clamped(read);
    return InterstitialPolicyEntity(
      firstAfterGames: value('inter_first_after_games'),
      everyGames: value('inter_every_games'),
      minGap: Duration(seconds: value('inter_min_gap_s')),
    );
  }

  static ReminderPolicyEntity buildReminder(int Function(String key) read) {
    final value = _clamped(read);
    return ReminderPolicyEntity(
      firstAfterDays: value('reminder_first_after_days'),
      growthPercent: value('reminder_growth_pct'),
      hour: value('reminder_hour'),
      enabled: value('reminders_on') == 1,
    );
  }

  static bool buildOtherGameCardOn(int Function(String key) read) =>
      _clamped(read)('other_game_card_on') == 1;

  static bool buildCategoryLocksOn(int Function(String key) read) =>
      _clamped(read)('category_locks_on') == 1;

  @override
  Future<void> initialize() async {
    try {
      final config = FirebaseRemoteConfig.instance;
      await config.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: const Duration(hours: 12),
        ),
      );
      await config.setDefaults({
        for (final entry in params.entries) entry.key: entry.value.$1,
      });
      // what was fetched at the previous start
      await config.activate();
      _interstitial = buildInterstitial(config.getInt);
      _reminder = buildReminder(config.getInt);
      _otherGameCardOn = buildOtherGameCardOn(config.getInt);
      _categoryLocksOn = buildCategoryLocksOn(config.getInt);
      // for the next start
      unawaited(
        config.fetch().catchError(
              (Object e) => developer.log('[REMOTE CONFIG] $e'),
            ),
      );
    } catch (e) {
      developer.log('[REMOTE CONFIG] $e');
    }
  }
}
