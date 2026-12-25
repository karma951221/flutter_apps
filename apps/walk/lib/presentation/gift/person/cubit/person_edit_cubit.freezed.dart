// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'person_edit_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PersonEditState {

 Loadable<Person?> get initial; Relation get relation; bool get isSaving; Person? get phoneOwner;
/// Create a copy of PersonEditState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonEditStateCopyWith<PersonEditState> get copyWith => _$PersonEditStateCopyWithImpl<PersonEditState>(this as PersonEditState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonEditState&&(identical(other.initial, initial) || other.initial == initial)&&(identical(other.relation, relation) || other.relation == relation)&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving)&&(identical(other.phoneOwner, phoneOwner) || other.phoneOwner == phoneOwner));
}


@override
int get hashCode => Object.hash(runtimeType,initial,relation,isSaving,phoneOwner);

@override
String toString() {
  return 'PersonEditState(initial: $initial, relation: $relation, isSaving: $isSaving, phoneOwner: $phoneOwner)';
}


}

/// @nodoc
abstract mixin class $PersonEditStateCopyWith<$Res>  {
  factory $PersonEditStateCopyWith(PersonEditState value, $Res Function(PersonEditState) _then) = _$PersonEditStateCopyWithImpl;
@useResult
$Res call({
 Loadable<Person?> initial, Relation relation, bool isSaving, Person? phoneOwner
});




}
/// @nodoc
class _$PersonEditStateCopyWithImpl<$Res>
    implements $PersonEditStateCopyWith<$Res> {
  _$PersonEditStateCopyWithImpl(this._self, this._then);

  final PersonEditState _self;
  final $Res Function(PersonEditState) _then;

/// Create a copy of PersonEditState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? initial = null,Object? relation = null,Object? isSaving = null,Object? phoneOwner = freezed,}) {
  return _then(PersonEditState(
initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as Loadable<Person?>,relation: null == relation ? _self.relation : relation // ignore: cast_nullable_to_non_nullable
as Relation,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,phoneOwner: freezed == phoneOwner ? _self.phoneOwner : phoneOwner // ignore: cast_nullable_to_non_nullable
as Person?,
  ));
}

}


/// Adds pattern-matching-related methods to [PersonEditState].
extension PersonEditStatePatterns on PersonEditState {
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
