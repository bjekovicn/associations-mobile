import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';
import '/app/categories/data/remote/mappers/category_remote_mappers.dart';
import '/app/categories/domain/entities/category_entity.dart';
import '/app/categories/data/remote/sources/categories_remote_service.dart';
import '/app/categories/domain/repositories/categories_repository.dart';

@LazySingleton(as: CategoriesRepository, env: ['remote'])
class CategoriesRemoteRepository implements CategoriesRepository {
  final CategoriesRemoteService _apiService;

  CategoriesRemoteRepository(this._apiService);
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
