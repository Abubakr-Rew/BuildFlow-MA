// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'supply_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SupplyItem {

 String get id; String get name; double get quantity; String get unit;/// Soms per [unit], once the supplier has set it.
 double? get price;/// How much has arrived so far, over all deliveries.
 double get receivedQuantity;
/// Create a copy of SupplyItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupplyItemCopyWith<SupplyItem> get copyWith => _$SupplyItemCopyWithImpl<SupplyItem>(this as SupplyItem, _$identity);

  /// Serializes this SupplyItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SupplyItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupplyItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.receivedQuantity, _this.receivedQuantity) || other.receivedQuantity == _this.receivedQuantity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SupplyItem;
  return Object.hash(runtimeType,_this.id,_this.name,_this.quantity,_this.unit,_this.price,_this.receivedQuantity);
}

@override
String toString() {
  final _this = this as SupplyItem;
  return 'SupplyItem(id: ${_this.id}, name: ${_this.name}, quantity: ${_this.quantity}, unit: ${_this.unit}, price: ${_this.price}, receivedQuantity: ${_this.receivedQuantity})';
}


}

/// @nodoc
abstract mixin class $SupplyItemCopyWith<$Res>  {
  factory $SupplyItemCopyWith(SupplyItem value, $Res Function(SupplyItem) _then) = _$SupplyItemCopyWithImpl;
@useResult
$Res call({
 String id, String name, double quantity, String unit, double? price, double receivedQuantity
});




}
/// @nodoc
class _$SupplyItemCopyWithImpl<$Res>
    implements $SupplyItemCopyWith<$Res> {
  _$SupplyItemCopyWithImpl(this._self, this._then);

  final SupplyItem _self;
  final $Res Function(SupplyItem) _then;

/// Create a copy of SupplyItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? quantity = null,Object? unit = null,Object? price = freezed,Object? receivedQuantity = null,}) {
  return _then(SupplyItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as double,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double?,receivedQuantity: null == receivedQuantity ? _self.receivedQuantity : receivedQuantity // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [SupplyItem].
extension SupplyItemPatterns on SupplyItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SupplyItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SupplyItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SupplyItem value)  $default,){
final _that = this;
switch (_that) {
case _SupplyItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SupplyItem value)?  $default,){
final _that = this;
switch (_that) {
case _SupplyItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  double quantity,  String unit,  double? price,  double receivedQuantity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SupplyItem() when $default != null:
return $default(_that.id,_that.name,_that.quantity,_that.unit,_that.price,_that.receivedQuantity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  double quantity,  String unit,  double? price,  double receivedQuantity)  $default,) {final _that = this;
switch (_that) {
case _SupplyItem():
return $default(_that.id,_that.name,_that.quantity,_that.unit,_that.price,_that.receivedQuantity);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  double quantity,  String unit,  double? price,  double receivedQuantity)?  $default,) {final _that = this;
switch (_that) {
case _SupplyItem() when $default != null:
return $default(_that.id,_that.name,_that.quantity,_that.unit,_that.price,_that.receivedQuantity);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SupplyItem extends SupplyItem {
  const _SupplyItem({required this.id, required this.name, required this.quantity, required this.unit, this.price, this.receivedQuantity = 0}): super._();
  factory _SupplyItem.fromJson(Map<String, dynamic> json) => _$SupplyItemFromJson(json);

@override final  String id;
@override final  String name;
@override final  double quantity;
@override final  String unit;
/// Soms per [unit], once the supplier has set it.
@override final  double? price;
/// How much has arrived so far, over all deliveries.
@override@JsonKey() final  double receivedQuantity;

/// Create a copy of SupplyItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SupplyItemCopyWith<_SupplyItem> get copyWith => __$SupplyItemCopyWithImpl<_SupplyItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SupplyItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SupplyItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.price, price) || other.price == price)&&(identical(other.receivedQuantity, receivedQuantity) || other.receivedQuantity == receivedQuantity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,quantity,unit,price,receivedQuantity);
}

@override
String toString() {
    return 'SupplyItem(id: $id, name: $name, quantity: $quantity, unit: $unit, price: $price, receivedQuantity: $receivedQuantity)';
}


}

/// @nodoc
abstract mixin class _$SupplyItemCopyWith<$Res> implements $SupplyItemCopyWith<$Res> {
  factory _$SupplyItemCopyWith(_SupplyItem value, $Res Function(_SupplyItem) _then) = __$SupplyItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, double quantity, String unit, double? price, double receivedQuantity
});




}
/// @nodoc
class __$SupplyItemCopyWithImpl<$Res>
    implements _$SupplyItemCopyWith<$Res> {
  __$SupplyItemCopyWithImpl(this._self, this._then);

  final _SupplyItem _self;
  final $Res Function(_SupplyItem) _then;

/// Create a copy of SupplyItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? quantity = null,Object? unit = null,Object? price = freezed,Object? receivedQuantity = null,}) {
  return _then(_SupplyItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as double,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double?,receivedQuantity: null == receivedQuantity ? _self.receivedQuantity : receivedQuantity // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
