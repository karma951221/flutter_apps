// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SessionState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SessionState()';
}


}

/// @nodoc
class $SessionStateCopyWith<$Res>  {
$SessionStateCopyWith(SessionState _, $Res Function(SessionState) __);
}


/// Adds pattern-matching-related methods to [SessionState].
extension SessionStatePatterns on SessionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SessionUnknown value)?  unknown,TResult Function( SessionSignedOut value)?  signedOut,TResult Function( SessionNeedsOnboarding value)?  needsOnboarding,TResult Function( SessionReady value)?  ready,TResult Function( SessionLoadFailed value)?  loadFailed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SessionUnknown() when unknown != null:
return unknown(_that);case SessionSignedOut() when signedOut != null:
return signedOut(_that);case SessionNeedsOnboarding() when needsOnboarding != null:
return needsOnboarding(_that);case SessionReady() when ready != null:
return ready(_that);case SessionLoadFailed() when loadFailed != null:
return loadFailed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SessionUnknown value)  unknown,required TResult Function( SessionSignedOut value)  signedOut,required TResult Function( SessionNeedsOnboarding value)  needsOnboarding,required TResult Function( SessionReady value)  ready,required TResult Function( SessionLoadFailed value)  loadFailed,}){
final _that = this;
switch (_that) {
case SessionUnknown():
return unknown(_that);case SessionSignedOut():
return signedOut(_that);case SessionNeedsOnboarding():
return needsOnboarding(_that);case SessionReady():
return ready(_that);case SessionLoadFailed():
return loadFailed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SessionUnknown value)?  unknown,TResult? Function( SessionSignedOut value)?  signedOut,TResult? Function( SessionNeedsOnboarding value)?  needsOnboarding,TResult? Function( SessionReady value)?  ready,TResult? Function( SessionLoadFailed value)?  loadFailed,}){
final _that = this;
switch (_that) {
case SessionUnknown() when unknown != null:
return unknown(_that);case SessionSignedOut() when signedOut != null:
return signedOut(_that);case SessionNeedsOnboarding() when needsOnboarding != null:
return needsOnboarding(_that);case SessionReady() when ready != null:
return ready(_that);case SessionLoadFailed() when loadFailed != null:
return loadFailed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  unknown,TResult Function()?  signedOut,TResult Function( ModakProfile? profile)?  needsOnboarding,TResult Function( ModakProfile profile)?  ready,TResult Function( Failure failure)?  loadFailed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SessionUnknown() when unknown != null:
return unknown();case SessionSignedOut() when signedOut != null:
return signedOut();case SessionNeedsOnboarding() when needsOnboarding != null:
return needsOnboarding(_that.profile);case SessionReady() when ready != null:
return ready(_that.profile);case SessionLoadFailed() when loadFailed != null:
return loadFailed(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  unknown,required TResult Function()  signedOut,required TResult Function( ModakProfile? profile)  needsOnboarding,required TResult Function( ModakProfile profile)  ready,required TResult Function( Failure failure)  loadFailed,}) {final _that = this;
switch (_that) {
case SessionUnknown():
return unknown();case SessionSignedOut():
return signedOut();case SessionNeedsOnboarding():
return needsOnboarding(_that.profile);case SessionReady():
return ready(_that.profile);case SessionLoadFailed():
return loadFailed(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  unknown,TResult? Function()?  signedOut,TResult? Function( ModakProfile? profile)?  needsOnboarding,TResult? Function( ModakProfile profile)?  ready,TResult? Function( Failure failure)?  loadFailed,}) {final _that = this;
switch (_that) {
case SessionUnknown() when unknown != null:
return unknown();case SessionSignedOut() when signedOut != null:
return signedOut();case SessionNeedsOnboarding() when needsOnboarding != null:
return needsOnboarding(_that.profile);case SessionReady() when ready != null:
return ready(_that.profile);case SessionLoadFailed() when loadFailed != null:
return loadFailed(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class SessionUnknown implements SessionState {
  const SessionUnknown();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionUnknown);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SessionState.unknown()';
}


}




/// @nodoc


class SessionSignedOut implements SessionState {
  const SessionSignedOut();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionSignedOut);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SessionState.signedOut()';
}


}




/// @nodoc


class SessionNeedsOnboarding implements SessionState {
  const SessionNeedsOnboarding(this.profile);
  

 final  ModakProfile? profile;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionNeedsOnboardingCopyWith<SessionNeedsOnboarding> get copyWith => _$SessionNeedsOnboardingCopyWithImpl<SessionNeedsOnboarding>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionNeedsOnboarding&&(identical(other.profile, profile) || other.profile == profile));
}


@override
int get hashCode => Object.hash(runtimeType,profile);

@override
String toString() {
  return 'SessionState.needsOnboarding(profile: $profile)';
}


}

/// @nodoc
abstract mixin class $SessionNeedsOnboardingCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionNeedsOnboardingCopyWith(SessionNeedsOnboarding value, $Res Function(SessionNeedsOnboarding) _then) = _$SessionNeedsOnboardingCopyWithImpl;
@useResult
$Res call({
 ModakProfile? profile
});


$ModakProfileCopyWith<$Res>? get profile;

}
/// @nodoc
class _$SessionNeedsOnboardingCopyWithImpl<$Res>
    implements $SessionNeedsOnboardingCopyWith<$Res> {
  _$SessionNeedsOnboardingCopyWithImpl(this._self, this._then);

  final SessionNeedsOnboarding _self;
  final $Res Function(SessionNeedsOnboarding) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? profile = freezed,}) {
  return _then(SessionNeedsOnboarding(
freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as ModakProfile?,
  ));
}

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ModakProfileCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $ModakProfileCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}

/// @nodoc


class SessionReady implements SessionState {
  const SessionReady(this.profile);
  

 final  ModakProfile profile;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionReadyCopyWith<SessionReady> get copyWith => _$SessionReadyCopyWithImpl<SessionReady>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionReady&&(identical(other.profile, profile) || other.profile == profile));
}


@override
int get hashCode => Object.hash(runtimeType,profile);

@override
String toString() {
  return 'SessionState.ready(profile: $profile)';
}


}

/// @nodoc
abstract mixin class $SessionReadyCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionReadyCopyWith(SessionReady value, $Res Function(SessionReady) _then) = _$SessionReadyCopyWithImpl;
@useResult
$Res call({
 ModakProfile profile
});


$ModakProfileCopyWith<$Res> get profile;

}
/// @nodoc
class _$SessionReadyCopyWithImpl<$Res>
    implements $SessionReadyCopyWith<$Res> {
  _$SessionReadyCopyWithImpl(this._self, this._then);

  final SessionReady _self;
  final $Res Function(SessionReady) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? profile = null,}) {
  return _then(SessionReady(
null == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as ModakProfile,
  ));
}

/// Create a copy of SessionState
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


class SessionLoadFailed implements SessionState {
  const SessionLoadFailed(this.failure);
  

 final  Failure failure;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionLoadFailedCopyWith<SessionLoadFailed> get copyWith => _$SessionLoadFailedCopyWithImpl<SessionLoadFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionLoadFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'SessionState.loadFailed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $SessionLoadFailedCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionLoadFailedCopyWith(SessionLoadFailed value, $Res Function(SessionLoadFailed) _then) = _$SessionLoadFailedCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$SessionLoadFailedCopyWithImpl<$Res>
    implements $SessionLoadFailedCopyWith<$Res> {
  _$SessionLoadFailedCopyWithImpl(this._self, this._then);

  final SessionLoadFailed _self;
  final $Res Function(SessionLoadFailed) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(SessionLoadFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of SessionState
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
