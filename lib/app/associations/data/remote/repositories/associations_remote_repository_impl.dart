import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/app/associations/data/mappers/association_remote_mapper.dart';
import '/app/associations/data/models/association_history_request_model.dart';
import '/app/associations/data/remote/sources/associations_api_service.dart';
import '/app/associations/data/remote/sources/player_id_storage_service.dart';
import '/app/associations/domain/entities/association_entity.dart';
import '/app/associations/domain/repositories/associations_repository.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: AssociationsRepository, env: ['remote'])
class AssociationsRemoteRepositoryImpl implements AssociationsRepository {
  final AssociationsApiService _apiService;
  final PlayerIdStorageService _playerId;

  AssociationsRemoteRepositoryImpl(this._apiService, this._playerId);

  @override
  Future<Either<Failure, List<AssociationEntity>>>
      getRandomAssociationsByCategories(
    List<int>? categoriesIdList, {
    required String language,
  }) async {
    try {
      final res = await _apiService.getRandomAssociationsByCategories(
        categoriesIdList,
        _playerId.userUuid,
      );

      final entities = res.data.map((model) {
        return model.toEntity();
      }).toList();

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
      await _apiService.addManyAssociationHistories(
        AssociationHistoryRequestModel(
          userUuid: _playerId.userUuid,
          associations: associations,
        ),
      );

      return const Right(null);
    } catch (exception) {
      return Left(FailureMapper.fromException(exception));
    }
  }
}
