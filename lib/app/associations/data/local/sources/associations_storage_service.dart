import 'dart:math';

import 'package:injectable/injectable.dart';
import 'package:objectbox/objectbox.dart';

import '/app/associations/data/models/answered_association_local_model.dart';
import '/app/associations/data/models/association_local_model.dart';

@lazySingleton
class AssociationsStorageService {
  final Box<AssociationLocalModel> _associationBox;
  final Box<AnsweredAssociationLocalModel> _answeredBox;
  final Random _random = Random();

  AssociationsStorageService(Store store)
      : _associationBox = store.box<AssociationLocalModel>(),
        _answeredBox = store.box<AnsweredAssociationLocalModel>();

  Future<List<AssociationLocalModel>> getUnansweredAssociations({
    required String language,
    int limit = 30,
    List<int>? categoryIds,
  }) async {
    final allAssociations = _associationBox.getAll();

    final associationsByBusinessId = {
      for (final a in allAssociations) a.businessId: a,
    };

    final answered = _answeredBox.getAll().where(
      (item) => item.languageCode == language,
    ).toList();
    final answeredBusinessIds =
        answered.map((e) => e.associationBusinessId).toSet();

    // -------- UNANSWERED --------
    var unanswered = allAssociations.where(
      (a) => !answeredBusinessIds.contains(a.businessId),
    );

    if (categoryIds != null && categoryIds.isNotEmpty) {
      unanswered = unanswered.where((a) => categoryIds.contains(a.categoryId));
    }

    final result = unanswered.toList()..shuffle(_random);

    // -------- REUSE ANSWERED --------
    if (result.length < limit && answered.isNotEmpty) {
      final remaining = limit - result.length;

      answered.sort((a, b) => a.answeredAt.compareTo(b.answeredAt));

      final reusable = answered.where((answeredItem) {
        final assoc =
            associationsByBusinessId[answeredItem.associationBusinessId];
        if (assoc == null) {
          return false;
        }

        return categoryIds == null ||
            categoryIds.isEmpty ||
            categoryIds.contains(assoc.categoryId);
      }).take(remaining);

      for (final answeredItem in reusable) {
        final assoc =
            associationsByBusinessId[answeredItem.associationBusinessId];
        if (assoc == null) {
          continue;
        }

        result.add(assoc);
        _answeredBox.remove(answeredItem.objectBoxId);
      }
    }

    return result.take(limit).toList();
  }

  Future<void> addAnsweredAssociations(
    List<int> associationBusinessIds, {
    required String language,
  }) async {
    final existingKeys = _answeredBox
        .getAll()
        .map((item) => item.progressKey)
        .toSet();
    final answered = associationBusinessIds
        .where(
          (id) => !existingKeys.contains(
            AnsweredAssociationLocalModel.buildProgressKey(language, id),
          ),
        )
        .map(
          (id) => AnsweredAssociationLocalModel(
            associationBusinessId: id,
            languageCode: language,
          ),
        )
        .toList();

    if (answered.isEmpty) {
      return;
    }

    _answeredBox.putMany(answered);
  }
}
