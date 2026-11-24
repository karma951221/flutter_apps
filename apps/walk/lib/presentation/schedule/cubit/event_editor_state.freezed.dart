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
mixin _$EventSaveOutcome {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventSaveOutcome);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'EventSaveOutcome()';
}


}

/// @nodoc
class $EventSaveOutcomeCopyWith<$Res>  {
$EventSaveOutcomeCopyWith(EventSaveOutcome _, $Res Function(EventSaveOutcome) __);
}


/// Adds pattern-matching-related methods to [EventSaveOutcome].
extension EventSaveOutcomePatterns on EventSaveOutcome {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( EventSaved value)?  saved,TResult Function( EventSaveNeedsConfirm value)?  needsConfirm,TResult Function( EventSaveGone value)?  gone,TResult Function( EventSaveChanged value)?  changed,TResult Function( EventSaveFailed value)?  failed,TResult Function( EventSaveBlocked value)?  blocked,required TResult orElse(),}){
final _that = this;
switch (_that) {
case EventSaved() when saved != null:
return saved(_that);case EventSaveNeedsConfirm() when needsConfirm != null:
return needsConfirm(_that);case EventSaveGone() when gone != null:
return gone(_that);case EventSaveChanged() when changed != null:
return changed(_that);case EventSaveFailed() when failed != null:
return failed(_that);case EventSaveBlocked() when blocked != null:
return blocked(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( EventSaved value)  saved,required TResult Function( EventSaveNeedsConfirm value)  needsConfirm,required TResult Function( EventSaveGone value)  gone,required TResult Function( EventSaveChanged value)  changed,required TResult Function( EventSaveFailed value)  failed,required TResult Function( EventSaveBlocked value)  blocked,}){
final _that = this;
switch (_that) {
case EventSaved():
return saved(_that);case EventSaveNeedsConfirm():
return needsConfirm(_that);case EventSaveGone():
return gone(_that);case EventSaveChanged():
return changed(_that);case EventSaveFailed():
return failed(_that);case EventSaveBlocked():
return blocked(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( EventSaved value)?  saved,TResult? Function( EventSaveNeedsConfirm value)?  needsConfirm,TResult? Function( EventSaveGone value)?  gone,TResult? Function( EventSaveChanged value)?  changed,TResult? Function( EventSaveFailed value)?  failed,TResult? Function( EventSaveBlocked value)?  blocked,}){
final _that = this;
switch (_that) {
case EventSaved() when saved != null:
return saved(_that);case EventSaveNeedsConfirm() when needsConfirm != null:
return needsConfirm(_that);case EventSaveGone() when gone != null:
return gone(_that);case EventSaveChanged() when changed != null:
return changed(_that);case EventSaveFailed() when failed != null:
return failed(_that);case EventSaveBlocked() when blocked != null:
return blocked(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( SavedEvent saved,  AppliedSeriesEdit? undo)?  saved,TResult Function( SaveConsequence consequence)?  needsConfirm,TResult Function()?  gone,TResult Function()?  changed,TResult Function()?  failed,TResult Function()?  blocked,required TResult orElse(),}) {final _that = this;
switch (_that) {
case EventSaved() when saved != null:
return saved(_that.saved,_that.undo);case EventSaveNeedsConfirm() when needsConfirm != null:
return needsConfirm(_that.consequence);case EventSaveGone() when gone != null:
return gone();case EventSaveChanged() when changed != null:
return changed();case EventSaveFailed() when failed != null:
return failed();case EventSaveBlocked() when blocked != null:
return blocked();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( SavedEvent saved,  AppliedSeriesEdit? undo)  saved,required TResult Function( SaveConsequence consequence)  needsConfirm,required TResult Function()  gone,required TResult Function()  changed,required TResult Function()  failed,required TResult Function()  blocked,}) {final _that = this;
switch (_that) {
case EventSaved():
return saved(_that.saved,_that.undo);case EventSaveNeedsConfirm():
return needsConfirm(_that.consequence);case EventSaveGone():
return gone();case EventSaveChanged():
return changed();case EventSaveFailed():
return failed();case EventSaveBlocked():
return blocked();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( SavedEvent saved,  AppliedSeriesEdit? undo)?  saved,TResult? Function( SaveConsequence consequence)?  needsConfirm,TResult? Function()?  gone,TResult? Function()?  changed,TResult? Function()?  failed,TResult? Function()?  blocked,}) {final _that = this;
switch (_that) {
case EventSaved() when saved != null:
return saved(_that.saved,_that.undo);case EventSaveNeedsConfirm() when needsConfirm != null:
return needsConfirm(_that.consequence);case EventSaveGone() when gone != null:
return gone();case EventSaveChanged() when changed != null:
return changed();case EventSaveFailed() when failed != null:
return failed();case EventSaveBlocked() when blocked != null:
return blocked();case _:
  return null;

}
}

}

/// @nodoc


class EventSaved implements EventSaveOutcome {
  const EventSaved(this.saved, {this.undo});
  

 final  SavedEvent saved;
 final  AppliedSeriesEdit? undo;

/// Create a copy of EventSaveOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventSavedCopyWith<EventSaved> get copyWith => _$EventSavedCopyWithImpl<EventSaved>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventSaved&&(identical(other.saved, saved) || other.saved == saved)&&(identical(other.undo, undo) || other.undo == undo));
}


@override
int get hashCode => Object.hash(runtimeType,saved,undo);

@override
String toString() {
  return 'EventSaveOutcome.saved(saved: $saved, undo: $undo)';
}


}

/// @nodoc
abstract mixin class $EventSavedCopyWith<$Res> implements $EventSaveOutcomeCopyWith<$Res> {
  factory $EventSavedCopyWith(EventSaved value, $Res Function(EventSaved) _then) = _$EventSavedCopyWithImpl;
@useResult
$Res call({
 SavedEvent saved, AppliedSeriesEdit? undo
});




}
/// @nodoc
class _$EventSavedCopyWithImpl<$Res>
    implements $EventSavedCopyWith<$Res> {
  _$EventSavedCopyWithImpl(this._self, this._then);

  final EventSaved _self;
  final $Res Function(EventSaved) _then;

/// Create a copy of EventSaveOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? saved = null,Object? undo = freezed,}) {
  return _then(EventSaved(
null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as SavedEvent,undo: freezed == undo ? _self.undo : undo // ignore: cast_nullable_to_non_nullable
as AppliedSeriesEdit?,
  ));
}


}

