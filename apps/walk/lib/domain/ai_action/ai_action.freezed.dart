// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_action.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AiActionReceipt {

 AiActionArea get area; AiActionVerb get verb; String get title; int get count; DateTime? get when; DateTime? get previousWhen; bool get allDay; Future<bool> Function()? get undo;
/// Create a copy of AiActionReceipt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiActionReceiptCopyWith<AiActionReceipt> get copyWith => _$AiActionReceiptCopyWithImpl<AiActionReceipt>(this as AiActionReceipt, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiActionReceipt&&(identical(other.area, area) || other.area == area)&&(identical(other.verb, verb) || other.verb == verb)&&(identical(other.title, title) || other.title == title)&&(identical(other.count, count) || other.count == count)&&(identical(other.when, when) || other.when == when)&&(identical(other.previousWhen, previousWhen) || other.previousWhen == previousWhen)&&(identical(other.allDay, allDay) || other.allDay == allDay)&&(identical(other.undo, undo) || other.undo == undo));
}


@override
int get hashCode => Object.hash(runtimeType,area,verb,title,count,when,previousWhen,allDay,undo);



}

/// @nodoc
abstract mixin class $AiActionReceiptCopyWith<$Res>  {
  factory $AiActionReceiptCopyWith(AiActionReceipt value, $Res Function(AiActionReceipt) _then) = _$AiActionReceiptCopyWithImpl;
@useResult
$Res call({
 AiActionArea area, AiActionVerb verb, String title, int count, DateTime? when, DateTime? previousWhen, bool allDay, Future<bool> Function()? undo
});




}
/// @nodoc
class _$AiActionReceiptCopyWithImpl<$Res>
    implements $AiActionReceiptCopyWith<$Res> {
  _$AiActionReceiptCopyWithImpl(this._self, this._then);

  final AiActionReceipt _self;
  final $Res Function(AiActionReceipt) _then;

/// Create a copy of AiActionReceipt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? area = null,Object? verb = null,Object? title = null,Object? count = null,Object? when = freezed,Object? previousWhen = freezed,Object? allDay = null,Object? undo = freezed,}) {
  return _then(AiActionReceipt(
area: null == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as AiActionArea,verb: null == verb ? _self.verb : verb // ignore: cast_nullable_to_non_nullable
as AiActionVerb,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,when: freezed == when ? _self.when : when // ignore: cast_nullable_to_non_nullable
as DateTime?,previousWhen: freezed == previousWhen ? _self.previousWhen : previousWhen // ignore: cast_nullable_to_non_nullable
as DateTime?,allDay: null == allDay ? _self.allDay : allDay // ignore: cast_nullable_to_non_nullable
as bool,undo: freezed == undo ? _self.undo : undo // ignore: cast_nullable_to_non_nullable
as Future<bool> Function()?,
  ));
}

}


