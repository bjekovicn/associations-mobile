import 'package:associations/app/categories/domain/entities/category_entity.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/core/error_handling/failure.dart';
import '../mappers/associations_remote_mapper.dart';
import '/app/associations/domain/entities/association_entity.dart';
import '/app/associations/domain/repositories/associations_repository.dart';
import '../models/association_report_remote_model.dart';
import '../models/association_history_remote_model.dart';
import '../sources/associations_remote_service.dart';

@LazySingleton(as: AssociationsRepository, env: ['remote'])
class AssociationsRemoteRepository implements AssociationsRepository {
  final AssociationsRemoteService _apiService;

  AssociationsRemoteRepository(this._apiService);

  @override
  Future<Either<Failure, List<AssociationEntity>>>
      getRandomAssociationsByCategories(
          List<int>? categoriesIdList, String userUuid) async {
    try {
      final res = await _apiService.getRandomAssociationsByCategories(
        categoriesIdList,
        userUuid,
      );

      final entities = res.data.map((model) {
        return model.toEntity();
      }).toList();

      return Right(entities);
    } catch (exception) {
      return Left(Failure.handle(exception));
    }
  }

  @override
  Future<Either<Failure, void>> addManyAssociationHistories(
      String userUuid, Map<int, bool> associations) async {
    try {
      await _apiService.addManyAssociationHistories(
        AssociationHistoryRemoteModel(
          userUuid: userUuid,
          associations: associations,
        ),
      );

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
      await _apiService.reportAssociation(AssociationReportRemoteModel(
        associationId: association.id,
        comment: report,
      ));

      return const Right(null);
    } catch (exception) {
      return Left(Failure.handle(exception));
    }
  }
}
