// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'todo_parser.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TodoAiAvailability {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodoAiAvailability);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TodoAiAvailability()';
}


}

/// @nodoc
class $TodoAiAvailabilityCopyWith<$Res>  {
$TodoAiAvailabilityCopyWith(TodoAiAvailability _, $Res Function(TodoAiAvailability) __);
}


/// Adds pattern-matching-related methods to [TodoAiAvailability].
extension TodoAiAvailabilityPatterns on TodoAiAvailability {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TodoAiUnavailable value)?  unavailable,TResult Function( TodoAiConsentNeeded value)?  needsConsent,TResult Function( TodoAiReady value)?  ready,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TodoAiUnavailable() when unavailable != null:
return unavailable(_that);case TodoAiConsentNeeded() when needsConsent != null:
return needsConsent(_that);case TodoAiReady() when ready != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TodoAiUnavailable value)  unavailable,required TResult Function( TodoAiConsentNeeded value)  needsConsent,required TResult Function( TodoAiReady value)  ready,}){
final _that = this;
switch (_that) {
case TodoAiUnavailable():
return unavailable(_that);case TodoAiConsentNeeded():
return needsConsent(_that);case TodoAiReady():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TodoAiUnavailable value)?  unavailable,TResult? Function( TodoAiConsentNeeded value)?  needsConsent,TResult? Function( TodoAiReady value)?  ready,}){
final _that = this;
switch (_that) {
case TodoAiUnavailable() when unavailable != null:
return unavailable(_that);case TodoAiConsentNeeded() when needsConsent != null:
return needsConsent(_that);case TodoAiReady() when ready != null:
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
case TodoAiUnavailable() when unavailable != null:
return unavailable();case TodoAiConsentNeeded() when needsConsent != null:
return needsConsent(_that.vendor);case TodoAiReady() when ready != null:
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
case TodoAiUnavailable():
return unavailable();case TodoAiConsentNeeded():
return needsConsent(_that.vendor);case TodoAiReady():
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
case TodoAiUnavailable() when unavailable != null:
return unavailable();case TodoAiConsentNeeded() when needsConsent != null:
return needsConsent(_that.vendor);case TodoAiReady() when ready != null:
return ready(_that.vendor);case _:
  return null;

}
}

}

/// @nodoc


class TodoAiUnavailable implements TodoAiAvailability {
  const TodoAiUnavailable();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodoAiUnavailable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TodoAiAvailability.unavailable()';
}


}




/// @nodoc


class TodoAiConsentNeeded implements TodoAiAvailability {
  const TodoAiConsentNeeded(this.vendor);
  

 final  ChatVendor vendor;

/// Create a copy of TodoAiAvailability
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TodoAiConsentNeededCopyWith<TodoAiConsentNeeded> get copyWith => _$TodoAiConsentNeededCopyWithImpl<TodoAiConsentNeeded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodoAiConsentNeeded&&(identical(other.vendor, vendor) || other.vendor == vendor));
}


@override
int get hashCode => Object.hash(runtimeType,vendor);

@override
String toString() {
  return 'TodoAiAvailability.needsConsent(vendor: $vendor)';
}


}

/// @nodoc
abstract mixin class $TodoAiConsentNeededCopyWith<$Res> implements $TodoAiAvailabilityCopyWith<$Res> {
  factory $TodoAiConsentNeededCopyWith(TodoAiConsentNeeded value, $Res Function(TodoAiConsentNeeded) _then) = _$TodoAiConsentNeededCopyWithImpl;
@useResult
$Res call({
 ChatVendor vendor
});




}
/// @nodoc
class _$TodoAiConsentNeededCopyWithImpl<$Res>
    implements $TodoAiConsentNeededCopyWith<$Res> {
  _$TodoAiConsentNeededCopyWithImpl(this._self, this._then);

  final TodoAiConsentNeeded _self;
  final $Res Function(TodoAiConsentNeeded) _then;

/// Create a copy of TodoAiAvailability
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? vendor = null,}) {
  return _then(TodoAiConsentNeeded(
null == vendor ? _self.vendor : vendor // ignore: cast_nullable_to_non_nullable
as ChatVendor,
  ));
}


}

/// @nodoc


class TodoAiReady implements TodoAiAvailability {
  const TodoAiReady(this.vendor);
  

 final  ChatVendor vendor;

/// Create a copy of TodoAiAvailability
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TodoAiReadyCopyWith<TodoAiReady> get copyWith => _$TodoAiReadyCopyWithImpl<TodoAiReady>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodoAiReady&&(identical(other.vendor, vendor) || other.vendor == vendor));
}


