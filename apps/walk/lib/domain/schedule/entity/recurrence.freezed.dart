// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recurrence.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MonthlyBy {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyBy);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MonthlyBy()';
}


}

/// @nodoc
class $MonthlyByCopyWith<$Res>  {
$MonthlyByCopyWith(MonthlyBy _, $Res Function(MonthlyBy) __);
}


/// Adds pattern-matching-related methods to [MonthlyBy].
extension MonthlyByPatterns on MonthlyBy {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( MonthlyByDay value)?  day,TResult Function( MonthlyByNthWeekday value)?  nthWeekday,TResult Function( MonthlyByLastDay value)?  lastDay,required TResult orElse(),}){
final _that = this;
switch (_that) {
case MonthlyByDay() when day != null:
return day(_that);case MonthlyByNthWeekday() when nthWeekday != null:
return nthWeekday(_that);case MonthlyByLastDay() when lastDay != null:
return lastDay(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( MonthlyByDay value)  day,required TResult Function( MonthlyByNthWeekday value)  nthWeekday,required TResult Function( MonthlyByLastDay value)  lastDay,}){
final _that = this;
switch (_that) {
case MonthlyByDay():
return day(_that);case MonthlyByNthWeekday():
return nthWeekday(_that);case MonthlyByLastDay():
return lastDay(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( MonthlyByDay value)?  day,TResult? Function( MonthlyByNthWeekday value)?  nthWeekday,TResult? Function( MonthlyByLastDay value)?  lastDay,}){
final _that = this;
switch (_that) {
case MonthlyByDay() when day != null:
return day(_that);case MonthlyByNthWeekday() when nthWeekday != null:
return nthWeekday(_that);case MonthlyByLastDay() when lastDay != null:
return lastDay(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int day)?  day,TResult Function( int nth,  int weekday)?  nthWeekday,TResult Function()?  lastDay,required TResult orElse(),}) {final _that = this;
switch (_that) {
case MonthlyByDay() when day != null:
return day(_that.day);case MonthlyByNthWeekday() when nthWeekday != null:
return nthWeekday(_that.nth,_that.weekday);case MonthlyByLastDay() when lastDay != null:
return lastDay();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int day)  day,required TResult Function( int nth,  int weekday)  nthWeekday,required TResult Function()  lastDay,}) {final _that = this;
switch (_that) {
case MonthlyByDay():
return day(_that.day);case MonthlyByNthWeekday():
return nthWeekday(_that.nth,_that.weekday);case MonthlyByLastDay():
return lastDay();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int day)?  day,TResult? Function( int nth,  int weekday)?  nthWeekday,TResult? Function()?  lastDay,}) {final _that = this;
switch (_that) {
case MonthlyByDay() when day != null:
return day(_that.day);case MonthlyByNthWeekday() when nthWeekday != null:
return nthWeekday(_that.nth,_that.weekday);case MonthlyByLastDay() when lastDay != null:
return lastDay();case _:
  return null;

}
}

}

/// @nodoc


class MonthlyByDay implements MonthlyBy {
  const MonthlyByDay(this.day);
  

 final  int day;

/// Create a copy of MonthlyBy
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthlyByDayCopyWith<MonthlyByDay> get copyWith => _$MonthlyByDayCopyWithImpl<MonthlyByDay>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyByDay&&(identical(other.day, day) || other.day == day));
}


@override
int get hashCode => Object.hash(runtimeType,day);

@override
String toString() {
  return 'MonthlyBy.day(day: $day)';
}


}

