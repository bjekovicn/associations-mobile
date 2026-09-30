import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

import '/app/categories/domain/entities/category_entity.dart';
import '/app/categories/domain/repositories/categories_repository.dart';
import '/app/categories/data/local/mappers/category_local_mappers.dart';
import '/app/categories/data/local/sources/categories_local_service.dart';

@LazySingleton(as: CategoriesRepository, env: ['local'])
class CategoriesLocalRepository implements CategoriesRepository {
  final CategoriesLocalService _localService;

  CategoriesLocalRepository(this._localService);

  @override
  Future<Either<Failure, List<CategoryEntity>>> getAllCategories() async {
    try {
      final localModels = await _localService.getAllCategories();

      final entities = localModels.map((model) => model.toEntity()).toList();

      return Right(entities);
    } catch (exception) {
      return Left(FailureMapper.fromException(exception));
    }
  }
}
