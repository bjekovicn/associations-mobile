import 'package:associations/app/categories/domain/entities/category_entity.dart';
import 'package:fpdart/fpdart.dart';

import '/core/error_handling/failure.dart';
import '/app/associations/domain/entities/association_entity.dart';

abstract class AssociationsRepository {
  Future<Either<Failure, List<AssociationEntity>>>
      getRandomAssociationsByCategories(
          List<int>? categoriesIdList, String userUuid);

  Future<Either<Failure, void>> addManyAssociationHistories(
      String userUuid, Map<int, bool> associations);

  Future<Either<Failure, void>> addAssociationReport(
      AssociationEntity association, CategoryEntity category, String report);
}
