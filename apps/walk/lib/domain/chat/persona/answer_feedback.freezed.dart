// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'answer_feedback.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AnswerFeedback {

 AnswerRating get rating; List<AnswerDislikeReason> get reasons; String? get note; DateTime get ratedAt;
/// Create a copy of AnswerFeedback
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnswerFeedbackCopyWith<AnswerFeedback> get copyWith => _$AnswerFeedbackCopyWithImpl<AnswerFeedback>(this as AnswerFeedback, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnswerFeedback&&(identical(other.rating, rating) || other.rating == rating)&&const DeepCollectionEquality().equals(other.reasons, reasons)&&(identical(other.note, note) || other.note == note)&&(identical(other.ratedAt, ratedAt) || other.ratedAt == ratedAt));
}


@override
int get hashCode => Object.hash(runtimeType,rating,const DeepCollectionEquality().hash(reasons),note,ratedAt);



}

/// @nodoc
abstract mixin class $AnswerFeedbackCopyWith<$Res>  {
  factory $AnswerFeedbackCopyWith(AnswerFeedback value, $Res Function(AnswerFeedback) _then) = _$AnswerFeedbackCopyWithImpl;
@useResult
$Res call({
 AnswerRating rating, List<AnswerDislikeReason> reasons, String? note, DateTime ratedAt
});




}
/// @nodoc
class _$AnswerFeedbackCopyWithImpl<$Res>
    implements $AnswerFeedbackCopyWith<$Res> {
  _$AnswerFeedbackCopyWithImpl(this._self, this._then);

  final AnswerFeedback _self;
  final $Res Function(AnswerFeedback) _then;

/// Create a copy of AnswerFeedback
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rating = null,Object? reasons = null,Object? note = freezed,Object? ratedAt = null,}) {
  return _then(AnswerFeedback(
rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as AnswerRating,reasons: null == reasons ? _self.reasons : reasons // ignore: cast_nullable_to_non_nullable
as List<AnswerDislikeReason>,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,ratedAt: null == ratedAt ? _self.ratedAt : ratedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [AnswerFeedback].
extension AnswerFeedbackPatterns on AnswerFeedback {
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
