// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_mode_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AiModeCard {

 String get callId; AiModeCardStatus get status; AiActionReceipt? get receipt; AiActionPreview? get preview;
/// Create a copy of AiModeCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiModeCardCopyWith<AiModeCard> get copyWith => _$AiModeCardCopyWithImpl<AiModeCard>(this as AiModeCard, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiModeCard&&(identical(other.callId, callId) || other.callId == callId)&&(identical(other.status, status) || other.status == status)&&(identical(other.receipt, receipt) || other.receipt == receipt)&&(identical(other.preview, preview) || other.preview == preview));
}


@override
int get hashCode => Object.hash(runtimeType,callId,status,receipt,preview);

@override
String toString() {
  return 'AiModeCard(callId: $callId, status: $status, receipt: $receipt, preview: $preview)';
}


}

/// @nodoc
abstract mixin class $AiModeCardCopyWith<$Res>  {
  factory $AiModeCardCopyWith(AiModeCard value, $Res Function(AiModeCard) _then) = _$AiModeCardCopyWithImpl;
@useResult
$Res call({
 String callId, AiModeCardStatus status, AiActionReceipt? receipt, AiActionPreview? preview
});




}
/// @nodoc
class _$AiModeCardCopyWithImpl<$Res>
    implements $AiModeCardCopyWith<$Res> {
  _$AiModeCardCopyWithImpl(this._self, this._then);

  final AiModeCard _self;
  final $Res Function(AiModeCard) _then;

/// Create a copy of AiModeCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? callId = null,Object? status = null,Object? receipt = freezed,Object? preview = freezed,}) {
  return _then(AiModeCard(
callId: null == callId ? _self.callId : callId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AiModeCardStatus,receipt: freezed == receipt ? _self.receipt : receipt // ignore: cast_nullable_to_non_nullable
as AiActionReceipt?,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as AiActionPreview?,
  ));
}

}


/// Adds pattern-matching-related methods to [AiModeCard].
extension AiModeCardPatterns on AiModeCard {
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
mixin _$AiModeTurn {

 String get question; String get answer; List<AiModeCard> get cards; bool get running; ChatFailure? get failure; ChatErrorDetail? get detail; List<AiFillDraft> get forms;
/// Create a copy of AiModeTurn
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiModeTurnCopyWith<AiModeTurn> get copyWith => _$AiModeTurnCopyWithImpl<AiModeTurn>(this as AiModeTurn, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiModeTurn&&(identical(other.question, question) || other.question == question)&&(identical(other.answer, answer) || other.answer == answer)&&const DeepCollectionEquality().equals(other.cards, cards)&&(identical(other.running, running) || other.running == running)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.detail, detail) || other.detail == detail)&&const DeepCollectionEquality().equals(other.forms, forms));
}


@override
int get hashCode => Object.hash(runtimeType,question,answer,const DeepCollectionEquality().hash(cards),running,failure,detail,const DeepCollectionEquality().hash(forms));

@override
String toString() {
  return 'AiModeTurn(question: $question, answer: $answer, cards: $cards, running: $running, failure: $failure, detail: $detail, forms: $forms)';
}


}

/// @nodoc
abstract mixin class $AiModeTurnCopyWith<$Res>  {
  factory $AiModeTurnCopyWith(AiModeTurn value, $Res Function(AiModeTurn) _then) = _$AiModeTurnCopyWithImpl;
@useResult
$Res call({
 String question, String answer, List<AiModeCard> cards, bool running, ChatFailure? failure, ChatErrorDetail? detail, List<AiFillDraft> forms
});




}
/// @nodoc
class _$AiModeTurnCopyWithImpl<$Res>
    implements $AiModeTurnCopyWith<$Res> {
  _$AiModeTurnCopyWithImpl(this._self, this._then);

  final AiModeTurn _self;
  final $Res Function(AiModeTurn) _then;

/// Create a copy of AiModeTurn
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? question = null,Object? answer = null,Object? cards = null,Object? running = null,Object? failure = freezed,Object? detail = freezed,Object? forms = null,}) {
  return _then(AiModeTurn(
question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,answer: null == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as String,cards: null == cards ? _self.cards : cards // ignore: cast_nullable_to_non_nullable
as List<AiModeCard>,running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as ChatFailure?,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as ChatErrorDetail?,forms: null == forms ? _self.forms : forms // ignore: cast_nullable_to_non_nullable
as List<AiFillDraft>,
  ));
}

}


/// Adds pattern-matching-related methods to [AiModeTurn].
extension AiModeTurnPatterns on AiModeTurn {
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
mixin _$AiModeState {

 bool get open; AiModeAccess get access; ChatVendor? get vendor; List<AiModeTurn> get turns; bool get expanded; AiFillDraft? get formRequest; AiModeEntry? get entry;
/// Create a copy of AiModeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiModeStateCopyWith<AiModeState> get copyWith => _$AiModeStateCopyWithImpl<AiModeState>(this as AiModeState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiModeState&&(identical(other.open, open) || other.open == open)&&(identical(other.access, access) || other.access == access)&&(identical(other.vendor, vendor) || other.vendor == vendor)&&const DeepCollectionEquality().equals(other.turns, turns)&&(identical(other.expanded, expanded) || other.expanded == expanded)&&(identical(other.formRequest, formRequest) || other.formRequest == formRequest)&&(identical(other.entry, entry) || other.entry == entry));
}


@override
int get hashCode => Object.hash(runtimeType,open,access,vendor,const DeepCollectionEquality().hash(turns),expanded,formRequest,entry);

@override
String toString() {
  return 'AiModeState(open: $open, access: $access, vendor: $vendor, turns: $turns, expanded: $expanded, formRequest: $formRequest, entry: $entry)';
}


}

/// @nodoc
abstract mixin class $AiModeStateCopyWith<$Res>  {
  factory $AiModeStateCopyWith(AiModeState value, $Res Function(AiModeState) _then) = _$AiModeStateCopyWithImpl;
@useResult
$Res call({
 bool open, AiModeAccess access, ChatVendor? vendor, List<AiModeTurn> turns, bool expanded, AiFillDraft? formRequest, AiModeEntry? entry
});




}
/// @nodoc
class _$AiModeStateCopyWithImpl<$Res>
    implements $AiModeStateCopyWith<$Res> {
  _$AiModeStateCopyWithImpl(this._self, this._then);

  final AiModeState _self;
  final $Res Function(AiModeState) _then;

/// Create a copy of AiModeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? open = null,Object? access = null,Object? vendor = freezed,Object? turns = null,Object? expanded = null,Object? formRequest = freezed,Object? entry = freezed,}) {
  return _then(AiModeState(
open: null == open ? _self.open : open // ignore: cast_nullable_to_non_nullable
as bool,access: null == access ? _self.access : access // ignore: cast_nullable_to_non_nullable
as AiModeAccess,vendor: freezed == vendor ? _self.vendor : vendor // ignore: cast_nullable_to_non_nullable
as ChatVendor?,turns: null == turns ? _self.turns : turns // ignore: cast_nullable_to_non_nullable
as List<AiModeTurn>,expanded: null == expanded ? _self.expanded : expanded // ignore: cast_nullable_to_non_nullable
as bool,formRequest: freezed == formRequest ? _self.formRequest : formRequest // ignore: cast_nullable_to_non_nullable
as AiFillDraft?,entry: freezed == entry ? _self.entry : entry // ignore: cast_nullable_to_non_nullable
as AiModeEntry?,
  ));
}

}


/// Adds pattern-matching-related methods to [AiModeState].
extension AiModeStatePatterns on AiModeState {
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

// dart format on
