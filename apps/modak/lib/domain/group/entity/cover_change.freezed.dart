// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cover_change.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CoverChange {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CoverChange);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CoverChange()';
}


}

/// @nodoc
class $CoverChangeCopyWith<$Res>  {
$CoverChangeCopyWith(CoverChange _, $Res Function(CoverChange) __);
}


/// Adds pattern-matching-related methods to [CoverChange].
extension CoverChangePatterns on CoverChange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CoverKeep value)?  keep,TResult Function( CoverRemove value)?  remove,TResult Function( CoverReplace value)?  replace,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CoverKeep() when keep != null:
return keep(_that);case CoverRemove() when remove != null:
return remove(_that);case CoverReplace() when replace != null:
return replace(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CoverKeep value)  keep,required TResult Function( CoverRemove value)  remove,required TResult Function( CoverReplace value)  replace,}){
final _that = this;
switch (_that) {
case CoverKeep():
return keep(_that);case CoverRemove():
return remove(_that);case CoverReplace():
return replace(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CoverKeep value)?  keep,TResult? Function( CoverRemove value)?  remove,TResult? Function( CoverReplace value)?  replace,}){
final _that = this;
switch (_that) {
case CoverKeep() when keep != null:
return keep(_that);case CoverRemove() when remove != null:
return remove(_that);case CoverReplace() when replace != null:
return replace(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  keep,TResult Function()?  remove,TResult Function( ImageDraft image)?  replace,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CoverKeep() when keep != null:
return keep();case CoverRemove() when remove != null:
return remove();case CoverReplace() when replace != null:
return replace(_that.image);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  keep,required TResult Function()  remove,required TResult Function( ImageDraft image)  replace,}) {final _that = this;
switch (_that) {
case CoverKeep():
return keep();case CoverRemove():
return remove();case CoverReplace():
return replace(_that.image);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  keep,TResult? Function()?  remove,TResult? Function( ImageDraft image)?  replace,}) {final _that = this;
switch (_that) {
case CoverKeep() when keep != null:
return keep();case CoverRemove() when remove != null:
return remove();case CoverReplace() when replace != null:
return replace(_that.image);case _:
  return null;

}
}

}

/// @nodoc


class CoverKeep implements CoverChange {
  const CoverKeep();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CoverKeep);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CoverChange.keep()';
}


}




/// @nodoc


class CoverRemove implements CoverChange {
  const CoverRemove();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CoverRemove);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CoverChange.remove()';
}


}




/// @nodoc


class CoverReplace implements CoverChange {
  const CoverReplace(this.image);
  

 final  ImageDraft image;

/// Create a copy of CoverChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CoverReplaceCopyWith<CoverReplace> get copyWith => _$CoverReplaceCopyWithImpl<CoverReplace>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CoverReplace&&(identical(other.image, image) || other.image == image));
}


@override
int get hashCode => Object.hash(runtimeType,image);

@override
String toString() {
  return 'CoverChange.replace(image: $image)';
}


}

/// @nodoc
abstract mixin class $CoverReplaceCopyWith<$Res> implements $CoverChangeCopyWith<$Res> {
  factory $CoverReplaceCopyWith(CoverReplace value, $Res Function(CoverReplace) _then) = _$CoverReplaceCopyWithImpl;
@useResult
$Res call({
 ImageDraft image
});




}
/// @nodoc
class _$CoverReplaceCopyWithImpl<$Res>
    implements $CoverReplaceCopyWith<$Res> {
  _$CoverReplaceCopyWithImpl(this._self, this._then);

  final CoverReplace _self;
  final $Res Function(CoverReplace) _then;

/// Create a copy of CoverChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? image = null,}) {
  return _then(CoverReplace(
null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as ImageDraft,
  ));
}


}

// dart format on
