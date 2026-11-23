// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'alarm_edit_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AlarmEditResult {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AlarmEditResult);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AlarmEditResult()';
}


}

/// @nodoc
class $AlarmEditResultCopyWith<$Res>  {
$AlarmEditResultCopyWith(AlarmEditResult _, $Res Function(AlarmEditResult) __);
}


/// Adds pattern-matching-related methods to [AlarmEditResult].
extension AlarmEditResultPatterns on AlarmEditResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AlarmEditSaved value)?  saved,TResult Function( AlarmEditDeleted value)?  deleted,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AlarmEditSaved() when saved != null:
return saved(_that);case AlarmEditDeleted() when deleted != null:
return deleted(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AlarmEditSaved value)  saved,required TResult Function( AlarmEditDeleted value)  deleted,}){
final _that = this;
switch (_that) {
case AlarmEditSaved():
return saved(_that);case AlarmEditDeleted():
return deleted(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AlarmEditSaved value)?  saved,TResult? Function( AlarmEditDeleted value)?  deleted,}){
final _that = this;
switch (_that) {
case AlarmEditSaved() when saved != null:
return saved(_that);case AlarmEditDeleted() when deleted != null:
return deleted(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( AlarmSaveResult result)?  saved,TResult Function( DeletedAlarm deleted)?  deleted,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AlarmEditSaved() when saved != null:
return saved(_that.result);case AlarmEditDeleted() when deleted != null:
return deleted(_that.deleted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( AlarmSaveResult result)  saved,required TResult Function( DeletedAlarm deleted)  deleted,}) {final _that = this;
switch (_that) {
case AlarmEditSaved():
return saved(_that.result);case AlarmEditDeleted():
return deleted(_that.deleted);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( AlarmSaveResult result)?  saved,TResult? Function( DeletedAlarm deleted)?  deleted,}) {final _that = this;
switch (_that) {
case AlarmEditSaved() when saved != null:
return saved(_that.result);case AlarmEditDeleted() when deleted != null:
return deleted(_that.deleted);case _:
  return null;

}
}

}

/// @nodoc


class AlarmEditSaved implements AlarmEditResult {
  const AlarmEditSaved(this.result);
  

 final  AlarmSaveResult result;

/// Create a copy of AlarmEditResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlarmEditSavedCopyWith<AlarmEditSaved> get copyWith => _$AlarmEditSavedCopyWithImpl<AlarmEditSaved>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AlarmEditSaved&&(identical(other.result, result) || other.result == result));
}


@override
int get hashCode => Object.hash(runtimeType,result);

@override
String toString() {
  return 'AlarmEditResult.saved(result: $result)';
}


}

/// @nodoc
abstract mixin class $AlarmEditSavedCopyWith<$Res> implements $AlarmEditResultCopyWith<$Res> {
  factory $AlarmEditSavedCopyWith(AlarmEditSaved value, $Res Function(AlarmEditSaved) _then) = _$AlarmEditSavedCopyWithImpl;
@useResult
$Res call({
 AlarmSaveResult result
});


$AlarmSaveResultCopyWith<$Res> get result;

}
/// @nodoc
class _$AlarmEditSavedCopyWithImpl<$Res>
    implements $AlarmEditSavedCopyWith<$Res> {
  _$AlarmEditSavedCopyWithImpl(this._self, this._then);

  final AlarmEditSaved _self;
  final $Res Function(AlarmEditSaved) _then;

/// Create a copy of AlarmEditResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? result = null,}) {
  return _then(AlarmEditSaved(
null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as AlarmSaveResult,
  ));
}

/// Create a copy of AlarmEditResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AlarmSaveResultCopyWith<$Res> get result {
  
  return $AlarmSaveResultCopyWith<$Res>(_self.result, (value) {
    return _then(_self.copyWith(result: value));
  });
}
}

/// @nodoc


class AlarmEditDeleted implements AlarmEditResult {
  const AlarmEditDeleted(this.deleted);
  

 final  DeletedAlarm deleted;

/// Create a copy of AlarmEditResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlarmEditDeletedCopyWith<AlarmEditDeleted> get copyWith => _$AlarmEditDeletedCopyWithImpl<AlarmEditDeleted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AlarmEditDeleted&&(identical(other.deleted, deleted) || other.deleted == deleted));
}


@override
int get hashCode => Object.hash(runtimeType,deleted);

@override
String toString() {
  return 'AlarmEditResult.deleted(deleted: $deleted)';
}


}

/// @nodoc
abstract mixin class $AlarmEditDeletedCopyWith<$Res> implements $AlarmEditResultCopyWith<$Res> {
  factory $AlarmEditDeletedCopyWith(AlarmEditDeleted value, $Res Function(AlarmEditDeleted) _then) = _$AlarmEditDeletedCopyWithImpl;
@useResult
$Res call({
 DeletedAlarm deleted
});




}
/// @nodoc
class _$AlarmEditDeletedCopyWithImpl<$Res>
    implements $AlarmEditDeletedCopyWith<$Res> {
  _$AlarmEditDeletedCopyWithImpl(this._self, this._then);

  final AlarmEditDeleted _self;
  final $Res Function(AlarmEditDeleted) _then;

/// Create a copy of AlarmEditResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? deleted = null,}) {
  return _then(AlarmEditDeleted(
null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as DeletedAlarm,
  ));
}


}

// dart format on
