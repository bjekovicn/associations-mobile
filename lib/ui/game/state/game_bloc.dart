import 'dart:async';

import 'package:associations/app/categories/domain/entities/category_entity.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/ui/game/state/game_event.dart';
import '/ui/game/state/game_state.dart';
import '/core/error_handling/failure.dart';
import '/app/associations/domain/entities/association_entity.dart';
import '/app/associations/domain/repositories/associations_repository.dart';
import '/app/associations/domain/entities/association_answers_collector.dart';

@injectable
class GameBloc extends Bloc<GameEvent, GameState> {
  final int seconds;
  final String userUuid;
  final AssociationsRepository repository;
  final List<int> categoriesIdList;

  final _temporaryAnswersCollector = AssociationAnswersCollector();

  final _permanentAnswersCollector = AssociationAnswersCollector();
  AssociationAnswersCollector get permanentAnswersCollector =>
      _permanentAnswersCollector;

  GameBloc(
    this.seconds,
    this.userUuid,
    this.categoriesIdList,
    this.repository,
  ) : super(InitialGameState()) {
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

  Future<void> _onFetchAssociations(
    FetchAssociationsEvent event,
    Emitter<GameState> emit,
  ) async {
    final result = await repository.getRandomAssociationsByCategories(
        categoriesIdList, userUuid);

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
    if (_temporaryAnswersCollector.isEmpty()) return;

    await repository.addManyAssociationHistories(
      userUuid,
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
  }

  void _onAnswerCorrect(
    AnswerCorrectEvent event,
    Emitter<GameState> emit,
  ) async {
    if (state is! NewAssociationGameState) return;

    //RECORD THE CORRECT ANSWER
    final association = state.currentAssociation!;
    _temporaryAnswersCollector.addCorrect(association);
    _permanentAnswersCollector.addCorrect(association);

    emit(CorrectAnswerGameState(
      entity: state.currentAssociation!,
      correctCount: state.correctCount + 1,
      incorrectCount: state.incorrectCount,
    ));
  }

  void _onAnswerWrong(
    AnswerWrongEvent event,
    Emitter<GameState> emit,
  ) async {
    if (state is! NewAssociationGameState) return;

    //RECORD THE INCORRECT ANSWER
    final association = state.currentAssociation!;
    _temporaryAnswersCollector.addIncorrect(association);
    _permanentAnswersCollector.addIncorrect(association);

    emit(WrongAnswerGameState(
      entity: state.currentAssociation!,
      correctCount: state.correctCount,
      incorrectCount: state.incorrectCount + 1,
    ));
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

  Future<Either<Failure, void>> addAssociationReport(
    AssociationEntity association,
    CategoryEntity category,
    String report,
  ) async {
    final result = await repository.addAssociationReport(
      association,
      category,
      report,
    );
    return result;
  }
}
