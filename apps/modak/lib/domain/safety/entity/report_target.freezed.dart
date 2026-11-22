// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_target.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReportTarget {

 String get id;
/// Create a copy of ReportTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportTargetCopyWith<ReportTarget> get copyWith => _$ReportTargetCopyWithImpl<ReportTarget>(this as ReportTarget, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportTarget&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode => Object.hash(runtimeType,id);

@override
String toString() {
  return 'ReportTarget(id: $id)';
}


}

/// @nodoc
abstract mixin class $ReportTargetCopyWith<$Res>  {
  factory $ReportTargetCopyWith(ReportTarget value, $Res Function(ReportTarget) _then) = _$ReportTargetCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class _$ReportTargetCopyWithImpl<$Res>
    implements $ReportTargetCopyWith<$Res> {
  _$ReportTargetCopyWithImpl(this._self, this._then);

  final ReportTarget _self;
  final $Res Function(ReportTarget) _then;

/// Create a copy of ReportTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportTarget].
extension ReportTargetPatterns on ReportTarget {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ReportGroup value)?  group,TResult Function( ReportMessage value)?  message,TResult Function( ReportUser value)?  user,TResult Function( ReportEvent value)?  event,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ReportGroup() when group != null:
return group(_that);case ReportMessage() when message != null:
return message(_that);case ReportUser() when user != null:
return user(_that);case ReportEvent() when event != null:
return event(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ReportGroup value)  group,required TResult Function( ReportMessage value)  message,required TResult Function( ReportUser value)  user,required TResult Function( ReportEvent value)  event,}){
final _that = this;
switch (_that) {
case ReportGroup():
return group(_that);case ReportMessage():
return message(_that);case ReportUser():
return user(_that);case ReportEvent():
return event(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ReportGroup value)?  group,TResult? Function( ReportMessage value)?  message,TResult? Function( ReportUser value)?  user,TResult? Function( ReportEvent value)?  event,}){
final _that = this;
switch (_that) {
case ReportGroup() when group != null:
return group(_that);case ReportMessage() when message != null:
return message(_that);case ReportUser() when user != null:
return user(_that);case ReportEvent() when event != null:
return event(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id)?  group,TResult Function( String id)?  message,TResult Function( String id)?  user,TResult Function( String id)?  event,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ReportGroup() when group != null:
return group(_that.id);case ReportMessage() when message != null:
return message(_that.id);case ReportUser() when user != null:
return user(_that.id);case ReportEvent() when event != null:
return event(_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id)  group,required TResult Function( String id)  message,required TResult Function( String id)  user,required TResult Function( String id)  event,}) {final _that = this;
switch (_that) {
case ReportGroup():
return group(_that.id);case ReportMessage():
return message(_that.id);case ReportUser():
return user(_that.id);case ReportEvent():
return event(_that.id);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id)?  group,TResult? Function( String id)?  message,TResult? Function( String id)?  user,TResult? Function( String id)?  event,}) {final _that = this;
switch (_that) {
case ReportGroup() when group != null:
return group(_that.id);case ReportMessage() when message != null:
return message(_that.id);case ReportUser() when user != null:
return user(_that.id);case ReportEvent() when event != null:
return event(_that.id);case _:
  return null;

}
}

}

/// @nodoc


class ReportGroup implements ReportTarget {
  const ReportGroup(this.id);
  

@override final  String id;

/// Create a copy of ReportTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportGroupCopyWith<ReportGroup> get copyWith => _$ReportGroupCopyWithImpl<ReportGroup>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportGroup&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode => Object.hash(runtimeType,id);

@override
String toString() {
  return 'ReportTarget.group(id: $id)';
}


}

/// @nodoc
abstract mixin class $ReportGroupCopyWith<$Res> implements $ReportTargetCopyWith<$Res> {
  factory $ReportGroupCopyWith(ReportGroup value, $Res Function(ReportGroup) _then) = _$ReportGroupCopyWithImpl;
@override @useResult
$Res call({
 String id
});




}
/// @nodoc
class _$ReportGroupCopyWithImpl<$Res>
    implements $ReportGroupCopyWith<$Res> {
  _$ReportGroupCopyWithImpl(this._self, this._then);

  final ReportGroup _self;
  final $Res Function(ReportGroup) _then;

/// Create a copy of ReportTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(ReportGroup(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ReportMessage implements ReportTarget {
  const ReportMessage(this.id);
  

@override final  String id;

/// Create a copy of ReportTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportMessageCopyWith<ReportMessage> get copyWith => _$ReportMessageCopyWithImpl<ReportMessage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportMessage&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode => Object.hash(runtimeType,id);

@override
String toString() {
  return 'ReportTarget.message(id: $id)';
}


}

/// @nodoc
abstract mixin class $ReportMessageCopyWith<$Res> implements $ReportTargetCopyWith<$Res> {
  factory $ReportMessageCopyWith(ReportMessage value, $Res Function(ReportMessage) _then) = _$ReportMessageCopyWithImpl;
@override @useResult
$Res call({
 String id
});




}
/// @nodoc
class _$ReportMessageCopyWithImpl<$Res>
    implements $ReportMessageCopyWith<$Res> {
  _$ReportMessageCopyWithImpl(this._self, this._then);

  final ReportMessage _self;
  final $Res Function(ReportMessage) _then;

/// Create a copy of ReportTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(ReportMessage(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ReportUser implements ReportTarget {
  const ReportUser(this.id);
  

@override final  String id;

/// Create a copy of ReportTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportUserCopyWith<ReportUser> get copyWith => _$ReportUserCopyWithImpl<ReportUser>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportUser&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode => Object.hash(runtimeType,id);

@override
String toString() {
  return 'ReportTarget.user(id: $id)';
}


}

/// @nodoc
abstract mixin class $ReportUserCopyWith<$Res> implements $ReportTargetCopyWith<$Res> {
  factory $ReportUserCopyWith(ReportUser value, $Res Function(ReportUser) _then) = _$ReportUserCopyWithImpl;
@override @useResult
$Res call({
 String id
});




}
/// @nodoc
class _$ReportUserCopyWithImpl<$Res>
    implements $ReportUserCopyWith<$Res> {
  _$ReportUserCopyWithImpl(this._self, this._then);

  final ReportUser _self;
  final $Res Function(ReportUser) _then;

/// Create a copy of ReportTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(ReportUser(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ReportEvent implements ReportTarget {
  const ReportEvent(this.id);
  

@override final  String id;

/// Create a copy of ReportTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportEventCopyWith<ReportEvent> get copyWith => _$ReportEventCopyWithImpl<ReportEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportEvent&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode => Object.hash(runtimeType,id);

@override
String toString() {
  return 'ReportTarget.event(id: $id)';
}


}

/// @nodoc
abstract mixin class $ReportEventCopyWith<$Res> implements $ReportTargetCopyWith<$Res> {
  factory $ReportEventCopyWith(ReportEvent value, $Res Function(ReportEvent) _then) = _$ReportEventCopyWithImpl;
@override @useResult
$Res call({
 String id
});




}
/// @nodoc
class _$ReportEventCopyWithImpl<$Res>
    implements $ReportEventCopyWith<$Res> {
  _$ReportEventCopyWithImpl(this._self, this._then);

  final ReportEvent _self;
  final $Res Function(ReportEvent) _then;

/// Create a copy of ReportTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(ReportEvent(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
