// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'person_ref_picker_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PersonRefPickerState {

 Loadable<List<Person>> get people; PermissionStatus? get permission; bool get isRefused; Loadable<List<ContactCandidate>> get contacts; String get query;
/// Create a copy of PersonRefPickerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonRefPickerStateCopyWith<PersonRefPickerState> get copyWith => _$PersonRefPickerStateCopyWithImpl<PersonRefPickerState>(this as PersonRefPickerState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonRefPickerState&&(identical(other.people, people) || other.people == people)&&(identical(other.permission, permission) || other.permission == permission)&&(identical(other.isRefused, isRefused) || other.isRefused == isRefused)&&(identical(other.contacts, contacts) || other.contacts == contacts)&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode => Object.hash(runtimeType,people,permission,isRefused,contacts,query);

@override
String toString() {
  return 'PersonRefPickerState(people: $people, permission: $permission, isRefused: $isRefused, contacts: $contacts, query: $query)';
}


}

/// @nodoc
abstract mixin class $PersonRefPickerStateCopyWith<$Res>  {
  factory $PersonRefPickerStateCopyWith(PersonRefPickerState value, $Res Function(PersonRefPickerState) _then) = _$PersonRefPickerStateCopyWithImpl;
@useResult
$Res call({
 Loadable<List<Person>> people, PermissionStatus? permission, bool isRefused, Loadable<List<ContactCandidate>> contacts, String query
});




}
/// @nodoc
class _$PersonRefPickerStateCopyWithImpl<$Res>
    implements $PersonRefPickerStateCopyWith<$Res> {
  _$PersonRefPickerStateCopyWithImpl(this._self, this._then);

  final PersonRefPickerState _self;
  final $Res Function(PersonRefPickerState) _then;

/// Create a copy of PersonRefPickerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? people = null,Object? permission = freezed,Object? isRefused = null,Object? contacts = null,Object? query = null,}) {
  return _then(PersonRefPickerState(
people: null == people ? _self.people : people // ignore: cast_nullable_to_non_nullable
as Loadable<List<Person>>,permission: freezed == permission ? _self.permission : permission // ignore: cast_nullable_to_non_nullable
as PermissionStatus?,isRefused: null == isRefused ? _self.isRefused : isRefused // ignore: cast_nullable_to_non_nullable
as bool,contacts: null == contacts ? _self.contacts : contacts // ignore: cast_nullable_to_non_nullable
as Loadable<List<ContactCandidate>>,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PersonRefPickerState].
extension PersonRefPickerStatePatterns on PersonRefPickerState {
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
