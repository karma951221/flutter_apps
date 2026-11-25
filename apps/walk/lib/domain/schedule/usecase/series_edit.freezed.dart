// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'series_edit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OccurrenceEdit {

 String get eventId; DateTime get occurrenceDay; EventContent get opened; EventContent get edited; Recurrence? get openedRule; Recurrence? get editedRule; EditScope get scope; String get newId;
/// Create a copy of OccurrenceEdit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OccurrenceEditCopyWith<OccurrenceEdit> get copyWith => _$OccurrenceEditCopyWithImpl<OccurrenceEdit>(this as OccurrenceEdit, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OccurrenceEdit&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.occurrenceDay, occurrenceDay) || other.occurrenceDay == occurrenceDay)&&(identical(other.opened, opened) || other.opened == opened)&&(identical(other.edited, edited) || other.edited == edited)&&(identical(other.openedRule, openedRule) || other.openedRule == openedRule)&&(identical(other.editedRule, editedRule) || other.editedRule == editedRule)&&(identical(other.scope, scope) || other.scope == scope)&&(identical(other.newId, newId) || other.newId == newId));
}


@override
int get hashCode => Object.hash(runtimeType,eventId,occurrenceDay,opened,edited,openedRule,editedRule,scope,newId);

@override
String toString() {
  return 'OccurrenceEdit(eventId: $eventId, occurrenceDay: $occurrenceDay, opened: $opened, edited: $edited, openedRule: $openedRule, editedRule: $editedRule, scope: $scope, newId: $newId)';
}


}

