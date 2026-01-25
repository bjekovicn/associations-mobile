import 'dart:math';

import 'package:injectable/injectable.dart';
import 'package:objectbox/objectbox.dart';

import '/app/associations/data/local/models/associations_local_model.dart';
import '../models/answered_association_local_model.dart';

@lazySingleton
class AssociationsLocalService {
  final Box<AssociationLocalModel> _associationBox;
  final Box<AnsweredAssociationLocalModel> _answeredBox;
  final Random _random = Random();

  AssociationsLocalService(Store store)
      : _associationBox = store.box<AssociationLocalModel>(),
        _answeredBox = store.box<AnsweredAssociationLocalModel>();

  Future<List<AssociationLocalModel>> getUnansweredAssociations({
    int limit = 30,
    List<int>? categoryIds,
  }) async {
    final answeredIds = _answeredBox.getAll().map((e) {
      return e.associationId;
    }).toSet();

    var unanswered = _associationBox.getAll().where((a) {
      return !answeredIds.contains(a.id);
    });

    if (categoryIds != null && categoryIds.isNotEmpty) {
      unanswered = unanswered.where((a) => categoryIds.contains(a.categoryId));
    }

    final result = unanswered.toList()..shuffle(_random);

    if (result.length < limit && answeredIds.isNotEmpty) {
      final remainingCount = limit - result.length;
      final allAnswered = _answeredBox.getAll()
        ..sort((a, b) => a.answeredAt.compareTo(b.answeredAt));

      final filtered = categoryIds == null || categoryIds.isEmpty
          ? allAnswered
          : allAnswered.where((answered) {
              final association = _associationBox.get(answered.associationId);
              return association != null &&
                  categoryIds.contains(association.categoryId);
            }).toList();

      final toReuse = filtered.take(remainingCount).toList();

      if (toReuse.isNotEmpty) {
        _answeredBox.removeMany(toReuse.map((e) => e.associationId).toList());
        result.addAll(toReuse
            .map((answered) => _associationBox.get(answered.associationId))
            .whereType<AssociationLocalModel>());
      }
    }

    return result.take(limit).toList();
  }

  Future<void> addAnsweredAssociations(List<int> associationIds) async {
    final answered = associationIds.map((objectBoxId) {
      return AnsweredAssociationLocalModel(associationId: objectBoxId);
    }).toList();
    _answeredBox.putMany(answered);
  }

  Future<void> saveAssociations(
      List<AssociationLocalModel> associations) async {
    _associationBox.putMany(associations);
  }
}
