import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/core/error_handling/failure.dart';
import '/app/associations/data/mappers/associations_mapper.dart';
import '/app/associations/domain/entities/association_entity.dart';
import '/app/associations/domain/repositories/associations_repository.dart';
import '/app/associations/data/models/remote/association_report_remote_model.dart';
import '/app/associations/data/models/remote/association_history_remote_model.dart';
import '/app/associations/data/data_sources/remote/associations_remote_service.dart';

@LazySingleton(as: AssociationsRepository)
class AssociationsRepositoryRemote implements AssociationsRepository {
  final AssociationsRemoteService _apiService;

  AssociationsRepositoryRemote(this._apiService);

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
    int associationId,
    String report,
  ) async {
    try {
      await _apiService.reportAssociation(AssociationReportRemoteModel(
        associationId: associationId,
        comment: report,
      ));

      return const Right(null);
    } catch (exception) {
      return Left(Failure.handle(exception));
    }
  }
}
