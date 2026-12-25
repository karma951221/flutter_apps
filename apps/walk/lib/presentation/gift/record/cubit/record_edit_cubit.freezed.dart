// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'record_edit_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RecordEditState {

 Loadable<GiftRecord?> get initial; Note? get idea; List<RecordType> get types; Direction get direction; Person? get person; String get typeId; CalendarDate get occurredOn; bool get isSaving; int get savedCount;
/// Create a copy of RecordEditState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecordEditStateCopyWith<RecordEditState> get copyWith => _$RecordEditStateCopyWithImpl<RecordEditState>(this as RecordEditState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecordEditState&&(identical(other.initial, initial) || other.initial == initial)&&(identical(other.idea, idea) || other.idea == idea)&&const DeepCollectionEquality().equals(other.types, types)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.person, person) || other.person == person)&&(identical(other.typeId, typeId) || other.typeId == typeId)&&(identical(other.occurredOn, occurredOn) || other.occurredOn == occurredOn)&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving)&&(identical(other.savedCount, savedCount) || other.savedCount == savedCount));
}


@override
int get hashCode => Object.hash(runtimeType,initial,idea,const DeepCollectionEquality().hash(types),direction,person,typeId,occurredOn,isSaving,savedCount);

@override
String toString() {
  return 'RecordEditState(initial: $initial, idea: $idea, types: $types, direction: $direction, person: $person, typeId: $typeId, occurredOn: $occurredOn, isSaving: $isSaving, savedCount: $savedCount)';
}


}

/// @nodoc
abstract mixin class $RecordEditStateCopyWith<$Res>  {
  factory $RecordEditStateCopyWith(RecordEditState value, $Res Function(RecordEditState) _then) = _$RecordEditStateCopyWithImpl;
@useResult
$Res call({
 Loadable<GiftRecord?> initial, Note? idea, List<RecordType> types, Direction direction, Person? person, String typeId, CalendarDate occurredOn, bool isSaving, int savedCount
});




}
/// @nodoc
class _$RecordEditStateCopyWithImpl<$Res>
    implements $RecordEditStateCopyWith<$Res> {
  _$RecordEditStateCopyWithImpl(this._self, this._then);

  final RecordEditState _self;
  final $Res Function(RecordEditState) _then;

/// Create a copy of RecordEditState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? initial = null,Object? idea = freezed,Object? types = null,Object? direction = null,Object? person = freezed,Object? typeId = null,Object? occurredOn = null,Object? isSaving = null,Object? savedCount = null,}) {
  return _then(RecordEditState(
initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as Loadable<GiftRecord?>,idea: freezed == idea ? _self.idea : idea // ignore: cast_nullable_to_non_nullable
as Note?,types: null == types ? _self.types : types // ignore: cast_nullable_to_non_nullable
as List<RecordType>,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as Direction,person: freezed == person ? _self.person : person // ignore: cast_nullable_to_non_nullable
as Person?,typeId: null == typeId ? _self.typeId : typeId // ignore: cast_nullable_to_non_nullable
as String,occurredOn: null == occurredOn ? _self.occurredOn : occurredOn // ignore: cast_nullable_to_non_nullable
as CalendarDate,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,savedCount: null == savedCount ? _self.savedCount : savedCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RecordEditState].
extension RecordEditStatePatterns on RecordEditState {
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
