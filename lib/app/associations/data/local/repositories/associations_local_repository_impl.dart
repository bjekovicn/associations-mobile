import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/app/associations/data/local/sources/associations_storage_service.dart';
import '/app/associations/data/local/sources/categories_storage_service.dart';
import '/app/associations/data/mappers/association_local_mapper.dart';
import '/app/associations/domain/entities/association_entity.dart';
import '/app/associations/domain/repositories/associations_repository.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: AssociationsRepository, env: ['local'])
class AssociationsLocalRepositoryImpl implements AssociationsRepository {
  final AssociationsStorageService _localService;
  final CategoriesStorageService _categoriesLocalService;

  AssociationsLocalRepositoryImpl(
    this._localService,
    this._categoriesLocalService,
  );

  @override
  Future<Either<Failure, List<AssociationEntity>>>
      getRandomAssociationsByCategories(
    List<int>? categoriesIdList, {
    required String language,
  }) async {
    try {
      final models = await _localService.getUnansweredAssociations(
        language: language,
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
    Map<int, bool> associations, {
    required String language,
  }) async {
    try {
      final associationIds = associations.keys.toList();

      await _localService.addAnsweredAssociations(
        associationIds,
        language: language,
      );

      return const Right(null);
    } catch (exception) {
      return Left(FailureMapper.fromException(exception));
    }
  }
}
