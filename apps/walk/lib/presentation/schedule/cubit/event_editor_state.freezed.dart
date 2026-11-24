// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_editor_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventEditorState {

 EventEditorStatus get status; bool get isNew; EventContent get opened; EventContent get draft; Recurrence? get openedRule; Recurrence? get draftRule; bool get timeLocked; Map<String, EventCategory> get categories; List<Occurrence> get overlaps; bool get saving; Failure? get failure;
/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventEditorStateCopyWith<EventEditorState> get copyWith => _$EventEditorStateCopyWithImpl<EventEditorState>(this as EventEditorState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventEditorState&&(identical(other.status, status) || other.status == status)&&(identical(other.isNew, isNew) || other.isNew == isNew)&&(identical(other.opened, opened) || other.opened == opened)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.openedRule, openedRule) || other.openedRule == openedRule)&&(identical(other.draftRule, draftRule) || other.draftRule == draftRule)&&(identical(other.timeLocked, timeLocked) || other.timeLocked == timeLocked)&&const DeepCollectionEquality().equals(other.categories, categories)&&const DeepCollectionEquality().equals(other.overlaps, overlaps)&&(identical(other.saving, saving) || other.saving == saving)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,status,isNew,opened,draft,openedRule,draftRule,timeLocked,const DeepCollectionEquality().hash(categories),const DeepCollectionEquality().hash(overlaps),saving,failure);

@override
String toString() {
  return 'EventEditorState(status: $status, isNew: $isNew, opened: $opened, draft: $draft, openedRule: $openedRule, draftRule: $draftRule, timeLocked: $timeLocked, categories: $categories, overlaps: $overlaps, saving: $saving, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $EventEditorStateCopyWith<$Res>  {
  factory $EventEditorStateCopyWith(EventEditorState value, $Res Function(EventEditorState) _then) = _$EventEditorStateCopyWithImpl;
@useResult
$Res call({
 EventEditorStatus status, bool isNew, EventContent opened, EventContent draft, Recurrence? openedRule, Recurrence? draftRule, bool timeLocked, Map<String, EventCategory> categories, List<Occurrence> overlaps, bool saving, Failure? failure
});




}
/// @nodoc
class _$EventEditorStateCopyWithImpl<$Res>
    implements $EventEditorStateCopyWith<$Res> {
  _$EventEditorStateCopyWithImpl(this._self, this._then);

  final EventEditorState _self;
  final $Res Function(EventEditorState) _then;

/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? isNew = null,Object? opened = null,Object? draft = null,Object? openedRule = freezed,Object? draftRule = freezed,Object? timeLocked = null,Object? categories = null,Object? overlaps = null,Object? saving = null,Object? failure = freezed,}) {
  return _then(EventEditorState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EventEditorStatus,isNew: null == isNew ? _self.isNew : isNew // ignore: cast_nullable_to_non_nullable
as bool,opened: null == opened ? _self.opened : opened // ignore: cast_nullable_to_non_nullable
as EventContent,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as EventContent,openedRule: freezed == openedRule ? _self.openedRule : openedRule // ignore: cast_nullable_to_non_nullable
as Recurrence?,draftRule: freezed == draftRule ? _self.draftRule : draftRule // ignore: cast_nullable_to_non_nullable
as Recurrence?,timeLocked: null == timeLocked ? _self.timeLocked : timeLocked // ignore: cast_nullable_to_non_nullable
as bool,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as Map<String, EventCategory>,overlaps: null == overlaps ? _self.overlaps : overlaps // ignore: cast_nullable_to_non_nullable
as List<Occurrence>,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [EventEditorState].
extension EventEditorStatePatterns on EventEditorState {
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
