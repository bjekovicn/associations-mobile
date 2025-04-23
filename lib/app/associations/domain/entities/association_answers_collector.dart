class AssociationAnswersCollector {
  final Map<int, bool> _answers = {};

  void addCorrect(int associationId) => _answers[associationId] = true;

  void addIncorrect(int associationId) => _answers[associationId] = false;

  Map<int, bool> get answers => Map.from(_answers);

  bool isEmpty() => _answers.isEmpty;

  void clear() => _answers.clear();
}
