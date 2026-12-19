// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewDetailState {

 ReviewPeriod get period; bool get loading; ReviewData? get data; PeriodReview? get review; LifeAiAvailability? get ai; bool get writing; LifeAiError? get error; bool get tooLittle;
/// Create a copy of ReviewDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewDetailStateCopyWith<ReviewDetailState> get copyWith => _$ReviewDetailStateCopyWithImpl<ReviewDetailState>(this as ReviewDetailState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewDetailState&&(identical(other.period, period) || other.period == period)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.data, data) || other.data == data)&&(identical(other.review, review) || other.review == review)&&(identical(other.ai, ai) || other.ai == ai)&&(identical(other.writing, writing) || other.writing == writing)&&(identical(other.error, error) || other.error == error)&&(identical(other.tooLittle, tooLittle) || other.tooLittle == tooLittle));
}


@override
int get hashCode => Object.hash(runtimeType,period,loading,data,review,ai,writing,error,tooLittle);



}

/// @nodoc
abstract mixin class $ReviewDetailStateCopyWith<$Res>  {
  factory $ReviewDetailStateCopyWith(ReviewDetailState value, $Res Function(ReviewDetailState) _then) = _$ReviewDetailStateCopyWithImpl;
@useResult
$Res call({
 ReviewPeriod period, bool loading, ReviewData? data, PeriodReview? review, LifeAiAvailability? ai, bool writing, LifeAiError? error, bool tooLittle
});




}
/// @nodoc
class _$ReviewDetailStateCopyWithImpl<$Res>
    implements $ReviewDetailStateCopyWith<$Res> {
  _$ReviewDetailStateCopyWithImpl(this._self, this._then);

  final ReviewDetailState _self;
  final $Res Function(ReviewDetailState) _then;

/// Create a copy of ReviewDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? period = null,Object? loading = null,Object? data = freezed,Object? review = freezed,Object? ai = freezed,Object? writing = null,Object? error = freezed,Object? tooLittle = null,}) {
  return _then(ReviewDetailState(
period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as ReviewPeriod,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ReviewData?,review: freezed == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as PeriodReview?,ai: freezed == ai ? _self.ai : ai // ignore: cast_nullable_to_non_nullable
as LifeAiAvailability?,writing: null == writing ? _self.writing : writing // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as LifeAiError?,tooLittle: null == tooLittle ? _self.tooLittle : tooLittle // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewDetailState].
extension ReviewDetailStatePatterns on ReviewDetailState {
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
