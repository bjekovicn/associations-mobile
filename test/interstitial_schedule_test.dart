import 'package:associations/app/ads/domain/entities/interstitial_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no interstitial in the first game, then before every game', () {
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
        if (schedule.isDue(game)) game
    ];

    expect(due, [5, 8]);
  });

  test('never due when the interval is not positive', () {
    const schedule =
        InterstitialSchedule(gamesWithoutAd: 0, gamesBetweenAds: 0);

    expect(schedule.isDue(5), isFalse);
  });
}
