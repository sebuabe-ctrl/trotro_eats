import 'package:freezed_annotation/freezed_annotation.dart';

part 'meal.freezed.dart';

@freezed
abstract class Meal with _$Meal {
  const Meal._();

  const factory Meal({
    required String id,
    required String vendorId,
    required String name,
    required String description,
    required double price,
    required String category,
    required int portionsLeft,
    String? imageUrl,
  }) = _Meal;

  bool get isSoldOut => portionsLeft <= 0;
}
