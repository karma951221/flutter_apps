// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feed_failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FeedFailure {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'FeedFailure()';
}


}

/// @nodoc
class $FeedFailureCopyWith<$Res>  {
$FeedFailureCopyWith(FeedFailure _, $Res Function(FeedFailure) __);
}


/// Adds pattern-matching-related methods to [FeedFailure].
extension FeedFailurePatterns on FeedFailure {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( FeedNotConfigured value)?  notConfigured,TResult Function( FeedUnreachable value)?  unreachable,TResult Function( FeedServerError value)?  server,required TResult orElse(),}){
final _that = this;
switch (_that) {
case FeedNotConfigured() when notConfigured != null:
return notConfigured(_that);case FeedUnreachable() when unreachable != null:
return unreachable(_that);case FeedServerError() when server != null:
return server(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( FeedNotConfigured value)  notConfigured,required TResult Function( FeedUnreachable value)  unreachable,required TResult Function( FeedServerError value)  server,}){
final _that = this;
switch (_that) {
case FeedNotConfigured():
return notConfigured(_that);case FeedUnreachable():
return unreachable(_that);case FeedServerError():
return server(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( FeedNotConfigured value)?  notConfigured,TResult? Function( FeedUnreachable value)?  unreachable,TResult? Function( FeedServerError value)?  server,}){
final _that = this;
switch (_that) {
case FeedNotConfigured() when notConfigured != null:
return notConfigured(_that);case FeedUnreachable() when unreachable != null:
return unreachable(_that);case FeedServerError() when server != null:
return server(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  notConfigured,TResult Function()?  unreachable,TResult Function( int status)?  server,required TResult orElse(),}) {final _that = this;
switch (_that) {
case FeedNotConfigured() when notConfigured != null:
return notConfigured();case FeedUnreachable() when unreachable != null:
return unreachable();case FeedServerError() when server != null:
return server(_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  notConfigured,required TResult Function()  unreachable,required TResult Function( int status)  server,}) {final _that = this;
switch (_that) {
case FeedNotConfigured():
return notConfigured();case FeedUnreachable():
return unreachable();case FeedServerError():
return server(_that.status);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  notConfigured,TResult? Function()?  unreachable,TResult? Function( int status)?  server,}) {final _that = this;
switch (_that) {
case FeedNotConfigured() when notConfigured != null:
return notConfigured();case FeedUnreachable() when unreachable != null:
return unreachable();case FeedServerError() when server != null:
return server(_that.status);case _:
  return null;

}
}

}

/// @nodoc


class FeedNotConfigured implements FeedFailure {
  const FeedNotConfigured();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedNotConfigured);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'FeedFailure.notConfigured()';
}


}




/// @nodoc


class FeedUnreachable implements FeedFailure {
  const FeedUnreachable();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedUnreachable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'FeedFailure.unreachable()';
}


}




/// @nodoc


class FeedServerError implements FeedFailure {
  const FeedServerError(this.status);
  

 final  int status;

/// Create a copy of FeedFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedServerErrorCopyWith<FeedServerError> get copyWith => _$FeedServerErrorCopyWithImpl<FeedServerError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedServerError&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,status);

@override
String toString() {
  return 'FeedFailure.server(status: $status)';
}


}

/// @nodoc
abstract mixin class $FeedServerErrorCopyWith<$Res> implements $FeedFailureCopyWith<$Res> {
  factory $FeedServerErrorCopyWith(FeedServerError value, $Res Function(FeedServerError) _then) = _$FeedServerErrorCopyWithImpl;
@useResult
$Res call({
 int status
});




}
/// @nodoc
class _$FeedServerErrorCopyWithImpl<$Res>
    implements $FeedServerErrorCopyWith<$Res> {
  _$FeedServerErrorCopyWithImpl(this._self, this._then);

  final FeedServerError _self;
  final $Res Function(FeedServerError) _then;

/// Create a copy of FeedFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? status = null,}) {
  return _then(FeedServerError(
null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
