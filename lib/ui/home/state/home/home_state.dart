import '/app/associations/domain/entities/category_entity.dart';
import '/core/error_handling/failure.dart';

abstract class HomeState {}

class CategoryInitial extends HomeState {}

class CategoryLoading extends HomeState {}

class CategoryLoaded extends HomeState {
  final List<CategoryEntity> categories;
  final Set<int> selectedIds;

  CategoryLoaded(this.categories, {this.selectedIds = const {}});

  bool get hasSelection => selectedIds.isNotEmpty;

  bool isSelected(int categoryId) => selectedIds.contains(categoryId);
}

class CategoryError extends HomeState {
  final Failure failure;
  CategoryError(this.failure);
}
