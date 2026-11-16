import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';
import '/app/associations/data/remote/mappers/associations_remote_mapper.dart';
import '/app/associations/domain/entities/association_entity.dart';
import '/app/associations/domain/repositories/associations_repository.dart';
import '/app/settings/domain/repositories/settings_repository.dart';
import '/app/associations/data/remote/models/association_history_remote_model.dart';
import '/app/associations/data/remote/sources/associations_remote_service.dart';

@LazySingleton(as: AssociationsRepository, env: ['remote'])
class AssociationsRemoteRepository implements AssociationsRepository {
  final AssociationsRemoteService _apiService;
  final SettingsRepository _settings;

  AssociationsRemoteRepository(this._apiService, this._settings);

  @override
  Future<Either<Failure, List<AssociationEntity>>>
      getRandomAssociationsByCategories(List<int>? categoriesIdList) async {
    try {
      final res = await _apiService.getRandomAssociationsByCategories(
        categoriesIdList,
        _settings.userUuid,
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
      Map<int, bool> associations) async {
    try {
      await _apiService.addManyAssociationHistories(
        AssociationHistoryRemoteModel(
          userUuid: _settings.userUuid,
          associations: associations,
        ),
      );

      return const Right(null);
    } catch (exception) {
      return Left(FailureMapper.fromException(exception));
    }
  }
}
