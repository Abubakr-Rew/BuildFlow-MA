// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'supply_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SupplyEvent {

 String get id; SupplyEventType get type; String get actorId; String get actorName; DateTime get createdAt; String get comment;/// The total that was set, approved, given or spent.
 double? get amount;/// Receipts of a purchase, photos of a delivery.
 List<SupplyPhoto> get photos;
/// Create a copy of SupplyEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupplyEventCopyWith<SupplyEvent> get copyWith => _$SupplyEventCopyWithImpl<SupplyEvent>(this as SupplyEvent, _$identity);

  /// Serializes this SupplyEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SupplyEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupplyEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.actorId, _this.actorId) || other.actorId == _this.actorId)&&(identical(other.actorName, _this.actorName) || other.actorName == _this.actorName)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.comment, _this.comment) || other.comment == _this.comment)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&const DeepCollectionEquality().equals(other.photos, _this.photos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SupplyEvent;
  return Object.hash(runtimeType,_this.id,_this.type,_this.actorId,_this.actorName,_this.createdAt,_this.comment,_this.amount,const DeepCollectionEquality().hash(_this.photos));
}

@override
String toString() {
  final _this = this as SupplyEvent;
  return 'SupplyEvent(id: ${_this.id}, type: ${_this.type}, actorId: ${_this.actorId}, actorName: ${_this.actorName}, createdAt: ${_this.createdAt}, comment: ${_this.comment}, amount: ${_this.amount}, photos: ${_this.photos})';
}


}

/// @nodoc
abstract mixin class $SupplyEventCopyWith<$Res>  {
  factory $SupplyEventCopyWith(SupplyEvent value, $Res Function(SupplyEvent) _then) = _$SupplyEventCopyWithImpl;
@useResult
$Res call({
 String id, SupplyEventType type, String actorId, String actorName, DateTime createdAt, String comment, double? amount, List<SupplyPhoto> photos
});




}
/// @nodoc
class _$SupplyEventCopyWithImpl<$Res>
    implements $SupplyEventCopyWith<$Res> {
  _$SupplyEventCopyWithImpl(this._self, this._then);

  final SupplyEvent _self;
  final $Res Function(SupplyEvent) _then;

/// Create a copy of SupplyEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? actorId = null,Object? actorName = null,Object? createdAt = null,Object? comment = null,Object? amount = freezed,Object? photos = null,}) {
  return _then(SupplyEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as SupplyEventType,actorId: null == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String,actorName: null == actorName ? _self.actorName : actorName // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,comment: null == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double?,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<SupplyPhoto>,
  ));
}

}


/// Adds pattern-matching-related methods to [SupplyEvent].
extension SupplyEventPatterns on SupplyEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SupplyEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SupplyEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SupplyEvent value)  $default,){
final _that = this;
switch (_that) {
case _SupplyEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SupplyEvent value)?  $default,){
final _that = this;
switch (_that) {
case _SupplyEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  SupplyEventType type,  String actorId,  String actorName,  DateTime createdAt,  String comment,  double? amount,  List<SupplyPhoto> photos)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SupplyEvent() when $default != null:
return $default(_that.id,_that.type,_that.actorId,_that.actorName,_that.createdAt,_that.comment,_that.amount,_that.photos);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  SupplyEventType type,  String actorId,  String actorName,  DateTime createdAt,  String comment,  double? amount,  List<SupplyPhoto> photos)  $default,) {final _that = this;
switch (_that) {
case _SupplyEvent():
return $default(_that.id,_that.type,_that.actorId,_that.actorName,_that.createdAt,_that.comment,_that.amount,_that.photos);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  SupplyEventType type,  String actorId,  String actorName,  DateTime createdAt,  String comment,  double? amount,  List<SupplyPhoto> photos)?  $default,) {final _that = this;
switch (_that) {
case _SupplyEvent() when $default != null:
return $default(_that.id,_that.type,_that.actorId,_that.actorName,_that.createdAt,_that.comment,_that.amount,_that.photos);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SupplyEvent implements SupplyEvent {
  const _SupplyEvent({required this.id, required this.type, required this.actorId, required this.actorName, required this.createdAt, this.comment = '', this.amount,  List<SupplyPhoto> photos = const []}): _photos = photos;
  factory _SupplyEvent.fromJson(Map<String, dynamic> json) => _$SupplyEventFromJson(json);

@override final  String id;
@override final  SupplyEventType type;
@override final  String actorId;
@override final  String actorName;
@override final  DateTime createdAt;
@override@JsonKey() final  String comment;
/// The total that was set, approved, given or spent.
@override final  double? amount;
/// Receipts of a purchase, photos of a delivery.
 final  List<SupplyPhoto> _photos;
/// Receipts of a purchase, photos of a delivery.
@override@JsonKey() List<SupplyPhoto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}


/// Create a copy of SupplyEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SupplyEventCopyWith<_SupplyEvent> get copyWith => __$SupplyEventCopyWithImpl<_SupplyEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SupplyEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SupplyEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.actorId, actorId) || other.actorId == actorId)&&(identical(other.actorName, actorName) || other.actorName == actorName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.amount, amount) || other.amount == amount)&&const DeepCollectionEquality().equals(other.photos, _photos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,actorId,actorName,createdAt,comment,amount,const DeepCollectionEquality().hash(_photos));
}

@override
String toString() {
    return 'SupplyEvent(id: $id, type: $type, actorId: $actorId, actorName: $actorName, createdAt: $createdAt, comment: $comment, amount: $amount, photos: $photos)';
}


}

