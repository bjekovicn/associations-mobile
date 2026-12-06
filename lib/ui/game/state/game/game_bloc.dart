import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '/ui/game/state/game/game_event.dart';
import '/ui/game/state/game/game_state.dart';
import '/core/config/app_behavior_config.dart';
import '/app/ads/domain/entities/interstitial_schedule.dart';
import '/app/ads/domain/repositories/ads_repository.dart';
import '/app/sound/domain/repositories/sound_repository.dart';
import '/app/settings/domain/repositories/settings_repository.dart';
import '/app/associations/domain/entities/association_entity.dart';
import '/app/associations/domain/repositories/associations_repository.dart';
import '/app/associations/domain/entities/association_answers_collector.dart';

@injectable
class GameBloc extends Bloc<GameEvent, GameState> {
  final int seconds;
  final AssociationsRepository repository;
  final List<int> categoriesIdList;
  final SettingsRepository _settings;
  final AdsRepository _ads;
  final SoundRepository _sound;

  final _temporaryAnswersCollector = AssociationAnswersCollector();

  final _permanentAnswersCollector = AssociationAnswersCollector();
  AssociationAnswersCollector get permanentAnswersCollector =>
      _permanentAnswersCollector;

  GameBloc(
    @factoryParam this.seconds,
    @factoryParam this.categoriesIdList,
    this.repository,
    this._settings,
    this._ads,
    this._sound,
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

  Future<void> _onStartGame(
    StartGameEvent event,
    Emitter<GameState> emit,
  ) async {
    await _settings.setGamesPlayed(_settings.gamesPlayed + 1);

    const schedule = InterstitialSchedule(
      gamesWithoutAd: AppBehaviorConfig.gamesBeforeAd,
      gamesBetweenAds: AppBehaviorConfig.gamesBetweenAds,
    );
    if (schedule.isDue(_settings.gamesPlayed)) {
      await _ads.showInterstitialIfReady();
    }

    if (!isClosed) {
      add(FetchAssociationsEvent());
    }
  }

  Future<void> _onFetchAssociations(
    FetchAssociationsEvent event,
    Emitter<GameState> emit,
  ) async {
    final result =
        await repository.getRandomAssociationsByCategories(categoriesIdList);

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
    unawaited(_sound.playSwipe());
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
    unawaited(_sound.playCorrect());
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
    unawaited(_sound.playIncorrect());
  }

  void _onGameEnd(
    GameEndEvent event,
    Emitter<GameState> emit,
  ) {
    add(UpdateAssociationsHistoryEvent());

    emit(GameOverState(
      correctCount: state.correctCount,
      incorrectCount: state.incorrectCount,
    ));
  }
}
