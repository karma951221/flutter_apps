// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'blocked_users_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BlockedUser {

 String get userId; String? get nickname; String? get avatarUrl;
/// Create a copy of BlockedUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlockedUserCopyWith<BlockedUser> get copyWith => _$BlockedUserCopyWithImpl<BlockedUser>(this as BlockedUser, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockedUser&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.nickname, nickname) || other.nickname == nickname)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl));
}


@override
int get hashCode => Object.hash(runtimeType,userId,nickname,avatarUrl);

@override
String toString() {
  return 'BlockedUser(userId: $userId, nickname: $nickname, avatarUrl: $avatarUrl)';
}


}

/// @nodoc
abstract mixin class $BlockedUserCopyWith<$Res>  {
  factory $BlockedUserCopyWith(BlockedUser value, $Res Function(BlockedUser) _then) = _$BlockedUserCopyWithImpl;
@useResult
$Res call({
 String userId, String? nickname, String? avatarUrl
});




}
/// @nodoc
class _$BlockedUserCopyWithImpl<$Res>
    implements $BlockedUserCopyWith<$Res> {
  _$BlockedUserCopyWithImpl(this._self, this._then);

  final BlockedUser _self;
  final $Res Function(BlockedUser) _then;

/// Create a copy of BlockedUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? nickname = freezed,Object? avatarUrl = freezed,}) {
  return _then(BlockedUser(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,nickname: freezed == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BlockedUser].
extension BlockedUserPatterns on BlockedUser {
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

/// @nodoc
mixin _$BlockedUsersState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockedUsersState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'BlockedUsersState()';
}


}

/// @nodoc
class $BlockedUsersStateCopyWith<$Res>  {
$BlockedUsersStateCopyWith(BlockedUsersState _, $Res Function(BlockedUsersState) __);
}


/// Adds pattern-matching-related methods to [BlockedUsersState].
extension BlockedUsersStatePatterns on BlockedUsersState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BlockedUsersLoading value)?  loading,TResult Function( BlockedUsersLoaded value)?  loaded,TResult Function( BlockedUsersFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BlockedUsersLoading() when loading != null:
return loading(_that);case BlockedUsersLoaded() when loaded != null:
return loaded(_that);case BlockedUsersFailed() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BlockedUsersLoading value)  loading,required TResult Function( BlockedUsersLoaded value)  loaded,required TResult Function( BlockedUsersFailed value)  failed,}){
final _that = this;
switch (_that) {
case BlockedUsersLoading():
return loading(_that);case BlockedUsersLoaded():
return loaded(_that);case BlockedUsersFailed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BlockedUsersLoading value)?  loading,TResult? Function( BlockedUsersLoaded value)?  loaded,TResult? Function( BlockedUsersFailed value)?  failed,}){
final _that = this;
switch (_that) {
case BlockedUsersLoading() when loading != null:
return loading(_that);case BlockedUsersLoaded() when loaded != null:
return loaded(_that);case BlockedUsersFailed() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<BlockedUser> users,  String? busyUserId)?  loaded,TResult Function( Failure failure)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BlockedUsersLoading() when loading != null:
return loading();case BlockedUsersLoaded() when loaded != null:
return loaded(_that.users,_that.busyUserId);case BlockedUsersFailed() when failed != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<BlockedUser> users,  String? busyUserId)  loaded,required TResult Function( Failure failure)  failed,}) {final _that = this;
switch (_that) {
case BlockedUsersLoading():
return loading();case BlockedUsersLoaded():
return loaded(_that.users,_that.busyUserId);case BlockedUsersFailed():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<BlockedUser> users,  String? busyUserId)?  loaded,TResult? Function( Failure failure)?  failed,}) {final _that = this;
switch (_that) {
case BlockedUsersLoading() when loading != null:
return loading();case BlockedUsersLoaded() when loaded != null:
return loaded(_that.users,_that.busyUserId);case BlockedUsersFailed() when failed != null:
return failed(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class BlockedUsersLoading implements BlockedUsersState {
  const BlockedUsersLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockedUsersLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'BlockedUsersState.loading()';
}


}




/// @nodoc


class BlockedUsersLoaded implements BlockedUsersState {
  const BlockedUsersLoaded(final  List<BlockedUser> users, {this.busyUserId}): _users = users;
  

 final  List<BlockedUser> _users;
 List<BlockedUser> get users {
  if (_users is EqualUnmodifiableListView) return _users;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_users);
}

 final  String? busyUserId;

/// Create a copy of BlockedUsersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlockedUsersLoadedCopyWith<BlockedUsersLoaded> get copyWith => _$BlockedUsersLoadedCopyWithImpl<BlockedUsersLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockedUsersLoaded&&const DeepCollectionEquality().equals(other._users, _users)&&(identical(other.busyUserId, busyUserId) || other.busyUserId == busyUserId));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_users),busyUserId);

@override
String toString() {
  return 'BlockedUsersState.loaded(users: $users, busyUserId: $busyUserId)';
}


}

/// @nodoc
abstract mixin class $BlockedUsersLoadedCopyWith<$Res> implements $BlockedUsersStateCopyWith<$Res> {
  factory $BlockedUsersLoadedCopyWith(BlockedUsersLoaded value, $Res Function(BlockedUsersLoaded) _then) = _$BlockedUsersLoadedCopyWithImpl;
@useResult
$Res call({
 List<BlockedUser> users, String? busyUserId
});




}
/// @nodoc
class _$BlockedUsersLoadedCopyWithImpl<$Res>
    implements $BlockedUsersLoadedCopyWith<$Res> {
  _$BlockedUsersLoadedCopyWithImpl(this._self, this._then);

  final BlockedUsersLoaded _self;
  final $Res Function(BlockedUsersLoaded) _then;

/// Create a copy of BlockedUsersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? users = null,Object? busyUserId = freezed,}) {
  return _then(BlockedUsersLoaded(
null == users ? _self._users : users // ignore: cast_nullable_to_non_nullable
as List<BlockedUser>,busyUserId: freezed == busyUserId ? _self.busyUserId : busyUserId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class BlockedUsersFailed implements BlockedUsersState {
  const BlockedUsersFailed(this.failure);
  

 final  Failure failure;

/// Create a copy of BlockedUsersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlockedUsersFailedCopyWith<BlockedUsersFailed> get copyWith => _$BlockedUsersFailedCopyWithImpl<BlockedUsersFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockedUsersFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'BlockedUsersState.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $BlockedUsersFailedCopyWith<$Res> implements $BlockedUsersStateCopyWith<$Res> {
  factory $BlockedUsersFailedCopyWith(BlockedUsersFailed value, $Res Function(BlockedUsersFailed) _then) = _$BlockedUsersFailedCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$BlockedUsersFailedCopyWithImpl<$Res>
    implements $BlockedUsersFailedCopyWith<$Res> {
  _$BlockedUsersFailedCopyWithImpl(this._self, this._then);

  final BlockedUsersFailed _self;
  final $Res Function(BlockedUsersFailed) _then;

/// Create a copy of BlockedUsersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(BlockedUsersFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of BlockedUsersState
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
