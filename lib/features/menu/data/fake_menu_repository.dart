import '../../../core/result.dart';
import '../domain/meal.dart';
import '../domain/menu_repository.dart';

class FakeMenuRepository implements MenuRepository {
  static const _meals = [
    Meal(
      id: 'm1',
      vendorId: 'v1',
      name: 'Jollof with Chicken',
      description: 'Party jollof, grilled chicken and shito',
      price: 35,
      category: 'Rice',
      portionsLeft: 12,
    ),
    Meal(
      id: 'm2',
      vendorId: 'v1',
      name: 'Waakye Special',
      description: 'Waakye, gari, spaghetti, egg and wele',
      price: 30,
      category: 'Rice',
      portionsLeft: 8,
    ),
    Meal(
      id: 'm3',
      vendorId: 'v2',
      name: 'Banku and Tilapia',
      description: 'Hot banku, grilled tilapia and pepper',
      price: 55,
      category: 'Local',
      portionsLeft: 0,
    ),
    Meal(
      id: 'm4',
      vendorId: 'v2',
      name: 'Kelewele',
      description: 'Spicy fried plantain with groundnuts',
      price: 15,
      category: 'Snacks',
      portionsLeft: 20,
    ),
  ];

  @override
  Future<Result<List<Meal>>> fetchMeals() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return const Success(_meals);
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
