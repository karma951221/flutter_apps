// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_profile_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UserProfileState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfileState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'UserProfileState()';
}


}

/// @nodoc
class $UserProfileStateCopyWith<$Res>  {
$UserProfileStateCopyWith(UserProfileState _, $Res Function(UserProfileState) __);
}


/// Adds pattern-matching-related methods to [UserProfileState].
extension UserProfileStatePatterns on UserProfileState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( UserProfileLoading value)?  loading,TResult Function( UserProfileLoaded value)?  loaded,TResult Function( UserProfileFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case UserProfileLoading() when loading != null:
return loading(_that);case UserProfileLoaded() when loaded != null:
return loaded(_that);case UserProfileFailed() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( UserProfileLoading value)  loading,required TResult Function( UserProfileLoaded value)  loaded,required TResult Function( UserProfileFailed value)  failed,}){
final _that = this;
switch (_that) {
case UserProfileLoading():
return loading(_that);case UserProfileLoaded():
return loaded(_that);case UserProfileFailed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( UserProfileLoading value)?  loading,TResult? Function( UserProfileLoaded value)?  loaded,TResult? Function( UserProfileFailed value)?  failed,}){
final _that = this;
switch (_that) {
case UserProfileLoading() when loading != null:
return loading(_that);case UserProfileLoaded() when loaded != null:
return loaded(_that);case UserProfileFailed() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( ModakProfile profile,  List<String> interestLabels,  bool isMe,  bool isBlocking)?  loaded,TResult Function( Failure failure)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case UserProfileLoading() when loading != null:
return loading();case UserProfileLoaded() when loaded != null:
return loaded(_that.profile,_that.interestLabels,_that.isMe,_that.isBlocking);case UserProfileFailed() when failed != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( ModakProfile profile,  List<String> interestLabels,  bool isMe,  bool isBlocking)  loaded,required TResult Function( Failure failure)  failed,}) {final _that = this;
switch (_that) {
case UserProfileLoading():
return loading();case UserProfileLoaded():
return loaded(_that.profile,_that.interestLabels,_that.isMe,_that.isBlocking);case UserProfileFailed():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( ModakProfile profile,  List<String> interestLabels,  bool isMe,  bool isBlocking)?  loaded,TResult? Function( Failure failure)?  failed,}) {final _that = this;
switch (_that) {
case UserProfileLoading() when loading != null:
return loading();case UserProfileLoaded() when loaded != null:
return loaded(_that.profile,_that.interestLabels,_that.isMe,_that.isBlocking);case UserProfileFailed() when failed != null:
return failed(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class UserProfileLoading implements UserProfileState {
  const UserProfileLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfileLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'UserProfileState.loading()';
}


}




/// @nodoc


class UserProfileLoaded implements UserProfileState {
  const UserProfileLoaded({required this.profile, final  List<String> interestLabels = const [], this.isMe = false, this.isBlocking = false}): _interestLabels = interestLabels;
  

 final  ModakProfile profile;
 final  List<String> _interestLabels;
@JsonKey() List<String> get interestLabels {
  if (_interestLabels is EqualUnmodifiableListView) return _interestLabels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_interestLabels);
}

@JsonKey() final  bool isMe;
@JsonKey() final  bool isBlocking;

/// Create a copy of UserProfileState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserProfileLoadedCopyWith<UserProfileLoaded> get copyWith => _$UserProfileLoadedCopyWithImpl<UserProfileLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfileLoaded&&(identical(other.profile, profile) || other.profile == profile)&&const DeepCollectionEquality().equals(other._interestLabels, _interestLabels)&&(identical(other.isMe, isMe) || other.isMe == isMe)&&(identical(other.isBlocking, isBlocking) || other.isBlocking == isBlocking));
}


@override
int get hashCode => Object.hash(runtimeType,profile,const DeepCollectionEquality().hash(_interestLabels),isMe,isBlocking);

@override
String toString() {
  return 'UserProfileState.loaded(profile: $profile, interestLabels: $interestLabels, isMe: $isMe, isBlocking: $isBlocking)';
}


}

/// @nodoc
abstract mixin class $UserProfileLoadedCopyWith<$Res> implements $UserProfileStateCopyWith<$Res> {
  factory $UserProfileLoadedCopyWith(UserProfileLoaded value, $Res Function(UserProfileLoaded) _then) = _$UserProfileLoadedCopyWithImpl;
@useResult
$Res call({
 ModakProfile profile, List<String> interestLabels, bool isMe, bool isBlocking
});


$ModakProfileCopyWith<$Res> get profile;

}
/// @nodoc
class _$UserProfileLoadedCopyWithImpl<$Res>
    implements $UserProfileLoadedCopyWith<$Res> {
  _$UserProfileLoadedCopyWithImpl(this._self, this._then);

  final UserProfileLoaded _self;
  final $Res Function(UserProfileLoaded) _then;

/// Create a copy of UserProfileState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? profile = null,Object? interestLabels = null,Object? isMe = null,Object? isBlocking = null,}) {
  return _then(UserProfileLoaded(
profile: null == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as ModakProfile,interestLabels: null == interestLabels ? _self._interestLabels : interestLabels // ignore: cast_nullable_to_non_nullable
as List<String>,isMe: null == isMe ? _self.isMe : isMe // ignore: cast_nullable_to_non_nullable
as bool,isBlocking: null == isBlocking ? _self.isBlocking : isBlocking // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of UserProfileState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ModakProfileCopyWith<$Res> get profile {
  
  return $ModakProfileCopyWith<$Res>(_self.profile, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}

/// @nodoc


class UserProfileFailed implements UserProfileState {
  const UserProfileFailed(this.failure);
  

 final  Failure failure;

/// Create a copy of UserProfileState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserProfileFailedCopyWith<UserProfileFailed> get copyWith => _$UserProfileFailedCopyWithImpl<UserProfileFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfileFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'UserProfileState.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $UserProfileFailedCopyWith<$Res> implements $UserProfileStateCopyWith<$Res> {
  factory $UserProfileFailedCopyWith(UserProfileFailed value, $Res Function(UserProfileFailed) _then) = _$UserProfileFailedCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$UserProfileFailedCopyWithImpl<$Res>
    implements $UserProfileFailedCopyWith<$Res> {
  _$UserProfileFailedCopyWithImpl(this._self, this._then);

  final UserProfileFailed _self;
  final $Res Function(UserProfileFailed) _then;

/// Create a copy of UserProfileState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(UserProfileFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of UserProfileState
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
