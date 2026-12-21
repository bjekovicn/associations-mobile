import 'dart:math';
import 'package:injectable/injectable.dart';
import 'package:objectbox/objectbox.dart';
import '/app/associations/data/local/models/associations_local_model.dart';
import '/app/settings/data/sources/settings_storage_service.dart';
import '/app/associations/data/local/models/answered_association_local_model.dart';

@lazySingleton
class AssociationsLocalService {
  final Box<AssociationLocalModel> _associationBox;
  final Box<AnsweredAssociationLocalModel> _answeredBox;
  final SettingsStorageService _prefsService;
  final Random _random = Random();

  AssociationsLocalService(Store store, this._prefsService)
      : _associationBox = store.box<AssociationLocalModel>(),
        _answeredBox = store.box<AnsweredAssociationLocalModel>();

  Future<List<AssociationLocalModel>> getUnansweredAssociations({
    int limit = 30,
    List<int>? categoryIds,
  }) async {
    final currentLanguage = _prefsService.language;
    final allAssociations = _associationBox.getAll();

    final associationsByBusinessId = {
      for (final a in allAssociations) a.businessId: a,
    };

    final answered = _answeredBox.getAll().where(
      (item) => item.languageCode == currentLanguage,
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
    List<int> associationBusinessIds,
  ) async {
    final currentLanguage = _prefsService.language;
    final existingKeys = _answeredBox
        .getAll()
        .map((item) => item.progressKey)
        .toSet();
    final answered = associationBusinessIds
        .where(
          (id) => !existingKeys.contains(
            AnsweredAssociationLocalModel.buildProgressKey(currentLanguage, id),
          ),
        )
        .map(
          (id) => AnsweredAssociationLocalModel(
            associationBusinessId: id,
            languageCode: currentLanguage,
          ),
        )
        .toList();

    if (answered.isEmpty) {
      return;
    }

    _answeredBox.putMany(answered);
  }
}
