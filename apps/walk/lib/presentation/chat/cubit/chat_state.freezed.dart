// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AttachmentNotice {

 String get name; AttachmentRejection get reason;
/// Create a copy of AttachmentNotice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttachmentNoticeCopyWith<AttachmentNotice> get copyWith => _$AttachmentNoticeCopyWithImpl<AttachmentNotice>(this as AttachmentNotice, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttachmentNotice&&(identical(other.name, name) || other.name == name)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode => Object.hash(runtimeType,name,reason);

@override
String toString() {
  return 'AttachmentNotice(name: $name, reason: $reason)';
}


}

/// @nodoc
abstract mixin class $AttachmentNoticeCopyWith<$Res>  {
  factory $AttachmentNoticeCopyWith(AttachmentNotice value, $Res Function(AttachmentNotice) _then) = _$AttachmentNoticeCopyWithImpl;
@useResult
$Res call({
 String name, AttachmentRejection reason
});




}
/// @nodoc
class _$AttachmentNoticeCopyWithImpl<$Res>
    implements $AttachmentNoticeCopyWith<$Res> {
  _$AttachmentNoticeCopyWithImpl(this._self, this._then);

  final AttachmentNotice _self;
  final $Res Function(AttachmentNotice) _then;

/// Create a copy of AttachmentNotice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? reason = null,}) {
  return _then(AttachmentNotice(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as AttachmentRejection,
  ));
}

}


/// Adds pattern-matching-related methods to [AttachmentNotice].
extension AttachmentNoticePatterns on AttachmentNotice {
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
mixin _$PendingApproval {

 String get callId; WritePlan get plan;
/// Create a copy of PendingApproval
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingApprovalCopyWith<PendingApproval> get copyWith => _$PendingApprovalCopyWithImpl<PendingApproval>(this as PendingApproval, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingApproval&&(identical(other.callId, callId) || other.callId == callId)&&(identical(other.plan, plan) || other.plan == plan));
}


@override
int get hashCode => Object.hash(runtimeType,callId,plan);

@override
String toString() {
  return 'PendingApproval(callId: $callId, plan: $plan)';
}


}

/// @nodoc
abstract mixin class $PendingApprovalCopyWith<$Res>  {
  factory $PendingApprovalCopyWith(PendingApproval value, $Res Function(PendingApproval) _then) = _$PendingApprovalCopyWithImpl;
@useResult
$Res call({
 String callId, WritePlan plan
});




}
/// @nodoc
class _$PendingApprovalCopyWithImpl<$Res>
    implements $PendingApprovalCopyWith<$Res> {
  _$PendingApprovalCopyWithImpl(this._self, this._then);

  final PendingApproval _self;
  final $Res Function(PendingApproval) _then;

/// Create a copy of PendingApproval
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? callId = null,Object? plan = null,}) {
  return _then(PendingApproval(
callId: null == callId ? _self.callId : callId // ignore: cast_nullable_to_non_nullable
as String,plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as WritePlan,
  ));
}

}


/// Adds pattern-matching-related methods to [PendingApproval].
extension PendingApprovalPatterns on PendingApproval {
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
mixin _$SavedFileNotice {

 String get path; String get name; bool get deleted;
/// Create a copy of SavedFileNotice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedFileNoticeCopyWith<SavedFileNotice> get copyWith => _$SavedFileNoticeCopyWithImpl<SavedFileNotice>(this as SavedFileNotice, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedFileNotice&&(identical(other.path, path) || other.path == path)&&(identical(other.name, name) || other.name == name)&&(identical(other.deleted, deleted) || other.deleted == deleted));
}


@override
int get hashCode => Object.hash(runtimeType,path,name,deleted);



}

