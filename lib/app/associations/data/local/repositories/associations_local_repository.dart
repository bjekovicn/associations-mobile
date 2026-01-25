import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/core/error_handling/failure.dart';
import '/app/associations/domain/entities/association_entity.dart';
import '/app/associations/domain/repositories/associations_repository.dart';
import '/app/associations/data/local/mappers/associations_local_mapper.dart';
import '/app/associations/data/local/sources/associations_local_service.dart';

@LazySingleton(as: AssociationsRepository, env: ['local'])
class AssociationsLocalRepository implements AssociationsRepository {
  final AssociationsLocalService _localService;

  AssociationsLocalRepository(this._localService);

  @override
  Future<Either<Failure, List<AssociationEntity>>>
      getRandomAssociationsByCategories(
    List<int>? categoriesIdList,
    String userUuid,
  ) async {
    try {
      final models = await _localService.getUnansweredAssociations(
        limit: 30,
        categoryIds: categoriesIdList,
      );

      final entities = models.map((model) => model.toEntity()).toList();

      return Right(entities);
    } catch (exception) {
      return Left(Failure.handle(exception));
    }
  }

  @override
  Future<Either<Failure, void>> addManyAssociationHistories(
    String userUuid,
    Map<int, bool> associations,
  ) async {
    try {
      final associationIds = associations.keys.toList();

      await _localService.addAnsweredAssociations(associationIds);

      return const Right(null);
    } catch (exception) {
      return Left(Failure.handle(exception));
    }
  }

  @override
  Future<Either<Failure, void>> addAssociationReport(
    int associationId,
    String report,
  ) async {
    return const Right(null);
  }
}