/// @nodoc


class EventSaveNeedsConfirm implements EventSaveOutcome {
  const EventSaveNeedsConfirm(this.consequence);
  

 final  SaveConsequence consequence;

/// Create a copy of EventSaveOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventSaveNeedsConfirmCopyWith<EventSaveNeedsConfirm> get copyWith => _$EventSaveNeedsConfirmCopyWithImpl<EventSaveNeedsConfirm>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventSaveNeedsConfirm&&(identical(other.consequence, consequence) || other.consequence == consequence));
}


@override
int get hashCode => Object.hash(runtimeType,consequence);

@override
String toString() {
  return 'EventSaveOutcome.needsConfirm(consequence: $consequence)';
}


}

/// @nodoc
abstract mixin class $EventSaveNeedsConfirmCopyWith<$Res> implements $EventSaveOutcomeCopyWith<$Res> {
  factory $EventSaveNeedsConfirmCopyWith(EventSaveNeedsConfirm value, $Res Function(EventSaveNeedsConfirm) _then) = _$EventSaveNeedsConfirmCopyWithImpl;
@useResult
$Res call({
 SaveConsequence consequence
});




}
/// @nodoc
class _$EventSaveNeedsConfirmCopyWithImpl<$Res>
    implements $EventSaveNeedsConfirmCopyWith<$Res> {
  _$EventSaveNeedsConfirmCopyWithImpl(this._self, this._then);

  final EventSaveNeedsConfirm _self;
  final $Res Function(EventSaveNeedsConfirm) _then;

/// Create a copy of EventSaveOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? consequence = null,}) {
  return _then(EventSaveNeedsConfirm(
null == consequence ? _self.consequence : consequence // ignore: cast_nullable_to_non_nullable
as SaveConsequence,
  ));
}


}

/// @nodoc


class EventSaveGone implements EventSaveOutcome {
  const EventSaveGone();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventSaveGone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'EventSaveOutcome.gone()';
}


}




/// @nodoc


class EventSaveChanged implements EventSaveOutcome {
  const EventSaveChanged();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventSaveChanged);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'EventSaveOutcome.changed()';
}


}




/// @nodoc


class EventSaveFailed implements EventSaveOutcome {
  const EventSaveFailed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventSaveFailed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'EventSaveOutcome.failed()';
}


}




/// @nodoc


class EventSaveBlocked implements EventSaveOutcome {
  const EventSaveBlocked();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventSaveBlocked);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'EventSaveOutcome.blocked()';
}


}