@override
int get hashCode => Object.hash(runtimeType,vendor);

@override
String toString() {
  return 'TodoAiAvailability.ready(vendor: $vendor)';
}


}

/// @nodoc
abstract mixin class $TodoAiReadyCopyWith<$Res> implements $TodoAiAvailabilityCopyWith<$Res> {
  factory $TodoAiReadyCopyWith(TodoAiReady value, $Res Function(TodoAiReady) _then) = _$TodoAiReadyCopyWithImpl;
@useResult
$Res call({
 ChatVendor vendor
});




}
/// @nodoc
class _$TodoAiReadyCopyWithImpl<$Res>
    implements $TodoAiReadyCopyWith<$Res> {
  _$TodoAiReadyCopyWithImpl(this._self, this._then);

  final TodoAiReady _self;
  final $Res Function(TodoAiReady) _then;

/// Create a copy of TodoAiAvailability
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? vendor = null,}) {
  return _then(TodoAiReady(
null == vendor ? _self.vendor : vendor // ignore: cast_nullable_to_non_nullable
as ChatVendor,
  ));
}


}

/// @nodoc
mixin _$TodoParseResult {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodoParseResult);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TodoParseResult()';
}


}

/// @nodoc
class $TodoParseResultCopyWith<$Res>  {
$TodoParseResultCopyWith(TodoParseResult _, $Res Function(TodoParseResult) __);
}


/// Adds pattern-matching-related methods to [TodoParseResult].
extension TodoParseResultPatterns on TodoParseResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TodoParsed value)?  items,TResult Function( TodoParseFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TodoParsed() when items != null:
return items(_that);case TodoParseFailed() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TodoParsed value)  items,required TResult Function( TodoParseFailed value)  failed,}){
final _that = this;
switch (_that) {
case TodoParsed():
return items(_that);case TodoParseFailed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TodoParsed value)?  items,TResult? Function( TodoParseFailed value)?  failed,}){
final _that = this;
switch (_that) {
case TodoParsed() when items != null:
return items(_that);case TodoParseFailed() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( List<TodoDraft> drafts)?  items,TResult Function()?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TodoParsed() when items != null:
return items(_that.drafts);case TodoParseFailed() when failed != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( List<TodoDraft> drafts)  items,required TResult Function()  failed,}) {final _that = this;
switch (_that) {
case TodoParsed():
return items(_that.drafts);case TodoParseFailed():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( List<TodoDraft> drafts)?  items,TResult? Function()?  failed,}) {final _that = this;
switch (_that) {
case TodoParsed() when items != null:
return items(_that.drafts);case TodoParseFailed() when failed != null:
return failed();case _:
  return null;

}
}

}

/// @nodoc


class TodoParsed implements TodoParseResult {
  const TodoParsed(final  List<TodoDraft> drafts): _drafts = drafts;
  

 final  List<TodoDraft> _drafts;
 List<TodoDraft> get drafts {
  if (_drafts is EqualUnmodifiableListView) return _drafts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_drafts);
}


/// Create a copy of TodoParseResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TodoParsedCopyWith<TodoParsed> get copyWith => _$TodoParsedCopyWithImpl<TodoParsed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodoParsed&&const DeepCollectionEquality().equals(other._drafts, _drafts));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_drafts));

@override
String toString() {
  return 'TodoParseResult.items(drafts: $drafts)';
}


}

/// @nodoc
abstract mixin class $TodoParsedCopyWith<$Res> implements $TodoParseResultCopyWith<$Res> {
  factory $TodoParsedCopyWith(TodoParsed value, $Res Function(TodoParsed) _then) = _$TodoParsedCopyWithImpl;
@useResult
$Res call({
 List<TodoDraft> drafts
});




}
/// @nodoc
class _$TodoParsedCopyWithImpl<$Res>
    implements $TodoParsedCopyWith<$Res> {
  _$TodoParsedCopyWithImpl(this._self, this._then);

  final TodoParsed _self;
  final $Res Function(TodoParsed) _then;

/// Create a copy of TodoParseResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? drafts = null,}) {
  return _then(TodoParsed(
null == drafts ? _self._drafts : drafts // ignore: cast_nullable_to_non_nullable
as List<TodoDraft>,
  ));
}


}

/// @nodoc


class TodoParseFailed implements TodoParseResult {
  const TodoParseFailed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodoParseFailed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TodoParseResult.failed()';
}


}




// dart format on
