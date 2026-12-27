import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/ads/domain/logic/show_interstitial_after_game.dart';
import '/app/analytics/domain/events/analytics_event.dart';
import '/app/analytics/domain/repositories/analytics_repository.dart';
import '/app/associations/domain/entities/association_entity.dart';
import '/app/associations/domain/logic/association_answers_collector.dart';
import '/app/associations/domain/repositories/associations_repository.dart';
import '/app/settings/domain/repositories/settings_repository.dart';
import '/app/sound/domain/repositories/sound_repository.dart';
import '/app/stats/domain/repositories/stats_repository.dart';
import '/app/unlocks/domain/logic/random_game_categories.dart';
import '/ui/game/state/game_event.dart';
import '/ui/game/state/game_state.dart';

@injectable
class GameBloc extends Bloc<GameEvent, GameState> {
  final int seconds;
  final AssociationsRepository repository;
  final List<int> categoriesIdList;
  final SettingsRepository _settings;
  final StatsRepository _stats;
  final ShowInterstitialAfterGame _showInterstitial;
  final AnalyticsRepository _analytics;
  final SoundRepository _sound;
  final RandomGameCategories _randomCategories;

  final _temporaryAnswersCollector = AssociationAnswersCollector();

  final _permanentAnswersCollector = AssociationAnswersCollector();
  AssociationAnswersCollector get permanentAnswersCollector =>
      _permanentAnswersCollector;

  GameBloc(
    @factoryParam this.seconds,
    @factoryParam this.categoriesIdList,
    this.repository,
    this._settings,
    this._stats,
    this._showInterstitial,
    this._analytics,
    this._sound,
    this._randomCategories,
  ) : super(InitialGameState()) {
    on<StartGameEvent>(_onStartGame);
    on<FetchAssociationsEvent>(_onFetchAssociations);
    on<ShowAssociationEvent>(_onShowNewAssociation);
    on<AnswerCorrectEvent>(_onAnswerCorrect);
    on<AnswerWrongEvent>(_onAnswerWrong);
    on<GameEndEvent>(_onGameEnd);
    on<UpdateAssociationsHistoryEvent>(
      _onUpdateAssociationsHistory,
    );
  }
  final _associations = <AssociationEntity>[];

  /// The categories of this game, set once so an unlock that ends during the
  /// game does not change it.
  List<int>? _gameCategories;

  Future<void> _onStartGame(
    StartGameEvent event,
    Emitter<GameState> emit,
  ) async {
    await _stats.setGamesPlayed(_stats.gamesPlayed + 1);
    final games = _stats.gamesPlayed;
    _analytics.log(AnalyticsEvent.gameStart(
      gameN: games,
      seconds: seconds,
      categories: categoriesIdList.length,
    ));
    _analytics.setUserProperty(
      'games_bucket',
      AnalyticsEvent.gamesBucket(games),
    );

    // no ad on the way into a game: the group is waiting for it to start
    if (!isClosed) {
      add(FetchAssociationsEvent());
    }
  }

  Future<void> _onFetchAssociations(
    FetchAssociationsEvent event,
    Emitter<GameState> emit,
  ) async {
    if (categoriesIdList.isEmpty && _gameCategories == null) {
      // nothing chosen: every category except the locked ones
      final open = await _randomCategories();
      final failure = open.getLeft().toNullable();
      if (failure != null) {
        emit(GameErrorState(failure: failure));
        return;
      }
      _gameCategories = open.getRight().toNullable();
    }

    final result = await repository.getRandomAssociationsByCategories(
      _gameCategories ?? categoriesIdList,
      language: _settings.language,
    );

    result.fold(
      (failure) => emit(GameErrorState(failure: failure)),
      (associations) {
        _associations.addAll(associations);
        add(ShowAssociationEvent());
      },
    );
  }

  Future<void> _onUpdateAssociationsHistory(
    UpdateAssociationsHistoryEvent event,
    Emitter<GameState> emit,
  ) async {
    if (_temporaryAnswersCollector.isEmpty()) {
      return;
    }

    await repository.addManyAssociationHistories(
      _temporaryAnswersCollector.answersFormattedMap,
      language: _settings.language,
    );
    _temporaryAnswersCollector.clear();
  }

  void _onShowNewAssociation(
    ShowAssociationEvent event,
    Emitter<GameState> emit,
  ) async {
    if (state is GameOverState) {
      return;
    }

    if (_associations.isEmpty) {
      await _onUpdateAssociationsHistory(
        UpdateAssociationsHistoryEvent(),
        emit,
      );

      return add(FetchAssociationsEvent());
    }

    emit(NewAssociationGameState(
      entity: _associations.removeAt(0),
      correctCount: state.correctCount,
      incorrectCount: state.incorrectCount,
    ));
    _play(_sound.playSwipe);
  }

  void _onAnswerCorrect(
    AnswerCorrectEvent event,
    Emitter<GameState> emit,
  ) async {
    if (state is! NewAssociationGameState) {
      return;
    }

    //RECORD THE CORRECT ANSWER
    final association = state.currentAssociation!;
    _temporaryAnswersCollector.addCorrect(association);
    _permanentAnswersCollector.addCorrect(association);

    emit(CorrectAnswerGameState(
      entity: state.currentAssociation!,
      correctCount: state.correctCount + 1,
      incorrectCount: state.incorrectCount,
    ));
    _play(_sound.playCorrect);
  }

  void _onAnswerWrong(
    AnswerWrongEvent event,
    Emitter<GameState> emit,
  ) async {
    if (state is! NewAssociationGameState) {
      return;
    }

    //RECORD THE INCORRECT ANSWER
    final association = state.currentAssociation!;
    _temporaryAnswersCollector.addIncorrect(association);
    _permanentAnswersCollector.addIncorrect(association);

    emit(WrongAnswerGameState(
      entity: state.currentAssociation!,
      correctCount: state.correctCount,
      incorrectCount: state.incorrectCount + 1,
    ));
    _play(_sound.playIncorrect);
  }

  void _onGameEnd(
    GameEndEvent event,
    Emitter<GameState> emit,
  ) {
    add(UpdateAssociationsHistoryEvent());
    _analytics.log(AnalyticsEvent.gameEnd(
      gameN: _stats.gamesPlayed,
      durationS: seconds,
      correct: state.correctCount,
      incorrect: state.incorrectCount,
    ));

    emit(GameOverState(
      correctCount: state.correctCount,
      incorrectCount: state.incorrectCount,
    ));
  }

  /// Plays [sound] in the background, only when the player has sound on.
  void _play(Future<void> Function() sound) {
    if (_settings.useSound) {
      unawaited(sound());
    }
  }

  /// Called when the group leaves the results screen: the natural break for an
  /// interstitial. Completes when the ad is closed (or right away).
  Future<void> leaveResults() => _showInterstitial();
}