/// @nodoc
abstract mixin class $MonthlyByDayCopyWith<$Res> implements $MonthlyByCopyWith<$Res> {
  factory $MonthlyByDayCopyWith(MonthlyByDay value, $Res Function(MonthlyByDay) _then) = _$MonthlyByDayCopyWithImpl;
@useResult
$Res call({
 int day
});




}
/// @nodoc
class _$MonthlyByDayCopyWithImpl<$Res>
    implements $MonthlyByDayCopyWith<$Res> {
  _$MonthlyByDayCopyWithImpl(this._self, this._then);

  final MonthlyByDay _self;
  final $Res Function(MonthlyByDay) _then;

/// Create a copy of MonthlyBy
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? day = null,}) {
  return _then(MonthlyByDay(
null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class MonthlyByNthWeekday implements MonthlyBy {
  const MonthlyByNthWeekday(this.nth, this.weekday);
  

 final  int nth;
 final  int weekday;

/// Create a copy of MonthlyBy
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthlyByNthWeekdayCopyWith<MonthlyByNthWeekday> get copyWith => _$MonthlyByNthWeekdayCopyWithImpl<MonthlyByNthWeekday>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyByNthWeekday&&(identical(other.nth, nth) || other.nth == nth)&&(identical(other.weekday, weekday) || other.weekday == weekday));
}


@override
int get hashCode => Object.hash(runtimeType,nth,weekday);

@override
String toString() {
  return 'MonthlyBy.nthWeekday(nth: $nth, weekday: $weekday)';
}


}

/// @nodoc
abstract mixin class $MonthlyByNthWeekdayCopyWith<$Res> implements $MonthlyByCopyWith<$Res> {
  factory $MonthlyByNthWeekdayCopyWith(MonthlyByNthWeekday value, $Res Function(MonthlyByNthWeekday) _then) = _$MonthlyByNthWeekdayCopyWithImpl;
@useResult
$Res call({
 int nth, int weekday
});




}
/// @nodoc
class _$MonthlyByNthWeekdayCopyWithImpl<$Res>
    implements $MonthlyByNthWeekdayCopyWith<$Res> {
  _$MonthlyByNthWeekdayCopyWithImpl(this._self, this._then);

  final MonthlyByNthWeekday _self;
  final $Res Function(MonthlyByNthWeekday) _then;

/// Create a copy of MonthlyBy
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? nth = null,Object? weekday = null,}) {
  return _then(MonthlyByNthWeekday(
null == nth ? _self.nth : nth // ignore: cast_nullable_to_non_nullable
as int,null == weekday ? _self.weekday : weekday // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class MonthlyByLastDay implements MonthlyBy {
  const MonthlyByLastDay();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyByLastDay);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MonthlyBy.lastDay()';
}


}




/// @nodoc
mixin _$Recurrence {

 RecurFreq get freq; int get interval; Set<int> get weekdays; MonthlyBy? get monthly; int get weekStart; DateTime? get until; int? get count;
/// Create a copy of Recurrence
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecurrenceCopyWith<Recurrence> get copyWith => _$RecurrenceCopyWithImpl<Recurrence>(this as Recurrence, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Recurrence&&(identical(other.freq, freq) || other.freq == freq)&&(identical(other.interval, interval) || other.interval == interval)&&const DeepCollectionEquality().equals(other.weekdays, weekdays)&&(identical(other.monthly, monthly) || other.monthly == monthly)&&(identical(other.weekStart, weekStart) || other.weekStart == weekStart)&&(identical(other.until, until) || other.until == until)&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode => Object.hash(runtimeType,freq,interval,const DeepCollectionEquality().hash(weekdays),monthly,weekStart,until,count);

@override
String toString() {
  return 'Recurrence(freq: $freq, interval: $interval, weekdays: $weekdays, monthly: $monthly, weekStart: $weekStart, until: $until, count: $count)';
}


}

/// @nodoc
abstract mixin class $RecurrenceCopyWith<$Res>  {
  factory $RecurrenceCopyWith(Recurrence value, $Res Function(Recurrence) _then) = _$RecurrenceCopyWithImpl;
@useResult
$Res call({
 RecurFreq freq, int interval, Set<int> weekdays, MonthlyBy? monthly, int weekStart, DateTime? until, int? count
});




}
/// @nodoc
class _$RecurrenceCopyWithImpl<$Res>
    implements $RecurrenceCopyWith<$Res> {
  _$RecurrenceCopyWithImpl(this._self, this._then);

  final Recurrence _self;
  final $Res Function(Recurrence) _then;

/// Create a copy of Recurrence
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? freq = null,Object? interval = null,Object? weekdays = null,Object? monthly = freezed,Object? weekStart = null,Object? until = freezed,Object? count = freezed,}) {
  return _then(Recurrence(
freq: null == freq ? _self.freq : freq // ignore: cast_nullable_to_non_nullable
as RecurFreq,interval: null == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as int,weekdays: null == weekdays ? _self.weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as Set<int>,monthly: freezed == monthly ? _self.monthly : monthly // ignore: cast_nullable_to_non_nullable
as MonthlyBy?,weekStart: null == weekStart ? _self.weekStart : weekStart // ignore: cast_nullable_to_non_nullable
as int,until: freezed == until ? _self.until : until // ignore: cast_nullable_to_non_nullable
as DateTime?,count: freezed == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [Recurrence].
extension RecurrencePatterns on Recurrence {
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
