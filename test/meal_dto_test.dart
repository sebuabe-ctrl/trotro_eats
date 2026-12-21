import 'package:flutter_test/flutter_test.dart';
import 'package:trotro_eats/features/menu/data/meal_dto.dart';

void main() {
  test('MealDto reads snake_case JSON and fills defaults', () {
    final meal = MealDto.fromJson({
      'id': 'm5',
      'vendor_id': 'v3',
      'name': 'Fried Rice and Chicken',
      'price': 40,
      'category': 'Rice',
      'portions_left': 5,
    }).toDomain();

    expect(meal.vendorId, 'v3');
    expect(meal.price, 40.0);
    expect(meal.description, '');
    expect(meal.isSoldOut, isFalse);
  });

  test('a meal with no portions is sold out', () {
    final meal = MealDto.fromJson({
      'id': 'm3',
      'vendor_id': 'v2',
      'name': 'Banku and Tilapia',
      'price': 55,
      'portions_left': 0,
    }).toDomain();

    expect(meal.isSoldOut, isTrue);
  });
}
