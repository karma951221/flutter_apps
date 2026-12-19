// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'translator.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TranslateAvailability {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TranslateAvailability);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TranslateAvailability()';
}


}

/// @nodoc
class $TranslateAvailabilityCopyWith<$Res>  {
$TranslateAvailabilityCopyWith(TranslateAvailability _, $Res Function(TranslateAvailability) __);
}


/// Adds pattern-matching-related methods to [TranslateAvailability].
extension TranslateAvailabilityPatterns on TranslateAvailability {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TranslateNoKey value)?  noKey,TResult Function( TranslateConsentNeeded value)?  needsConsent,TResult Function( TranslateReady value)?  ready,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TranslateNoKey() when noKey != null:
return noKey(_that);case TranslateConsentNeeded() when needsConsent != null:
return needsConsent(_that);case TranslateReady() when ready != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TranslateNoKey value)  noKey,required TResult Function( TranslateConsentNeeded value)  needsConsent,required TResult Function( TranslateReady value)  ready,}){
final _that = this;
switch (_that) {
case TranslateNoKey():
return noKey(_that);case TranslateConsentNeeded():
return needsConsent(_that);case TranslateReady():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TranslateNoKey value)?  noKey,TResult? Function( TranslateConsentNeeded value)?  needsConsent,TResult? Function( TranslateReady value)?  ready,}){
final _that = this;
switch (_that) {
case TranslateNoKey() when noKey != null:
return noKey(_that);case TranslateConsentNeeded() when needsConsent != null:
return needsConsent(_that);case TranslateReady() when ready != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  noKey,TResult Function( ChatVendor vendor)?  needsConsent,TResult Function( ChatVendor vendor)?  ready,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TranslateNoKey() when noKey != null:
return noKey();case TranslateConsentNeeded() when needsConsent != null:
return needsConsent(_that.vendor);case TranslateReady() when ready != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  noKey,required TResult Function( ChatVendor vendor)  needsConsent,required TResult Function( ChatVendor vendor)  ready,}) {final _that = this;
switch (_that) {
case TranslateNoKey():
return noKey();case TranslateConsentNeeded():
return needsConsent(_that.vendor);case TranslateReady():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  noKey,TResult? Function( ChatVendor vendor)?  needsConsent,TResult? Function( ChatVendor vendor)?  ready,}) {final _that = this;
switch (_that) {
case TranslateNoKey() when noKey != null:
return noKey();case TranslateConsentNeeded() when needsConsent != null:
return needsConsent(_that.vendor);case TranslateReady() when ready != null:
return ready(_that.vendor);case _:
  return null;

}
}

}

/// @nodoc


class TranslateNoKey implements TranslateAvailability {
  const TranslateNoKey();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TranslateNoKey);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TranslateAvailability.noKey()';
}


}




/// @nodoc


class TranslateConsentNeeded implements TranslateAvailability {
  const TranslateConsentNeeded(this.vendor);
  

 final  ChatVendor vendor;

/// Create a copy of TranslateAvailability
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TranslateConsentNeededCopyWith<TranslateConsentNeeded> get copyWith => _$TranslateConsentNeededCopyWithImpl<TranslateConsentNeeded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TranslateConsentNeeded&&(identical(other.vendor, vendor) || other.vendor == vendor));
}


@override
int get hashCode => Object.hash(runtimeType,vendor);

@override
String toString() {
  return 'TranslateAvailability.needsConsent(vendor: $vendor)';
}


}

/// @nodoc
abstract mixin class $TranslateConsentNeededCopyWith<$Res> implements $TranslateAvailabilityCopyWith<$Res> {
  factory $TranslateConsentNeededCopyWith(TranslateConsentNeeded value, $Res Function(TranslateConsentNeeded) _then) = _$TranslateConsentNeededCopyWithImpl;
@useResult
$Res call({
 ChatVendor vendor
});




}
/// @nodoc
class _$TranslateConsentNeededCopyWithImpl<$Res>
    implements $TranslateConsentNeededCopyWith<$Res> {
  _$TranslateConsentNeededCopyWithImpl(this._self, this._then);

  final TranslateConsentNeeded _self;
  final $Res Function(TranslateConsentNeeded) _then;

/// Create a copy of TranslateAvailability
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? vendor = null,}) {
  return _then(TranslateConsentNeeded(
null == vendor ? _self.vendor : vendor // ignore: cast_nullable_to_non_nullable
as ChatVendor,
  ));
}


}

/// @nodoc


class TranslateReady implements TranslateAvailability {
  const TranslateReady(this.vendor);
  

 final  ChatVendor vendor;

/// Create a copy of TranslateAvailability
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TranslateReadyCopyWith<TranslateReady> get copyWith => _$TranslateReadyCopyWithImpl<TranslateReady>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TranslateReady&&(identical(other.vendor, vendor) || other.vendor == vendor));
}


@override
int get hashCode => Object.hash(runtimeType,vendor);

@override
String toString() {
  return 'TranslateAvailability.ready(vendor: $vendor)';
}


}

/// @nodoc
abstract mixin class $TranslateReadyCopyWith<$Res> implements $TranslateAvailabilityCopyWith<$Res> {
  factory $TranslateReadyCopyWith(TranslateReady value, $Res Function(TranslateReady) _then) = _$TranslateReadyCopyWithImpl;
@useResult
$Res call({
 ChatVendor vendor
});




}
/// @nodoc
class _$TranslateReadyCopyWithImpl<$Res>
    implements $TranslateReadyCopyWith<$Res> {
  _$TranslateReadyCopyWithImpl(this._self, this._then);

  final TranslateReady _self;
  final $Res Function(TranslateReady) _then;

/// Create a copy of TranslateAvailability
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? vendor = null,}) {
  return _then(TranslateReady(
null == vendor ? _self.vendor : vendor // ignore: cast_nullable_to_non_nullable
as ChatVendor,
  ));
}


}

// dart format on
