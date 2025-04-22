import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/ui/game/state/game_event.dart';
import '/ui/game/state/game_state.dart';
import '/app/associations/domain/entities/association_entity.dart';
import '/app/associations/domain/repositories/associations_repository.dart';

var _questionsCount = 2;
var _roundDelaySeconds = 2;

@injectable
class GameBloc extends Bloc<GameEvent, GameState> {
  final String userUuid;
  final AssociationsRepository repository;
  final List<int> categoriesIdList;

  GameBloc(
    this.userUuid,
    this.categoriesIdList,
    this.repository,
  ) : super(InitialGameState()) {
    on<FetchAssociationsEvent>(_onFetchAssociations);
    on<AnswerCorrectEvent>(_onAnswerCorrect);
    on<AnswerWrongEvent>(_onAnswerWrong);
    on<GameEndEvent>(_onGameEnd);
  }
  final _associations = <AssociationEntity>[];

  Future<void> _onFetchAssociations(
    FetchAssociationsEvent event,
    Emitter<GameState> emit,
  ) async {
    final result = await repository.getRandomAssociationsByCategories(
        categoriesIdList, _questionsCount, userUuid);

    result.fold(
      (failure) => emit(GameErrorState(failure: failure)),
      (associations) {
        if (associations.isEmpty) return;
        //
        _associations.addAll(associations);
        emit(NewAssociationGameState(
          correctCount: state.correctCount,
          incorrectCount: state.incorrectCount,
          entity: _associations.removeAt(0),
        ));
      },
    );
  }

  void _onAnswerCorrect(
    AnswerCorrectEvent event,
    Emitter<GameState> emit,
  ) async {
    if (state is! NewAssociationGameState) return;

    emit(CorrectAnswerGameState(
      entity: state.currentAssociation!,
      correctCount: state.correctCount + 1,
      incorrectCount: state.incorrectCount,
    ));

    await _emitNextAssociation(emit);
  }

  void _onAnswerWrong(
    AnswerWrongEvent event,
    Emitter<GameState> emit,
  ) async {
    if (state is! NewAssociationGameState) return;

    emit(WrongAnswerGameState(
      entity: state.currentAssociation!,
      correctCount: state.correctCount,
      incorrectCount: state.incorrectCount + 1,
    ));

    await _emitNextAssociation(emit);
  }

  void _onGameEnd(
    GameEndEvent event,
    Emitter<GameState> emit,
  ) {
    emit(GameOverState(
      correctCount: state.correctCount,
      incorrectCount: state.incorrectCount,
    ));
  }

  Future<void> _emitNextAssociation(
    Emitter<GameState> emit,
  ) async {
    await Future.delayed(Duration(seconds: _roundDelaySeconds));

    if (_associations.isEmpty) return add(FetchAssociationsEvent());

    emit(NewAssociationGameState(
      entity: _associations.removeAt(0),
      correctCount: state.correctCount,
      incorrectCount: state.incorrectCount,
    ));
  }
}
