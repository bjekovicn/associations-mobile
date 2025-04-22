import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/core/error_handling/failure.dart';
import '/app/categories/data/mappers/category_mappers.dart';
import '/app/categories/domain/entities/category_entity.dart';
import '/app/categories/data/data_sources/categories_api_service.dart';
import '/app/categories/domain/repositories/categories_repository.dart';

@LazySingleton(as: CategoriesRepository)
class CategoriesRepositoryRemote implements CategoriesRepository {
  final CategoriesApiService _apiService;

  CategoriesRepositoryRemote(this._apiService);
  @override
  Future<Either<Failure, List<CategoryEntity>>> getAllCategories() async {
    try {
      final res = await _apiService.getAllCategories();

      final entities = res.data.map((model) {
        return model.toEntity();
      }).toList();

      return Right(entities);
    } catch (exception) {
      return Left(Failure.handle(exception));
    }
  }
}
