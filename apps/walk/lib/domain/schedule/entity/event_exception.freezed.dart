// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_exception.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventException {

 String get eventId; DateTime get occurrenceDay; bool get cancelled; EventContent? get overrideContent; DateTime get updatedAt;
/// Create a copy of EventException
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventExceptionCopyWith<EventException> get copyWith => _$EventExceptionCopyWithImpl<EventException>(this as EventException, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventException&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.occurrenceDay, occurrenceDay) || other.occurrenceDay == occurrenceDay)&&(identical(other.cancelled, cancelled) || other.cancelled == cancelled)&&(identical(other.overrideContent, overrideContent) || other.overrideContent == overrideContent)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode => Object.hash(runtimeType,eventId,occurrenceDay,cancelled,overrideContent,updatedAt);

@override
String toString() {
  return 'EventException(eventId: $eventId, occurrenceDay: $occurrenceDay, cancelled: $cancelled, overrideContent: $overrideContent, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $EventExceptionCopyWith<$Res>  {
  factory $EventExceptionCopyWith(EventException value, $Res Function(EventException) _then) = _$EventExceptionCopyWithImpl;
@useResult
$Res call({
 String eventId, DateTime occurrenceDay, bool cancelled, EventContent? overrideContent, DateTime updatedAt
});




}
/// @nodoc
class _$EventExceptionCopyWithImpl<$Res>
    implements $EventExceptionCopyWith<$Res> {
  _$EventExceptionCopyWithImpl(this._self, this._then);

  final EventException _self;
  final $Res Function(EventException) _then;

/// Create a copy of EventException
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eventId = null,Object? occurrenceDay = null,Object? cancelled = null,Object? overrideContent = freezed,Object? updatedAt = null,}) {
  return _then(EventException(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,occurrenceDay: null == occurrenceDay ? _self.occurrenceDay : occurrenceDay // ignore: cast_nullable_to_non_nullable
as DateTime,cancelled: null == cancelled ? _self.cancelled : cancelled // ignore: cast_nullable_to_non_nullable
as bool,overrideContent: freezed == overrideContent ? _self.overrideContent : overrideContent // ignore: cast_nullable_to_non_nullable
as EventContent?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [EventException].
extension EventExceptionPatterns on EventException {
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