/// @nodoc
abstract mixin class $SavedFileNoticeCopyWith<$Res>  {
  factory $SavedFileNoticeCopyWith(SavedFileNotice value, $Res Function(SavedFileNotice) _then) = _$SavedFileNoticeCopyWithImpl;
@useResult
$Res call({
 String path, String name, bool deleted
});




}
/// @nodoc
class _$SavedFileNoticeCopyWithImpl<$Res>
    implements $SavedFileNoticeCopyWith<$Res> {
  _$SavedFileNoticeCopyWithImpl(this._self, this._then);

  final SavedFileNotice _self;
  final $Res Function(SavedFileNotice) _then;

/// Create a copy of SavedFileNotice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? path = null,Object? name = null,Object? deleted = null,}) {
  return _then(SavedFileNotice(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SavedFileNotice].
extension SavedFileNoticePatterns on SavedFileNotice {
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
mixin _$ChatTodoForm {

 String get callId; List<TodoDraft> get drafts; bool get saved;
/// Create a copy of ChatTodoForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatTodoFormCopyWith<ChatTodoForm> get copyWith => _$ChatTodoFormCopyWithImpl<ChatTodoForm>(this as ChatTodoForm, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatTodoForm&&(identical(other.callId, callId) || other.callId == callId)&&const DeepCollectionEquality().equals(other.drafts, drafts)&&(identical(other.saved, saved) || other.saved == saved));
}


@override
int get hashCode => Object.hash(runtimeType,callId,const DeepCollectionEquality().hash(drafts),saved);



}

/// @nodoc
abstract mixin class $ChatTodoFormCopyWith<$Res>  {
  factory $ChatTodoFormCopyWith(ChatTodoForm value, $Res Function(ChatTodoForm) _then) = _$ChatTodoFormCopyWithImpl;
@useResult
$Res call({
 String callId, List<TodoDraft> drafts, bool saved
});




}
/// @nodoc
class _$ChatTodoFormCopyWithImpl<$Res>
    implements $ChatTodoFormCopyWith<$Res> {
  _$ChatTodoFormCopyWithImpl(this._self, this._then);

  final ChatTodoForm _self;
  final $Res Function(ChatTodoForm) _then;

/// Create a copy of ChatTodoForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? callId = null,Object? drafts = null,Object? saved = null,}) {
  return _then(ChatTodoForm(
callId: null == callId ? _self.callId : callId // ignore: cast_nullable_to_non_nullable
as String,drafts: null == drafts ? _self.drafts : drafts // ignore: cast_nullable_to_non_nullable
as List<TodoDraft>,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatTodoForm].
extension ChatTodoFormPatterns on ChatTodoForm {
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
mixin _$ChatEventForm {

 String get callId; EventContent get content; bool get saved;
/// Create a copy of ChatEventForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatEventFormCopyWith<ChatEventForm> get copyWith => _$ChatEventFormCopyWithImpl<ChatEventForm>(this as ChatEventForm, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatEventForm&&(identical(other.callId, callId) || other.callId == callId)&&(identical(other.content, content) || other.content == content)&&(identical(other.saved, saved) || other.saved == saved));
}


@override
int get hashCode => Object.hash(runtimeType,callId,content,saved);



}

/// @nodoc
abstract mixin class $ChatEventFormCopyWith<$Res>  {
  factory $ChatEventFormCopyWith(ChatEventForm value, $Res Function(ChatEventForm) _then) = _$ChatEventFormCopyWithImpl;
@useResult
$Res call({
 String callId, EventContent content, bool saved
});




}
/// @nodoc
class _$ChatEventFormCopyWithImpl<$Res>
    implements $ChatEventFormCopyWith<$Res> {
  _$ChatEventFormCopyWithImpl(this._self, this._then);

  final ChatEventForm _self;
  final $Res Function(ChatEventForm) _then;

/// Create a copy of ChatEventForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? callId = null,Object? content = null,Object? saved = null,}) {
  return _then(ChatEventForm(
callId: null == callId ? _self.callId : callId // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as EventContent,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatEventForm].
extension ChatEventFormPatterns on ChatEventForm {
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
mixin _$ChatBubble {

 ChatRole get role; String get text; List<DiaryEntry> get cited; ChatFailure? get failure; ChatErrorDetail? get failureDetail; bool get stopped; int? get seq; ChatProgress? get progress; List<ChatAttachmentRef> get attachments; String? get model; List<ChatEventForm> get eventForms; List<ChatTodoForm> get todoForms;
/// Create a copy of ChatBubble
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatBubbleCopyWith<ChatBubble> get copyWith => _$ChatBubbleCopyWithImpl<ChatBubble>(this as ChatBubble, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatBubble&&(identical(other.role, role) || other.role == role)&&(identical(other.text, text) || other.text == text)&&const DeepCollectionEquality().equals(other.cited, cited)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.failureDetail, failureDetail) || other.failureDetail == failureDetail)&&(identical(other.stopped, stopped) || other.stopped == stopped)&&(identical(other.seq, seq) || other.seq == seq)&&(identical(other.progress, progress) || other.progress == progress)&&const DeepCollectionEquality().equals(other.attachments, attachments)&&(identical(other.model, model) || other.model == model)&&const DeepCollectionEquality().equals(other.eventForms, eventForms)&&const DeepCollectionEquality().equals(other.todoForms, todoForms));
}


@override
int get hashCode => Object.hash(runtimeType,role,text,const DeepCollectionEquality().hash(cited),failure,failureDetail,stopped,seq,progress,const DeepCollectionEquality().hash(attachments),model,const DeepCollectionEquality().hash(eventForms),const DeepCollectionEquality().hash(todoForms));



}

/// @nodoc
abstract mixin class $ChatBubbleCopyWith<$Res>  {
  factory $ChatBubbleCopyWith(ChatBubble value, $Res Function(ChatBubble) _then) = _$ChatBubbleCopyWithImpl;
@useResult
$Res call({
 ChatRole role, String text, List<DiaryEntry> cited, ChatFailure? failure, ChatErrorDetail? failureDetail, bool stopped, int? seq, ChatProgress? progress, List<ChatAttachmentRef> attachments, String? model, List<ChatEventForm> eventForms, List<ChatTodoForm> todoForms
});




}
/// @nodoc
class _$ChatBubbleCopyWithImpl<$Res>
    implements $ChatBubbleCopyWith<$Res> {
  _$ChatBubbleCopyWithImpl(this._self, this._then);

  final ChatBubble _self;
  final $Res Function(ChatBubble) _then;

/// Create a copy of ChatBubble
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = null,Object? text = null,Object? cited = null,Object? failure = freezed,Object? failureDetail = freezed,Object? stopped = null,Object? seq = freezed,Object? progress = freezed,Object? attachments = null,Object? model = freezed,Object? eventForms = null,Object? todoForms = null,}) {
  return _then(ChatBubble(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as ChatRole,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,cited: null == cited ? _self.cited : cited // ignore: cast_nullable_to_non_nullable
as List<DiaryEntry>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as ChatFailure?,failureDetail: freezed == failureDetail ? _self.failureDetail : failureDetail // ignore: cast_nullable_to_non_nullable
as ChatErrorDetail?,stopped: null == stopped ? _self.stopped : stopped // ignore: cast_nullable_to_non_nullable
as bool,seq: freezed == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int?,progress: freezed == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as ChatProgress?,attachments: null == attachments ? _self.attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<ChatAttachmentRef>,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String?,eventForms: null == eventForms ? _self.eventForms : eventForms // ignore: cast_nullable_to_non_nullable
as List<ChatEventForm>,todoForms: null == todoForms ? _self.todoForms : todoForms // ignore: cast_nullable_to_non_nullable
as List<ChatTodoForm>,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatBubble].
extension ChatBubblePatterns on ChatBubble {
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
mixin _$ChatState {

 ChatAccess get access; List<ChatBubble> get bubbles; bool get busy; String? get restoredDraft; String? get conversationId; bool get temporary; ChatVendor get vendor; bool get loading; ModelChipData? get model; bool get modelsInvalidKey; bool get selectionReplaced; List<ChatAttachment> get pendingAttachments; AttachmentNotice? get attachmentNotice; AttachBlock? get attachBlock; bool get preparing; bool get useRecords; PendingApproval? get pendingApproval; SavedFileNotice? get savedFile; ChatEventForm? get eventFormRequest; ChatTodoForm? get todoFormRequest;
/// Create a copy of ChatState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatStateCopyWith<ChatState> get copyWith => _$ChatStateCopyWithImpl<ChatState>(this as ChatState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatState&&(identical(other.access, access) || other.access == access)&&const DeepCollectionEquality().equals(other.bubbles, bubbles)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.restoredDraft, restoredDraft) || other.restoredDraft == restoredDraft)&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&(identical(other.temporary, temporary) || other.temporary == temporary)&&(identical(other.vendor, vendor) || other.vendor == vendor)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.model, model) || other.model == model)&&(identical(other.modelsInvalidKey, modelsInvalidKey) || other.modelsInvalidKey == modelsInvalidKey)&&(identical(other.selectionReplaced, selectionReplaced) || other.selectionReplaced == selectionReplaced)&&const DeepCollectionEquality().equals(other.pendingAttachments, pendingAttachments)&&(identical(other.attachmentNotice, attachmentNotice) || other.attachmentNotice == attachmentNotice)&&(identical(other.attachBlock, attachBlock) || other.attachBlock == attachBlock)&&(identical(other.preparing, preparing) || other.preparing == preparing)&&(identical(other.useRecords, useRecords) || other.useRecords == useRecords)&&(identical(other.pendingApproval, pendingApproval) || other.pendingApproval == pendingApproval)&&(identical(other.savedFile, savedFile) || other.savedFile == savedFile)&&(identical(other.eventFormRequest, eventFormRequest) || other.eventFormRequest == eventFormRequest)&&(identical(other.todoFormRequest, todoFormRequest) || other.todoFormRequest == todoFormRequest));
}


@override
int get hashCode => Object.hashAll([runtimeType,access,const DeepCollectionEquality().hash(bubbles),busy,restoredDraft,conversationId,temporary,vendor,loading,model,modelsInvalidKey,selectionReplaced,const DeepCollectionEquality().hash(pendingAttachments),attachmentNotice,attachBlock,preparing,useRecords,pendingApproval,savedFile,eventFormRequest,todoFormRequest]);



}

/// @nodoc
abstract mixin class $ChatStateCopyWith<$Res>  {
  factory $ChatStateCopyWith(ChatState value, $Res Function(ChatState) _then) = _$ChatStateCopyWithImpl;
@useResult
$Res call({
 ChatAccess access, List<ChatBubble> bubbles, bool busy, String? restoredDraft, String? conversationId, bool temporary, ChatVendor vendor, bool loading, ModelChipData? model, bool modelsInvalidKey, bool selectionReplaced, List<ChatAttachment> pendingAttachments, AttachmentNotice? attachmentNotice, AttachBlock? attachBlock, bool preparing, bool useRecords, PendingApproval? pendingApproval, SavedFileNotice? savedFile, ChatEventForm? eventFormRequest, ChatTodoForm? todoFormRequest
});




}
/// @nodoc
class _$ChatStateCopyWithImpl<$Res>
    implements $ChatStateCopyWith<$Res> {
  _$ChatStateCopyWithImpl(this._self, this._then);

  final ChatState _self;
  final $Res Function(ChatState) _then;

/// Create a copy of ChatState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? access = null,Object? bubbles = null,Object? busy = null,Object? restoredDraft = freezed,Object? conversationId = freezed,Object? temporary = null,Object? vendor = null,Object? loading = null,Object? model = freezed,Object? modelsInvalidKey = null,Object? selectionReplaced = null,Object? pendingAttachments = null,Object? attachmentNotice = freezed,Object? attachBlock = freezed,Object? preparing = null,Object? useRecords = null,Object? pendingApproval = freezed,Object? savedFile = freezed,Object? eventFormRequest = freezed,Object? todoFormRequest = freezed,}) {
  return _then(ChatState(
access: null == access ? _self.access : access // ignore: cast_nullable_to_non_nullable
as ChatAccess,bubbles: null == bubbles ? _self.bubbles : bubbles // ignore: cast_nullable_to_non_nullable
as List<ChatBubble>,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,restoredDraft: freezed == restoredDraft ? _self.restoredDraft : restoredDraft // ignore: cast_nullable_to_non_nullable
as String?,conversationId: freezed == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String?,temporary: null == temporary ? _self.temporary : temporary // ignore: cast_nullable_to_non_nullable
as bool,vendor: null == vendor ? _self.vendor : vendor // ignore: cast_nullable_to_non_nullable
as ChatVendor,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as ModelChipData?,modelsInvalidKey: null == modelsInvalidKey ? _self.modelsInvalidKey : modelsInvalidKey // ignore: cast_nullable_to_non_nullable
as bool,selectionReplaced: null == selectionReplaced ? _self.selectionReplaced : selectionReplaced // ignore: cast_nullable_to_non_nullable
as bool,pendingAttachments: null == pendingAttachments ? _self.pendingAttachments : pendingAttachments // ignore: cast_nullable_to_non_nullable
as List<ChatAttachment>,attachmentNotice: freezed == attachmentNotice ? _self.attachmentNotice : attachmentNotice // ignore: cast_nullable_to_non_nullable
as AttachmentNotice?,attachBlock: freezed == attachBlock ? _self.attachBlock : attachBlock // ignore: cast_nullable_to_non_nullable
as AttachBlock?,preparing: null == preparing ? _self.preparing : preparing // ignore: cast_nullable_to_non_nullable
as bool,useRecords: null == useRecords ? _self.useRecords : useRecords // ignore: cast_nullable_to_non_nullable
as bool,pendingApproval: freezed == pendingApproval ? _self.pendingApproval : pendingApproval // ignore: cast_nullable_to_non_nullable
as PendingApproval?,savedFile: freezed == savedFile ? _self.savedFile : savedFile // ignore: cast_nullable_to_non_nullable
as SavedFileNotice?,eventFormRequest: freezed == eventFormRequest ? _self.eventFormRequest : eventFormRequest // ignore: cast_nullable_to_non_nullable
as ChatEventForm?,todoFormRequest: freezed == todoFormRequest ? _self.todoFormRequest : todoFormRequest // ignore: cast_nullable_to_non_nullable
as ChatTodoForm?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatState].
extension ChatStatePatterns on ChatState {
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
