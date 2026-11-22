// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_edit_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GroupEditState {

 GroupEditStatus get status; List<Interest> get interests; String? get interestSlug; int get memberLimit; Group? get group; Failure? get failure; String? get savedId; CoverChange get cover; bool get pickingCover; Failure? get coverFailure;
/// Create a copy of GroupEditState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupEditStateCopyWith<GroupEditState> get copyWith => _$GroupEditStateCopyWithImpl<GroupEditState>(this as GroupEditState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupEditState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.interests, interests)&&(identical(other.interestSlug, interestSlug) || other.interestSlug == interestSlug)&&(identical(other.memberLimit, memberLimit) || other.memberLimit == memberLimit)&&(identical(other.group, group) || other.group == group)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.savedId, savedId) || other.savedId == savedId)&&(identical(other.cover, cover) || other.cover == cover)&&(identical(other.pickingCover, pickingCover) || other.pickingCover == pickingCover)&&(identical(other.coverFailure, coverFailure) || other.coverFailure == coverFailure));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(interests),interestSlug,memberLimit,group,failure,savedId,cover,pickingCover,coverFailure);

@override
String toString() {
  return 'GroupEditState(status: $status, interests: $interests, interestSlug: $interestSlug, memberLimit: $memberLimit, group: $group, failure: $failure, savedId: $savedId, cover: $cover, pickingCover: $pickingCover, coverFailure: $coverFailure)';
}


}

/// @nodoc
abstract mixin class $GroupEditStateCopyWith<$Res>  {
  factory $GroupEditStateCopyWith(GroupEditState value, $Res Function(GroupEditState) _then) = _$GroupEditStateCopyWithImpl;
@useResult
$Res call({
 GroupEditStatus status, List<Interest> interests, String? interestSlug, int memberLimit, Group? group, Failure? failure, String? savedId, CoverChange cover, bool pickingCover, Failure? coverFailure
});




}
/// @nodoc
class _$GroupEditStateCopyWithImpl<$Res>
    implements $GroupEditStateCopyWith<$Res> {
  _$GroupEditStateCopyWithImpl(this._self, this._then);

  final GroupEditState _self;
  final $Res Function(GroupEditState) _then;

/// Create a copy of GroupEditState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? interests = null,Object? interestSlug = freezed,Object? memberLimit = null,Object? group = freezed,Object? failure = freezed,Object? savedId = freezed,Object? cover = null,Object? pickingCover = null,Object? coverFailure = freezed,}) {
  return _then(GroupEditState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GroupEditStatus,interests: null == interests ? _self.interests : interests // ignore: cast_nullable_to_non_nullable
as List<Interest>,interestSlug: freezed == interestSlug ? _self.interestSlug : interestSlug // ignore: cast_nullable_to_non_nullable
as String?,memberLimit: null == memberLimit ? _self.memberLimit : memberLimit // ignore: cast_nullable_to_non_nullable
as int,group: freezed == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as Group?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,savedId: freezed == savedId ? _self.savedId : savedId // ignore: cast_nullable_to_non_nullable
as String?,cover: null == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as CoverChange,pickingCover: null == pickingCover ? _self.pickingCover : pickingCover // ignore: cast_nullable_to_non_nullable
as bool,coverFailure: freezed == coverFailure ? _self.coverFailure : coverFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [GroupEditState].
extension GroupEditStatePatterns on GroupEditState {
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
