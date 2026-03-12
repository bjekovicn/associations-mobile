import 'package:associations/app/categories/domain/entities/category_entity.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:objectbox/objectbox.dart';

import '/core/error_handling/failure.dart';
import '/core/firebase/firebase_service.dart';
import '/app/associations/domain/entities/association_entity.dart';
import '/app/associations/domain/repositories/associations_repository.dart';
import '/app/associations/data/local/mappers/associations_local_mapper.dart';
import '/app/associations/data/local/sources/associations_local_service.dart';
import '/app/categories/data/local/models/category_local_model.dart';

@LazySingleton(as: AssociationsRepository, env: ['local'])
class AssociationsLocalRepository implements AssociationsRepository {
  final AssociationsLocalService _localService;
  final FirebaseReportService _firebaseService;
  final Store _store;

  AssociationsLocalRepository(
    this._localService,
    this._firebaseService,
    this._store,
  );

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

      final categoryMap = {
        for (final c in _store.box<CategoryLocalModel>().getAll())
          c.businessId: c,
      };
      final entities =
          models.map((model) => model.toEntity(categoryMap)).toList();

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
    AssociationEntity association,
    CategoryEntity category,
    String report,
  ) async {
    try {
      await _firebaseService.reportAssociation(
        association: association.name,
        category: category.name,
        report: report,
      );

      return const Right(null);
    } catch (exception) {
      return Left(Failure.handle(exception));
    }
  }
}
