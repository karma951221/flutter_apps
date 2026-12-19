// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'life_ai.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LifeAiAvailability {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeAiAvailability);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LifeAiAvailability()';
}


}

/// @nodoc
class $LifeAiAvailabilityCopyWith<$Res>  {
$LifeAiAvailabilityCopyWith(LifeAiAvailability _, $Res Function(LifeAiAvailability) __);
}


/// Adds pattern-matching-related methods to [LifeAiAvailability].
extension LifeAiAvailabilityPatterns on LifeAiAvailability {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LifeAiUnavailable value)?  unavailable,TResult Function( LifeAiConsentNeeded value)?  needsConsent,TResult Function( LifeAiReady value)?  ready,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LifeAiUnavailable() when unavailable != null:
return unavailable(_that);case LifeAiConsentNeeded() when needsConsent != null:
return needsConsent(_that);case LifeAiReady() when ready != null:
return ready(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LifeAiUnavailable value)  unavailable,required TResult Function( LifeAiConsentNeeded value)  needsConsent,required TResult Function( LifeAiReady value)  ready,}){
final _that = this;
switch (_that) {
case LifeAiUnavailable():
return unavailable(_that);case LifeAiConsentNeeded():
return needsConsent(_that);case LifeAiReady():
return ready(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LifeAiUnavailable value)?  unavailable,TResult? Function( LifeAiConsentNeeded value)?  needsConsent,TResult? Function( LifeAiReady value)?  ready,}){
final _that = this;
switch (_that) {
case LifeAiUnavailable() when unavailable != null:
return unavailable(_that);case LifeAiConsentNeeded() when needsConsent != null:
return needsConsent(_that);case LifeAiReady() when ready != null:
return ready(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  unavailable,TResult Function( ChatVendor vendor)?  needsConsent,TResult Function( ChatVendor vendor)?  ready,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LifeAiUnavailable() when unavailable != null:
return unavailable();case LifeAiConsentNeeded() when needsConsent != null:
return needsConsent(_that.vendor);case LifeAiReady() when ready != null:
return ready(_that.vendor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  unavailable,required TResult Function( ChatVendor vendor)  needsConsent,required TResult Function( ChatVendor vendor)  ready,}) {final _that = this;
switch (_that) {
case LifeAiUnavailable():
return unavailable();case LifeAiConsentNeeded():
return needsConsent(_that.vendor);case LifeAiReady():
return ready(_that.vendor);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  unavailable,TResult? Function( ChatVendor vendor)?  needsConsent,TResult? Function( ChatVendor vendor)?  ready,}) {final _that = this;
switch (_that) {
case LifeAiUnavailable() when unavailable != null:
return unavailable();case LifeAiConsentNeeded() when needsConsent != null:
return needsConsent(_that.vendor);case LifeAiReady() when ready != null:
return ready(_that.vendor);case _:
  return null;

}
}

}

/// @nodoc


class LifeAiUnavailable implements LifeAiAvailability {
  const LifeAiUnavailable();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeAiUnavailable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LifeAiAvailability.unavailable()';
}


}




/// @nodoc


class LifeAiConsentNeeded implements LifeAiAvailability {
  const LifeAiConsentNeeded(this.vendor);
  

 final  ChatVendor vendor;

/// Create a copy of LifeAiAvailability
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LifeAiConsentNeededCopyWith<LifeAiConsentNeeded> get copyWith => _$LifeAiConsentNeededCopyWithImpl<LifeAiConsentNeeded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeAiConsentNeeded&&(identical(other.vendor, vendor) || other.vendor == vendor));
}


@override
int get hashCode => Object.hash(runtimeType,vendor);

@override
String toString() {
  return 'LifeAiAvailability.needsConsent(vendor: $vendor)';
}


}

/// @nodoc
abstract mixin class $LifeAiConsentNeededCopyWith<$Res> implements $LifeAiAvailabilityCopyWith<$Res> {
  factory $LifeAiConsentNeededCopyWith(LifeAiConsentNeeded value, $Res Function(LifeAiConsentNeeded) _then) = _$LifeAiConsentNeededCopyWithImpl;
@useResult
$Res call({
 ChatVendor vendor
});




}
/// @nodoc
class _$LifeAiConsentNeededCopyWithImpl<$Res>
    implements $LifeAiConsentNeededCopyWith<$Res> {
  _$LifeAiConsentNeededCopyWithImpl(this._self, this._then);

  final LifeAiConsentNeeded _self;
  final $Res Function(LifeAiConsentNeeded) _then;

/// Create a copy of LifeAiAvailability
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? vendor = null,}) {
  return _then(LifeAiConsentNeeded(
null == vendor ? _self.vendor : vendor // ignore: cast_nullable_to_non_nullable
as ChatVendor,
  ));
}


}

/// @nodoc


class LifeAiReady implements LifeAiAvailability {
  const LifeAiReady(this.vendor);
  

 final  ChatVendor vendor;

/// Create a copy of LifeAiAvailability
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LifeAiReadyCopyWith<LifeAiReady> get copyWith => _$LifeAiReadyCopyWithImpl<LifeAiReady>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeAiReady&&(identical(other.vendor, vendor) || other.vendor == vendor));
}


