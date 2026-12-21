import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/app/associations/data/mappers/category_remote_mapper.dart';
import '/app/associations/data/remote/sources/categories_api_service.dart';
import '/app/associations/domain/entities/category_entity.dart';
import '/app/associations/domain/repositories/categories_repository.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: CategoriesRepository, env: ['remote'])
class CategoriesRemoteRepositoryImpl implements CategoriesRepository {
  final CategoriesApiService _apiService;

  CategoriesRemoteRepositoryImpl(this._apiService);
  @override
  Future<Either<Failure, List<CategoryEntity>>> getAllCategories() async {
    try {
      final res = await _apiService.getAllCategories();

      final entities = res.data.map((model) {
        return model.toEntity();
      }).toList();

      return Right(entities);
    } catch (exception) {
      return Left(FailureMapper.fromException(exception));
    }
  }
}
