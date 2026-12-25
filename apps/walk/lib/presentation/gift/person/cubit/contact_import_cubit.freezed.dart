// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'contact_import_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ContactImportState {

 PermissionStatus? get permission; Loadable<List<ContactCandidate>> get contacts; String get query; List<ContactCandidate> get selected; bool get isSaving;
/// Create a copy of ContactImportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactImportStateCopyWith<ContactImportState> get copyWith => _$ContactImportStateCopyWithImpl<ContactImportState>(this as ContactImportState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactImportState&&(identical(other.permission, permission) || other.permission == permission)&&(identical(other.contacts, contacts) || other.contacts == contacts)&&(identical(other.query, query) || other.query == query)&&const DeepCollectionEquality().equals(other.selected, selected)&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving));
}


@override
int get hashCode => Object.hash(runtimeType,permission,contacts,query,const DeepCollectionEquality().hash(selected),isSaving);

@override
String toString() {
  return 'ContactImportState(permission: $permission, contacts: $contacts, query: $query, selected: $selected, isSaving: $isSaving)';
}


}

/// @nodoc
abstract mixin class $ContactImportStateCopyWith<$Res>  {
  factory $ContactImportStateCopyWith(ContactImportState value, $Res Function(ContactImportState) _then) = _$ContactImportStateCopyWithImpl;
@useResult
$Res call({
 PermissionStatus? permission, Loadable<List<ContactCandidate>> contacts, String query, List<ContactCandidate> selected, bool isSaving
});




}
/// @nodoc
class _$ContactImportStateCopyWithImpl<$Res>
    implements $ContactImportStateCopyWith<$Res> {
  _$ContactImportStateCopyWithImpl(this._self, this._then);

  final ContactImportState _self;
  final $Res Function(ContactImportState) _then;

/// Create a copy of ContactImportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? permission = freezed,Object? contacts = null,Object? query = null,Object? selected = null,Object? isSaving = null,}) {
  return _then(ContactImportState(
permission: freezed == permission ? _self.permission : permission // ignore: cast_nullable_to_non_nullable
as PermissionStatus?,contacts: null == contacts ? _self.contacts : contacts // ignore: cast_nullable_to_non_nullable
as Loadable<List<ContactCandidate>>,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as List<ContactCandidate>,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ContactImportState].
extension ContactImportStatePatterns on ContactImportState {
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
