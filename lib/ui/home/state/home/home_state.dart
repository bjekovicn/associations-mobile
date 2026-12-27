import '/app/associations/domain/entities/category_entity.dart';
import '/core/error_handling/failure.dart';

abstract class HomeState {}

class CategoryInitial extends HomeState {}

class CategoryLoading extends HomeState {}

class CategoryLoaded extends HomeState {
  final List<CategoryEntity> categories;
  final Set<int> selectedIds;

  /// Categories the player has to open with a rewarded ad.
  final Set<int> lockedIds;

  /// Opened categories and when they lock again.
  final Map<int, DateTime> openUntil;

  CategoryLoaded(
    this.categories, {
    this.selectedIds = const {},
    this.lockedIds = const {},
    this.openUntil = const {},
  });

  bool get hasSelection => selectedIds.isNotEmpty;

  bool get hasLocks => lockedIds.isNotEmpty;

  bool isLocked(int categoryId) => lockedIds.contains(categoryId);

  bool isSelected(int categoryId) => selectedIds.contains(categoryId);
}

class CategoryError extends HomeState {
  final Failure failure;
  CategoryError(this.failure);
}
