import 'package:associations/app/policy/data/repositories/remote_config_policy_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults: ad after every game but the first, reminders at 3 days', () {
    int defaults(String key) => RemoteConfigPolicyRepository.params[key]!.$1;

    final inter = RemoteConfigPolicyRepository.buildInterstitial(defaults);
    final reminder = RemoteConfigPolicyRepository.buildReminder(defaults);

    expect(inter.firstAfterGames, 1);
    expect(inter.everyGames, 1);
    expect(inter.minGap, const Duration(seconds: 120));
    expect(reminder.firstAfterDays, 3);
    expect(reminder.growthPercent, 140);
    expect(reminder.hour, 18);
    expect(reminder.enabled, isTrue);
  });

  test('a console typo is clamped to the allowed range', () {
    final inter = RemoteConfigPolicyRepository.buildInterstitial((_) => 0);
    final reminder = RemoteConfigPolicyRepository.buildReminder((_) => 9999);

    expect(inter.firstAfterGames, 1);
    expect(inter.everyGames, 1);
    expect(inter.minGap, const Duration(seconds: 60));
    expect(reminder.firstAfterDays, 7);
    expect(reminder.growthPercent, 200);
    expect(reminder.hour, 21);
    expect(reminder.enabled, isTrue);
  });
}
