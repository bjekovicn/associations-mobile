import '/app/associations/data/local/models/answered_association_local_model.dart';

class AnsweredProgressMigration {
  static List<AnsweredAssociationLocalModel> backfillLanguage(
    Iterable<AnsweredAssociationLocalModel> items,
    String fallbackLanguage,
  ) {
    final uniqueAnswered = <String, AnsweredAssociationLocalModel>{};

    for (final item in items) {
      final languageCode =
          item.languageCode.isEmpty ? fallbackLanguage : item.languageCode;
      final migrated = AnsweredAssociationLocalModel(
        objectBoxId: item.objectBoxId,
        associationBusinessId: item.associationBusinessId,
        languageCode: languageCode,
        answeredAt: item.answeredAt,
      );

      final existing = uniqueAnswered[migrated.progressKey];
      if (existing == null || existing.answeredAt.isBefore(migrated.answeredAt)) {
        uniqueAnswered[migrated.progressKey] = migrated;
      }
    }

    return uniqueAnswered.values.toList();
  }

  static List<AnsweredAssociationLocalModel> pruneForLanguage(
    Iterable<AnsweredAssociationLocalModel> items, {
    required String language,
    required Set<int> validAssociationIds,
  }) {
    return items
        .where(
          (item) =>
              item.languageCode != language ||
              validAssociationIds.contains(item.associationBusinessId),
        )
        .toList();
  }
}
