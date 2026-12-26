import 'package:associations/app/policy/data/repositories/policy_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults: ad after every game but the first, reminders at 3 days', () {
    int defaults(String key) => PolicyRepositoryImpl.params[key]!.$1;

    final inter = PolicyRepositoryImpl.buildInterstitial(defaults);
    final reminder = PolicyRepositoryImpl.buildReminder(defaults);

    expect(inter.firstAfterGames, 1);
    expect(inter.everyGames, 1);
    expect(inter.minGap, const Duration(seconds: 120));
    expect(reminder.firstAfterDays, 3);
    expect(reminder.growthPercent, 140);
    expect(reminder.hour, 18);
    expect(reminder.enabled, isTrue);
    expect(PolicyRepositoryImpl.buildOtherGameCardOn(defaults), isTrue);
  });

  test('the card of the other game is switched off with 0', () {
    expect(PolicyRepositoryImpl.buildOtherGameCardOn((_) => 0), isFalse);
    expect(PolicyRepositoryImpl.buildOtherGameCardOn((_) => 1), isTrue);
  });

  test('a console typo is clamped to the allowed range', () {
    final inter = PolicyRepositoryImpl.buildInterstitial((_) => 0);
    final reminder = PolicyRepositoryImpl.buildReminder((_) => 9999);

    expect(inter.firstAfterGames, 1);
    expect(inter.everyGames, 1);
    expect(inter.minGap, const Duration(seconds: 60));
    expect(reminder.firstAfterDays, 7);
    expect(reminder.growthPercent, 200);
    expect(reminder.hour, 21);
    expect(reminder.enabled, isTrue);
  });
}
