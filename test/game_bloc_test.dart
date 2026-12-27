import 'package:associations/app/ads/domain/logic/show_interstitial_after_game.dart';
import 'package:associations/app/analytics/domain/events/analytics_event.dart';
import 'package:associations/app/analytics/domain/repositories/analytics_repository.dart';
import 'package:associations/app/associations/domain/entities/association_entity.dart';
import 'package:associations/app/associations/domain/entities/category_entity.dart';
import 'package:associations/app/associations/domain/repositories/associations_repository.dart';
import 'package:associations/app/settings/domain/repositories/settings_repository.dart';
import 'package:associations/app/sound/domain/repositories/sound_repository.dart';
import 'package:associations/app/stats/domain/repositories/stats_repository.dart';
import 'package:associations/core/error_handling/failure.dart';
import 'package:associations/app/unlocks/domain/logic/random_game_categories.dart';
import 'package:associations/ui/game/state/game_bloc.dart';
import 'package:associations/ui/game/state/game_event.dart';
import 'package:associations/ui/game/state/game_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeAssociations implements AssociationsRepository {
  final List<String> languages = [];
  final List<Map<int, bool>> histories = [];

  @override
  Future<Either<Failure, List<AssociationEntity>>>
      getRandomAssociationsByCategories(
    List<int>? categoriesIdList, {
    required String language,
  }) async {
    languages.add(language);
    const category = CategoryEntity(id: 1, name: 'History', photo: null);
    return const Right([
      AssociationEntity(id: 1, name: 'one', category: category),
      AssociationEntity(id: 2, name: 'two', category: category),
    ]);
  }

  @override
  Future<Either<Failure, void>> addManyAssociationHistories(
    Map<int, bool> associations, {
    required String language,
  }) async {
    languages.add(language);
    histories.add(associations);
    return const Right(null);
  }
}

class _FakeSettings implements SettingsRepository {
  _FakeSettings({required this.useSound});

  @override
  final bool useSound;

  @override
  String get language => 'de';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStats implements StatsRepository {
  @override
  int gamesPlayed = 4;

  @override
  Future<void> setGamesPlayed(int value) async => gamesPlayed = value;
}

class _FakeSound implements SoundRepository {
  final List<String> played = [];

  @override
  Future<void> playSwipe() async => played.add('swipe');

  @override
  Future<void> playCorrect() async => played.add('correct');

  @override
  Future<void> playIncorrect() async => played.add('incorrect');
}

class _FakeAnalytics implements AnalyticsRepository {
  @override
  void log(AnalyticsEvent event) {}

  @override
  void setUserProperty(String name, String value) {}
}

class _FakeInterstitial implements ShowInterstitialAfterGame {
  @override
  Future<void> call({DateTime? now}) async {}
}

class _FakeRandomCategories implements RandomGameCategories {
  @override
  Future<Either<Failure, List<int>>> call() async => right([1]);
}

void main() {
  late _FakeAssociations associations;
  late _FakeStats stats;
  late _FakeSound sound;

  Future<void> playOneRound({required bool useSound}) async {
    associations = _FakeAssociations();
    stats = _FakeStats();
    sound = _FakeSound();
    final bloc = GameBloc(
      60,
      const [1],
      associations,
      _FakeSettings(useSound: useSound),
      stats,
      _FakeInterstitial(),
      _FakeAnalytics(),
      sound,
      _FakeRandomCategories(),
    );
    bloc.add(StartGameEvent());
    await bloc.stream.firstWhere((state) => state is NewAssociationGameState);
    bloc.add(AnswerCorrectEvent());
    bloc.add(ShowAssociationEvent());
    bloc.add(AnswerWrongEvent());
    bloc.add(GameEndEvent(correctCounter: 1, incorrectCounter: 1));
    await bloc.stream.firstWhere((state) => state is GameOverState);
    await Future<void>.delayed(Duration.zero);
    await bloc.close();
  }

  test('a round plays its sounds, counts the game and saves the progress',
      () async {
    await playOneRound(useSound: true);

    expect(sound.played, ['swipe', 'correct', 'swipe', 'incorrect']);
    expect(stats.gamesPlayed, 5);
    expect(associations.histories, [
      {1: true, 2: false},
    ]);
    expect(associations.languages, ['de', 'de']);
  });

  test('no sound when the player switched it off', () async {
    await playOneRound(useSound: false);

    expect(sound.played, isEmpty);
  });
}
