import 'package:fpdart/fpdart.dart';

import '/core/error_handling/failure.dart';
import '/app/associations/domain/entities/association_entity.dart';

abstract class AssociationsRepository {
  Future<Either<Failure, List<AssociationEntity>>>
      getRandomAssociationsByCategories(
          List<int>? categoriesIdList, int count, String userUuid);
}
