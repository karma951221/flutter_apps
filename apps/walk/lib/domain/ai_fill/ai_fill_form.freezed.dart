// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_fill_form.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AiFillOutcome<D extends AiFillDraft> {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiFillOutcome<D>);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $AiFillOutcomeCopyWith<D extends AiFillDraft,$Res>  {
$AiFillOutcomeCopyWith(AiFillOutcome<D> _, $Res Function(AiFillOutcome<D>) __);
}


/// Adds pattern-matching-related methods to [AiFillOutcome].
extension AiFillOutcomePatterns<D extends AiFillDraft> on AiFillOutcome<D> {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AiFillFilled<D> value)?  filled,TResult Function( AiFillRejected<D> value)?  rejected,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AiFillFilled() when filled != null:
return filled(_that);case AiFillRejected() when rejected != null:
return rejected(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AiFillFilled<D> value)  filled,required TResult Function( AiFillRejected<D> value)  rejected,}){
final _that = this;
switch (_that) {
case AiFillFilled():
return filled(_that);case AiFillRejected():
return rejected(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AiFillFilled<D> value)?  filled,TResult? Function( AiFillRejected<D> value)?  rejected,}){
final _that = this;
switch (_that) {
case AiFillFilled() when filled != null:
return filled(_that);case AiFillRejected() when rejected != null:
return rejected(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( D draft,  Map<String, Object?> echo)?  filled,TResult Function( String code)?  rejected,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AiFillFilled() when filled != null:
return filled(_that.draft,_that.echo);case AiFillRejected() when rejected != null:
return rejected(_that.code);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( D draft,  Map<String, Object?> echo)  filled,required TResult Function( String code)  rejected,}) {final _that = this;
switch (_that) {
case AiFillFilled():
return filled(_that.draft,_that.echo);case AiFillRejected():
return rejected(_that.code);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( D draft,  Map<String, Object?> echo)?  filled,TResult? Function( String code)?  rejected,}) {final _that = this;
switch (_that) {
case AiFillFilled() when filled != null:
return filled(_that.draft,_that.echo);case AiFillRejected() when rejected != null:
return rejected(_that.code);case _:
  return null;

}
}

}

/// @nodoc


class AiFillFilled<D extends AiFillDraft> extends AiFillOutcome<D> {
  const AiFillFilled(this.draft, final  Map<String, Object?> echo): _echo = echo,super._();
  

 final  D draft;
 final  Map<String, Object?> _echo;
 Map<String, Object?> get echo {
  if (_echo is EqualUnmodifiableMapView) return _echo;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_echo);
}


/// Create a copy of AiFillOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiFillFilledCopyWith<D, AiFillFilled<D>> get copyWith => _$AiFillFilledCopyWithImpl<D, AiFillFilled<D>>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiFillFilled<D>&&const DeepCollectionEquality().equals(other.draft, draft)&&const DeepCollectionEquality().equals(other._echo, _echo));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(draft),const DeepCollectionEquality().hash(_echo));



}

/// @nodoc
abstract mixin class $AiFillFilledCopyWith<D extends AiFillDraft,$Res> implements $AiFillOutcomeCopyWith<D, $Res> {
  factory $AiFillFilledCopyWith(AiFillFilled<D> value, $Res Function(AiFillFilled<D>) _then) = _$AiFillFilledCopyWithImpl;
@useResult
$Res call({
 D draft, Map<String, Object?> echo
});




}
/// @nodoc
class _$AiFillFilledCopyWithImpl<D extends AiFillDraft,$Res>
    implements $AiFillFilledCopyWith<D, $Res> {
  _$AiFillFilledCopyWithImpl(this._self, this._then);

  final AiFillFilled<D> _self;
  final $Res Function(AiFillFilled<D>) _then;

/// Create a copy of AiFillOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? draft = null,Object? echo = null,}) {
  return _then(AiFillFilled<D>(
null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as D,null == echo ? _self._echo : echo // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}


}

/// @nodoc


class AiFillRejected<D extends AiFillDraft> extends AiFillOutcome<D> {
  const AiFillRejected(this.code): super._();
  

 final  String code;

/// Create a copy of AiFillOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiFillRejectedCopyWith<D, AiFillRejected<D>> get copyWith => _$AiFillRejectedCopyWithImpl<D, AiFillRejected<D>>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiFillRejected<D>&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode => Object.hash(runtimeType,code);



}

/// @nodoc
abstract mixin class $AiFillRejectedCopyWith<D extends AiFillDraft,$Res> implements $AiFillOutcomeCopyWith<D, $Res> {
  factory $AiFillRejectedCopyWith(AiFillRejected<D> value, $Res Function(AiFillRejected<D>) _then) = _$AiFillRejectedCopyWithImpl;
@useResult
$Res call({
 String code
});




}
/// @nodoc
class _$AiFillRejectedCopyWithImpl<D extends AiFillDraft,$Res>
    implements $AiFillRejectedCopyWith<D, $Res> {
  _$AiFillRejectedCopyWithImpl(this._self, this._then);

  final AiFillRejected<D> _self;
  final $Res Function(AiFillRejected<D>) _then;

/// Create a copy of AiFillOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,}) {
  return _then(AiFillRejected<D>(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
