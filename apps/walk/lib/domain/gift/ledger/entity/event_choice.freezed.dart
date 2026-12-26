// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_choice.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventChoice {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventChoice);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'EventChoice()';
}


}

/// @nodoc
class $EventChoiceCopyWith<$Res>  {
$EventChoiceCopyWith(EventChoice _, $Res Function(EventChoice) __);
}


/// Adds pattern-matching-related methods to [EventChoice].
extension EventChoicePatterns on EventChoice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AutoEvent value)?  auto,TResult Function( ExistingEvent value)?  existing,TResult Function( NewEvent value)?  create,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AutoEvent() when auto != null:
return auto(_that);case ExistingEvent() when existing != null:
return existing(_that);case NewEvent() when create != null:
return create(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AutoEvent value)  auto,required TResult Function( ExistingEvent value)  existing,required TResult Function( NewEvent value)  create,}){
final _that = this;
switch (_that) {
case AutoEvent():
return auto(_that);case ExistingEvent():
return existing(_that);case NewEvent():
return create(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AutoEvent value)?  auto,TResult? Function( ExistingEvent value)?  existing,TResult? Function( NewEvent value)?  create,}){
final _that = this;
switch (_that) {
case AutoEvent() when auto != null:
return auto(_that);case ExistingEvent() when existing != null:
return existing(_that);case NewEvent() when create != null:
return create(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( CalendarDate date)?  auto,TResult Function( String eventId)?  existing,TResult Function( CalendarDate date,  String title)?  create,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AutoEvent() when auto != null:
return auto(_that.date);case ExistingEvent() when existing != null:
return existing(_that.eventId);case NewEvent() when create != null:
return create(_that.date,_that.title);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( CalendarDate date)  auto,required TResult Function( String eventId)  existing,required TResult Function( CalendarDate date,  String title)  create,}) {final _that = this;
switch (_that) {
case AutoEvent():
return auto(_that.date);case ExistingEvent():
return existing(_that.eventId);case NewEvent():
return create(_that.date,_that.title);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( CalendarDate date)?  auto,TResult? Function( String eventId)?  existing,TResult? Function( CalendarDate date,  String title)?  create,}) {final _that = this;
switch (_that) {
case AutoEvent() when auto != null:
return auto(_that.date);case ExistingEvent() when existing != null:
return existing(_that.eventId);case NewEvent() when create != null:
return create(_that.date,_that.title);case _:
  return null;

}
}

}

/// @nodoc


class AutoEvent implements EventChoice {
  const AutoEvent(this.date);
  

 final  CalendarDate date;

/// Create a copy of EventChoice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AutoEventCopyWith<AutoEvent> get copyWith => _$AutoEventCopyWithImpl<AutoEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutoEvent&&(identical(other.date, date) || other.date == date));
}


@override
int get hashCode => Object.hash(runtimeType,date);

@override
String toString() {
  return 'EventChoice.auto(date: $date)';
}


}

/// @nodoc
abstract mixin class $AutoEventCopyWith<$Res> implements $EventChoiceCopyWith<$Res> {
  factory $AutoEventCopyWith(AutoEvent value, $Res Function(AutoEvent) _then) = _$AutoEventCopyWithImpl;
@useResult
$Res call({
 CalendarDate date
});




}
/// @nodoc
class _$AutoEventCopyWithImpl<$Res>
    implements $AutoEventCopyWith<$Res> {
  _$AutoEventCopyWithImpl(this._self, this._then);

  final AutoEvent _self;
  final $Res Function(AutoEvent) _then;

/// Create a copy of EventChoice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? date = null,}) {
  return _then(AutoEvent(
null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as CalendarDate,
  ));
}


}

/// @nodoc


class ExistingEvent implements EventChoice {
  const ExistingEvent(this.eventId);
  

 final  String eventId;

/// Create a copy of EventChoice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExistingEventCopyWith<ExistingEvent> get copyWith => _$ExistingEventCopyWithImpl<ExistingEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExistingEvent&&(identical(other.eventId, eventId) || other.eventId == eventId));
}


@override
int get hashCode => Object.hash(runtimeType,eventId);

@override
String toString() {
  return 'EventChoice.existing(eventId: $eventId)';
}


}

/// @nodoc
abstract mixin class $ExistingEventCopyWith<$Res> implements $EventChoiceCopyWith<$Res> {
  factory $ExistingEventCopyWith(ExistingEvent value, $Res Function(ExistingEvent) _then) = _$ExistingEventCopyWithImpl;
@useResult
$Res call({
 String eventId
});




}
/// @nodoc
class _$ExistingEventCopyWithImpl<$Res>
    implements $ExistingEventCopyWith<$Res> {
  _$ExistingEventCopyWithImpl(this._self, this._then);

  final ExistingEvent _self;
  final $Res Function(ExistingEvent) _then;

/// Create a copy of EventChoice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? eventId = null,}) {
  return _then(ExistingEvent(
null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class NewEvent implements EventChoice {
  const NewEvent({required this.date, required this.title});
  

 final  CalendarDate date;
 final  String title;

/// Create a copy of EventChoice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewEventCopyWith<NewEvent> get copyWith => _$NewEventCopyWithImpl<NewEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewEvent&&(identical(other.date, date) || other.date == date)&&(identical(other.title, title) || other.title == title));
}


@override
int get hashCode => Object.hash(runtimeType,date,title);

@override
String toString() {
  return 'EventChoice.create(date: $date, title: $title)';
}


}

/// @nodoc
abstract mixin class $NewEventCopyWith<$Res> implements $EventChoiceCopyWith<$Res> {
  factory $NewEventCopyWith(NewEvent value, $Res Function(NewEvent) _then) = _$NewEventCopyWithImpl;
@useResult
$Res call({
 CalendarDate date, String title
});




}
/// @nodoc
class _$NewEventCopyWithImpl<$Res>
    implements $NewEventCopyWith<$Res> {
  _$NewEventCopyWithImpl(this._self, this._then);

  final NewEvent _self;
  final $Res Function(NewEvent) _then;

/// Create a copy of EventChoice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? date = null,Object? title = null,}) {
  return _then(NewEvent(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as CalendarDate,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