/// Adds pattern-matching-related methods to [AiActionReceipt].
extension AiActionReceiptPatterns on AiActionReceipt {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({required TResult orElse(),}){
final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(){
final _that = this;
switch (_that) {
case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(){
final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({required TResult orElse(),}) {final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
  return null;

}
}

}

/// @nodoc
mixin _$AiActionPreview {

 AiActionArea get area; AiActionVerb get verb; List<String> get titles; int get count; bool get series;
/// Create a copy of AiActionPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiActionPreviewCopyWith<AiActionPreview> get copyWith => _$AiActionPreviewCopyWithImpl<AiActionPreview>(this as AiActionPreview, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiActionPreview&&(identical(other.area, area) || other.area == area)&&(identical(other.verb, verb) || other.verb == verb)&&const DeepCollectionEquality().equals(other.titles, titles)&&(identical(other.count, count) || other.count == count)&&(identical(other.series, series) || other.series == series));
}


@override
int get hashCode => Object.hash(runtimeType,area,verb,const DeepCollectionEquality().hash(titles),count,series);



}

/// @nodoc
abstract mixin class $AiActionPreviewCopyWith<$Res>  {
  factory $AiActionPreviewCopyWith(AiActionPreview value, $Res Function(AiActionPreview) _then) = _$AiActionPreviewCopyWithImpl;
@useResult
$Res call({
 AiActionArea area, AiActionVerb verb, List<String> titles, int count, bool series
});




}
/// @nodoc
class _$AiActionPreviewCopyWithImpl<$Res>
    implements $AiActionPreviewCopyWith<$Res> {
  _$AiActionPreviewCopyWithImpl(this._self, this._then);

  final AiActionPreview _self;
  final $Res Function(AiActionPreview) _then;

/// Create a copy of AiActionPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? area = null,Object? verb = null,Object? titles = null,Object? count = null,Object? series = null,}) {
  return _then(AiActionPreview(
area: null == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as AiActionArea,verb: null == verb ? _self.verb : verb // ignore: cast_nullable_to_non_nullable
as AiActionVerb,titles: null == titles ? _self.titles : titles // ignore: cast_nullable_to_non_nullable
as List<String>,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,series: null == series ? _self.series : series // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AiActionPreview].
extension AiActionPreviewPatterns on AiActionPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({required TResult orElse(),}){
final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(){
final _that = this;
switch (_that) {
case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(){
final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({required TResult orElse(),}) {final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
  return null;

}
}

}

/// @nodoc
mixin _$AiActionOutcome {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiActionOutcome);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $AiActionOutcomeCopyWith<$Res>  {
$AiActionOutcomeCopyWith(AiActionOutcome _, $Res Function(AiActionOutcome) __);
}


/// Adds pattern-matching-related methods to [AiActionOutcome].
extension AiActionOutcomePatterns on AiActionOutcome {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AiActionDone value)?  done,TResult Function( AiActionNeedsConfirm value)?  confirm,TResult Function( AiActionRejected value)?  rejected,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AiActionDone() when done != null:
return done(_that);case AiActionNeedsConfirm() when confirm != null:
return confirm(_that);case AiActionRejected() when rejected != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AiActionDone value)  done,required TResult Function( AiActionNeedsConfirm value)  confirm,required TResult Function( AiActionRejected value)  rejected,}){
final _that = this;
switch (_that) {
case AiActionDone():
return done(_that);case AiActionNeedsConfirm():
return confirm(_that);case AiActionRejected():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AiActionDone value)?  done,TResult? Function( AiActionNeedsConfirm value)?  confirm,TResult? Function( AiActionRejected value)?  rejected,}){
final _that = this;
switch (_that) {
case AiActionDone() when done != null:
return done(_that);case AiActionNeedsConfirm() when confirm != null:
return confirm(_that);case AiActionRejected() when rejected != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( Map<String, Object?> echo,  AiActionReceipt? receipt)?  done,TResult Function( AiActionPreview preview,  Future<AiActionOutcome> Function() apply)?  confirm,TResult Function( String code)?  rejected,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AiActionDone() when done != null:
return done(_that.echo,_that.receipt);case AiActionNeedsConfirm() when confirm != null:
return confirm(_that.preview,_that.apply);case AiActionRejected() when rejected != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( Map<String, Object?> echo,  AiActionReceipt? receipt)  done,required TResult Function( AiActionPreview preview,  Future<AiActionOutcome> Function() apply)  confirm,required TResult Function( String code)  rejected,}) {final _that = this;
switch (_that) {
case AiActionDone():
return done(_that.echo,_that.receipt);case AiActionNeedsConfirm():
return confirm(_that.preview,_that.apply);case AiActionRejected():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( Map<String, Object?> echo,  AiActionReceipt? receipt)?  done,TResult? Function( AiActionPreview preview,  Future<AiActionOutcome> Function() apply)?  confirm,TResult? Function( String code)?  rejected,}) {final _that = this;
switch (_that) {
case AiActionDone() when done != null:
return done(_that.echo,_that.receipt);case AiActionNeedsConfirm() when confirm != null:
return confirm(_that.preview,_that.apply);case AiActionRejected() when rejected != null:
return rejected(_that.code);case _:
  return null;

}
}

}

/// @nodoc


class AiActionDone extends AiActionOutcome {
  const AiActionDone(final  Map<String, Object?> echo, {this.receipt}): _echo = echo,super._();
  

 final  Map<String, Object?> _echo;
 Map<String, Object?> get echo {
  if (_echo is EqualUnmodifiableMapView) return _echo;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_echo);
}