/// @nodoc
abstract mixin class $OccurrenceEditCopyWith<$Res>  {
  factory $OccurrenceEditCopyWith(OccurrenceEdit value, $Res Function(OccurrenceEdit) _then) = _$OccurrenceEditCopyWithImpl;
@useResult
$Res call({
 String eventId, DateTime occurrenceDay, EventContent opened, EventContent edited, Recurrence? openedRule, Recurrence? editedRule, EditScope scope, String newId
});




}
/// @nodoc
class _$OccurrenceEditCopyWithImpl<$Res>
    implements $OccurrenceEditCopyWith<$Res> {
  _$OccurrenceEditCopyWithImpl(this._self, this._then);

  final OccurrenceEdit _self;
  final $Res Function(OccurrenceEdit) _then;

/// Create a copy of OccurrenceEdit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eventId = null,Object? occurrenceDay = null,Object? opened = null,Object? edited = null,Object? openedRule = freezed,Object? editedRule = freezed,Object? scope = null,Object? newId = null,}) {
  return _then(OccurrenceEdit(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,occurrenceDay: null == occurrenceDay ? _self.occurrenceDay : occurrenceDay // ignore: cast_nullable_to_non_nullable
as DateTime,opened: null == opened ? _self.opened : opened // ignore: cast_nullable_to_non_nullable
as EventContent,edited: null == edited ? _self.edited : edited // ignore: cast_nullable_to_non_nullable
as EventContent,openedRule: freezed == openedRule ? _self.openedRule : openedRule // ignore: cast_nullable_to_non_nullable
as Recurrence?,editedRule: freezed == editedRule ? _self.editedRule : editedRule // ignore: cast_nullable_to_non_nullable
as Recurrence?,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as EditScope,newId: null == newId ? _self.newId : newId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [OccurrenceEdit].
extension OccurrenceEditPatterns on OccurrenceEdit {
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

/// @nodoc
mixin _$SeriesEditResult {

 List<ScheduleEvent> get upsertEvents; List<EventException> get upsertExceptions; List<(String, DateTime)> get removeExceptions; List<String> get removeEvents; int get droppedOverrides; int get droppedCancelled; bool get scopeUnavailable; bool get unconfirmed;
/// Create a copy of SeriesEditResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeriesEditResultCopyWith<SeriesEditResult> get copyWith => _$SeriesEditResultCopyWithImpl<SeriesEditResult>(this as SeriesEditResult, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeriesEditResult&&const DeepCollectionEquality().equals(other.upsertEvents, upsertEvents)&&const DeepCollectionEquality().equals(other.upsertExceptions, upsertExceptions)&&const DeepCollectionEquality().equals(other.removeExceptions, removeExceptions)&&const DeepCollectionEquality().equals(other.removeEvents, removeEvents)&&(identical(other.droppedOverrides, droppedOverrides) || other.droppedOverrides == droppedOverrides)&&(identical(other.droppedCancelled, droppedCancelled) || other.droppedCancelled == droppedCancelled)&&(identical(other.scopeUnavailable, scopeUnavailable) || other.scopeUnavailable == scopeUnavailable)&&(identical(other.unconfirmed, unconfirmed) || other.unconfirmed == unconfirmed));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(upsertEvents),const DeepCollectionEquality().hash(upsertExceptions),const DeepCollectionEquality().hash(removeExceptions),const DeepCollectionEquality().hash(removeEvents),droppedOverrides,droppedCancelled,scopeUnavailable,unconfirmed);

@override
String toString() {
  return 'SeriesEditResult(upsertEvents: $upsertEvents, upsertExceptions: $upsertExceptions, removeExceptions: $removeExceptions, removeEvents: $removeEvents, droppedOverrides: $droppedOverrides, droppedCancelled: $droppedCancelled, scopeUnavailable: $scopeUnavailable, unconfirmed: $unconfirmed)';
}


}

/// @nodoc
abstract mixin class $SeriesEditResultCopyWith<$Res>  {
  factory $SeriesEditResultCopyWith(SeriesEditResult value, $Res Function(SeriesEditResult) _then) = _$SeriesEditResultCopyWithImpl;
@useResult
$Res call({
 List<ScheduleEvent> upsertEvents, List<EventException> upsertExceptions, List<(String, DateTime)> removeExceptions, List<String> removeEvents, int droppedOverrides, int droppedCancelled, bool scopeUnavailable, bool unconfirmed
});




}
/// @nodoc
class _$SeriesEditResultCopyWithImpl<$Res>
    implements $SeriesEditResultCopyWith<$Res> {
  _$SeriesEditResultCopyWithImpl(this._self, this._then);

  final SeriesEditResult _self;
  final $Res Function(SeriesEditResult) _then;

/// Create a copy of SeriesEditResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? upsertEvents = null,Object? upsertExceptions = null,Object? removeExceptions = null,Object? removeEvents = null,Object? droppedOverrides = null,Object? droppedCancelled = null,Object? scopeUnavailable = null,Object? unconfirmed = null,}) {
  return _then(SeriesEditResult(
upsertEvents: null == upsertEvents ? _self.upsertEvents : upsertEvents // ignore: cast_nullable_to_non_nullable
as List<ScheduleEvent>,upsertExceptions: null == upsertExceptions ? _self.upsertExceptions : upsertExceptions // ignore: cast_nullable_to_non_nullable
as List<EventException>,removeExceptions: null == removeExceptions ? _self.removeExceptions : removeExceptions // ignore: cast_nullable_to_non_nullable
as List<(String, DateTime)>,removeEvents: null == removeEvents ? _self.removeEvents : removeEvents // ignore: cast_nullable_to_non_nullable
as List<String>,droppedOverrides: null == droppedOverrides ? _self.droppedOverrides : droppedOverrides // ignore: cast_nullable_to_non_nullable
as int,droppedCancelled: null == droppedCancelled ? _self.droppedCancelled : droppedCancelled // ignore: cast_nullable_to_non_nullable
as int,scopeUnavailable: null == scopeUnavailable ? _self.scopeUnavailable : scopeUnavailable // ignore: cast_nullable_to_non_nullable
as bool,unconfirmed: null == unconfirmed ? _self.unconfirmed : unconfirmed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SeriesEditResult].
extension SeriesEditResultPatterns on SeriesEditResult {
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