/// @nodoc
mixin _$EventEditorState {

 EventEditorStatus get status; bool get isNew; EventContent get opened; EventContent get draft; Recurrence? get openedRule; Recurrence? get draftRule; bool get ruleEdited; ScheduleEvent? get series; DateTime? get occurrenceDay; bool get overridden; int get weekStart; Map<String, EventCategory> get categories; List<Occurrence> get overlaps; bool get saving;
/// Create a copy of EventEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventEditorStateCopyWith<EventEditorState> get copyWith => _$EventEditorStateCopyWithImpl<EventEditorState>(this as EventEditorState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventEditorState&&(identical(other.status, status) || other.status == status)&&(identical(other.isNew, isNew) || other.isNew == isNew)&&(identical(other.opened, opened) || other.opened == opened)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.openedRule, openedRule) || other.openedRule == openedRule)&&(identical(other.draftRule, draftRule) || other.draftRule == draftRule)&&(identical(other.ruleEdited, ruleEdited) || other.ruleEdited == ruleEdited)&&(identical(other.series, series) || other.series == series)&&(identical(other.occurrenceDay, occurrenceDay) || other.occurrenceDay == occurrenceDay)&&(identical(other.overridden, overridden) || other.overridden == overridden)&&(identical(other.weekStart, weekStart) || other.weekStart == weekStart)&&const DeepCollectionEquality().equals(other.categories, categories)&&const DeepCollectionEquality().equals(other.overlaps, overlaps)&&(identical(other.saving, saving) || other.saving == saving));
}


@override
int get hashCode => Object.hash(runtimeType,status,isNew,opened,draft,openedRule,draftRule,ruleEdited,series,occurrenceDay,overridden,weekStart,const DeepCollectionEquality().hash(categories),const DeepCollectionEquality().hash(overlaps),saving);

@override
String toString() {
  return 'EventEditorState(status: $status, isNew: $isNew, opened: $opened, draft: $draft, openedRule: $openedRule, draftRule: $draftRule, ruleEdited: $ruleEdited, series: $series, occurrenceDay: $occurrenceDay, overridden: $overridden, weekStart: $weekStart, categories: $categories, overlaps: $overlaps, saving: $saving)';
}


}

/// @nodoc
abstract mixin class $EventEditorStateCopyWith<$Res>  {
  factory $EventEditorStateCopyWith(EventEditorState value, $Res Function(EventEditorState) _then) = _$EventEditorStateCopyWithImpl;
@useResult
$Res call({
 EventEditorStatus status, bool isNew, EventContent opened, EventContent draft, Recurrence? openedRule, Recurrence? draftRule, bool ruleEdited, ScheduleEvent? series, DateTime? occurrenceDay, bool overridden, int weekStart, Map<String, EventCategory> categories, List<Occurrence> overlaps, bool saving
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
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? isNew = null,Object? opened = null,Object? draft = null,Object? openedRule = freezed,Object? draftRule = freezed,Object? ruleEdited = null,Object? series = freezed,Object? occurrenceDay = freezed,Object? overridden = null,Object? weekStart = null,Object? categories = null,Object? overlaps = null,Object? saving = null,}) {
  return _then(EventEditorState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EventEditorStatus,isNew: null == isNew ? _self.isNew : isNew // ignore: cast_nullable_to_non_nullable
as bool,opened: null == opened ? _self.opened : opened // ignore: cast_nullable_to_non_nullable
as EventContent,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as EventContent,openedRule: freezed == openedRule ? _self.openedRule : openedRule // ignore: cast_nullable_to_non_nullable
as Recurrence?,draftRule: freezed == draftRule ? _self.draftRule : draftRule // ignore: cast_nullable_to_non_nullable
as Recurrence?,ruleEdited: null == ruleEdited ? _self.ruleEdited : ruleEdited // ignore: cast_nullable_to_non_nullable
as bool,series: freezed == series ? _self.series : series // ignore: cast_nullable_to_non_nullable
as ScheduleEvent?,occurrenceDay: freezed == occurrenceDay ? _self.occurrenceDay : occurrenceDay // ignore: cast_nullable_to_non_nullable
as DateTime?,overridden: null == overridden ? _self.overridden : overridden // ignore: cast_nullable_to_non_nullable
as bool,weekStart: null == weekStart ? _self.weekStart : weekStart // ignore: cast_nullable_to_non_nullable
as int,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as Map<String, EventCategory>,overlaps: null == overlaps ? _self.overlaps : overlaps // ignore: cast_nullable_to_non_nullable
as List<Occurrence>,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,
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
