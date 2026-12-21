import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/result.dart';
import '../domain/meal.dart';
import '../domain/menu_repository.dart';
import 'meal_dto.dart';

class FirestoreMenuRepository implements MenuRepository {
  FirestoreMenuRepository(this._db);

  final FirebaseFirestore _db;

  Meal _toMeal(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = {...doc.data()!, 'id': doc.id};
    return MealDto.fromJson(_snakeCase(data)).toDomain();
  }

  // Firestore fields are camelCase; MealDto expects the snake_case
  // JSON from Chapter 3. This keeps one DTO for both sources.
  Map<String, dynamic> _snakeCase(Map<String, dynamic> d) => {
        ...d,
        'vendor_id': d['vendorId'],
        'portions_left': d['portionsLeft'],
        'image_url': d['imageUrl'],
      };

  @override
  Future<Result<List<Meal>>> fetchMeals() async {
    final page = await fetchPage(pageSize: 100);
    return switch (page) {
      Success(:final value) => Success(value.meals),
      Failure(:final error) => Failure(error),
    };
  }

  @override
  Future<Result<MealPage>> fetchPage({
    String? category,
    String search = '',
    Object? cursor,
    int pageSize = 10,
  }) async {
    try {
      Query<Map<String, dynamic>> q = _db.collectionGroup('meals');
      if (category != null) q = q.where('category', isEqualTo: category);
      final s = search.trim().toLowerCase();
      if (s.isNotEmpty) {
        q = q
            .where('nameLower', isGreaterThanOrEqualTo: s)
            .where('nameLower', isLessThan: '$s\uf8ff');
      }
      q = q.orderBy('nameLower').limit(pageSize);
      if (cursor is DocumentSnapshot) q = q.startAfterDocument(cursor);

      final snap = await q.get();
      return Success(
        MealPage(
          meals: snap.docs.map(_toMeal).toList(),
          cursor: snap.docs.isEmpty ? null : snap.docs.last,
          hasMore: snap.docs.length == pageSize,
        ),
      );
    } on FirebaseException catch (e) {
      return Failure(AppException(e.message ?? 'Could not load meals.'));
    }
  }

  @override
  Future<Result<Meal?>> fetchMeal(String vendorId, String mealId) async {
    try {
      final doc = await _db.doc('vendors/$vendorId/meals/$mealId').get();
      return Success(doc.exists ? _toMeal(doc) : null);
    } on FirebaseException catch (e) {
      return Failure(AppException(e.message ?? 'Could not load meal.'));
    }
  }
}
