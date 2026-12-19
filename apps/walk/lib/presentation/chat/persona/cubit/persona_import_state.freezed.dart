// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'persona_import_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PersonaImportState {

 PersonaImportMode get mode; PersonaImportPhase get phase; PersonaImportError? get error; bool get ready; bool get learn; int get docCount; List<PersonaCandidate> get candidates; Set<int> get selected; int get freeSlots;
/// Create a copy of PersonaImportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonaImportStateCopyWith<PersonaImportState> get copyWith => _$PersonaImportStateCopyWithImpl<PersonaImportState>(this as PersonaImportState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonaImportState&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.error, error) || other.error == error)&&(identical(other.ready, ready) || other.ready == ready)&&(identical(other.learn, learn) || other.learn == learn)&&(identical(other.docCount, docCount) || other.docCount == docCount)&&const DeepCollectionEquality().equals(other.candidates, candidates)&&const DeepCollectionEquality().equals(other.selected, selected)&&(identical(other.freeSlots, freeSlots) || other.freeSlots == freeSlots));
}


@override
int get hashCode => Object.hash(runtimeType,mode,phase,error,ready,learn,docCount,const DeepCollectionEquality().hash(candidates),const DeepCollectionEquality().hash(selected),freeSlots);

@override
String toString() {
  return 'PersonaImportState(mode: $mode, phase: $phase, error: $error, ready: $ready, learn: $learn, docCount: $docCount, candidates: $candidates, selected: $selected, freeSlots: $freeSlots)';
}


}

/// @nodoc
abstract mixin class $PersonaImportStateCopyWith<$Res>  {
  factory $PersonaImportStateCopyWith(PersonaImportState value, $Res Function(PersonaImportState) _then) = _$PersonaImportStateCopyWithImpl;
@useResult
$Res call({
 PersonaImportMode mode, PersonaImportPhase phase, PersonaImportError? error, bool ready, bool learn, int docCount, List<PersonaCandidate> candidates, Set<int> selected, int freeSlots
});




}
/// @nodoc
class _$PersonaImportStateCopyWithImpl<$Res>
    implements $PersonaImportStateCopyWith<$Res> {
  _$PersonaImportStateCopyWithImpl(this._self, this._then);

  final PersonaImportState _self;
  final $Res Function(PersonaImportState) _then;

/// Create a copy of PersonaImportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? phase = null,Object? error = freezed,Object? ready = null,Object? learn = null,Object? docCount = null,Object? candidates = null,Object? selected = null,Object? freeSlots = null,}) {
  return _then(PersonaImportState(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PersonaImportMode,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as PersonaImportPhase,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as PersonaImportError?,ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,learn: null == learn ? _self.learn : learn // ignore: cast_nullable_to_non_nullable
as bool,docCount: null == docCount ? _self.docCount : docCount // ignore: cast_nullable_to_non_nullable
as int,candidates: null == candidates ? _self.candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<PersonaCandidate>,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as Set<int>,freeSlots: null == freeSlots ? _self.freeSlots : freeSlots // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PersonaImportState].
extension PersonaImportStatePatterns on PersonaImportState {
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
