import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/services.dart';

import '../../../core/result.dart';
import '../domain/meal.dart';
import '../domain/menu_repository.dart';
import 'meal_dto.dart';

List<Meal> parseMeals(String text) {
  final list = jsonDecode(text) as List<dynamic>;
  return [
    for (final item in list)
      MealDto.fromJson(item as Map<String, dynamic>).toDomain(),
  ];
}

class JsonMenuRepository implements MenuRepository {
  @override
  Future<Result<List<Meal>>> fetchMeals() async {
    try {
      final text = await rootBundle.loadString('assets/data/menu.json');
      final meals = await Isolate.run(() => parseMeals(text));
      return Success(meals);
    } on FormatException {
      return const Failure(AppException('The menu data is damaged.'));
    } catch (e) {
      return Failure(AppException('Could not load the menu: $e'));
    }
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
