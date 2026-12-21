import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../domain/meal.dart';
import 'menu_providers.dart';

class MealListState {
  const MealListState({
    this.meals = const [],
    this.category,
    this.search = '',
    this.cursor,
    this.hasMore = true,
    this.loading = false,
    this.error,
  });

  final List<Meal> meals;
  final String? category;
  final String search;
  final Object? cursor;
  final bool hasMore;
  final bool loading;
  final String? error;
}

class MealListController extends Notifier<MealListState> {
  @override
  MealListState build() {
    Future.microtask(loadMore);
    return const MealListState();
  }

  void setFilters({String? category, String? search}) {
    state = MealListState(
      category: category,
      search: search ?? state.search,
    );
    loadMore();
  }

  Future<void> loadMore() async {
    if (state.loading || !state.hasMore) return;
    final old = state;
    state = MealListState(
      meals: old.meals,
      category: old.category,
      search: old.search,
      cursor: old.cursor,
      loading: true,
    );
    final result = await ref.read(menuRepositoryProvider).fetchPage(
          category: old.category,
          search: old.search,
          cursor: old.cursor,
        );
    state = switch (result) {
      Success(:final value) => MealListState(
          meals: [...old.meals, ...value.meals],
          category: old.category,
          search: old.search,
          cursor: value.cursor,
          hasMore: value.hasMore,
        ),
      Failure(:final error) => MealListState(
          meals: old.meals,
          category: old.category,
          search: old.search,
          cursor: old.cursor,
          error: error.message,
        ),
    };
  }
}

final mealListProvider = NotifierProvider<MealListController, MealListState>(
  MealListController.new,
);
