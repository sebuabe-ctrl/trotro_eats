import '../../../core/result.dart';
import 'meal.dart';

class MealPage {
  const MealPage({required this.meals, this.cursor, this.hasMore = false});

  final List<Meal> meals;
  final Object? cursor;
  final bool hasMore;
}

abstract class MenuRepository {
  Future<Result<List<Meal>>> fetchMeals();

  Future<Result<MealPage>> fetchPage({
    String? category,
    String search = '',
    Object? cursor,
    int pageSize = 10,
  });

  Future<Result<Meal?>> fetchMeal(String vendorId, String mealId);
}
