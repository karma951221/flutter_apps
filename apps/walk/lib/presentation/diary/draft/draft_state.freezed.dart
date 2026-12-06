// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'draft_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DraftRun {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DraftRun);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'DraftRun()';
}


}

/// @nodoc
class $DraftRunCopyWith<$Res>  {
$DraftRunCopyWith(DraftRun _, $Res Function(DraftRun) __);
}


/// Adds pattern-matching-related methods to [DraftRun].
extension DraftRunPatterns on DraftRun {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DraftRunIdle value)?  idle,TResult Function( DraftRunWriting value)?  writing,TResult Function( DraftRunDone value)?  done,TResult Function( DraftRunFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DraftRunIdle() when idle != null:
return idle(_that);case DraftRunWriting() when writing != null:
return writing(_that);case DraftRunDone() when done != null:
return done(_that);case DraftRunFailed() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DraftRunIdle value)  idle,required TResult Function( DraftRunWriting value)  writing,required TResult Function( DraftRunDone value)  done,required TResult Function( DraftRunFailed value)  failed,}){
final _that = this;
switch (_that) {
case DraftRunIdle():
return idle(_that);case DraftRunWriting():
return writing(_that);case DraftRunDone():
return done(_that);case DraftRunFailed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DraftRunIdle value)?  idle,TResult? Function( DraftRunWriting value)?  writing,TResult? Function( DraftRunDone value)?  done,TResult? Function( DraftRunFailed value)?  failed,}){
final _that = this;
switch (_that) {
case DraftRunIdle() when idle != null:
return idle(_that);case DraftRunWriting() when writing != null:
return writing(_that);case DraftRunDone() when done != null:
return done(_that);case DraftRunFailed() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  writing,TResult Function()?  done,TResult Function( ChatFailure failure,  ChatErrorDetail? detail)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DraftRunIdle() when idle != null:
return idle();case DraftRunWriting() when writing != null:
return writing();case DraftRunDone() when done != null:
return done();case DraftRunFailed() when failed != null:
return failed(_that.failure,_that.detail);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  writing,required TResult Function()  done,required TResult Function( ChatFailure failure,  ChatErrorDetail? detail)  failed,}) {final _that = this;
switch (_that) {
case DraftRunIdle():
return idle();case DraftRunWriting():
return writing();case DraftRunDone():
return done();case DraftRunFailed():
return failed(_that.failure,_that.detail);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  writing,TResult? Function()?  done,TResult? Function( ChatFailure failure,  ChatErrorDetail? detail)?  failed,}) {final _that = this;
switch (_that) {
case DraftRunIdle() when idle != null:
return idle();case DraftRunWriting() when writing != null:
return writing();case DraftRunDone() when done != null:
return done();case DraftRunFailed() when failed != null:
return failed(_that.failure,_that.detail);case _:
  return null;

}
}

}

/// @nodoc


class DraftRunIdle implements DraftRun {
  const DraftRunIdle();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DraftRunIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'DraftRun.idle()';
}


}




/// @nodoc


class DraftRunWriting implements DraftRun {
  const DraftRunWriting();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DraftRunWriting);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'DraftRun.writing()';
}


}




/// @nodoc


class DraftRunDone implements DraftRun {
  const DraftRunDone();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DraftRunDone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'DraftRun.done()';
}


}




/// @nodoc


class DraftRunFailed implements DraftRun {
  const DraftRunFailed(this.failure, {this.detail});
  

 final  ChatFailure failure;
 final  ChatErrorDetail? detail;

/// Create a copy of DraftRun
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DraftRunFailedCopyWith<DraftRunFailed> get copyWith => _$DraftRunFailedCopyWithImpl<DraftRunFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DraftRunFailed&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode => Object.hash(runtimeType,failure,detail);

@override
String toString() {
  return 'DraftRun.failed(failure: $failure, detail: $detail)';
}


}

/// @nodoc
abstract mixin class $DraftRunFailedCopyWith<$Res> implements $DraftRunCopyWith<$Res> {
  factory $DraftRunFailedCopyWith(DraftRunFailed value, $Res Function(DraftRunFailed) _then) = _$DraftRunFailedCopyWithImpl;
@useResult
$Res call({
 ChatFailure failure, ChatErrorDetail? detail
});


$ChatErrorDetailCopyWith<$Res>? get detail;

}
/// @nodoc
class _$DraftRunFailedCopyWithImpl<$Res>
    implements $DraftRunFailedCopyWith<$Res> {
  _$DraftRunFailedCopyWithImpl(this._self, this._then);

  final DraftRunFailed _self;
  final $Res Function(DraftRunFailed) _then;

/// Create a copy of DraftRun
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,Object? detail = freezed,}) {
  return _then(DraftRunFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as ChatFailure,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as ChatErrorDetail?,
  ));
}

/// Create a copy of DraftRun
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatErrorDetailCopyWith<$Res>? get detail {
    if (_self.detail == null) {
    return null;
  }

  return $ChatErrorDetailCopyWith<$Res>(_self.detail!, (value) {
    return _then(_self.copyWith(detail: value));
  });
}
}

/// @nodoc
mixin _$DraftState {

 DraftRun get run; String get text; String? get memo; bool get polish; String? get lastDraft; bool get includePhotos; List<String> get addedTags;
/// Create a copy of DraftState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DraftStateCopyWith<DraftState> get copyWith => _$DraftStateCopyWithImpl<DraftState>(this as DraftState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DraftState&&(identical(other.run, run) || other.run == run)&&(identical(other.text, text) || other.text == text)&&(identical(other.memo, memo) || other.memo == memo)&&(identical(other.polish, polish) || other.polish == polish)&&(identical(other.lastDraft, lastDraft) || other.lastDraft == lastDraft)&&(identical(other.includePhotos, includePhotos) || other.includePhotos == includePhotos)&&const DeepCollectionEquality().equals(other.addedTags, addedTags));
}


@override
int get hashCode => Object.hash(runtimeType,run,text,memo,polish,lastDraft,includePhotos,const DeepCollectionEquality().hash(addedTags));



}

/// @nodoc
abstract mixin class $DraftStateCopyWith<$Res>  {
  factory $DraftStateCopyWith(DraftState value, $Res Function(DraftState) _then) = _$DraftStateCopyWithImpl;
@useResult
$Res call({
 DraftRun run, String text, String? memo, bool polish, String? lastDraft, bool includePhotos, List<String> addedTags
});




}
/// @nodoc
class _$DraftStateCopyWithImpl<$Res>
    implements $DraftStateCopyWith<$Res> {
  _$DraftStateCopyWithImpl(this._self, this._then);

  final DraftState _self;
  final $Res Function(DraftState) _then;

/// Create a copy of DraftState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? run = null,Object? text = null,Object? memo = freezed,Object? polish = null,Object? lastDraft = freezed,Object? includePhotos = null,Object? addedTags = null,}) {
  return _then(DraftState(
run: null == run ? _self.run : run // ignore: cast_nullable_to_non_nullable
as DraftRun,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,memo: freezed == memo ? _self.memo : memo // ignore: cast_nullable_to_non_nullable
as String?,polish: null == polish ? _self.polish : polish // ignore: cast_nullable_to_non_nullable
as bool,lastDraft: freezed == lastDraft ? _self.lastDraft : lastDraft // ignore: cast_nullable_to_non_nullable
as String?,includePhotos: null == includePhotos ? _self.includePhotos : includePhotos // ignore: cast_nullable_to_non_nullable
as bool,addedTags: null == addedTags ? _self.addedTags : addedTags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [DraftState].
extension DraftStatePatterns on DraftState {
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
