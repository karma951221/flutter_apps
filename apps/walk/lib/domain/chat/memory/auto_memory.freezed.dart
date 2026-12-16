// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auto_memory.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MemorizeNowResult {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemorizeNowResult);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MemorizeNowResult()';
}


}

/// @nodoc
class $MemorizeNowResultCopyWith<$Res>  {
$MemorizeNowResultCopyWith(MemorizeNowResult _, $Res Function(MemorizeNowResult) __);
}


/// Adds pattern-matching-related methods to [MemorizeNowResult].
extension MemorizeNowResultPatterns on MemorizeNowResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( MemorizeNowUnavailable value)?  unavailable,TResult Function( MemorizeNowDone value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case MemorizeNowUnavailable() when unavailable != null:
return unavailable(_that);case MemorizeNowDone() when done != null:
return done(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( MemorizeNowUnavailable value)  unavailable,required TResult Function( MemorizeNowDone value)  done,}){
final _that = this;
switch (_that) {
case MemorizeNowUnavailable():
return unavailable(_that);case MemorizeNowDone():
return done(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( MemorizeNowUnavailable value)?  unavailable,TResult? Function( MemorizeNowDone value)?  done,}){
final _that = this;
switch (_that) {
case MemorizeNowUnavailable() when unavailable != null:
return unavailable(_that);case MemorizeNowDone() when done != null:
return done(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  unavailable,TResult Function( MemorizeOutcome outcome)?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case MemorizeNowUnavailable() when unavailable != null:
return unavailable();case MemorizeNowDone() when done != null:
return done(_that.outcome);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  unavailable,required TResult Function( MemorizeOutcome outcome)  done,}) {final _that = this;
switch (_that) {
case MemorizeNowUnavailable():
return unavailable();case MemorizeNowDone():
return done(_that.outcome);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  unavailable,TResult? Function( MemorizeOutcome outcome)?  done,}) {final _that = this;
switch (_that) {
case MemorizeNowUnavailable() when unavailable != null:
return unavailable();case MemorizeNowDone() when done != null:
return done(_that.outcome);case _:
  return null;

}
}

}

/// @nodoc


class MemorizeNowUnavailable implements MemorizeNowResult {
  const MemorizeNowUnavailable();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemorizeNowUnavailable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MemorizeNowResult.unavailable()';
}


}




/// @nodoc


class MemorizeNowDone implements MemorizeNowResult {
  const MemorizeNowDone(this.outcome);
  

 final  MemorizeOutcome outcome;

/// Create a copy of MemorizeNowResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemorizeNowDoneCopyWith<MemorizeNowDone> get copyWith => _$MemorizeNowDoneCopyWithImpl<MemorizeNowDone>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemorizeNowDone&&(identical(other.outcome, outcome) || other.outcome == outcome));
}


@override
int get hashCode => Object.hash(runtimeType,outcome);

@override
String toString() {
  return 'MemorizeNowResult.done(outcome: $outcome)';
}


}

/// @nodoc
abstract mixin class $MemorizeNowDoneCopyWith<$Res> implements $MemorizeNowResultCopyWith<$Res> {
  factory $MemorizeNowDoneCopyWith(MemorizeNowDone value, $Res Function(MemorizeNowDone) _then) = _$MemorizeNowDoneCopyWithImpl;
@useResult
$Res call({
 MemorizeOutcome outcome
});


$MemorizeOutcomeCopyWith<$Res> get outcome;

}
/// @nodoc
class _$MemorizeNowDoneCopyWithImpl<$Res>
    implements $MemorizeNowDoneCopyWith<$Res> {
  _$MemorizeNowDoneCopyWithImpl(this._self, this._then);

  final MemorizeNowDone _self;
  final $Res Function(MemorizeNowDone) _then;

/// Create a copy of MemorizeNowResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? outcome = null,}) {
  return _then(MemorizeNowDone(
null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as MemorizeOutcome,
  ));
}

/// Create a copy of MemorizeNowResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemorizeOutcomeCopyWith<$Res> get outcome {
  
  return $MemorizeOutcomeCopyWith<$Res>(_self.outcome, (value) {
    return _then(_self.copyWith(outcome: value));
  });
}
}

// dart format on