/// @nodoc
abstract mixin class _$SupplyEventCopyWith<$Res> implements $SupplyEventCopyWith<$Res> {
  factory _$SupplyEventCopyWith(_SupplyEvent value, $Res Function(_SupplyEvent) _then) = __$SupplyEventCopyWithImpl;
@override @useResult
$Res call({
 String id, SupplyEventType type, String actorId, String actorName, DateTime createdAt, String comment, double? amount, List<SupplyPhoto> photos
});




}
/// @nodoc
class __$SupplyEventCopyWithImpl<$Res>
    implements _$SupplyEventCopyWith<$Res> {
  __$SupplyEventCopyWithImpl(this._self, this._then);

  final _SupplyEvent _self;
  final $Res Function(_SupplyEvent) _then;

/// Create a copy of SupplyEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? actorId = null,Object? actorName = null,Object? createdAt = null,Object? comment = null,Object? amount = freezed,Object? photos = null,}) {
  return _then(_SupplyEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as SupplyEventType,actorId: null == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String,actorName: null == actorName ? _self.actorName : actorName // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,comment: null == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double?,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<SupplyPhoto>,
  ));
}


}


/// @nodoc
mixin _$SupplyPhoto {

 String get id;/// `fake:`, a local path, or `storage:<bucket>/<path>` of the server.
@JsonKey(readValue: readStorageUrl) String get url;
/// Create a copy of SupplyPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupplyPhotoCopyWith<SupplyPhoto> get copyWith => _$SupplyPhotoCopyWithImpl<SupplyPhoto>(this as SupplyPhoto, _$identity);

  /// Serializes this SupplyPhoto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SupplyPhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupplyPhoto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.url, _this.url) || other.url == _this.url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SupplyPhoto;
  return Object.hash(runtimeType,_this.id,_this.url);
}

@override
String toString() {
  final _this = this as SupplyPhoto;
  return 'SupplyPhoto(id: ${_this.id}, url: ${_this.url})';
}


}

/// @nodoc
abstract mixin class $SupplyPhotoCopyWith<$Res>  {
  factory $SupplyPhotoCopyWith(SupplyPhoto value, $Res Function(SupplyPhoto) _then) = _$SupplyPhotoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(readValue: readStorageUrl) String url
});




}
/// @nodoc
class _$SupplyPhotoCopyWithImpl<$Res>
    implements $SupplyPhotoCopyWith<$Res> {
  _$SupplyPhotoCopyWithImpl(this._self, this._then);

  final SupplyPhoto _self;
  final $Res Function(SupplyPhoto) _then;

/// Create a copy of SupplyPhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? url = null,}) {
  return _then(SupplyPhoto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SupplyPhoto].
extension SupplyPhotoPatterns on SupplyPhoto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SupplyPhoto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SupplyPhoto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SupplyPhoto value)  $default,){
final _that = this;
switch (_that) {
case _SupplyPhoto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SupplyPhoto value)?  $default,){
final _that = this;
switch (_that) {
case _SupplyPhoto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(readValue: readStorageUrl)  String url)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SupplyPhoto() when $default != null:
return $default(_that.id,_that.url);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(readValue: readStorageUrl)  String url)  $default,) {final _that = this;
switch (_that) {
case _SupplyPhoto():
return $default(_that.id,_that.url);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(readValue: readStorageUrl)  String url)?  $default,) {final _that = this;
switch (_that) {
case _SupplyPhoto() when $default != null:
return $default(_that.id,_that.url);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SupplyPhoto implements SupplyPhoto {
  const _SupplyPhoto({required this.id, @JsonKey(readValue: readStorageUrl) required this.url});
  factory _SupplyPhoto.fromJson(Map<String, dynamic> json) => _$SupplyPhotoFromJson(json);

@override final  String id;
/// `fake:`, a local path, or `storage:<bucket>/<path>` of the server.
@override@JsonKey(readValue: readStorageUrl) final  String url;

/// Create a copy of SupplyPhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SupplyPhotoCopyWith<_SupplyPhoto> get copyWith => __$SupplyPhotoCopyWithImpl<_SupplyPhoto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SupplyPhotoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SupplyPhoto&&(identical(other.id, id) || other.id == id)&&(identical(other.url, url) || other.url == url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,url);
}

@override
String toString() {
    return 'SupplyPhoto(id: $id, url: $url)';
}


}

/// @nodoc
abstract mixin class _$SupplyPhotoCopyWith<$Res> implements $SupplyPhotoCopyWith<$Res> {
  factory _$SupplyPhotoCopyWith(_SupplyPhoto value, $Res Function(_SupplyPhoto) _then) = __$SupplyPhotoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(readValue: readStorageUrl) String url
});




}
/// @nodoc
class __$SupplyPhotoCopyWithImpl<$Res>
    implements _$SupplyPhotoCopyWith<$Res> {
  __$SupplyPhotoCopyWithImpl(this._self, this._then);

  final _SupplyPhoto _self;
  final $Res Function(_SupplyPhoto) _then;

/// Create a copy of SupplyPhoto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? url = null,}) {
  return _then(_SupplyPhoto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
