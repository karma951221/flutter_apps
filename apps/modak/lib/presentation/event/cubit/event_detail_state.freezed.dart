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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( EventDetailLoading value)?  loading,TResult Function( EventDetailFailed value)?  failed,TResult Function( EventDetailLoaded value)?  loaded,required TResult orElse(),}){
final _that = this;
switch (_that) {
case EventDetailLoading() when loading != null:
return loading(_that);case EventDetailFailed() when failed != null:
return failed(_that);case EventDetailLoaded() when loaded != null:
return loaded(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( EventDetailLoading value)  loading,required TResult Function( EventDetailFailed value)  failed,required TResult Function( EventDetailLoaded value)  loaded,}){
final _that = this;
switch (_that) {
case EventDetailLoading():
return loading(_that);case EventDetailFailed():
return failed(_that);case EventDetailLoaded():
return loaded(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( EventDetailLoading value)?  loading,TResult? Function( EventDetailFailed value)?  failed,TResult? Function( EventDetailLoaded value)?  loaded,}){
final _that = this;
switch (_that) {
case EventDetailLoading() when loading != null:
return loading(_that);case EventDetailFailed() when failed != null:
return failed(_that);case EventDetailLoaded() when loaded != null:
return loaded(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( Failure failure)?  failed,TResult Function( ModakEvent event,  List<EventAttendee> attendees,  bool hasStarted,  bool canCancel,  bool busy)?  loaded,required TResult orElse(),}) {final _that = this;
switch (_that) {
case EventDetailLoading() when loading != null:
return loading();case EventDetailFailed() when failed != null:
return failed(_that.failure);case EventDetailLoaded() when loaded != null:
return loaded(_that.event,_that.attendees,_that.hasStarted,_that.canCancel,_that.busy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( Failure failure)  failed,required TResult Function( ModakEvent event,  List<EventAttendee> attendees,  bool hasStarted,  bool canCancel,  bool busy)  loaded,}) {final _that = this;
switch (_that) {
case EventDetailLoading():
return loading();case EventDetailFailed():
return failed(_that.failure);case EventDetailLoaded():
return loaded(_that.event,_that.attendees,_that.hasStarted,_that.canCancel,_that.busy);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( Failure failure)?  failed,TResult? Function( ModakEvent event,  List<EventAttendee> attendees,  bool hasStarted,  bool canCancel,  bool busy)?  loaded,}) {final _that = this;
switch (_that) {
case EventDetailLoading() when loading != null:
return loading();case EventDetailFailed() when failed != null:
return failed(_that.failure);case EventDetailLoaded() when loaded != null:
return loaded(_that.event,_that.attendees,_that.hasStarted,_that.canCancel,_that.busy);case _:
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


class EventDetailFailed implements EventDetailState {
  const EventDetailFailed(this.failure);
  

 final  Failure failure;

/// Create a copy of EventDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventDetailFailedCopyWith<EventDetailFailed> get copyWith => _$EventDetailFailedCopyWithImpl<EventDetailFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventDetailFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'EventDetailState.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $EventDetailFailedCopyWith<$Res> implements $EventDetailStateCopyWith<$Res> {
  factory $EventDetailFailedCopyWith(EventDetailFailed value, $Res Function(EventDetailFailed) _then) = _$EventDetailFailedCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$EventDetailFailedCopyWithImpl<$Res>
    implements $EventDetailFailedCopyWith<$Res> {
  _$EventDetailFailedCopyWithImpl(this._self, this._then);

  final EventDetailFailed _self;
  final $Res Function(EventDetailFailed) _then;

/// Create a copy of EventDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(EventDetailFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of EventDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res> get failure {
  
  return $FailureCopyWith<$Res>(_self.failure, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

/// @nodoc


class EventDetailLoaded implements EventDetailState {
  const EventDetailLoaded({required this.event, required final  List<EventAttendee> attendees, required this.hasStarted, required this.canCancel, this.busy = false}): _attendees = attendees;
  

 final  ModakEvent event;
 final  List<EventAttendee> _attendees;
 List<EventAttendee> get attendees {
  if (_attendees is EqualUnmodifiableListView) return _attendees;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attendees);
}

 final  bool hasStarted;
 final  bool canCancel;
@JsonKey() final  bool busy;

/// Create a copy of EventDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventDetailLoadedCopyWith<EventDetailLoaded> get copyWith => _$EventDetailLoadedCopyWithImpl<EventDetailLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventDetailLoaded&&(identical(other.event, event) || other.event == event)&&const DeepCollectionEquality().equals(other._attendees, _attendees)&&(identical(other.hasStarted, hasStarted) || other.hasStarted == hasStarted)&&(identical(other.canCancel, canCancel) || other.canCancel == canCancel)&&(identical(other.busy, busy) || other.busy == busy));
}


@override
int get hashCode => Object.hash(runtimeType,event,const DeepCollectionEquality().hash(_attendees),hasStarted,canCancel,busy);

@override
String toString() {
  return 'EventDetailState.loaded(event: $event, attendees: $attendees, hasStarted: $hasStarted, canCancel: $canCancel, busy: $busy)';
}


}

/// @nodoc
abstract mixin class $EventDetailLoadedCopyWith<$Res> implements $EventDetailStateCopyWith<$Res> {
  factory $EventDetailLoadedCopyWith(EventDetailLoaded value, $Res Function(EventDetailLoaded) _then) = _$EventDetailLoadedCopyWithImpl;
@useResult
$Res call({
 ModakEvent event, List<EventAttendee> attendees, bool hasStarted, bool canCancel, bool busy
});


$ModakEventCopyWith<$Res> get event;

}
/// @nodoc
class _$EventDetailLoadedCopyWithImpl<$Res>
    implements $EventDetailLoadedCopyWith<$Res> {
  _$EventDetailLoadedCopyWithImpl(this._self, this._then);

  final EventDetailLoaded _self;
  final $Res Function(EventDetailLoaded) _then;

/// Create a copy of EventDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? event = null,Object? attendees = null,Object? hasStarted = null,Object? canCancel = null,Object? busy = null,}) {
  return _then(EventDetailLoaded(
event: null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as ModakEvent,attendees: null == attendees ? _self._attendees : attendees // ignore: cast_nullable_to_non_nullable
as List<EventAttendee>,hasStarted: null == hasStarted ? _self.hasStarted : hasStarted // ignore: cast_nullable_to_non_nullable
as bool,canCancel: null == canCancel ? _self.canCancel : canCancel // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of EventDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ModakEventCopyWith<$Res> get event {
  
  return $ModakEventCopyWith<$Res>(_self.event, (value) {
    return _then(_self.copyWith(event: value));
  });
}
}

// dart format on
