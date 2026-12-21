// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MealDto _$MealDtoFromJson(Map<String, dynamic> json) => _MealDto(
  id: json['id'] as String,
  vendorId: json['vendor_id'] as String,
  name: json['name'] as String,
  description: json['description'] as String? ?? '',
  price: (json['price'] as num).toDouble(),
  category: json['category'] as String? ?? 'Other',
  portionsLeft: (json['portions_left'] as num?)?.toInt() ?? 0,
  imageUrl: json['image_url'] as String?,
);

Map<String, dynamic> _$MealDtoToJson(_MealDto instance) => <String, dynamic>{
  'id': instance.id,
  'vendor_id': instance.vendorId,
  'name': instance.name,
  'description': instance.description,
  'price': instance.price,
  'category': instance.category,
  'portions_left': instance.portionsLeft,
  'image_url': instance.imageUrl,
};
