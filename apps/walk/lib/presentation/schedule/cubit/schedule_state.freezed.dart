// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'schedule_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScheduleState {

 ScheduleView get view; DateTime get anchor; DateTime get selectedDay; DateTime get today; int get weekStart; DateTime get listFrom; List<Occurrence> get occurrences; Map<String, EventCategory> get categories; bool get hasEvents; bool get hasReminders; int get hiddenCategories; bool get remindersFailed; bool get loading; bool get loaded; Failure? get failure;
/// Create a copy of ScheduleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleStateCopyWith<ScheduleState> get copyWith => _$ScheduleStateCopyWithImpl<ScheduleState>(this as ScheduleState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleState&&(identical(other.view, view) || other.view == view)&&(identical(other.anchor, anchor) || other.anchor == anchor)&&(identical(other.selectedDay, selectedDay) || other.selectedDay == selectedDay)&&(identical(other.today, today) || other.today == today)&&(identical(other.weekStart, weekStart) || other.weekStart == weekStart)&&(identical(other.listFrom, listFrom) || other.listFrom == listFrom)&&const DeepCollectionEquality().equals(other.occurrences, occurrences)&&const DeepCollectionEquality().equals(other.categories, categories)&&(identical(other.hasEvents, hasEvents) || other.hasEvents == hasEvents)&&(identical(other.hasReminders, hasReminders) || other.hasReminders == hasReminders)&&(identical(other.hiddenCategories, hiddenCategories) || other.hiddenCategories == hiddenCategories)&&(identical(other.remindersFailed, remindersFailed) || other.remindersFailed == remindersFailed)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.loaded, loaded) || other.loaded == loaded)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,view,anchor,selectedDay,today,weekStart,listFrom,const DeepCollectionEquality().hash(occurrences),const DeepCollectionEquality().hash(categories),hasEvents,hasReminders,hiddenCategories,remindersFailed,loading,loaded,failure);

@override
String toString() {
  return 'ScheduleState(view: $view, anchor: $anchor, selectedDay: $selectedDay, today: $today, weekStart: $weekStart, listFrom: $listFrom, occurrences: $occurrences, categories: $categories, hasEvents: $hasEvents, hasReminders: $hasReminders, hiddenCategories: $hiddenCategories, remindersFailed: $remindersFailed, loading: $loading, loaded: $loaded, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ScheduleStateCopyWith<$Res>  {
  factory $ScheduleStateCopyWith(ScheduleState value, $Res Function(ScheduleState) _then) = _$ScheduleStateCopyWithImpl;
@useResult
$Res call({
 ScheduleView view, DateTime anchor, DateTime selectedDay, DateTime today, int weekStart, DateTime listFrom, List<Occurrence> occurrences, Map<String, EventCategory> categories, bool hasEvents, bool hasReminders, int hiddenCategories, bool remindersFailed, bool loading, bool loaded, Failure? failure
});




}
/// @nodoc
class _$ScheduleStateCopyWithImpl<$Res>
    implements $ScheduleStateCopyWith<$Res> {
  _$ScheduleStateCopyWithImpl(this._self, this._then);

  final ScheduleState _self;
  final $Res Function(ScheduleState) _then;

/// Create a copy of ScheduleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? view = null,Object? anchor = null,Object? selectedDay = null,Object? today = null,Object? weekStart = null,Object? listFrom = null,Object? occurrences = null,Object? categories = null,Object? hasEvents = null,Object? hasReminders = null,Object? hiddenCategories = null,Object? remindersFailed = null,Object? loading = null,Object? loaded = null,Object? failure = freezed,}) {
  return _then(ScheduleState(
view: null == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as ScheduleView,anchor: null == anchor ? _self.anchor : anchor // ignore: cast_nullable_to_non_nullable
as DateTime,selectedDay: null == selectedDay ? _self.selectedDay : selectedDay // ignore: cast_nullable_to_non_nullable
as DateTime,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,weekStart: null == weekStart ? _self.weekStart : weekStart // ignore: cast_nullable_to_non_nullable
as int,listFrom: null == listFrom ? _self.listFrom : listFrom // ignore: cast_nullable_to_non_nullable
as DateTime,occurrences: null == occurrences ? _self.occurrences : occurrences // ignore: cast_nullable_to_non_nullable
as List<Occurrence>,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as Map<String, EventCategory>,hasEvents: null == hasEvents ? _self.hasEvents : hasEvents // ignore: cast_nullable_to_non_nullable
as bool,hasReminders: null == hasReminders ? _self.hasReminders : hasReminders // ignore: cast_nullable_to_non_nullable
as bool,hiddenCategories: null == hiddenCategories ? _self.hiddenCategories : hiddenCategories // ignore: cast_nullable_to_non_nullable
as int,remindersFailed: null == remindersFailed ? _self.remindersFailed : remindersFailed // ignore: cast_nullable_to_non_nullable
as bool,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduleState].
extension ScheduleStatePatterns on ScheduleState {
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
