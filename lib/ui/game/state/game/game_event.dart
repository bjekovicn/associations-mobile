abstract class GameEvent {}

class StartGameEvent extends GameEvent {}

class FetchAssociationsEvent extends GameEvent {}

class UpdateAssociationsHistoryEvent extends GameEvent {}

class ShowAssociationEvent extends GameEvent {}

class AnswerCorrectEvent extends GameEvent {}

class AnswerWrongEvent extends GameEvent {}

class GameEndEvent extends GameEvent {
  final int correctCounter;
  final int incorrectCounter;
  GameEndEvent({required this.correctCounter, required this.incorrectCounter});
}
