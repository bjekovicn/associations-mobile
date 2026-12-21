import 'package:fpdart/fpdart.dart';

import '/app/associations/domain/entities/association_entity.dart';
import '/core/error_handling/failure.dart';

/// Words to play and the player's progress. Progress is kept per language.
abstract class AssociationsRepository {
  Future<Either<Failure, List<AssociationEntity>>>
      getRandomAssociationsByCategories(
    List<int>? categoriesIdList, {
    required String language,
  });

  Future<Either<Failure, void>> addManyAssociationHistories(
    Map<int, bool> associations, {
    required String language,
  });
}
