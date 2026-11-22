// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'modak_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ModakEvent {

 String get id; String get groupId; String get title; String? get description; DateTime get startsAt; String get place; int? get capacity; int get attendeeCount; bool get attendingByMe; String? get hostId; String? get hostNickname; bool get isCanceled;
/// Create a copy of ModakEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModakEventCopyWith<ModakEvent> get copyWith => _$ModakEventCopyWithImpl<ModakEvent>(this as ModakEvent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModakEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.place, place) || other.place == place)&&(identical(other.capacity, capacity) || other.capacity == capacity)&&(identical(other.attendeeCount, attendeeCount) || other.attendeeCount == attendeeCount)&&(identical(other.attendingByMe, attendingByMe) || other.attendingByMe == attendingByMe)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.hostNickname, hostNickname) || other.hostNickname == hostNickname)&&(identical(other.isCanceled, isCanceled) || other.isCanceled == isCanceled));
}


@override
int get hashCode => Object.hash(runtimeType,id,groupId,title,description,startsAt,place,capacity,attendeeCount,attendingByMe,hostId,hostNickname,isCanceled);

@override
String toString() {
  return 'ModakEvent(id: $id, groupId: $groupId, title: $title, description: $description, startsAt: $startsAt, place: $place, capacity: $capacity, attendeeCount: $attendeeCount, attendingByMe: $attendingByMe, hostId: $hostId, hostNickname: $hostNickname, isCanceled: $isCanceled)';
}


}

/// @nodoc
abstract mixin class $ModakEventCopyWith<$Res>  {
  factory $ModakEventCopyWith(ModakEvent value, $Res Function(ModakEvent) _then) = _$ModakEventCopyWithImpl;
@useResult
$Res call({
 String id, String groupId, String title, String? description, DateTime startsAt, String place, int? capacity, int attendeeCount, bool attendingByMe, String? hostId, String? hostNickname, bool isCanceled
});




}
/// @nodoc
class _$ModakEventCopyWithImpl<$Res>
    implements $ModakEventCopyWith<$Res> {
  _$ModakEventCopyWithImpl(this._self, this._then);

  final ModakEvent _self;
  final $Res Function(ModakEvent) _then;

/// Create a copy of ModakEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? groupId = null,Object? title = null,Object? description = freezed,Object? startsAt = null,Object? place = null,Object? capacity = freezed,Object? attendeeCount = null,Object? attendingByMe = null,Object? hostId = freezed,Object? hostNickname = freezed,Object? isCanceled = null,}) {
  return _then(ModakEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as String,capacity: freezed == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int?,attendeeCount: null == attendeeCount ? _self.attendeeCount : attendeeCount // ignore: cast_nullable_to_non_nullable
as int,attendingByMe: null == attendingByMe ? _self.attendingByMe : attendingByMe // ignore: cast_nullable_to_non_nullable
as bool,hostId: freezed == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String?,hostNickname: freezed == hostNickname ? _self.hostNickname : hostNickname // ignore: cast_nullable_to_non_nullable
as String?,isCanceled: null == isCanceled ? _self.isCanceled : isCanceled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ModakEvent].
extension ModakEventPatterns on ModakEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({required TResult orElse(),}){
final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(){
final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(){
final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({required TResult orElse(),}) {final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
  return null;

}
}

}

// dart format on
