// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'day_recap_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DayRecapState {

 DateTime get day; bool get loading; LifeFacts? get facts; LifeAiAvailability? get ai; bool get asking; List<RecapQuestion> get questions; LifeAiError? get questionsError; Map<int, String> get answers; Set<int> get skipped; String get extra; bool get drafting;
/// Create a copy of DayRecapState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayRecapStateCopyWith<DayRecapState> get copyWith => _$DayRecapStateCopyWithImpl<DayRecapState>(this as DayRecapState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayRecapState&&(identical(other.day, day) || other.day == day)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.facts, facts) || other.facts == facts)&&(identical(other.ai, ai) || other.ai == ai)&&(identical(other.asking, asking) || other.asking == asking)&&const DeepCollectionEquality().equals(other.questions, questions)&&(identical(other.questionsError, questionsError) || other.questionsError == questionsError)&&const DeepCollectionEquality().equals(other.answers, answers)&&const DeepCollectionEquality().equals(other.skipped, skipped)&&(identical(other.extra, extra) || other.extra == extra)&&(identical(other.drafting, drafting) || other.drafting == drafting));
}


@override
int get hashCode => Object.hash(runtimeType,day,loading,facts,ai,asking,const DeepCollectionEquality().hash(questions),questionsError,const DeepCollectionEquality().hash(answers),const DeepCollectionEquality().hash(skipped),extra,drafting);



}

/// @nodoc
abstract mixin class $DayRecapStateCopyWith<$Res>  {
  factory $DayRecapStateCopyWith(DayRecapState value, $Res Function(DayRecapState) _then) = _$DayRecapStateCopyWithImpl;
@useResult
$Res call({
 DateTime day, bool loading, LifeFacts? facts, LifeAiAvailability? ai, bool asking, List<RecapQuestion> questions, LifeAiError? questionsError, Map<int, String> answers, Set<int> skipped, String extra, bool drafting
});




}
/// @nodoc
class _$DayRecapStateCopyWithImpl<$Res>
    implements $DayRecapStateCopyWith<$Res> {
  _$DayRecapStateCopyWithImpl(this._self, this._then);

  final DayRecapState _self;
  final $Res Function(DayRecapState) _then;

/// Create a copy of DayRecapState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? loading = null,Object? facts = freezed,Object? ai = freezed,Object? asking = null,Object? questions = null,Object? questionsError = freezed,Object? answers = null,Object? skipped = null,Object? extra = null,Object? drafting = null,}) {
  return _then(DayRecapState(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,facts: freezed == facts ? _self.facts : facts // ignore: cast_nullable_to_non_nullable
as LifeFacts?,ai: freezed == ai ? _self.ai : ai // ignore: cast_nullable_to_non_nullable
as LifeAiAvailability?,asking: null == asking ? _self.asking : asking // ignore: cast_nullable_to_non_nullable
as bool,questions: null == questions ? _self.questions : questions // ignore: cast_nullable_to_non_nullable
as List<RecapQuestion>,questionsError: freezed == questionsError ? _self.questionsError : questionsError // ignore: cast_nullable_to_non_nullable
as LifeAiError?,answers: null == answers ? _self.answers : answers // ignore: cast_nullable_to_non_nullable
as Map<int, String>,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as Set<int>,extra: null == extra ? _self.extra : extra // ignore: cast_nullable_to_non_nullable
as String,drafting: null == drafting ? _self.drafting : drafting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DayRecapState].
extension DayRecapStatePatterns on DayRecapState {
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
