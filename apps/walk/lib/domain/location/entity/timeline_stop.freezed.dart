// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'timeline_stop.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TimelineStop {

 double get lat; double get lng; List<TimelineVisit> get visits; bool get isStart; bool get isEnd; bool get isNow; DateTime get at;
/// Create a copy of TimelineStop
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineStopCopyWith<TimelineStop> get copyWith => _$TimelineStopCopyWithImpl<TimelineStop>(this as TimelineStop, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineStop&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&const DeepCollectionEquality().equals(other.visits, visits)&&(identical(other.isStart, isStart) || other.isStart == isStart)&&(identical(other.isEnd, isEnd) || other.isEnd == isEnd)&&(identical(other.isNow, isNow) || other.isNow == isNow)&&(identical(other.at, at) || other.at == at));
}


@override
int get hashCode => Object.hash(runtimeType,lat,lng,const DeepCollectionEquality().hash(visits),isStart,isEnd,isNow,at);

@override
String toString() {
  return 'TimelineStop(lat: $lat, lng: $lng, visits: $visits, isStart: $isStart, isEnd: $isEnd, isNow: $isNow, at: $at)';
}


}

/// @nodoc
abstract mixin class $TimelineStopCopyWith<$Res>  {
  factory $TimelineStopCopyWith(TimelineStop value, $Res Function(TimelineStop) _then) = _$TimelineStopCopyWithImpl;
@useResult
$Res call({
 double lat, double lng, List<TimelineVisit> visits, DateTime at, bool isStart, bool isEnd, bool isNow
});




}
/// @nodoc
class _$TimelineStopCopyWithImpl<$Res>
    implements $TimelineStopCopyWith<$Res> {
  _$TimelineStopCopyWithImpl(this._self, this._then);

  final TimelineStop _self;
  final $Res Function(TimelineStop) _then;

/// Create a copy of TimelineStop
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lat = null,Object? lng = null,Object? visits = null,Object? at = null,Object? isStart = null,Object? isEnd = null,Object? isNow = null,}) {
  return _then(TimelineStop(
lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,visits: null == visits ? _self.visits : visits // ignore: cast_nullable_to_non_nullable
as List<TimelineVisit>,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,isStart: null == isStart ? _self.isStart : isStart // ignore: cast_nullable_to_non_nullable
as bool,isEnd: null == isEnd ? _self.isEnd : isEnd // ignore: cast_nullable_to_non_nullable
as bool,isNow: null == isNow ? _self.isNow : isNow // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TimelineStop].
extension TimelineStopPatterns on TimelineStop {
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
