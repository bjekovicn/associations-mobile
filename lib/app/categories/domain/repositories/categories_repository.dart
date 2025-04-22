import 'package:fpdart/fpdart.dart';

import '/core/error_handling/failure.dart';
import '/app/categories/domain/entities/category_entity.dart';

abstract class CategoriesRepository {
  Future<Either<Failure, List<CategoryEntity>>> getAllCategories();
}
