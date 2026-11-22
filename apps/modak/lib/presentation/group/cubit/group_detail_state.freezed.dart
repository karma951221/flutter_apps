// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GroupDetailState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupDetailState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GroupDetailState()';
}


}

/// @nodoc
class $GroupDetailStateCopyWith<$Res>  {
$GroupDetailStateCopyWith(GroupDetailState _, $Res Function(GroupDetailState) __);
}


/// Adds pattern-matching-related methods to [GroupDetailState].
extension GroupDetailStatePatterns on GroupDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( GroupDetailLoading value)?  loading,TResult Function( GroupDetailLoaded value)?  loaded,TResult Function( GroupDetailFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case GroupDetailLoading() when loading != null:
return loading(_that);case GroupDetailLoaded() when loaded != null:
return loaded(_that);case GroupDetailFailed() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( GroupDetailLoading value)  loading,required TResult Function( GroupDetailLoaded value)  loaded,required TResult Function( GroupDetailFailed value)  failed,}){
final _that = this;
switch (_that) {
case GroupDetailLoading():
return loading(_that);case GroupDetailLoaded():
return loaded(_that);case GroupDetailFailed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( GroupDetailLoading value)?  loading,TResult? Function( GroupDetailLoaded value)?  loaded,TResult? Function( GroupDetailFailed value)?  failed,}){
final _that = this;
switch (_that) {
case GroupDetailLoading() when loading != null:
return loading(_that);case GroupDetailLoaded() when loaded != null:
return loaded(_that);case GroupDetailFailed() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( Group group,  List<ModakEvent> events,  bool isGuest,  GroupDetailAction? busy)?  loaded,TResult Function( Failure failure)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case GroupDetailLoading() when loading != null:
return loading();case GroupDetailLoaded() when loaded != null:
return loaded(_that.group,_that.events,_that.isGuest,_that.busy);case GroupDetailFailed() when failed != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( Group group,  List<ModakEvent> events,  bool isGuest,  GroupDetailAction? busy)  loaded,required TResult Function( Failure failure)  failed,}) {final _that = this;
switch (_that) {
case GroupDetailLoading():
return loading();case GroupDetailLoaded():
return loaded(_that.group,_that.events,_that.isGuest,_that.busy);case GroupDetailFailed():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( Group group,  List<ModakEvent> events,  bool isGuest,  GroupDetailAction? busy)?  loaded,TResult? Function( Failure failure)?  failed,}) {final _that = this;
switch (_that) {
case GroupDetailLoading() when loading != null:
return loading();case GroupDetailLoaded() when loaded != null:
return loaded(_that.group,_that.events,_that.isGuest,_that.busy);case GroupDetailFailed() when failed != null:
return failed(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class GroupDetailLoading implements GroupDetailState {
  const GroupDetailLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupDetailLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GroupDetailState.loading()';
}


}




/// @nodoc


class GroupDetailLoaded implements GroupDetailState {
  const GroupDetailLoaded({required this.group, final  List<ModakEvent> events = const [], this.isGuest = false, this.busy}): _events = events;
  

 final  Group group;
 final  List<ModakEvent> _events;
@JsonKey() List<ModakEvent> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}

@JsonKey() final  bool isGuest;
 final  GroupDetailAction? busy;

/// Create a copy of GroupDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupDetailLoadedCopyWith<GroupDetailLoaded> get copyWith => _$GroupDetailLoadedCopyWithImpl<GroupDetailLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupDetailLoaded&&(identical(other.group, group) || other.group == group)&&const DeepCollectionEquality().equals(other._events, _events)&&(identical(other.isGuest, isGuest) || other.isGuest == isGuest)&&(identical(other.busy, busy) || other.busy == busy));
}


@override
int get hashCode => Object.hash(runtimeType,group,const DeepCollectionEquality().hash(_events),isGuest,busy);

@override
String toString() {
  return 'GroupDetailState.loaded(group: $group, events: $events, isGuest: $isGuest, busy: $busy)';
}


}

/// @nodoc
abstract mixin class $GroupDetailLoadedCopyWith<$Res> implements $GroupDetailStateCopyWith<$Res> {
  factory $GroupDetailLoadedCopyWith(GroupDetailLoaded value, $Res Function(GroupDetailLoaded) _then) = _$GroupDetailLoadedCopyWithImpl;
@useResult
$Res call({
 Group group, List<ModakEvent> events, bool isGuest, GroupDetailAction? busy
});


$GroupCopyWith<$Res> get group;

}
/// @nodoc
class _$GroupDetailLoadedCopyWithImpl<$Res>
    implements $GroupDetailLoadedCopyWith<$Res> {
  _$GroupDetailLoadedCopyWithImpl(this._self, this._then);

  final GroupDetailLoaded _self;
  final $Res Function(GroupDetailLoaded) _then;

/// Create a copy of GroupDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? group = null,Object? events = null,Object? isGuest = null,Object? busy = freezed,}) {
  return _then(GroupDetailLoaded(
group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as Group,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<ModakEvent>,isGuest: null == isGuest ? _self.isGuest : isGuest // ignore: cast_nullable_to_non_nullable
as bool,busy: freezed == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as GroupDetailAction?,
  ));
}

/// Create a copy of GroupDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupCopyWith<$Res> get group {
  
  return $GroupCopyWith<$Res>(_self.group, (value) {
    return _then(_self.copyWith(group: value));
  });
}
}

/// @nodoc


class GroupDetailFailed implements GroupDetailState {
  const GroupDetailFailed(this.failure);
  

 final  Failure failure;

/// Create a copy of GroupDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupDetailFailedCopyWith<GroupDetailFailed> get copyWith => _$GroupDetailFailedCopyWithImpl<GroupDetailFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupDetailFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'GroupDetailState.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $GroupDetailFailedCopyWith<$Res> implements $GroupDetailStateCopyWith<$Res> {
  factory $GroupDetailFailedCopyWith(GroupDetailFailed value, $Res Function(GroupDetailFailed) _then) = _$GroupDetailFailedCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$GroupDetailFailedCopyWithImpl<$Res>
    implements $GroupDetailFailedCopyWith<$Res> {
  _$GroupDetailFailedCopyWithImpl(this._self, this._then);

  final GroupDetailFailed _self;
  final $Res Function(GroupDetailFailed) _then;

/// Create a copy of GroupDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(GroupDetailFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of GroupDetailState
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
