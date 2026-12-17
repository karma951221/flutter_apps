// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_usage_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChatUsageState {

 ChatUsagePeriod get period; List<ChatCostBucket> get buckets; int get selected; ChatUsageWikiStats get wiki; bool get loading; bool get failed;
/// Create a copy of ChatUsageState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatUsageStateCopyWith<ChatUsageState> get copyWith => _$ChatUsageStateCopyWithImpl<ChatUsageState>(this as ChatUsageState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatUsageState&&(identical(other.period, period) || other.period == period)&&const DeepCollectionEquality().equals(other.buckets, buckets)&&(identical(other.selected, selected) || other.selected == selected)&&(identical(other.wiki, wiki) || other.wiki == wiki)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.failed, failed) || other.failed == failed));
}


@override
int get hashCode => Object.hash(runtimeType,period,const DeepCollectionEquality().hash(buckets),selected,wiki,loading,failed);

@override
String toString() {
  return 'ChatUsageState(period: $period, buckets: $buckets, selected: $selected, wiki: $wiki, loading: $loading, failed: $failed)';
}


}

/// @nodoc
abstract mixin class $ChatUsageStateCopyWith<$Res>  {
  factory $ChatUsageStateCopyWith(ChatUsageState value, $Res Function(ChatUsageState) _then) = _$ChatUsageStateCopyWithImpl;
@useResult
$Res call({
 ChatUsagePeriod period, List<ChatCostBucket> buckets, int selected, ChatUsageWikiStats wiki, bool loading, bool failed
});




}
/// @nodoc
class _$ChatUsageStateCopyWithImpl<$Res>
    implements $ChatUsageStateCopyWith<$Res> {
  _$ChatUsageStateCopyWithImpl(this._self, this._then);

  final ChatUsageState _self;
  final $Res Function(ChatUsageState) _then;

/// Create a copy of ChatUsageState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? period = null,Object? buckets = null,Object? selected = null,Object? wiki = null,Object? loading = null,Object? failed = null,}) {
  return _then(ChatUsageState(
period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as ChatUsagePeriod,buckets: null == buckets ? _self.buckets : buckets // ignore: cast_nullable_to_non_nullable
as List<ChatCostBucket>,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as int,wiki: null == wiki ? _self.wiki : wiki // ignore: cast_nullable_to_non_nullable
as ChatUsageWikiStats,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatUsageState].
extension ChatUsageStatePatterns on ChatUsageState {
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
