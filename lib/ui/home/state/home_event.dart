abstract class HomeEvent {}

class FetchCategories extends HomeEvent {}

class SelectCategory extends HomeEvent {
  final int categoryId;
  SelectCategory(this.categoryId);
}

class ClearSelectedCategories extends HomeEvent {}
