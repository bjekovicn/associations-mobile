import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';
import '/app/associations/domain/entities/association_entity.dart';
import '/app/associations/domain/repositories/associations_repository.dart';
import '/app/associations/data/local/mappers/associations_local_mapper.dart';
import '/app/associations/data/local/sources/associations_local_service.dart';
import '/app/categories/data/local/sources/categories_local_service.dart';

@LazySingleton(as: AssociationsRepository, env: ['local'])
class AssociationsLocalRepository implements AssociationsRepository {
  final AssociationsLocalService _localService;
  final CategoriesLocalService _categoriesLocalService;

  AssociationsLocalRepository(
    this._localService,
    this._categoriesLocalService,
  );

  @override
  Future<Either<Failure, List<AssociationEntity>>>
      getRandomAssociationsByCategories(
    List<int>? categoriesIdList,
  ) async {
    try {
      final models = await _localService.getUnansweredAssociations(
        limit: 30,
        categoryIds: categoriesIdList,
      );

      final categoryMap = {
        for (final c in await _categoriesLocalService.getAllCategories())
          c.businessId: c,
      };
      final entities =
          models.map((model) => model.toEntity(categoryMap)).toList();

      return Right(entities);
    } catch (exception) {
      return Left(FailureMapper.fromException(exception));
    }
  }

  @override
  Future<Either<Failure, void>> addManyAssociationHistories(
    Map<int, bool> associations,
  ) async {
    try {
      final associationIds = associations.keys.toList();

      await _localService.addAnsweredAssociations(associationIds);

      return const Right(null);
    } catch (exception) {
      return Left(FailureMapper.fromException(exception));
    }
  }
}
