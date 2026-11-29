// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'record_interval.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RecordInterval {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecordInterval);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RecordInterval()';
}


}

/// @nodoc
class $RecordIntervalCopyWith<$Res>  {
$RecordIntervalCopyWith(RecordInterval _, $Res Function(RecordInterval) __);
}


/// Adds pattern-matching-related methods to [RecordInterval].
extension RecordIntervalPatterns on RecordInterval {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RecordIntervalNormal value)?  normal,TResult Function( RecordIntervalFixed value)?  fixed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RecordIntervalNormal() when normal != null:
return normal(_that);case RecordIntervalFixed() when fixed != null:
return fixed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RecordIntervalNormal value)  normal,required TResult Function( RecordIntervalFixed value)  fixed,}){
final _that = this;
switch (_that) {
case RecordIntervalNormal():
return normal(_that);case RecordIntervalFixed():
return fixed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RecordIntervalNormal value)?  normal,TResult? Function( RecordIntervalFixed value)?  fixed,}){
final _that = this;
switch (_that) {
case RecordIntervalNormal() when normal != null:
return normal(_that);case RecordIntervalFixed() when fixed != null:
return fixed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  normal,TResult Function( int seconds)?  fixed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RecordIntervalNormal() when normal != null:
return normal();case RecordIntervalFixed() when fixed != null:
return fixed(_that.seconds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  normal,required TResult Function( int seconds)  fixed,}) {final _that = this;
switch (_that) {
case RecordIntervalNormal():
return normal();case RecordIntervalFixed():
return fixed(_that.seconds);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  normal,TResult? Function( int seconds)?  fixed,}) {final _that = this;
switch (_that) {
case RecordIntervalNormal() when normal != null:
return normal();case RecordIntervalFixed() when fixed != null:
return fixed(_that.seconds);case _:
  return null;

}
}

}

/// @nodoc


class RecordIntervalNormal extends RecordInterval {
  const RecordIntervalNormal(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecordIntervalNormal);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RecordInterval.normal()';
}


}




/// @nodoc


class RecordIntervalFixed extends RecordInterval {
  const RecordIntervalFixed(this.seconds): assert(seconds >= RecordInterval.minSeconds && seconds <= RecordInterval.maxSeconds),super._();
  

 final  int seconds;

/// Create a copy of RecordInterval
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecordIntervalFixedCopyWith<RecordIntervalFixed> get copyWith => _$RecordIntervalFixedCopyWithImpl<RecordIntervalFixed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecordIntervalFixed&&(identical(other.seconds, seconds) || other.seconds == seconds));
}


@override
int get hashCode => Object.hash(runtimeType,seconds);

@override
String toString() {
  return 'RecordInterval.fixed(seconds: $seconds)';
}


}

/// @nodoc
abstract mixin class $RecordIntervalFixedCopyWith<$Res> implements $RecordIntervalCopyWith<$Res> {
  factory $RecordIntervalFixedCopyWith(RecordIntervalFixed value, $Res Function(RecordIntervalFixed) _then) = _$RecordIntervalFixedCopyWithImpl;
@useResult
$Res call({
 int seconds
});




}
/// @nodoc
class _$RecordIntervalFixedCopyWithImpl<$Res>
    implements $RecordIntervalFixedCopyWith<$Res> {
  _$RecordIntervalFixedCopyWithImpl(this._self, this._then);

  final RecordIntervalFixed _self;
  final $Res Function(RecordIntervalFixed) _then;

/// Create a copy of RecordInterval
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? seconds = null,}) {
  return _then(RecordIntervalFixed(
null == seconds ? _self.seconds : seconds // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
