// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'todo_edit_sheet.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TodoEditResult {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodoEditResult);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TodoEditResult()';
}


}

/// @nodoc
class $TodoEditResultCopyWith<$Res>  {
$TodoEditResultCopyWith(TodoEditResult _, $Res Function(TodoEditResult) __);
}


/// Adds pattern-matching-related methods to [TodoEditResult].
extension TodoEditResultPatterns on TodoEditResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TodoEditSaved value)?  saved,TResult Function( TodoEditDeleted value)?  deleted,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TodoEditSaved() when saved != null:
return saved(_that);case TodoEditDeleted() when deleted != null:
return deleted(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TodoEditSaved value)  saved,required TResult Function( TodoEditDeleted value)  deleted,}){
final _that = this;
switch (_that) {
case TodoEditSaved():
return saved(_that);case TodoEditDeleted():
return deleted(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TodoEditSaved value)?  saved,TResult? Function( TodoEditDeleted value)?  deleted,}){
final _that = this;
switch (_that) {
case TodoEditSaved() when saved != null:
return saved(_that);case TodoEditDeleted() when deleted != null:
return deleted(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( TodoItem item)?  saved,TResult Function()?  deleted,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TodoEditSaved() when saved != null:
return saved(_that.item);case TodoEditDeleted() when deleted != null:
return deleted();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( TodoItem item)  saved,required TResult Function()  deleted,}) {final _that = this;
switch (_that) {
case TodoEditSaved():
return saved(_that.item);case TodoEditDeleted():
return deleted();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( TodoItem item)?  saved,TResult? Function()?  deleted,}) {final _that = this;
switch (_that) {
case TodoEditSaved() when saved != null:
return saved(_that.item);case TodoEditDeleted() when deleted != null:
return deleted();case _:
  return null;

}
}

}

/// @nodoc


class TodoEditSaved implements TodoEditResult {
  const TodoEditSaved(this.item);
  

 final  TodoItem item;

/// Create a copy of TodoEditResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TodoEditSavedCopyWith<TodoEditSaved> get copyWith => _$TodoEditSavedCopyWithImpl<TodoEditSaved>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodoEditSaved&&(identical(other.item, item) || other.item == item));
}


@override
int get hashCode => Object.hash(runtimeType,item);

@override
String toString() {
  return 'TodoEditResult.saved(item: $item)';
}


}

/// @nodoc
abstract mixin class $TodoEditSavedCopyWith<$Res> implements $TodoEditResultCopyWith<$Res> {
  factory $TodoEditSavedCopyWith(TodoEditSaved value, $Res Function(TodoEditSaved) _then) = _$TodoEditSavedCopyWithImpl;
@useResult
$Res call({
 TodoItem item
});


$TodoItemCopyWith<$Res> get item;

}
/// @nodoc
class _$TodoEditSavedCopyWithImpl<$Res>
    implements $TodoEditSavedCopyWith<$Res> {
  _$TodoEditSavedCopyWithImpl(this._self, this._then);

  final TodoEditSaved _self;
  final $Res Function(TodoEditSaved) _then;

/// Create a copy of TodoEditResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? item = null,}) {
  return _then(TodoEditSaved(
null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as TodoItem,
  ));
}

/// Create a copy of TodoEditResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TodoItemCopyWith<$Res> get item {
  
  return $TodoItemCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}

/// @nodoc


class TodoEditDeleted implements TodoEditResult {
  const TodoEditDeleted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodoEditDeleted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TodoEditResult.deleted()';
}


}




// dart format on