@override
int get hashCode => Object.hash(runtimeType,vendor);

@override
String toString() {
  return 'LifeAiAvailability.ready(vendor: $vendor)';
}


}

/// @nodoc
abstract mixin class $LifeAiReadyCopyWith<$Res> implements $LifeAiAvailabilityCopyWith<$Res> {
  factory $LifeAiReadyCopyWith(LifeAiReady value, $Res Function(LifeAiReady) _then) = _$LifeAiReadyCopyWithImpl;
@useResult
$Res call({
 ChatVendor vendor
});




}
/// @nodoc
class _$LifeAiReadyCopyWithImpl<$Res>
    implements $LifeAiReadyCopyWith<$Res> {
  _$LifeAiReadyCopyWithImpl(this._self, this._then);

  final LifeAiReady _self;
  final $Res Function(LifeAiReady) _then;

/// Create a copy of LifeAiAvailability
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? vendor = null,}) {
  return _then(LifeAiReady(
null == vendor ? _self.vendor : vendor // ignore: cast_nullable_to_non_nullable
as ChatVendor,
  ));
}


}

/// @nodoc
mixin _$LifeAiResult {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeAiResult);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LifeAiResult()';
}


}

/// @nodoc
class $LifeAiResultCopyWith<$Res>  {
$LifeAiResultCopyWith(LifeAiResult _, $Res Function(LifeAiResult) __);
}


/// Adds pattern-matching-related methods to [LifeAiResult].
extension LifeAiResultPatterns on LifeAiResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LifeAiText value)?  text,TResult Function( LifeAiFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LifeAiText() when text != null:
return text(_that);case LifeAiFailed() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LifeAiText value)  text,required TResult Function( LifeAiFailed value)  failed,}){
final _that = this;
switch (_that) {
case LifeAiText():
return text(_that);case LifeAiFailed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LifeAiText value)?  text,TResult? Function( LifeAiFailed value)?  failed,}){
final _that = this;
switch (_that) {
case LifeAiText() when text != null:
return text(_that);case LifeAiFailed() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String text)?  text,TResult Function( LifeAiError error)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LifeAiText() when text != null:
return text(_that.text);case LifeAiFailed() when failed != null:
return failed(_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String text)  text,required TResult Function( LifeAiError error)  failed,}) {final _that = this;
switch (_that) {
case LifeAiText():
return text(_that.text);case LifeAiFailed():
return failed(_that.error);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String text)?  text,TResult? Function( LifeAiError error)?  failed,}) {final _that = this;
switch (_that) {
case LifeAiText() when text != null:
return text(_that.text);case LifeAiFailed() when failed != null:
return failed(_that.error);case _:
  return null;

}
}

}

/// @nodoc


class LifeAiText implements LifeAiResult {
  const LifeAiText(this.text);
  

 final  String text;

/// Create a copy of LifeAiResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LifeAiTextCopyWith<LifeAiText> get copyWith => _$LifeAiTextCopyWithImpl<LifeAiText>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeAiText&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode => Object.hash(runtimeType,text);

@override
String toString() {
  return 'LifeAiResult.text(text: $text)';
}


}

/// @nodoc
abstract mixin class $LifeAiTextCopyWith<$Res> implements $LifeAiResultCopyWith<$Res> {
  factory $LifeAiTextCopyWith(LifeAiText value, $Res Function(LifeAiText) _then) = _$LifeAiTextCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class _$LifeAiTextCopyWithImpl<$Res>
    implements $LifeAiTextCopyWith<$Res> {
  _$LifeAiTextCopyWithImpl(this._self, this._then);

  final LifeAiText _self;
  final $Res Function(LifeAiText) _then;

/// Create a copy of LifeAiResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(LifeAiText(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class LifeAiFailed implements LifeAiResult {
  const LifeAiFailed(this.error);
  

 final  LifeAiError error;

/// Create a copy of LifeAiResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LifeAiFailedCopyWith<LifeAiFailed> get copyWith => _$LifeAiFailedCopyWithImpl<LifeAiFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeAiFailed&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,error);

@override
String toString() {
  return 'LifeAiResult.failed(error: $error)';
}


}

/// @nodoc
abstract mixin class $LifeAiFailedCopyWith<$Res> implements $LifeAiResultCopyWith<$Res> {
  factory $LifeAiFailedCopyWith(LifeAiFailed value, $Res Function(LifeAiFailed) _then) = _$LifeAiFailedCopyWithImpl;
@useResult
$Res call({
 LifeAiError error
});




}
/// @nodoc
class _$LifeAiFailedCopyWithImpl<$Res>
    implements $LifeAiFailedCopyWith<$Res> {
  _$LifeAiFailedCopyWithImpl(this._self, this._then);

  final LifeAiFailed _self;
  final $Res Function(LifeAiFailed) _then;

/// Create a copy of LifeAiResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(LifeAiFailed(
null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as LifeAiError,
  ));
}


}

// dart format on
