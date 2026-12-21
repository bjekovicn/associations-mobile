import '/app/associations/domain/entities/association_entity.dart';

class AssociationAnswersCollector {
  final Map<AssociationEntity, bool> _answers = {};

  void addCorrect(AssociationEntity association) =>
      _answers[association] = true;

  void addIncorrect(AssociationEntity association) =>
      _answers[association] = false;

  Map<AssociationEntity, bool> get answersMap => _answers;

  Map<int, bool> get answersFormattedMap {
    return Map.fromEntries(_answers.entries.map((e) {
      return MapEntry(e.key.id, e.value);
    }));
  }

  bool isEmpty() => _answers.isEmpty;

  void clear() => _answers.clear();
}
