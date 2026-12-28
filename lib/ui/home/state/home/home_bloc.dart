import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/associations/domain/repositories/categories_repository.dart';
import '/ui/home/state/home/home_event.dart';
import '/ui/home/state/home/home_state.dart';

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
    if (state is! CategoryLoaded) {
      return;
    }

    final loadedState = state as CategoryLoaded;
    final selectedIds = {...loadedState.selectedIds};
    if (!selectedIds.remove(event.categoryId)) {
      selectedIds.add(event.categoryId);
    }
    emit(CategoryLoaded(loadedState.categories, selectedIds: selectedIds));
  }

  void _onClearSelectedCategories(
    ClearSelectedCategories event,
    Emitter<HomeState> emit,
  ) {
    if (state is! CategoryLoaded) {
      return;
    }
    final loadedState = state as CategoryLoaded;
    emit(CategoryLoaded(loadedState.categories));
  }
}
