// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_filler.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AiFillAvailability {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiFillAvailability);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AiFillAvailability()';
}


}

/// @nodoc
class $AiFillAvailabilityCopyWith<$Res>  {
$AiFillAvailabilityCopyWith(AiFillAvailability _, $Res Function(AiFillAvailability) __);
}


/// Adds pattern-matching-related methods to [AiFillAvailability].
extension AiFillAvailabilityPatterns on AiFillAvailability {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AiFillUnavailable value)?  unavailable,TResult Function( AiFillConsentNeeded value)?  needsConsent,TResult Function( AiFillReady value)?  ready,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AiFillUnavailable() when unavailable != null:
return unavailable(_that);case AiFillConsentNeeded() when needsConsent != null:
return needsConsent(_that);case AiFillReady() when ready != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AiFillUnavailable value)  unavailable,required TResult Function( AiFillConsentNeeded value)  needsConsent,required TResult Function( AiFillReady value)  ready,}){
final _that = this;
switch (_that) {
case AiFillUnavailable():
return unavailable(_that);case AiFillConsentNeeded():
return needsConsent(_that);case AiFillReady():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AiFillUnavailable value)?  unavailable,TResult? Function( AiFillConsentNeeded value)?  needsConsent,TResult? Function( AiFillReady value)?  ready,}){
final _that = this;
switch (_that) {
case AiFillUnavailable() when unavailable != null:
return unavailable(_that);case AiFillConsentNeeded() when needsConsent != null:
return needsConsent(_that);case AiFillReady() when ready != null:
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
case AiFillUnavailable() when unavailable != null:
return unavailable();case AiFillConsentNeeded() when needsConsent != null:
return needsConsent(_that.vendor);case AiFillReady() when ready != null:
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
case AiFillUnavailable():
return unavailable();case AiFillConsentNeeded():
return needsConsent(_that.vendor);case AiFillReady():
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
case AiFillUnavailable() when unavailable != null:
return unavailable();case AiFillConsentNeeded() when needsConsent != null:
return needsConsent(_that.vendor);case AiFillReady() when ready != null:
return ready(_that.vendor);case _:
  return null;

}
}

}

/// @nodoc


class AiFillUnavailable implements AiFillAvailability {
  const AiFillUnavailable();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiFillUnavailable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AiFillAvailability.unavailable()';
}


}




/// @nodoc


class AiFillConsentNeeded implements AiFillAvailability {
  const AiFillConsentNeeded(this.vendor);
  

 final  ChatVendor vendor;

/// Create a copy of AiFillAvailability
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiFillConsentNeededCopyWith<AiFillConsentNeeded> get copyWith => _$AiFillConsentNeededCopyWithImpl<AiFillConsentNeeded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiFillConsentNeeded&&(identical(other.vendor, vendor) || other.vendor == vendor));
}


@override
int get hashCode => Object.hash(runtimeType,vendor);

@override
String toString() {
  return 'AiFillAvailability.needsConsent(vendor: $vendor)';
}


}

/// @nodoc
abstract mixin class $AiFillConsentNeededCopyWith<$Res> implements $AiFillAvailabilityCopyWith<$Res> {
  factory $AiFillConsentNeededCopyWith(AiFillConsentNeeded value, $Res Function(AiFillConsentNeeded) _then) = _$AiFillConsentNeededCopyWithImpl;
@useResult
$Res call({
 ChatVendor vendor
});




}
/// @nodoc
class _$AiFillConsentNeededCopyWithImpl<$Res>
    implements $AiFillConsentNeededCopyWith<$Res> {
  _$AiFillConsentNeededCopyWithImpl(this._self, this._then);

  final AiFillConsentNeeded _self;
  final $Res Function(AiFillConsentNeeded) _then;

/// Create a copy of AiFillAvailability
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? vendor = null,}) {
  return _then(AiFillConsentNeeded(
null == vendor ? _self.vendor : vendor // ignore: cast_nullable_to_non_nullable
as ChatVendor,
  ));
}


}

/// @nodoc


class AiFillReady implements AiFillAvailability {
  const AiFillReady(this.vendor);
  

 final  ChatVendor vendor;

/// Create a copy of AiFillAvailability
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiFillReadyCopyWith<AiFillReady> get copyWith => _$AiFillReadyCopyWithImpl<AiFillReady>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiFillReady&&(identical(other.vendor, vendor) || other.vendor == vendor));
}