 final  AiActionReceipt? receipt;

/// Create a copy of AiActionOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiActionDoneCopyWith<AiActionDone> get copyWith => _$AiActionDoneCopyWithImpl<AiActionDone>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiActionDone&&const DeepCollectionEquality().equals(other._echo, _echo)&&(identical(other.receipt, receipt) || other.receipt == receipt));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_echo),receipt);



}

/// @nodoc
abstract mixin class $AiActionDoneCopyWith<$Res> implements $AiActionOutcomeCopyWith<$Res> {
  factory $AiActionDoneCopyWith(AiActionDone value, $Res Function(AiActionDone) _then) = _$AiActionDoneCopyWithImpl;
@useResult
$Res call({
 Map<String, Object?> echo, AiActionReceipt? receipt
});


$AiActionReceiptCopyWith<$Res>? get receipt;

}
/// @nodoc
class _$AiActionDoneCopyWithImpl<$Res>
    implements $AiActionDoneCopyWith<$Res> {
  _$AiActionDoneCopyWithImpl(this._self, this._then);

  final AiActionDone _self;
  final $Res Function(AiActionDone) _then;

/// Create a copy of AiActionOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? echo = null,Object? receipt = freezed,}) {
  return _then(AiActionDone(
null == echo ? _self._echo : echo // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,receipt: freezed == receipt ? _self.receipt : receipt // ignore: cast_nullable_to_non_nullable
as AiActionReceipt?,
  ));
}

/// Create a copy of AiActionOutcome
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AiActionReceiptCopyWith<$Res>? get receipt {
    if (_self.receipt == null) {
    return null;
  }

  return $AiActionReceiptCopyWith<$Res>(_self.receipt!, (value) {
    return _then(_self.copyWith(receipt: value));
  });
}
}

/// @nodoc


class AiActionNeedsConfirm extends AiActionOutcome {
  const AiActionNeedsConfirm(this.preview, this.apply): super._();
  

 final  AiActionPreview preview;
 final  Future<AiActionOutcome> Function() apply;

/// Create a copy of AiActionOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiActionNeedsConfirmCopyWith<AiActionNeedsConfirm> get copyWith => _$AiActionNeedsConfirmCopyWithImpl<AiActionNeedsConfirm>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiActionNeedsConfirm&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.apply, apply) || other.apply == apply));
}


@override
int get hashCode => Object.hash(runtimeType,preview,apply);



}

/// @nodoc
abstract mixin class $AiActionNeedsConfirmCopyWith<$Res> implements $AiActionOutcomeCopyWith<$Res> {
  factory $AiActionNeedsConfirmCopyWith(AiActionNeedsConfirm value, $Res Function(AiActionNeedsConfirm) _then) = _$AiActionNeedsConfirmCopyWithImpl;
@useResult
$Res call({
 AiActionPreview preview, Future<AiActionOutcome> Function() apply
});


$AiActionPreviewCopyWith<$Res> get preview;

}
/// @nodoc
class _$AiActionNeedsConfirmCopyWithImpl<$Res>
    implements $AiActionNeedsConfirmCopyWith<$Res> {
  _$AiActionNeedsConfirmCopyWithImpl(this._self, this._then);

  final AiActionNeedsConfirm _self;
  final $Res Function(AiActionNeedsConfirm) _then;

/// Create a copy of AiActionOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? preview = null,Object? apply = null,}) {
  return _then(AiActionNeedsConfirm(
null == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as AiActionPreview,null == apply ? _self.apply : apply // ignore: cast_nullable_to_non_nullable
as Future<AiActionOutcome> Function(),
  ));
}

/// Create a copy of AiActionOutcome
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AiActionPreviewCopyWith<$Res> get preview {
  
  return $AiActionPreviewCopyWith<$Res>(_self.preview, (value) {
    return _then(_self.copyWith(preview: value));
  });
}
}

/// @nodoc


class AiActionRejected extends AiActionOutcome {
  const AiActionRejected(this.code): super._();
  

 final  String code;

/// Create a copy of AiActionOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiActionRejectedCopyWith<AiActionRejected> get copyWith => _$AiActionRejectedCopyWithImpl<AiActionRejected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiActionRejected&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode => Object.hash(runtimeType,code);



}

/// @nodoc
abstract mixin class $AiActionRejectedCopyWith<$Res> implements $AiActionOutcomeCopyWith<$Res> {
  factory $AiActionRejectedCopyWith(AiActionRejected value, $Res Function(AiActionRejected) _then) = _$AiActionRejectedCopyWithImpl;
@useResult
$Res call({
 String code
});




}
/// @nodoc
class _$AiActionRejectedCopyWithImpl<$Res>
    implements $AiActionRejectedCopyWith<$Res> {
  _$AiActionRejectedCopyWithImpl(this._self, this._then);

  final AiActionRejected _self;
  final $Res Function(AiActionRejected) _then;

/// Create a copy of AiActionOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,}) {
  return _then(AiActionRejected(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
