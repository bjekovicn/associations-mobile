import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/core/error_handling/failure.dart';
import '/app/associations/data/mappers/associations_mapper.dart';
import '/app/associations/domain/entities/association_entity.dart';
import '/app/associations/data/data_sources/associations_api_service.dart';
import '/app/associations/domain/repositories/associations_repository.dart';

@LazySingleton(as: AssociationsRepository)
class AssociationsRepositoryRemote implements AssociationsRepository {
  final AssociationsApiService _apiService;

  AssociationsRepositoryRemote(this._apiService);

  @override
  Future<Either<Failure, List<AssociationEntity>>>
      getRandomAssociationsByCategories(
          List<int>? categoriesIdList, int count, String userUuid) async {
    try {
      final res = await _apiService.getRandomAssociationsByCategories(
        count,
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
}
