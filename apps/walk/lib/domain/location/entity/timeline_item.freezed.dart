// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'timeline_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TimelineVisit {

 int get number; Stay get stay;
/// Create a copy of TimelineVisit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineVisitCopyWith<TimelineVisit> get copyWith => _$TimelineVisitCopyWithImpl<TimelineVisit>(this as TimelineVisit, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineVisit&&(identical(other.number, number) || other.number == number)&&(identical(other.stay, stay) || other.stay == stay));
}


@override
int get hashCode => Object.hash(runtimeType,number,stay);

@override
String toString() {
  return 'TimelineVisit(number: $number, stay: $stay)';
}


}

/// @nodoc
abstract mixin class $TimelineVisitCopyWith<$Res>  {
  factory $TimelineVisitCopyWith(TimelineVisit value, $Res Function(TimelineVisit) _then) = _$TimelineVisitCopyWithImpl;
@useResult
$Res call({
 int number, Stay stay
});




}
/// @nodoc
class _$TimelineVisitCopyWithImpl<$Res>
    implements $TimelineVisitCopyWith<$Res> {
  _$TimelineVisitCopyWithImpl(this._self, this._then);

  final TimelineVisit _self;
  final $Res Function(TimelineVisit) _then;

/// Create a copy of TimelineVisit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? number = null,Object? stay = null,}) {
  return _then(TimelineVisit(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,stay: null == stay ? _self.stay : stay // ignore: cast_nullable_to_non_nullable
as Stay,
  ));
}

}


/// Adds pattern-matching-related methods to [TimelineVisit].
extension TimelineVisitPatterns on TimelineVisit {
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
mixin _$TimelineItem {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineItem);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TimelineItem()';
}


}

/// @nodoc
class $TimelineItemCopyWith<$Res>  {
$TimelineItemCopyWith(TimelineItem _, $Res Function(TimelineItem) __);
}


/// Adds pattern-matching-related methods to [TimelineItem].
extension TimelineItemPatterns on TimelineItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TimelineStay value)?  stay,TResult Function( TimelineMove value)?  move,TResult Function( TimelineGap value)?  gap,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TimelineStay() when stay != null:
return stay(_that);case TimelineMove() when move != null:
return move(_that);case TimelineGap() when gap != null:
return gap(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TimelineStay value)  stay,required TResult Function( TimelineMove value)  move,required TResult Function( TimelineGap value)  gap,}){
final _that = this;
switch (_that) {
case TimelineStay():
return stay(_that);case TimelineMove():
return move(_that);case TimelineGap():
return gap(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TimelineStay value)?  stay,TResult? Function( TimelineMove value)?  move,TResult? Function( TimelineGap value)?  gap,}){
final _that = this;
switch (_that) {
case TimelineStay() when stay != null:
return stay(_that);case TimelineMove() when move != null:
return move(_that);case TimelineGap() when gap != null:
return gap(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( TimelineVisit visit)?  stay,TResult Function( TimelineVisit? from,  TimelineVisit? to,  DateTime start,  DateTime end,  double meters,  List<List<LocationPoint>> paths)?  move,TResult Function( DateTime start,  DateTime end)?  gap,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TimelineStay() when stay != null:
return stay(_that.visit);case TimelineMove() when move != null:
return move(_that.from,_that.to,_that.start,_that.end,_that.meters,_that.paths);case TimelineGap() when gap != null:
return gap(_that.start,_that.end);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( TimelineVisit visit)  stay,required TResult Function( TimelineVisit? from,  TimelineVisit? to,  DateTime start,  DateTime end,  double meters,  List<List<LocationPoint>> paths)  move,required TResult Function( DateTime start,  DateTime end)  gap,}) {final _that = this;
switch (_that) {
case TimelineStay():
return stay(_that.visit);case TimelineMove():
return move(_that.from,_that.to,_that.start,_that.end,_that.meters,_that.paths);case TimelineGap():
return gap(_that.start,_that.end);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( TimelineVisit visit)?  stay,TResult? Function( TimelineVisit? from,  TimelineVisit? to,  DateTime start,  DateTime end,  double meters,  List<List<LocationPoint>> paths)?  move,TResult? Function( DateTime start,  DateTime end)?  gap,}) {final _that = this;
switch (_that) {
case TimelineStay() when stay != null:
return stay(_that.visit);case TimelineMove() when move != null:
return move(_that.from,_that.to,_that.start,_that.end,_that.meters,_that.paths);case TimelineGap() when gap != null:
return gap(_that.start,_that.end);case _:
  return null;

}
}

}

/// @nodoc


class TimelineStay extends TimelineItem {
  const TimelineStay(this.visit): super._();
  

 final  TimelineVisit visit;

/// Create a copy of TimelineItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineStayCopyWith<TimelineStay> get copyWith => _$TimelineStayCopyWithImpl<TimelineStay>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineStay&&(identical(other.visit, visit) || other.visit == visit));
}


@override
int get hashCode => Object.hash(runtimeType,visit);

@override
String toString() {
  return 'TimelineItem.stay(visit: $visit)';
}


}

