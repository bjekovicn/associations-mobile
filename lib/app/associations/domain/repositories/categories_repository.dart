import 'package:fpdart/fpdart.dart';

import '/app/associations/domain/entities/category_entity.dart';
import '/core/error_handling/failure.dart';

abstract class CategoriesRepository {
  Future<Either<Failure, List<CategoryEntity>>> getAllCategories();
}
