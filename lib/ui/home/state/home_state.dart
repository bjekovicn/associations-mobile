import '/core/error_handling/failure.dart';
import '/app/categories/domain/entities/category_entity.dart';

abstract class HomeState {}

class CategoryInitial extends HomeState {}

class CategoryLoading extends HomeState {}

class CategoryLoaded extends HomeState {
  final List<CategoryEntity> categories;
  CategoryLoaded(this.categories);
}

class CategoryError extends HomeState {
  final Failure failure;
  CategoryError(this.failure);
}
