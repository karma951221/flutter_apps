// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventDetailState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventDetailState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'EventDetailState()';
}


}

/// @nodoc
class $EventDetailStateCopyWith<$Res>  {
$EventDetailStateCopyWith(EventDetailState _, $Res Function(EventDetailState) __);
}


/// Adds pattern-matching-related methods to [EventDetailState].
extension EventDetailStatePatterns on EventDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( EventDetailLoading value)?  loading,TResult Function( EventDetailLoaded value)?  loaded,TResult Function( EventDetailGone value)?  gone,TResult Function( EventDetailFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case EventDetailLoading() when loading != null:
return loading(_that);case EventDetailLoaded() when loaded != null:
return loaded(_that);case EventDetailGone() when gone != null:
return gone(_that);case EventDetailFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( EventDetailLoading value)  loading,required TResult Function( EventDetailLoaded value)  loaded,required TResult Function( EventDetailGone value)  gone,required TResult Function( EventDetailFailed value)  failed,}){
final _that = this;
switch (_that) {
case EventDetailLoading():
return loading(_that);case EventDetailLoaded():
return loaded(_that);case EventDetailGone():
return gone(_that);case EventDetailFailed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( EventDetailLoading value)?  loading,TResult? Function( EventDetailLoaded value)?  loaded,TResult? Function( EventDetailGone value)?  gone,TResult? Function( EventDetailFailed value)?  failed,}){
final _that = this;
switch (_that) {
case EventDetailLoading() when loading != null:
return loading(_that);case EventDetailLoaded() when loaded != null:
return loaded(_that);case EventDetailGone() when gone != null:
return gone(_that);case EventDetailFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( ScheduleEvent event,  Occurrence occurrence,  EventCategory category)?  loaded,TResult Function()?  gone,TResult Function()?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case EventDetailLoading() when loading != null:
return loading();case EventDetailLoaded() when loaded != null:
return loaded(_that.event,_that.occurrence,_that.category);case EventDetailGone() when gone != null:
return gone();case EventDetailFailed() when failed != null:
return failed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( ScheduleEvent event,  Occurrence occurrence,  EventCategory category)  loaded,required TResult Function()  gone,required TResult Function()  failed,}) {final _that = this;
switch (_that) {
case EventDetailLoading():
return loading();case EventDetailLoaded():
return loaded(_that.event,_that.occurrence,_that.category);case EventDetailGone():
return gone();case EventDetailFailed():
return failed();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( ScheduleEvent event,  Occurrence occurrence,  EventCategory category)?  loaded,TResult? Function()?  gone,TResult? Function()?  failed,}) {final _that = this;
switch (_that) {
case EventDetailLoading() when loading != null:
return loading();case EventDetailLoaded() when loaded != null:
return loaded(_that.event,_that.occurrence,_that.category);case EventDetailGone() when gone != null:
return gone();case EventDetailFailed() when failed != null:
return failed();case _:
  return null;

}
}

}

/// @nodoc


class EventDetailLoading implements EventDetailState {
  const EventDetailLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventDetailLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'EventDetailState.loading()';
}


}




/// @nodoc


class EventDetailLoaded implements EventDetailState {
  const EventDetailLoaded({required this.event, required this.occurrence, required this.category});
  

 final  ScheduleEvent event;
/// 보이는 내용 — 따로 고친 회차면 그 회차의 것.
 final  Occurrence occurrence;
 final  EventCategory category;

/// Create a copy of EventDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventDetailLoadedCopyWith<EventDetailLoaded> get copyWith => _$EventDetailLoadedCopyWithImpl<EventDetailLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventDetailLoaded&&(identical(other.event, event) || other.event == event)&&(identical(other.occurrence, occurrence) || other.occurrence == occurrence)&&(identical(other.category, category) || other.category == category));
}


@override
int get hashCode => Object.hash(runtimeType,event,occurrence,category);

@override
String toString() {
  return 'EventDetailState.loaded(event: $event, occurrence: $occurrence, category: $category)';
}


}

/// @nodoc
abstract mixin class $EventDetailLoadedCopyWith<$Res> implements $EventDetailStateCopyWith<$Res> {
  factory $EventDetailLoadedCopyWith(EventDetailLoaded value, $Res Function(EventDetailLoaded) _then) = _$EventDetailLoadedCopyWithImpl;
@useResult
$Res call({
 ScheduleEvent event, Occurrence occurrence, EventCategory category
});


$ScheduleEventCopyWith<$Res> get event;$OccurrenceCopyWith<$Res> get occurrence;$EventCategoryCopyWith<$Res> get category;

}
/// @nodoc
class _$EventDetailLoadedCopyWithImpl<$Res>
    implements $EventDetailLoadedCopyWith<$Res> {
  _$EventDetailLoadedCopyWithImpl(this._self, this._then);

  final EventDetailLoaded _self;
  final $Res Function(EventDetailLoaded) _then;

/// Create a copy of EventDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? event = null,Object? occurrence = null,Object? category = null,}) {
  return _then(EventDetailLoaded(
event: null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as ScheduleEvent,occurrence: null == occurrence ? _self.occurrence : occurrence // ignore: cast_nullable_to_non_nullable
as Occurrence,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as EventCategory,
  ));
}

/// Create a copy of EventDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScheduleEventCopyWith<$Res> get event {
  
  return $ScheduleEventCopyWith<$Res>(_self.event, (value) {
    return _then(_self.copyWith(event: value));
  });
}/// Create a copy of EventDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OccurrenceCopyWith<$Res> get occurrence {
  
  return $OccurrenceCopyWith<$Res>(_self.occurrence, (value) {
    return _then(_self.copyWith(occurrence: value));
  });
}/// Create a copy of EventDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventCategoryCopyWith<$Res> get category {
  
  return $EventCategoryCopyWith<$Res>(_self.category, (value) {
    return _then(_self.copyWith(category: value));
  });
}
}

/// @nodoc


class EventDetailGone implements EventDetailState {
  const EventDetailGone();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventDetailGone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'EventDetailState.gone()';
}


}




/// @nodoc


class EventDetailFailed implements EventDetailState {
  const EventDetailFailed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventDetailFailed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'EventDetailState.failed()';
}


}




// dart format on
