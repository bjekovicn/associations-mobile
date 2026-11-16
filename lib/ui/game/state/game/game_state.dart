import 'package:associations/core/error_handling/failure.dart';
import 'package:equatable/equatable.dart';

import '/app/associations/domain/entities/association_entity.dart';

abstract class GameState extends Equatable {
  final int correctCount;
  final int incorrectCount;
  final AssociationEntity? currentAssociation;

  const GameState({
    required this.correctCount,
    required this.incorrectCount,
    required this.currentAssociation,
  });

  @override
  List<Object> get props => [correctCount, incorrectCount];
}

class InitialGameState extends GameState {
  const InitialGameState()
      : super(correctCount: 0, incorrectCount: 0, currentAssociation: null);
}

class NewAssociationGameState extends GameState {
  const NewAssociationGameState({
    required AssociationEntity entity,
    required super.correctCount,
    required super.incorrectCount,
  }) : super(currentAssociation: entity);
}

class WrongAnswerGameState extends GameState {
  const WrongAnswerGameState({
    required AssociationEntity entity,
    required super.correctCount,
    required super.incorrectCount,
  }) : super(currentAssociation: entity);
}

class CorrectAnswerGameState extends GameState {
  const CorrectAnswerGameState({
    required AssociationEntity entity,
    required super.correctCount,
    required super.incorrectCount,
  }) : super(currentAssociation: entity);
}

class GameOverState extends GameState {
  const GameOverState({
    required super.correctCount,
    required super.incorrectCount,
  }) : super(currentAssociation: null);
}

class GameErrorState extends GameState {
  final Failure failure;
  const GameErrorState({
    required this.failure,
  }) : super(currentAssociation: null, correctCount: 0, incorrectCount: 0);
}
