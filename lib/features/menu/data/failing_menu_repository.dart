import '../../../core/result.dart';
import '../domain/meal.dart';
import '../domain/menu_repository.dart';

class FailingMenuRepository implements MenuRepository {
  @override
  Future<Result<List<Meal>>> fetchMeals() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return const Failure(
      AppException('Could not reach the TroTro Eats server.'),
    );
  }

  @override
  Future<Result<MealPage>> fetchPage({
    String? category,
    String search = '',
    Object? cursor,
    int pageSize = 10,
  }) async {
    final result = await fetchMeals();
    return switch (result) {
      Success(:final value) => Success(MealPage(meals: value)),
      Failure(:final error) => Failure(error),
    };
  }

  @override
  Future<Result<Meal?>> fetchMeal(String vendorId, String mealId) async {
    final result = await fetchMeals();
    return switch (result) {
      Success(:final value) =>
        Success(value.where((m) => m.id == mealId).firstOrNull),
      Failure(:final error) => Failure(error),
    };
  }
}
