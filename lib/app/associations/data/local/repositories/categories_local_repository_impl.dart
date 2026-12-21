import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/app/associations/data/local/sources/categories_storage_service.dart';
import '/app/associations/data/mappers/category_local_mapper.dart';
import '/app/associations/domain/entities/category_entity.dart';
import '/app/associations/domain/repositories/categories_repository.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: CategoriesRepository, env: ['local'])
class CategoriesLocalRepositoryImpl implements CategoriesRepository {
  final CategoriesStorageService _localService;

  CategoriesLocalRepositoryImpl(this._localService);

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
