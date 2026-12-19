// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_writer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewWriteResult {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewWriteResult);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ReviewWriteResult()';
}


}

/// @nodoc
class $ReviewWriteResultCopyWith<$Res>  {
$ReviewWriteResultCopyWith(ReviewWriteResult _, $Res Function(ReviewWriteResult) __);
}


/// Adds pattern-matching-related methods to [ReviewWriteResult].
extension ReviewWriteResultPatterns on ReviewWriteResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ReviewWritten value)?  written,TResult Function( ReviewTooLittle value)?  tooLittle,TResult Function( ReviewFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ReviewWritten() when written != null:
return written(_that);case ReviewTooLittle() when tooLittle != null:
return tooLittle(_that);case ReviewFailed() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ReviewWritten value)  written,required TResult Function( ReviewTooLittle value)  tooLittle,required TResult Function( ReviewFailed value)  failed,}){
final _that = this;
switch (_that) {
case ReviewWritten():
return written(_that);case ReviewTooLittle():
return tooLittle(_that);case ReviewFailed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ReviewWritten value)?  written,TResult? Function( ReviewTooLittle value)?  tooLittle,TResult? Function( ReviewFailed value)?  failed,}){
final _that = this;
switch (_that) {
case ReviewWritten() when written != null:
return written(_that);case ReviewTooLittle() when tooLittle != null:
return tooLittle(_that);case ReviewFailed() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( PeriodReview review)?  written,TResult Function()?  tooLittle,TResult Function( LifeAiError error)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ReviewWritten() when written != null:
return written(_that.review);case ReviewTooLittle() when tooLittle != null:
return tooLittle();case ReviewFailed() when failed != null:
return failed(_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( PeriodReview review)  written,required TResult Function()  tooLittle,required TResult Function( LifeAiError error)  failed,}) {final _that = this;
switch (_that) {
case ReviewWritten():
return written(_that.review);case ReviewTooLittle():
return tooLittle();case ReviewFailed():
return failed(_that.error);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( PeriodReview review)?  written,TResult? Function()?  tooLittle,TResult? Function( LifeAiError error)?  failed,}) {final _that = this;
switch (_that) {
case ReviewWritten() when written != null:
return written(_that.review);case ReviewTooLittle() when tooLittle != null:
return tooLittle();case ReviewFailed() when failed != null:
return failed(_that.error);case _:
  return null;

}
}

}

/// @nodoc


class ReviewWritten implements ReviewWriteResult {
  const ReviewWritten(this.review);
  

 final  PeriodReview review;

/// Create a copy of ReviewWriteResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewWrittenCopyWith<ReviewWritten> get copyWith => _$ReviewWrittenCopyWithImpl<ReviewWritten>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewWritten&&(identical(other.review, review) || other.review == review));
}


@override
int get hashCode => Object.hash(runtimeType,review);

@override
String toString() {
  return 'ReviewWriteResult.written(review: $review)';
}


}

/// @nodoc
abstract mixin class $ReviewWrittenCopyWith<$Res> implements $ReviewWriteResultCopyWith<$Res> {
  factory $ReviewWrittenCopyWith(ReviewWritten value, $Res Function(ReviewWritten) _then) = _$ReviewWrittenCopyWithImpl;
@useResult
$Res call({
 PeriodReview review
});




}
/// @nodoc
class _$ReviewWrittenCopyWithImpl<$Res>
    implements $ReviewWrittenCopyWith<$Res> {
  _$ReviewWrittenCopyWithImpl(this._self, this._then);

  final ReviewWritten _self;
  final $Res Function(ReviewWritten) _then;

/// Create a copy of ReviewWriteResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? review = null,}) {
  return _then(ReviewWritten(
null == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as PeriodReview,
  ));
}


}

/// @nodoc


class ReviewTooLittle implements ReviewWriteResult {
  const ReviewTooLittle();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewTooLittle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ReviewWriteResult.tooLittle()';
}


}




/// @nodoc


class ReviewFailed implements ReviewWriteResult {
  const ReviewFailed(this.error);
  

 final  LifeAiError error;

/// Create a copy of ReviewWriteResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewFailedCopyWith<ReviewFailed> get copyWith => _$ReviewFailedCopyWithImpl<ReviewFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewFailed&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,error);

@override
String toString() {
  return 'ReviewWriteResult.failed(error: $error)';
}


}

/// @nodoc
abstract mixin class $ReviewFailedCopyWith<$Res> implements $ReviewWriteResultCopyWith<$Res> {
  factory $ReviewFailedCopyWith(ReviewFailed value, $Res Function(ReviewFailed) _then) = _$ReviewFailedCopyWithImpl;
@useResult
$Res call({
 LifeAiError error
});




}
/// @nodoc
class _$ReviewFailedCopyWithImpl<$Res>
    implements $ReviewFailedCopyWith<$Res> {
  _$ReviewFailedCopyWithImpl(this._self, this._then);

  final ReviewFailed _self;
  final $Res Function(ReviewFailed) _then;

/// Create a copy of ReviewWriteResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(ReviewFailed(
null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as LifeAiError,
  ));
}


}

// dart format on
