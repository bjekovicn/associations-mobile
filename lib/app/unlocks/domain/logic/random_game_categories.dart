import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/app/associations/domain/repositories/categories_repository.dart';
import '/app/unlocks/domain/logic/category_locks.dart';
import '/core/error_handling/failure.dart';

/// The categories of a game started without a choice: every open one. Locked
/// categories are never in it.
@lazySingleton
class RandomGameCategories {
  final CategoriesRepository _categories;
  final CategoryLocks _locks;

  RandomGameCategories(this._categories, this._locks);

  Future<Either<Failure, List<int>>> call() async {
    final result = await _categories.getAllCategories();
    return result.map(
      (categories) => [
        for (final category in categories)
          if (!_locks.isLocked(category)) category.id,
      ],
    );
  }
}
