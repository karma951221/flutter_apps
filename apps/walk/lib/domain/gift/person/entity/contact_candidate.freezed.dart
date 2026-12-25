// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'contact_candidate.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ContactCandidate {

 String get contactId; String get name; String? get phone; String? get registeredPersonId; String? get sameNamePersonId;
/// Create a copy of ContactCandidate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactCandidateCopyWith<ContactCandidate> get copyWith => _$ContactCandidateCopyWithImpl<ContactCandidate>(this as ContactCandidate, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactCandidate&&(identical(other.contactId, contactId) || other.contactId == contactId)&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.registeredPersonId, registeredPersonId) || other.registeredPersonId == registeredPersonId)&&(identical(other.sameNamePersonId, sameNamePersonId) || other.sameNamePersonId == sameNamePersonId));
}


@override
int get hashCode => Object.hash(runtimeType,contactId,name,phone,registeredPersonId,sameNamePersonId);

@override
String toString() {
  return 'ContactCandidate(contactId: $contactId, name: $name, phone: $phone, registeredPersonId: $registeredPersonId, sameNamePersonId: $sameNamePersonId)';
}


}

/// @nodoc
abstract mixin class $ContactCandidateCopyWith<$Res>  {
  factory $ContactCandidateCopyWith(ContactCandidate value, $Res Function(ContactCandidate) _then) = _$ContactCandidateCopyWithImpl;
@useResult
$Res call({
 String contactId, String name, String? phone, String? registeredPersonId, String? sameNamePersonId
});




}
/// @nodoc
class _$ContactCandidateCopyWithImpl<$Res>
    implements $ContactCandidateCopyWith<$Res> {
  _$ContactCandidateCopyWithImpl(this._self, this._then);

  final ContactCandidate _self;
  final $Res Function(ContactCandidate) _then;

/// Create a copy of ContactCandidate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? contactId = null,Object? name = null,Object? phone = freezed,Object? registeredPersonId = freezed,Object? sameNamePersonId = freezed,}) {
  return _then(ContactCandidate(
contactId: null == contactId ? _self.contactId : contactId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,registeredPersonId: freezed == registeredPersonId ? _self.registeredPersonId : registeredPersonId // ignore: cast_nullable_to_non_nullable
as String?,sameNamePersonId: freezed == sameNamePersonId ? _self.sameNamePersonId : sameNamePersonId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ContactCandidate].
extension ContactCandidatePatterns on ContactCandidate {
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
