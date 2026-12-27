abstract class HomeEvent {}

class FetchCategories extends HomeEvent {}

class SelectCategory extends HomeEvent {
  final int categoryId;
  SelectCategory(this.categoryId);
}

class ClearSelectedCategories extends HomeEvent {}

/// A rewarded ad opened the category: it is shown open and selected.
class CategoryUnlocked extends HomeEvent {
  final int categoryId;
  CategoryUnlocked(this.categoryId);
}

/// Reads the locks again, because an unlock may have ended.
class RefreshLocks extends HomeEvent {}
