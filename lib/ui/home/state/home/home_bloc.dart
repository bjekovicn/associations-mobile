import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/associations/domain/entities/category_entity.dart';
import '/app/associations/domain/repositories/categories_repository.dart';
import '/app/unlocks/domain/logic/category_locks.dart';
import '/ui/home/state/home/home_event.dart';
import '/ui/home/state/home/home_state.dart';

@injectable
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final CategoriesRepository _repository;
  final CategoryLocks _locks;

  /// Fires when the next unlock ends.
  Timer? _lockTimer;

  HomeBloc(this._repository, this._locks) : super(CategoryInitial()) {
    on<FetchCategories>(_onFetchCategories);
    on<SelectCategory>(_onSelectCategory);
    on<ClearSelectedCategories>(_onClearSelectedCategories);
    on<CategoryUnlocked>(_onCategoryUnlocked);
    on<RefreshLocks>(_onRefreshLocks);
  }

  @override
  Future<void> close() {
    _lockTimer?.cancel();
    return super.close();
  }

  /// The loaded state with the locks as they are now. A locked category is
  /// never selected.
  CategoryLoaded _withLocks(
    List<CategoryEntity> categories, {
    Set<int> selectedIds = const {},
  }) {
    final now = DateTime.now();
    final lockedIds = <int>{};
    final openUntil = <int, DateTime>{};
    for (final category in categories) {
      if (_locks.isLocked(category, now: now)) {
        lockedIds.add(category.id);
      }
      final until = _locks.openUntil(category, now: now);
      if (until != null) {
        openUntil[category.id] = until;
      }
    }

    _lockTimer?.cancel();
    if (openUntil.isNotEmpty) {
      final next = openUntil.values.reduce((a, b) => a.isBefore(b) ? a : b);
      _lockTimer = Timer(
        next.difference(now) + const Duration(seconds: 1),
        () => add(RefreshLocks()),
      );
    }

    return CategoryLoaded(
      categories,
      selectedIds: selectedIds.difference(lockedIds),
      lockedIds: lockedIds,
      openUntil: openUntil,
    );
  }

  Future<void> _onFetchCategories(
    FetchCategories event,
    Emitter<HomeState> emit,
  ) async {
    emit(CategoryLoading());

    final result = await _repository.getAllCategories();

    result.fold(
      (failure) => emit(CategoryError(failure)),
      (categories) => emit(_withLocks(categories)),
    );
  }

  void _onSelectCategory(SelectCategory event, Emitter<HomeState> emit) {
    final loaded = state;
    if (loaded is! CategoryLoaded) {
      return;
    }
    final selectedIds = {...loaded.selectedIds};
    if (!selectedIds.remove(event.categoryId)) {
      selectedIds.add(event.categoryId);
    }
    emit(_withLocks(loaded.categories, selectedIds: selectedIds));
  }

  void _onClearSelectedCategories(
    ClearSelectedCategories event,
    Emitter<HomeState> emit,
  ) {
    final loaded = state;
    if (loaded is! CategoryLoaded) {
      return;
    }
    emit(_withLocks(loaded.categories));
  }

  void _onCategoryUnlocked(CategoryUnlocked event, Emitter<HomeState> emit) {
    final loaded = state;
    if (loaded is! CategoryLoaded) {
      return;
    }
    emit(
      _withLocks(
        loaded.categories,
        selectedIds: {...loaded.selectedIds, event.categoryId},
      ),
    );
  }

  void _onRefreshLocks(RefreshLocks event, Emitter<HomeState> emit) {
    final loaded = state;
    if (loaded is! CategoryLoaded) {
      return;
    }
    emit(_withLocks(loaded.categories, selectedIds: loaded.selectedIds));
  }
}
