// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_members_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GroupMembersState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupMembersState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GroupMembersState()';
}


}

/// @nodoc
class $GroupMembersStateCopyWith<$Res>  {
$GroupMembersStateCopyWith(GroupMembersState _, $Res Function(GroupMembersState) __);
}


/// Adds pattern-matching-related methods to [GroupMembersState].
extension GroupMembersStatePatterns on GroupMembersState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( GroupMembersLoading value)?  loading,TResult Function( GroupMembersLoaded value)?  loaded,TResult Function( GroupMembersFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case GroupMembersLoading() when loading != null:
return loading(_that);case GroupMembersLoaded() when loaded != null:
return loaded(_that);case GroupMembersFailed() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( GroupMembersLoading value)  loading,required TResult Function( GroupMembersLoaded value)  loaded,required TResult Function( GroupMembersFailed value)  failed,}){
final _that = this;
switch (_that) {
case GroupMembersLoading():
return loading(_that);case GroupMembersLoaded():
return loaded(_that);case GroupMembersFailed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( GroupMembersLoading value)?  loading,TResult? Function( GroupMembersLoaded value)?  loaded,TResult? Function( GroupMembersFailed value)?  failed,}){
final _that = this;
switch (_that) {
case GroupMembersLoading() when loading != null:
return loading(_that);case GroupMembersLoaded() when loaded != null:
return loaded(_that);case GroupMembersFailed() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<GroupMember> members,  String? myUserId,  bool isOwner,  String? busyUserId)?  loaded,TResult Function( Failure failure)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case GroupMembersLoading() when loading != null:
return loading();case GroupMembersLoaded() when loaded != null:
return loaded(_that.members,_that.myUserId,_that.isOwner,_that.busyUserId);case GroupMembersFailed() when failed != null:
return failed(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<GroupMember> members,  String? myUserId,  bool isOwner,  String? busyUserId)  loaded,required TResult Function( Failure failure)  failed,}) {final _that = this;
switch (_that) {
case GroupMembersLoading():
return loading();case GroupMembersLoaded():
return loaded(_that.members,_that.myUserId,_that.isOwner,_that.busyUserId);case GroupMembersFailed():
return failed(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<GroupMember> members,  String? myUserId,  bool isOwner,  String? busyUserId)?  loaded,TResult? Function( Failure failure)?  failed,}) {final _that = this;
switch (_that) {
case GroupMembersLoading() when loading != null:
return loading();case GroupMembersLoaded() when loaded != null:
return loaded(_that.members,_that.myUserId,_that.isOwner,_that.busyUserId);case GroupMembersFailed() when failed != null:
return failed(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class GroupMembersLoading implements GroupMembersState {
  const GroupMembersLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupMembersLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GroupMembersState.loading()';
}


}




/// @nodoc


class GroupMembersLoaded implements GroupMembersState {
  const GroupMembersLoaded({required final  List<GroupMember> members, this.myUserId, this.isOwner = false, this.busyUserId}): _members = members;
  

 final  List<GroupMember> _members;
 List<GroupMember> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}

 final  String? myUserId;
@JsonKey() final  bool isOwner;
 final  String? busyUserId;

/// Create a copy of GroupMembersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupMembersLoadedCopyWith<GroupMembersLoaded> get copyWith => _$GroupMembersLoadedCopyWithImpl<GroupMembersLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupMembersLoaded&&const DeepCollectionEquality().equals(other._members, _members)&&(identical(other.myUserId, myUserId) || other.myUserId == myUserId)&&(identical(other.isOwner, isOwner) || other.isOwner == isOwner)&&(identical(other.busyUserId, busyUserId) || other.busyUserId == busyUserId));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_members),myUserId,isOwner,busyUserId);

@override
String toString() {
  return 'GroupMembersState.loaded(members: $members, myUserId: $myUserId, isOwner: $isOwner, busyUserId: $busyUserId)';
}


}

/// @nodoc
abstract mixin class $GroupMembersLoadedCopyWith<$Res> implements $GroupMembersStateCopyWith<$Res> {
  factory $GroupMembersLoadedCopyWith(GroupMembersLoaded value, $Res Function(GroupMembersLoaded) _then) = _$GroupMembersLoadedCopyWithImpl;
@useResult
$Res call({
 List<GroupMember> members, String? myUserId, bool isOwner, String? busyUserId
});




}
/// @nodoc
class _$GroupMembersLoadedCopyWithImpl<$Res>
    implements $GroupMembersLoadedCopyWith<$Res> {
  _$GroupMembersLoadedCopyWithImpl(this._self, this._then);

  final GroupMembersLoaded _self;
  final $Res Function(GroupMembersLoaded) _then;

/// Create a copy of GroupMembersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? members = null,Object? myUserId = freezed,Object? isOwner = null,Object? busyUserId = freezed,}) {
  return _then(GroupMembersLoaded(
members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<GroupMember>,myUserId: freezed == myUserId ? _self.myUserId : myUserId // ignore: cast_nullable_to_non_nullable
as String?,isOwner: null == isOwner ? _self.isOwner : isOwner // ignore: cast_nullable_to_non_nullable
as bool,busyUserId: freezed == busyUserId ? _self.busyUserId : busyUserId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class GroupMembersFailed implements GroupMembersState {
  const GroupMembersFailed(this.failure);
  

 final  Failure failure;

/// Create a copy of GroupMembersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupMembersFailedCopyWith<GroupMembersFailed> get copyWith => _$GroupMembersFailedCopyWithImpl<GroupMembersFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupMembersFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'GroupMembersState.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $GroupMembersFailedCopyWith<$Res> implements $GroupMembersStateCopyWith<$Res> {
  factory $GroupMembersFailedCopyWith(GroupMembersFailed value, $Res Function(GroupMembersFailed) _then) = _$GroupMembersFailedCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$GroupMembersFailedCopyWithImpl<$Res>
    implements $GroupMembersFailedCopyWith<$Res> {
  _$GroupMembersFailedCopyWithImpl(this._self, this._then);

  final GroupMembersFailed _self;
  final $Res Function(GroupMembersFailed) _then;

/// Create a copy of GroupMembersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(GroupMembersFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of GroupMembersState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res> get failure {
  
  return $FailureCopyWith<$Res>(_self.failure, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
