import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/meal.dart';

part 'meal_dto.freezed.dart';
part 'meal_dto.g.dart';

@freezed
abstract class MealDto with _$MealDto {
  const MealDto._();

  const factory MealDto({
    required String id,
    @JsonKey(name: 'vendor_id') required String vendorId,
    required String name,
    @Default('') String description,
    required double price,
    @Default('Other') String category,
    @JsonKey(name: 'portions_left') @Default(0) int portionsLeft,
    @JsonKey(name: 'image_url') String? imageUrl,
  }) = _MealDto;

  factory MealDto.fromJson(Map<String, dynamic> json) =>
      _$MealDtoFromJson(json);

  Meal toDomain() => Meal(
        id: id,
        vendorId: vendorId,
        name: name,
        description: description,
        price: price,
        category: category,
        portionsLeft: portionsLeft,
        imageUrl: imageUrl,
      );
}
