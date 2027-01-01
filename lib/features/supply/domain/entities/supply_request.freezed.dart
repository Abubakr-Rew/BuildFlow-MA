// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'supply_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SupplyRequest {

 String get id;/// «№12», counted per company.
 int get number; String get projectId; String get projectName; String get authorId; String get authorName; SupplyStatus get status; List<SupplyItem> get items; List<SupplyEvent> get events; DateTime get createdAt; DateTime get updatedAt; String get note;/// The calendar day the materials are needed by.
 DateTime? get neededBy;/// The sum of the supplier's prices.
 double? get totalAmount; SupplyPayment? get paymentMethod;/// What the purchase cost in the end.
 double? get spentAmount;
/// Create a copy of SupplyRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupplyRequestCopyWith<SupplyRequest> get copyWith => _$SupplyRequestCopyWithImpl<SupplyRequest>(this as SupplyRequest, _$identity);

  /// Serializes this SupplyRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SupplyRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupplyRequest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.projectId, _this.projectId) || other.projectId == _this.projectId)&&(identical(other.projectName, _this.projectName) || other.projectName == _this.projectName)&&(identical(other.authorId, _this.authorId) || other.authorId == _this.authorId)&&(identical(other.authorName, _this.authorName) || other.authorName == _this.authorName)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.items, _this.items)&&const DeepCollectionEquality().equals(other.events, _this.events)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.neededBy, _this.neededBy) || other.neededBy == _this.neededBy)&&(identical(other.totalAmount, _this.totalAmount) || other.totalAmount == _this.totalAmount)&&(identical(other.paymentMethod, _this.paymentMethod) || other.paymentMethod == _this.paymentMethod)&&(identical(other.spentAmount, _this.spentAmount) || other.spentAmount == _this.spentAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SupplyRequest;
  return Object.hash(runtimeType,_this.id,_this.number,_this.projectId,_this.projectName,_this.authorId,_this.authorName,_this.status,const DeepCollectionEquality().hash(_this.items),const DeepCollectionEquality().hash(_this.events),_this.createdAt,_this.updatedAt,_this.note,_this.neededBy,_this.totalAmount,_this.paymentMethod,_this.spentAmount);
}

@override
String toString() {
  final _this = this as SupplyRequest;
  return 'SupplyRequest(id: ${_this.id}, number: ${_this.number}, projectId: ${_this.projectId}, projectName: ${_this.projectName}, authorId: ${_this.authorId}, authorName: ${_this.authorName}, status: ${_this.status}, items: ${_this.items}, events: ${_this.events}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, note: ${_this.note}, neededBy: ${_this.neededBy}, totalAmount: ${_this.totalAmount}, paymentMethod: ${_this.paymentMethod}, spentAmount: ${_this.spentAmount})';
}


}

