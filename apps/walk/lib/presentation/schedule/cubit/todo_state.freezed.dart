// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'todo_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TodoState {

 List<TodoItem> get items; DateTime get today; bool get loaded; bool get failed; bool get doneExpanded; bool get submitting;
/// Create a copy of TodoState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TodoStateCopyWith<TodoState> get copyWith => _$TodoStateCopyWithImpl<TodoState>(this as TodoState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodoState&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.today, today) || other.today == today)&&(identical(other.loaded, loaded) || other.loaded == loaded)&&(identical(other.failed, failed) || other.failed == failed)&&(identical(other.doneExpanded, doneExpanded) || other.doneExpanded == doneExpanded)&&(identical(other.submitting, submitting) || other.submitting == submitting));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),today,loaded,failed,doneExpanded,submitting);

@override
String toString() {
  return 'TodoState(items: $items, today: $today, loaded: $loaded, failed: $failed, doneExpanded: $doneExpanded, submitting: $submitting)';
}


}

/// @nodoc
abstract mixin class $TodoStateCopyWith<$Res>  {
  factory $TodoStateCopyWith(TodoState value, $Res Function(TodoState) _then) = _$TodoStateCopyWithImpl;
@useResult
$Res call({
 DateTime today, List<TodoItem> items, bool loaded, bool failed, bool doneExpanded, bool submitting
});




}
/// @nodoc
class _$TodoStateCopyWithImpl<$Res>
    implements $TodoStateCopyWith<$Res> {
  _$TodoStateCopyWithImpl(this._self, this._then);

  final TodoState _self;
  final $Res Function(TodoState) _then;

/// Create a copy of TodoState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? today = null,Object? items = null,Object? loaded = null,Object? failed = null,Object? doneExpanded = null,Object? submitting = null,}) {
  return _then(TodoState(
today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<TodoItem>,loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as bool,doneExpanded: null == doneExpanded ? _self.doneExpanded : doneExpanded // ignore: cast_nullable_to_non_nullable
as bool,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TodoState].
extension TodoStatePatterns on TodoState {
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
mixin _$TodoSubmitOutcome {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodoSubmitOutcome);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TodoSubmitOutcome()';
}


}

/// @nodoc
class $TodoSubmitOutcomeCopyWith<$Res>  {
$TodoSubmitOutcomeCopyWith(TodoSubmitOutcome _, $Res Function(TodoSubmitOutcome) __);
}


/// Adds pattern-matching-related methods to [TodoSubmitOutcome].
extension TodoSubmitOutcomePatterns on TodoSubmitOutcome {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TodoSubmitDrafts value)?  drafts,TResult Function( TodoSubmitConsent value)?  needsConsent,TResult Function( TodoSubmitAdded value)?  added,TResult Function( TodoSubmitFallback value)?  fallbackAdded,TResult Function( TodoSubmitSaveFailed value)?  saveFailed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TodoSubmitDrafts() when drafts != null:
return drafts(_that);case TodoSubmitConsent() when needsConsent != null:
return needsConsent(_that);case TodoSubmitAdded() when added != null:
return added(_that);case TodoSubmitFallback() when fallbackAdded != null:
return fallbackAdded(_that);case TodoSubmitSaveFailed() when saveFailed != null:
return saveFailed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TodoSubmitDrafts value)  drafts,required TResult Function( TodoSubmitConsent value)  needsConsent,required TResult Function( TodoSubmitAdded value)  added,required TResult Function( TodoSubmitFallback value)  fallbackAdded,required TResult Function( TodoSubmitSaveFailed value)  saveFailed,}){
final _that = this;
switch (_that) {
case TodoSubmitDrafts():
return drafts(_that);case TodoSubmitConsent():
return needsConsent(_that);case TodoSubmitAdded():
return added(_that);case TodoSubmitFallback():
return fallbackAdded(_that);case TodoSubmitSaveFailed():
return saveFailed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TodoSubmitDrafts value)?  drafts,TResult? Function( TodoSubmitConsent value)?  needsConsent,TResult? Function( TodoSubmitAdded value)?  added,TResult? Function( TodoSubmitFallback value)?  fallbackAdded,TResult? Function( TodoSubmitSaveFailed value)?  saveFailed,}){
final _that = this;
switch (_that) {
case TodoSubmitDrafts() when drafts != null:
return drafts(_that);case TodoSubmitConsent() when needsConsent != null:
return needsConsent(_that);case TodoSubmitAdded() when added != null:
return added(_that);case TodoSubmitFallback() when fallbackAdded != null:
return fallbackAdded(_that);case TodoSubmitSaveFailed() when saveFailed != null:
return saveFailed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( List<TodoDraft> drafts)?  drafts,TResult Function( ChatVendor vendor)?  needsConsent,TResult Function()?  added,TResult Function()?  fallbackAdded,TResult Function()?  saveFailed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TodoSubmitDrafts() when drafts != null:
return drafts(_that.drafts);case TodoSubmitConsent() when needsConsent != null:
return needsConsent(_that.vendor);case TodoSubmitAdded() when added != null:
return added();case TodoSubmitFallback() when fallbackAdded != null:
return fallbackAdded();case TodoSubmitSaveFailed() when saveFailed != null:
return saveFailed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( List<TodoDraft> drafts)  drafts,required TResult Function( ChatVendor vendor)  needsConsent,required TResult Function()  added,required TResult Function()  fallbackAdded,required TResult Function()  saveFailed,}) {final _that = this;
switch (_that) {
case TodoSubmitDrafts():
return drafts(_that.drafts);case TodoSubmitConsent():
return needsConsent(_that.vendor);case TodoSubmitAdded():
return added();case TodoSubmitFallback():
return fallbackAdded();case TodoSubmitSaveFailed():
return saveFailed();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( List<TodoDraft> drafts)?  drafts,TResult? Function( ChatVendor vendor)?  needsConsent,TResult? Function()?  added,TResult? Function()?  fallbackAdded,TResult? Function()?  saveFailed,}) {final _that = this;
switch (_that) {
case TodoSubmitDrafts() when drafts != null:
return drafts(_that.drafts);case TodoSubmitConsent() when needsConsent != null:
return needsConsent(_that.vendor);case TodoSubmitAdded() when added != null:
return added();case TodoSubmitFallback() when fallbackAdded != null:
return fallbackAdded();case TodoSubmitSaveFailed() when saveFailed != null:
return saveFailed();case _:
  return null;

}
}

}

