import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../data/firestore_menu_repository.dart';
import '../domain/meal.dart';
import '../domain/menu_repository.dart';

final menuRepositoryProvider = Provider<MenuRepository>(
  (ref) => FirestoreMenuRepository(FirebaseFirestore.instance),
);

final mealsProvider = FutureProvider<List<Meal>>((ref) async {
  final result = await ref.watch(menuRepositoryProvider).fetchMeals();
  return switch (result) {
    Success(:final value) => value,
    Failure(:final error) => throw error,
  };
});

final mealByIdProvider = FutureProvider.family<Meal?, (String, String)>(
  (ref, ids) async {
    final (vendorId, mealId) = ids;
    final result =
        await ref.watch(menuRepositoryProvider).fetchMeal(vendorId, mealId);
    return switch (result) {
      Success(:final value) => value,
      Failure(:final error) => throw error,
    };
  },
);
