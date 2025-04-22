import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/ui/home/state/home_state.dart';
import '/ui/home/state/home_event.dart';
import '/app/categories/domain/repositories/categories_repository.dart';

@injectable
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final CategoriesRepository _repository;

  HomeBloc(this._repository) : super(CategoryInitial()) {
    on<FetchCategories>(_onFetchCategories);
    on<SelectCategory>(_onSelectCategory);
    on<ClearSelectedCategories>(_onClearSelectedCategories);
  }

  void _onFetchCategories(
    FetchCategories event,
    Emitter<HomeState> emit,
  ) async {
    emit(CategoryLoading());

    final result = await _repository.getAllCategories();

    result.fold(
      (failure) => emit(CategoryError(failure)),
      (categories) => emit(CategoryLoaded(categories)),
    );
  }

  void _onSelectCategory(
    SelectCategory event,
    Emitter<HomeState> emit,
  ) {
    if (state is! CategoryLoaded) return;

    final loadedState = state as CategoryLoaded;
    final updatedCategories = loadedState.categories.map((category) {
      if (category.id != event.categoryId) return category;
      final model = category.copyWith(isSelected: !category.isSelected);
      return model;
    }).toList();
    emit(CategoryLoaded(updatedCategories));
  }

  void _onClearSelectedCategories(
    ClearSelectedCategories event,
    Emitter<HomeState> emit,
  ) {
    if (state is! CategoryLoaded) return;
    final loadedState = state as CategoryLoaded;
    final updatedCategories = loadedState.categories
        .map((category) => category.copyWith(isSelected: false))
        .toList();
    emit(CategoryLoaded(updatedCategories));
  }
}