/// @nodoc
abstract mixin class $TimelineStayCopyWith<$Res> implements $TimelineItemCopyWith<$Res> {
  factory $TimelineStayCopyWith(TimelineStay value, $Res Function(TimelineStay) _then) = _$TimelineStayCopyWithImpl;
@useResult
$Res call({
 TimelineVisit visit
});


$TimelineVisitCopyWith<$Res> get visit;

}
/// @nodoc
class _$TimelineStayCopyWithImpl<$Res>
    implements $TimelineStayCopyWith<$Res> {
  _$TimelineStayCopyWithImpl(this._self, this._then);

  final TimelineStay _self;
  final $Res Function(TimelineStay) _then;

/// Create a copy of TimelineItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? visit = null,}) {
  return _then(TimelineStay(
null == visit ? _self.visit : visit // ignore: cast_nullable_to_non_nullable
as TimelineVisit,
  ));
}

/// Create a copy of TimelineItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimelineVisitCopyWith<$Res> get visit {
  
  return $TimelineVisitCopyWith<$Res>(_self.visit, (value) {
    return _then(_self.copyWith(visit: value));
  });
}
}

/// @nodoc


class TimelineMove extends TimelineItem {
  const TimelineMove({required this.from, required this.to, required this.start, required this.end, required this.meters, required final  List<List<LocationPoint>> paths}): _paths = paths,super._();
  

 final  TimelineVisit? from;
 final  TimelineVisit? to;
 final  DateTime start;
 final  DateTime end;
 final  double meters;
 final  List<List<LocationPoint>> _paths;
 List<List<LocationPoint>> get paths {
  if (_paths is EqualUnmodifiableListView) return _paths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_paths);
}


/// Create a copy of TimelineItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineMoveCopyWith<TimelineMove> get copyWith => _$TimelineMoveCopyWithImpl<TimelineMove>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineMove&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.meters, meters) || other.meters == meters)&&const DeepCollectionEquality().equals(other._paths, _paths));
}


@override
int get hashCode => Object.hash(runtimeType,from,to,start,end,meters,const DeepCollectionEquality().hash(_paths));

@override
String toString() {
  return 'TimelineItem.move(from: $from, to: $to, start: $start, end: $end, meters: $meters, paths: $paths)';
}


}

/// @nodoc
abstract mixin class $TimelineMoveCopyWith<$Res> implements $TimelineItemCopyWith<$Res> {
  factory $TimelineMoveCopyWith(TimelineMove value, $Res Function(TimelineMove) _then) = _$TimelineMoveCopyWithImpl;
@useResult
$Res call({
 TimelineVisit? from, TimelineVisit? to, DateTime start, DateTime end, double meters, List<List<LocationPoint>> paths
});


$TimelineVisitCopyWith<$Res>? get from;$TimelineVisitCopyWith<$Res>? get to;

}
/// @nodoc
class _$TimelineMoveCopyWithImpl<$Res>
    implements $TimelineMoveCopyWith<$Res> {
  _$TimelineMoveCopyWithImpl(this._self, this._then);

  final TimelineMove _self;
  final $Res Function(TimelineMove) _then;

/// Create a copy of TimelineItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? from = freezed,Object? to = freezed,Object? start = null,Object? end = null,Object? meters = null,Object? paths = null,}) {
  return _then(TimelineMove(
from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as TimelineVisit?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as TimelineVisit?,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,meters: null == meters ? _self.meters : meters // ignore: cast_nullable_to_non_nullable
as double,paths: null == paths ? _self._paths : paths // ignore: cast_nullable_to_non_nullable
as List<List<LocationPoint>>,
  ));
}

/// Create a copy of TimelineItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimelineVisitCopyWith<$Res>? get from {
    if (_self.from == null) {
    return null;
  }

  return $TimelineVisitCopyWith<$Res>(_self.from!, (value) {
    return _then(_self.copyWith(from: value));
  });
}/// Create a copy of TimelineItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimelineVisitCopyWith<$Res>? get to {
    if (_self.to == null) {
    return null;
  }

  return $TimelineVisitCopyWith<$Res>(_self.to!, (value) {
    return _then(_self.copyWith(to: value));
  });
}
}

/// @nodoc


class TimelineGap extends TimelineItem {
  const TimelineGap({required this.start, required this.end}): super._();
  

 final  DateTime start;
 final  DateTime end;

/// Create a copy of TimelineItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineGapCopyWith<TimelineGap> get copyWith => _$TimelineGapCopyWithImpl<TimelineGap>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineGap&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end));
}


@override
int get hashCode => Object.hash(runtimeType,start,end);

@override
String toString() {
  return 'TimelineItem.gap(start: $start, end: $end)';
}


}

/// @nodoc
abstract mixin class $TimelineGapCopyWith<$Res> implements $TimelineItemCopyWith<$Res> {
  factory $TimelineGapCopyWith(TimelineGap value, $Res Function(TimelineGap) _then) = _$TimelineGapCopyWithImpl;
@useResult
$Res call({
 DateTime start, DateTime end
});




}
/// @nodoc
class _$TimelineGapCopyWithImpl<$Res>
    implements $TimelineGapCopyWith<$Res> {
  _$TimelineGapCopyWithImpl(this._self, this._then);

  final TimelineGap _self;
  final $Res Function(TimelineGap) _then;

/// Create a copy of TimelineItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? start = null,Object? end = null,}) {
  return _then(TimelineGap(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