/// @nodoc


class TodoSubmitDrafts implements TodoSubmitOutcome {
  const TodoSubmitDrafts(final  List<TodoDraft> drafts): _drafts = drafts;
  

 final  List<TodoDraft> _drafts;
 List<TodoDraft> get drafts {
  if (_drafts is EqualUnmodifiableListView) return _drafts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_drafts);
}


/// Create a copy of TodoSubmitOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TodoSubmitDraftsCopyWith<TodoSubmitDrafts> get copyWith => _$TodoSubmitDraftsCopyWithImpl<TodoSubmitDrafts>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodoSubmitDrafts&&const DeepCollectionEquality().equals(other._drafts, _drafts));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_drafts));

@override
String toString() {
  return 'TodoSubmitOutcome.drafts(drafts: $drafts)';
}


}

/// @nodoc
abstract mixin class $TodoSubmitDraftsCopyWith<$Res> implements $TodoSubmitOutcomeCopyWith<$Res> {
  factory $TodoSubmitDraftsCopyWith(TodoSubmitDrafts value, $Res Function(TodoSubmitDrafts) _then) = _$TodoSubmitDraftsCopyWithImpl;
@useResult
$Res call({
 List<TodoDraft> drafts
});




}
/// @nodoc
class _$TodoSubmitDraftsCopyWithImpl<$Res>
    implements $TodoSubmitDraftsCopyWith<$Res> {
  _$TodoSubmitDraftsCopyWithImpl(this._self, this._then);

  final TodoSubmitDrafts _self;
  final $Res Function(TodoSubmitDrafts) _then;

/// Create a copy of TodoSubmitOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? drafts = null,}) {
  return _then(TodoSubmitDrafts(
null == drafts ? _self._drafts : drafts // ignore: cast_nullable_to_non_nullable
as List<TodoDraft>,
  ));
}


}

/// @nodoc


class TodoSubmitConsent implements TodoSubmitOutcome {
  const TodoSubmitConsent(this.vendor);
  

 final  ChatVendor vendor;

/// Create a copy of TodoSubmitOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TodoSubmitConsentCopyWith<TodoSubmitConsent> get copyWith => _$TodoSubmitConsentCopyWithImpl<TodoSubmitConsent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodoSubmitConsent&&(identical(other.vendor, vendor) || other.vendor == vendor));
}


@override
int get hashCode => Object.hash(runtimeType,vendor);

@override
String toString() {
  return 'TodoSubmitOutcome.needsConsent(vendor: $vendor)';
}


}

/// @nodoc
abstract mixin class $TodoSubmitConsentCopyWith<$Res> implements $TodoSubmitOutcomeCopyWith<$Res> {
  factory $TodoSubmitConsentCopyWith(TodoSubmitConsent value, $Res Function(TodoSubmitConsent) _then) = _$TodoSubmitConsentCopyWithImpl;
@useResult
$Res call({
 ChatVendor vendor
});




}
/// @nodoc
class _$TodoSubmitConsentCopyWithImpl<$Res>
    implements $TodoSubmitConsentCopyWith<$Res> {
  _$TodoSubmitConsentCopyWithImpl(this._self, this._then);

  final TodoSubmitConsent _self;
  final $Res Function(TodoSubmitConsent) _then;

/// Create a copy of TodoSubmitOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? vendor = null,}) {
  return _then(TodoSubmitConsent(
null == vendor ? _self.vendor : vendor // ignore: cast_nullable_to_non_nullable
as ChatVendor,
  ));
}


}

/// @nodoc


class TodoSubmitAdded implements TodoSubmitOutcome {
  const TodoSubmitAdded();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodoSubmitAdded);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TodoSubmitOutcome.added()';
}


}




/// @nodoc


class TodoSubmitFallback implements TodoSubmitOutcome {
  const TodoSubmitFallback();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodoSubmitFallback);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TodoSubmitOutcome.fallbackAdded()';
}


}




/// @nodoc


class TodoSubmitSaveFailed implements TodoSubmitOutcome {
  const TodoSubmitSaveFailed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodoSubmitSaveFailed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TodoSubmitOutcome.saveFailed()';
}


}




// dart format on
