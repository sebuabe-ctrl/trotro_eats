// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meal_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MealDto {

 String get id;@JsonKey(name: 'vendor_id') String get vendorId; String get name; String get description; double get price; String get category;@JsonKey(name: 'portions_left') int get portionsLeft;@JsonKey(name: 'image_url') String? get imageUrl;
/// Create a copy of MealDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealDtoCopyWith<MealDto> get copyWith => _$MealDtoCopyWithImpl<MealDto>(this as MealDto, _$identity);

  /// Serializes this MealDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MealDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.vendorId, _this.vendorId) || other.vendorId == _this.vendorId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.portionsLeft, _this.portionsLeft) || other.portionsLeft == _this.portionsLeft)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MealDto;
  return Object.hash(runtimeType,_this.id,_this.vendorId,_this.name,_this.description,_this.price,_this.category,_this.portionsLeft,_this.imageUrl);
}

@override
String toString() {
  final _this = this as MealDto;
  return 'MealDto(id: ${_this.id}, vendorId: ${_this.vendorId}, name: ${_this.name}, description: ${_this.description}, price: ${_this.price}, category: ${_this.category}, portionsLeft: ${_this.portionsLeft}, imageUrl: ${_this.imageUrl})';
}


}

/// @nodoc
abstract mixin class $MealDtoCopyWith<$Res>  {
  factory $MealDtoCopyWith(MealDto value, $Res Function(MealDto) _then) = _$MealDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'vendor_id') String vendorId, String name, String description, double price, String category,@JsonKey(name: 'portions_left') int portionsLeft,@JsonKey(name: 'image_url') String? imageUrl
});




}
/// @nodoc
class _$MealDtoCopyWithImpl<$Res>
    implements $MealDtoCopyWith<$Res> {
  _$MealDtoCopyWithImpl(this._self, this._then);

  final MealDto _self;
  final $Res Function(MealDto) _then;

/// Create a copy of MealDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? vendorId = null,Object? name = null,Object? description = null,Object? price = null,Object? category = null,Object? portionsLeft = null,Object? imageUrl = freezed,}) {
  return _then(MealDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,vendorId: null == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,portionsLeft: null == portionsLeft ? _self.portionsLeft : portionsLeft // ignore: cast_nullable_to_non_nullable
as int,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MealDto].
extension MealDtoPatterns on MealDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealDto value)  $default,){
final _that = this;
switch (_that) {
case _MealDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealDto value)?  $default,){
final _that = this;
switch (_that) {
case _MealDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'vendor_id')  String vendorId,  String name,  String description,  double price,  String category, @JsonKey(name: 'portions_left')  int portionsLeft, @JsonKey(name: 'image_url')  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealDto() when $default != null:
return $default(_that.id,_that.vendorId,_that.name,_that.description,_that.price,_that.category,_that.portionsLeft,_that.imageUrl);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'vendor_id')  String vendorId,  String name,  String description,  double price,  String category, @JsonKey(name: 'portions_left')  int portionsLeft, @JsonKey(name: 'image_url')  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _MealDto():
return $default(_that.id,_that.vendorId,_that.name,_that.description,_that.price,_that.category,_that.portionsLeft,_that.imageUrl);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'vendor_id')  String vendorId,  String name,  String description,  double price,  String category, @JsonKey(name: 'portions_left')  int portionsLeft, @JsonKey(name: 'image_url')  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _MealDto() when $default != null:
return $default(_that.id,_that.vendorId,_that.name,_that.description,_that.price,_that.category,_that.portionsLeft,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealDto extends MealDto {
  const _MealDto({required this.id, @JsonKey(name: 'vendor_id') required this.vendorId, required this.name, this.description = '', required this.price, this.category = 'Other', @JsonKey(name: 'portions_left') this.portionsLeft = 0, @JsonKey(name: 'image_url') this.imageUrl}): super._();
  factory _MealDto.fromJson(Map<String, dynamic> json) => _$MealDtoFromJson(json);

@override final  String id;
@override@JsonKey(name: 'vendor_id') final  String vendorId;
@override final  String name;
@override@JsonKey() final  String description;
@override final  double price;
@override@JsonKey() final  String category;
@override@JsonKey(name: 'portions_left') final  int portionsLeft;
@override@JsonKey(name: 'image_url') final  String? imageUrl;

/// Create a copy of MealDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealDtoCopyWith<_MealDto> get copyWith => __$MealDtoCopyWithImpl<_MealDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealDto&&(identical(other.id, id) || other.id == id)&&(identical(other.vendorId, vendorId) || other.vendorId == vendorId)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.price, price) || other.price == price)&&(identical(other.category, category) || other.category == category)&&(identical(other.portionsLeft, portionsLeft) || other.portionsLeft == portionsLeft)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,vendorId,name,description,price,category,portionsLeft,imageUrl);
}

@override
String toString() {
    return 'MealDto(id: $id, vendorId: $vendorId, name: $name, description: $description, price: $price, category: $category, portionsLeft: $portionsLeft, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$MealDtoCopyWith<$Res> implements $MealDtoCopyWith<$Res> {
  factory _$MealDtoCopyWith(_MealDto value, $Res Function(_MealDto) _then) = __$MealDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'vendor_id') String vendorId, String name, String description, double price, String category,@JsonKey(name: 'portions_left') int portionsLeft,@JsonKey(name: 'image_url') String? imageUrl
});




}
/// @nodoc
class __$MealDtoCopyWithImpl<$Res>
    implements _$MealDtoCopyWith<$Res> {
  __$MealDtoCopyWithImpl(this._self, this._then);

  final _MealDto _self;
  final $Res Function(_MealDto) _then;

/// Create a copy of MealDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? vendorId = null,Object? name = null,Object? description = null,Object? price = null,Object? category = null,Object? portionsLeft = null,Object? imageUrl = freezed,}) {
  return _then(_MealDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,vendorId: null == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,portionsLeft: null == portionsLeft ? _self.portionsLeft : portionsLeft // ignore: cast_nullable_to_non_nullable
as int,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
