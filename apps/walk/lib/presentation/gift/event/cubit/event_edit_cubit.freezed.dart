// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_edit_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventEditState {

 Loadable<Ledger> get ledger; GiftEvent? get original; String get typeId; EventOwner get owner; PersonRef? get ownerPerson; CalendarDate get date; bool get isSaving;
/// Create a copy of EventEditState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventEditStateCopyWith<EventEditState> get copyWith => _$EventEditStateCopyWithImpl<EventEditState>(this as EventEditState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventEditState&&(identical(other.ledger, ledger) || other.ledger == ledger)&&(identical(other.original, original) || other.original == original)&&(identical(other.typeId, typeId) || other.typeId == typeId)&&(identical(other.owner, owner) || other.owner == owner)&&(identical(other.ownerPerson, ownerPerson) || other.ownerPerson == ownerPerson)&&(identical(other.date, date) || other.date == date)&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving));
}


@override
int get hashCode => Object.hash(runtimeType,ledger,original,typeId,owner,ownerPerson,date,isSaving);

@override
String toString() {
  return 'EventEditState(ledger: $ledger, original: $original, typeId: $typeId, owner: $owner, ownerPerson: $ownerPerson, date: $date, isSaving: $isSaving)';
}


}

/// @nodoc
abstract mixin class $EventEditStateCopyWith<$Res>  {
  factory $EventEditStateCopyWith(EventEditState value, $Res Function(EventEditState) _then) = _$EventEditStateCopyWithImpl;
@useResult
$Res call({
 Loadable<Ledger> ledger, GiftEvent? original, String typeId, EventOwner owner, PersonRef? ownerPerson, CalendarDate date, bool isSaving
});




}
/// @nodoc
class _$EventEditStateCopyWithImpl<$Res>
    implements $EventEditStateCopyWith<$Res> {
  _$EventEditStateCopyWithImpl(this._self, this._then);

  final EventEditState _self;
  final $Res Function(EventEditState) _then;

/// Create a copy of EventEditState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ledger = null,Object? original = freezed,Object? typeId = null,Object? owner = null,Object? ownerPerson = freezed,Object? date = null,Object? isSaving = null,}) {
  return _then(EventEditState(
ledger: null == ledger ? _self.ledger : ledger // ignore: cast_nullable_to_non_nullable
as Loadable<Ledger>,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as GiftEvent?,typeId: null == typeId ? _self.typeId : typeId // ignore: cast_nullable_to_non_nullable
as String,owner: null == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as EventOwner,ownerPerson: freezed == ownerPerson ? _self.ownerPerson : ownerPerson // ignore: cast_nullable_to_non_nullable
as PersonRef?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as CalendarDate,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [EventEditState].
extension EventEditStatePatterns on EventEditState {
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
