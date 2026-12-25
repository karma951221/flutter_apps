// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'entry_edit_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EntryEditState {

 Loadable<Ledger> get ledger; GiftEntry? get original; bool get isEventFixed; Direction get direction; PersonRef? get person; String get typeId; EventChoice get event; CalendarDate get today; bool get isSaving; Set<String> get savedPersonIds;
/// Create a copy of EntryEditState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EntryEditStateCopyWith<EntryEditState> get copyWith => _$EntryEditStateCopyWithImpl<EntryEditState>(this as EntryEditState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EntryEditState&&(identical(other.ledger, ledger) || other.ledger == ledger)&&(identical(other.original, original) || other.original == original)&&(identical(other.isEventFixed, isEventFixed) || other.isEventFixed == isEventFixed)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.person, person) || other.person == person)&&(identical(other.typeId, typeId) || other.typeId == typeId)&&(identical(other.event, event) || other.event == event)&&(identical(other.today, today) || other.today == today)&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving)&&const DeepCollectionEquality().equals(other.savedPersonIds, savedPersonIds));
}


@override
int get hashCode => Object.hash(runtimeType,ledger,original,isEventFixed,direction,person,typeId,event,today,isSaving,const DeepCollectionEquality().hash(savedPersonIds));

@override
String toString() {
  return 'EntryEditState(ledger: $ledger, original: $original, isEventFixed: $isEventFixed, direction: $direction, person: $person, typeId: $typeId, event: $event, today: $today, isSaving: $isSaving, savedPersonIds: $savedPersonIds)';
}


}

/// @nodoc
abstract mixin class $EntryEditStateCopyWith<$Res>  {
  factory $EntryEditStateCopyWith(EntryEditState value, $Res Function(EntryEditState) _then) = _$EntryEditStateCopyWithImpl;
@useResult
$Res call({
 Loadable<Ledger> ledger, GiftEntry? original, bool isEventFixed, Direction direction, PersonRef? person, String typeId, EventChoice event, CalendarDate today, bool isSaving, Set<String> savedPersonIds
});




}
/// @nodoc
class _$EntryEditStateCopyWithImpl<$Res>
    implements $EntryEditStateCopyWith<$Res> {
  _$EntryEditStateCopyWithImpl(this._self, this._then);

  final EntryEditState _self;
  final $Res Function(EntryEditState) _then;

/// Create a copy of EntryEditState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ledger = null,Object? original = freezed,Object? isEventFixed = null,Object? direction = null,Object? person = freezed,Object? typeId = null,Object? event = null,Object? today = null,Object? isSaving = null,Object? savedPersonIds = null,}) {
  return _then(EntryEditState(
ledger: null == ledger ? _self.ledger : ledger // ignore: cast_nullable_to_non_nullable
as Loadable<Ledger>,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as GiftEntry?,isEventFixed: null == isEventFixed ? _self.isEventFixed : isEventFixed // ignore: cast_nullable_to_non_nullable
as bool,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as Direction,person: freezed == person ? _self.person : person // ignore: cast_nullable_to_non_nullable
as PersonRef?,typeId: null == typeId ? _self.typeId : typeId // ignore: cast_nullable_to_non_nullable
as String,event: null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as EventChoice,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as CalendarDate,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,savedPersonIds: null == savedPersonIds ? _self.savedPersonIds : savedPersonIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [EntryEditState].
extension EntryEditStatePatterns on EntryEditState {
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