@override
int get hashCode => Object.hash(runtimeType,vendor);

@override
String toString() {
  return 'AiFillAvailability.ready(vendor: $vendor)';
}


}

/// @nodoc
abstract mixin class $AiFillReadyCopyWith<$Res> implements $AiFillAvailabilityCopyWith<$Res> {
  factory $AiFillReadyCopyWith(AiFillReady value, $Res Function(AiFillReady) _then) = _$AiFillReadyCopyWithImpl;
@useResult
$Res call({
 ChatVendor vendor
});




}
/// @nodoc
class _$AiFillReadyCopyWithImpl<$Res>
    implements $AiFillReadyCopyWith<$Res> {
  _$AiFillReadyCopyWithImpl(this._self, this._then);

  final AiFillReady _self;
  final $Res Function(AiFillReady) _then;

/// Create a copy of AiFillAvailability
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? vendor = null,}) {
  return _then(AiFillReady(
null == vendor ? _self.vendor : vendor // ignore: cast_nullable_to_non_nullable
as ChatVendor,
  ));
}


}

/// @nodoc
mixin _$AiFillResult<D extends AiFillDraft> {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiFillResult<D>);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $AiFillResultCopyWith<D extends AiFillDraft,$Res>  {
$AiFillResultCopyWith(AiFillResult<D> _, $Res Function(AiFillResult<D>) __);
}


/// Adds pattern-matching-related methods to [AiFillResult].
extension AiFillResultPatterns<D extends AiFillDraft> on AiFillResult<D> {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AiFillDone<D> value)?  filled,TResult Function( AiFillFailed<D> value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AiFillDone() when filled != null:
return filled(_that);case AiFillFailed() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AiFillDone<D> value)  filled,required TResult Function( AiFillFailed<D> value)  failed,}){
final _that = this;
switch (_that) {
case AiFillDone():
return filled(_that);case AiFillFailed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AiFillDone<D> value)?  filled,TResult? Function( AiFillFailed<D> value)?  failed,}){
final _that = this;
switch (_that) {
case AiFillDone() when filled != null:
return filled(_that);case AiFillFailed() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( D draft)?  filled,TResult Function()?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AiFillDone() when filled != null:
return filled(_that.draft);case AiFillFailed() when failed != null:
return failed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( D draft)  filled,required TResult Function()  failed,}) {final _that = this;
switch (_that) {
case AiFillDone():
return filled(_that.draft);case AiFillFailed():
return failed();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( D draft)?  filled,TResult? Function()?  failed,}) {final _that = this;
switch (_that) {
case AiFillDone() when filled != null:
return filled(_that.draft);case AiFillFailed() when failed != null:
return failed();case _:
  return null;

}
}

}

/// @nodoc


class AiFillDone<D extends AiFillDraft> extends AiFillResult<D> {
  const AiFillDone(this.draft): super._();
  

 final  D draft;

/// Create a copy of AiFillResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiFillDoneCopyWith<D, AiFillDone<D>> get copyWith => _$AiFillDoneCopyWithImpl<D, AiFillDone<D>>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiFillDone<D>&&const DeepCollectionEquality().equals(other.draft, draft));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(draft));



}

/// @nodoc
abstract mixin class $AiFillDoneCopyWith<D extends AiFillDraft,$Res> implements $AiFillResultCopyWith<D, $Res> {
  factory $AiFillDoneCopyWith(AiFillDone<D> value, $Res Function(AiFillDone<D>) _then) = _$AiFillDoneCopyWithImpl;
@useResult
$Res call({
 D draft
});




}
/// @nodoc
class _$AiFillDoneCopyWithImpl<D extends AiFillDraft,$Res>
    implements $AiFillDoneCopyWith<D, $Res> {
  _$AiFillDoneCopyWithImpl(this._self, this._then);

  final AiFillDone<D> _self;
  final $Res Function(AiFillDone<D>) _then;

/// Create a copy of AiFillResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? draft = null,}) {
  return _then(AiFillDone<D>(
null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as D,
  ));
}


}

/// @nodoc


class AiFillFailed<D extends AiFillDraft> extends AiFillResult<D> {
  const AiFillFailed(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiFillFailed<D>);
}


@override
int get hashCode => runtimeType.hashCode;



}




// dart format on
