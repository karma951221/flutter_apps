// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reminder_plan.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlannedReminder {

 String get key; String get eventId; DateTime get occurrenceDay; DateTime get at; DateTime get start; DateTime get end; EventContent get content;
/// Create a copy of PlannedReminder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlannedReminderCopyWith<PlannedReminder> get copyWith => _$PlannedReminderCopyWithImpl<PlannedReminder>(this as PlannedReminder, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlannedReminder&&(identical(other.key, key) || other.key == key)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.occurrenceDay, occurrenceDay) || other.occurrenceDay == occurrenceDay)&&(identical(other.at, at) || other.at == at)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.content, content) || other.content == content));
}


@override
int get hashCode => Object.hash(runtimeType,key,eventId,occurrenceDay,at,start,end,content);

@override
String toString() {
  return 'PlannedReminder(key: $key, eventId: $eventId, occurrenceDay: $occurrenceDay, at: $at, start: $start, end: $end, content: $content)';
}


}

/// @nodoc
abstract mixin class $PlannedReminderCopyWith<$Res>  {
  factory $PlannedReminderCopyWith(PlannedReminder value, $Res Function(PlannedReminder) _then) = _$PlannedReminderCopyWithImpl;
@useResult
$Res call({
 String key, String eventId, DateTime occurrenceDay, DateTime at, DateTime start, DateTime end, EventContent content
});




}
/// @nodoc
class _$PlannedReminderCopyWithImpl<$Res>
    implements $PlannedReminderCopyWith<$Res> {
  _$PlannedReminderCopyWithImpl(this._self, this._then);

  final PlannedReminder _self;
  final $Res Function(PlannedReminder) _then;

/// Create a copy of PlannedReminder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? eventId = null,Object? occurrenceDay = null,Object? at = null,Object? start = null,Object? end = null,Object? content = null,}) {
  return _then(PlannedReminder(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,occurrenceDay: null == occurrenceDay ? _self.occurrenceDay : occurrenceDay // ignore: cast_nullable_to_non_nullable
as DateTime,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as EventContent,
  ));
}

}


/// Adds pattern-matching-related methods to [PlannedReminder].
extension PlannedReminderPatterns on PlannedReminder {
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
mixin _$ReminderPlan {

 List<PlannedReminder> get future; List<PlannedReminder> get due;
/// Create a copy of ReminderPlan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReminderPlanCopyWith<ReminderPlan> get copyWith => _$ReminderPlanCopyWithImpl<ReminderPlan>(this as ReminderPlan, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReminderPlan&&const DeepCollectionEquality().equals(other.future, future)&&const DeepCollectionEquality().equals(other.due, due));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(future),const DeepCollectionEquality().hash(due));

@override
String toString() {
  return 'ReminderPlan(future: $future, due: $due)';
}


}

/// @nodoc
abstract mixin class $ReminderPlanCopyWith<$Res>  {
  factory $ReminderPlanCopyWith(ReminderPlan value, $Res Function(ReminderPlan) _then) = _$ReminderPlanCopyWithImpl;
@useResult
$Res call({
 List<PlannedReminder> future, List<PlannedReminder> due
});




}
/// @nodoc
class _$ReminderPlanCopyWithImpl<$Res>
    implements $ReminderPlanCopyWith<$Res> {
  _$ReminderPlanCopyWithImpl(this._self, this._then);

  final ReminderPlan _self;
  final $Res Function(ReminderPlan) _then;

/// Create a copy of ReminderPlan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? future = null,Object? due = null,}) {
  return _then(ReminderPlan(
future: null == future ? _self.future : future // ignore: cast_nullable_to_non_nullable
as List<PlannedReminder>,due: null == due ? _self.due : due // ignore: cast_nullable_to_non_nullable
as List<PlannedReminder>,
  ));
}

}


/// Adds pattern-matching-related methods to [ReminderPlan].
extension ReminderPlanPatterns on ReminderPlan {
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