/// @nodoc
abstract mixin class $SupplyRequestCopyWith<$Res>  {
  factory $SupplyRequestCopyWith(SupplyRequest value, $Res Function(SupplyRequest) _then) = _$SupplyRequestCopyWithImpl;
@useResult
$Res call({
 String id, int number, String projectId, String projectName, String authorId, String authorName, SupplyStatus status, List<SupplyItem> items, List<SupplyEvent> events, DateTime createdAt, DateTime updatedAt, String note, DateTime? neededBy, double? totalAmount, SupplyPayment? paymentMethod, double? spentAmount
});




}
/// @nodoc
class _$SupplyRequestCopyWithImpl<$Res>
    implements $SupplyRequestCopyWith<$Res> {
  _$SupplyRequestCopyWithImpl(this._self, this._then);

  final SupplyRequest _self;
  final $Res Function(SupplyRequest) _then;

/// Create a copy of SupplyRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? projectId = null,Object? projectName = null,Object? authorId = null,Object? authorName = null,Object? status = null,Object? items = null,Object? events = null,Object? createdAt = null,Object? updatedAt = null,Object? note = null,Object? neededBy = freezed,Object? totalAmount = freezed,Object? paymentMethod = freezed,Object? spentAmount = freezed,}) {
  return _then(SupplyRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as String,projectName: null == projectName ? _self.projectName : projectName // ignore: cast_nullable_to_non_nullable
as String,authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SupplyStatus,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<SupplyItem>,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<SupplyEvent>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,neededBy: freezed == neededBy ? _self.neededBy : neededBy // ignore: cast_nullable_to_non_nullable
as DateTime?,totalAmount: freezed == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as double?,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as SupplyPayment?,spentAmount: freezed == spentAmount ? _self.spentAmount : spentAmount // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [SupplyRequest].
extension SupplyRequestPatterns on SupplyRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SupplyRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SupplyRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SupplyRequest value)  $default,){
final _that = this;
switch (_that) {
case _SupplyRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SupplyRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SupplyRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int number,  String projectId,  String projectName,  String authorId,  String authorName,  SupplyStatus status,  List<SupplyItem> items,  List<SupplyEvent> events,  DateTime createdAt,  DateTime updatedAt,  String note,  DateTime? neededBy,  double? totalAmount,  SupplyPayment? paymentMethod,  double? spentAmount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SupplyRequest() when $default != null:
return $default(_that.id,_that.number,_that.projectId,_that.projectName,_that.authorId,_that.authorName,_that.status,_that.items,_that.events,_that.createdAt,_that.updatedAt,_that.note,_that.neededBy,_that.totalAmount,_that.paymentMethod,_that.spentAmount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int number,  String projectId,  String projectName,  String authorId,  String authorName,  SupplyStatus status,  List<SupplyItem> items,  List<SupplyEvent> events,  DateTime createdAt,  DateTime updatedAt,  String note,  DateTime? neededBy,  double? totalAmount,  SupplyPayment? paymentMethod,  double? spentAmount)  $default,) {final _that = this;
switch (_that) {
case _SupplyRequest():
return $default(_that.id,_that.number,_that.projectId,_that.projectName,_that.authorId,_that.authorName,_that.status,_that.items,_that.events,_that.createdAt,_that.updatedAt,_that.note,_that.neededBy,_that.totalAmount,_that.paymentMethod,_that.spentAmount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int number,  String projectId,  String projectName,  String authorId,  String authorName,  SupplyStatus status,  List<SupplyItem> items,  List<SupplyEvent> events,  DateTime createdAt,  DateTime updatedAt,  String note,  DateTime? neededBy,  double? totalAmount,  SupplyPayment? paymentMethod,  double? spentAmount)?  $default,) {final _that = this;
switch (_that) {
case _SupplyRequest() when $default != null:
return $default(_that.id,_that.number,_that.projectId,_that.projectName,_that.authorId,_that.authorName,_that.status,_that.items,_that.events,_that.createdAt,_that.updatedAt,_that.note,_that.neededBy,_that.totalAmount,_that.paymentMethod,_that.spentAmount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SupplyRequest extends SupplyRequest {
  const _SupplyRequest({required this.id, required this.number, required this.projectId, required this.projectName, required this.authorId, required this.authorName, required this.status, required  List<SupplyItem> items, required  List<SupplyEvent> events, required this.createdAt, required this.updatedAt, this.note = '', this.neededBy, this.totalAmount, this.paymentMethod, this.spentAmount}): _items = items,_events = events,super._();
  factory _SupplyRequest.fromJson(Map<String, dynamic> json) => _$SupplyRequestFromJson(json);

@override final  String id;
/// «№12», counted per company.
@override final  int number;
@override final  String projectId;
@override final  String projectName;
@override final  String authorId;
@override final  String authorName;
@override final  SupplyStatus status;
 final  List<SupplyItem> _items;
@override List<SupplyItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  List<SupplyEvent> _events;
@override List<SupplyEvent> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}

@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override@JsonKey() final  String note;
/// The calendar day the materials are needed by.
@override final  DateTime? neededBy;
/// The sum of the supplier's prices.
@override final  double? totalAmount;
@override final  SupplyPayment? paymentMethod;
/// What the purchase cost in the end.
@override final  double? spentAmount;

/// Create a copy of SupplyRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SupplyRequestCopyWith<_SupplyRequest> get copyWith => __$SupplyRequestCopyWithImpl<_SupplyRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SupplyRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SupplyRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.projectName, projectName) || other.projectName == projectName)&&(identical(other.authorId, authorId) || other.authorId == authorId)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.items, _items)&&const DeepCollectionEquality().equals(other.events, _events)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.note, note) || other.note == note)&&(identical(other.neededBy, neededBy) || other.neededBy == neededBy)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.spentAmount, spentAmount) || other.spentAmount == spentAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,number,projectId,projectName,authorId,authorName,status,const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_events),createdAt,updatedAt,note,neededBy,totalAmount,paymentMethod,spentAmount);
}

@override
String toString() {
    return 'SupplyRequest(id: $id, number: $number, projectId: $projectId, projectName: $projectName, authorId: $authorId, authorName: $authorName, status: $status, items: $items, events: $events, createdAt: $createdAt, updatedAt: $updatedAt, note: $note, neededBy: $neededBy, totalAmount: $totalAmount, paymentMethod: $paymentMethod, spentAmount: $spentAmount)';
}


}

/// @nodoc
abstract mixin class _$SupplyRequestCopyWith<$Res> implements $SupplyRequestCopyWith<$Res> {
  factory _$SupplyRequestCopyWith(_SupplyRequest value, $Res Function(_SupplyRequest) _then) = __$SupplyRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, int number, String projectId, String projectName, String authorId, String authorName, SupplyStatus status, List<SupplyItem> items, List<SupplyEvent> events, DateTime createdAt, DateTime updatedAt, String note, DateTime? neededBy, double? totalAmount, SupplyPayment? paymentMethod, double? spentAmount
});




}
/// @nodoc
class __$SupplyRequestCopyWithImpl<$Res>
    implements _$SupplyRequestCopyWith<$Res> {
  __$SupplyRequestCopyWithImpl(this._self, this._then);

  final _SupplyRequest _self;
  final $Res Function(_SupplyRequest) _then;

/// Create a copy of SupplyRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? projectId = null,Object? projectName = null,Object? authorId = null,Object? authorName = null,Object? status = null,Object? items = null,Object? events = null,Object? createdAt = null,Object? updatedAt = null,Object? note = null,Object? neededBy = freezed,Object? totalAmount = freezed,Object? paymentMethod = freezed,Object? spentAmount = freezed,}) {
  return _then(_SupplyRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as String,projectName: null == projectName ? _self.projectName : projectName // ignore: cast_nullable_to_non_nullable
as String,authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SupplyStatus,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<SupplyItem>,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<SupplyEvent>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,neededBy: freezed == neededBy ? _self.neededBy : neededBy // ignore: cast_nullable_to_non_nullable
as DateTime?,totalAmount: freezed == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as double?,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as SupplyPayment?,spentAmount: freezed == spentAmount ? _self.spentAmount : spentAmount // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
