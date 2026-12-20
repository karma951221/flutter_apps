// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'persona_prompt.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PersonaOp {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonaOp);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PersonaOp()';
}


}

/// @nodoc
class $PersonaOpCopyWith<$Res>  {
$PersonaOpCopyWith(PersonaOp _, $Res Function(PersonaOp) __);
}


/// Adds pattern-matching-related methods to [PersonaOp].
extension PersonaOpPatterns on PersonaOp {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PersonaAddOp value)?  add,TResult Function( PersonaReinforceOp value)?  reinforce,TResult Function( PersonaWeakenOp value)?  weaken,TResult Function( PersonaReviseOp value)?  revise,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PersonaAddOp() when add != null:
return add(_that);case PersonaReinforceOp() when reinforce != null:
return reinforce(_that);case PersonaWeakenOp() when weaken != null:
return weaken(_that);case PersonaReviseOp() when revise != null:
return revise(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PersonaAddOp value)  add,required TResult Function( PersonaReinforceOp value)  reinforce,required TResult Function( PersonaWeakenOp value)  weaken,required TResult Function( PersonaReviseOp value)  revise,}){
final _that = this;
switch (_that) {
case PersonaAddOp():
return add(_that);case PersonaReinforceOp():
return reinforce(_that);case PersonaWeakenOp():
return weaken(_that);case PersonaReviseOp():
return revise(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PersonaAddOp value)?  add,TResult? Function( PersonaReinforceOp value)?  reinforce,TResult? Function( PersonaWeakenOp value)?  weaken,TResult? Function( PersonaReviseOp value)?  revise,}){
final _that = this;
switch (_that) {
case PersonaAddOp() when add != null:
return add(_that);case PersonaReinforceOp() when reinforce != null:
return reinforce(_that);case PersonaWeakenOp() when weaken != null:
return weaken(_that);case PersonaReviseOp() when revise != null:
return revise(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( PersonaTraitDraft draft)?  add,TResult Function( int id)?  reinforce,TResult Function( int id)?  weaken,TResult Function( int id,  String text)?  revise,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PersonaAddOp() when add != null:
return add(_that.draft);case PersonaReinforceOp() when reinforce != null:
return reinforce(_that.id);case PersonaWeakenOp() when weaken != null:
return weaken(_that.id);case PersonaReviseOp() when revise != null:
return revise(_that.id,_that.text);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( PersonaTraitDraft draft)  add,required TResult Function( int id)  reinforce,required TResult Function( int id)  weaken,required TResult Function( int id,  String text)  revise,}) {final _that = this;
switch (_that) {
case PersonaAddOp():
return add(_that.draft);case PersonaReinforceOp():
return reinforce(_that.id);case PersonaWeakenOp():
return weaken(_that.id);case PersonaReviseOp():
return revise(_that.id,_that.text);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( PersonaTraitDraft draft)?  add,TResult? Function( int id)?  reinforce,TResult? Function( int id)?  weaken,TResult? Function( int id,  String text)?  revise,}) {final _that = this;
switch (_that) {
case PersonaAddOp() when add != null:
return add(_that.draft);case PersonaReinforceOp() when reinforce != null:
return reinforce(_that.id);case PersonaWeakenOp() when weaken != null:
return weaken(_that.id);case PersonaReviseOp() when revise != null:
return revise(_that.id,_that.text);case _:
  return null;

}
}

}

/// @nodoc


class PersonaAddOp implements PersonaOp {
  const PersonaAddOp(this.draft);
  

 final  PersonaTraitDraft draft;

/// Create a copy of PersonaOp
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonaAddOpCopyWith<PersonaAddOp> get copyWith => _$PersonaAddOpCopyWithImpl<PersonaAddOp>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonaAddOp&&(identical(other.draft, draft) || other.draft == draft));
}


@override
int get hashCode => Object.hash(runtimeType,draft);

@override
String toString() {
  return 'PersonaOp.add(draft: $draft)';
}


}

/// @nodoc
abstract mixin class $PersonaAddOpCopyWith<$Res> implements $PersonaOpCopyWith<$Res> {
  factory $PersonaAddOpCopyWith(PersonaAddOp value, $Res Function(PersonaAddOp) _then) = _$PersonaAddOpCopyWithImpl;
@useResult
$Res call({
 PersonaTraitDraft draft
});




}
/// @nodoc
class _$PersonaAddOpCopyWithImpl<$Res>
    implements $PersonaAddOpCopyWith<$Res> {
  _$PersonaAddOpCopyWithImpl(this._self, this._then);

  final PersonaAddOp _self;
  final $Res Function(PersonaAddOp) _then;

/// Create a copy of PersonaOp
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? draft = null,}) {
  return _then(PersonaAddOp(
null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as PersonaTraitDraft,
  ));
}


}

/// @nodoc


class PersonaReinforceOp implements PersonaOp {
  const PersonaReinforceOp(this.id);
  

 final  int id;

/// Create a copy of PersonaOp
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonaReinforceOpCopyWith<PersonaReinforceOp> get copyWith => _$PersonaReinforceOpCopyWithImpl<PersonaReinforceOp>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonaReinforceOp&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode => Object.hash(runtimeType,id);

@override
String toString() {
  return 'PersonaOp.reinforce(id: $id)';
}


}

/// @nodoc
abstract mixin class $PersonaReinforceOpCopyWith<$Res> implements $PersonaOpCopyWith<$Res> {
  factory $PersonaReinforceOpCopyWith(PersonaReinforceOp value, $Res Function(PersonaReinforceOp) _then) = _$PersonaReinforceOpCopyWithImpl;
@useResult
$Res call({
 int id
});




}
/// @nodoc
class _$PersonaReinforceOpCopyWithImpl<$Res>
    implements $PersonaReinforceOpCopyWith<$Res> {
  _$PersonaReinforceOpCopyWithImpl(this._self, this._then);

  final PersonaReinforceOp _self;
  final $Res Function(PersonaReinforceOp) _then;

/// Create a copy of PersonaOp
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(PersonaReinforceOp(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class PersonaWeakenOp implements PersonaOp {
  const PersonaWeakenOp(this.id);
  

 final  int id;

/// Create a copy of PersonaOp
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonaWeakenOpCopyWith<PersonaWeakenOp> get copyWith => _$PersonaWeakenOpCopyWithImpl<PersonaWeakenOp>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonaWeakenOp&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode => Object.hash(runtimeType,id);

@override
String toString() {
  return 'PersonaOp.weaken(id: $id)';
}


}

/// @nodoc
abstract mixin class $PersonaWeakenOpCopyWith<$Res> implements $PersonaOpCopyWith<$Res> {
  factory $PersonaWeakenOpCopyWith(PersonaWeakenOp value, $Res Function(PersonaWeakenOp) _then) = _$PersonaWeakenOpCopyWithImpl;
@useResult
$Res call({
 int id
});




}
/// @nodoc
class _$PersonaWeakenOpCopyWithImpl<$Res>
    implements $PersonaWeakenOpCopyWith<$Res> {
  _$PersonaWeakenOpCopyWithImpl(this._self, this._then);

  final PersonaWeakenOp _self;
  final $Res Function(PersonaWeakenOp) _then;

/// Create a copy of PersonaOp
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(PersonaWeakenOp(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class PersonaReviseOp implements PersonaOp {
  const PersonaReviseOp(this.id, this.text);
  

 final  int id;
 final  String text;

/// Create a copy of PersonaOp
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonaReviseOpCopyWith<PersonaReviseOp> get copyWith => _$PersonaReviseOpCopyWithImpl<PersonaReviseOp>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonaReviseOp&&(identical(other.id, id) || other.id == id)&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode => Object.hash(runtimeType,id,text);

@override
String toString() {
  return 'PersonaOp.revise(id: $id, text: $text)';
}


}

/// @nodoc
abstract mixin class $PersonaReviseOpCopyWith<$Res> implements $PersonaOpCopyWith<$Res> {
  factory $PersonaReviseOpCopyWith(PersonaReviseOp value, $Res Function(PersonaReviseOp) _then) = _$PersonaReviseOpCopyWithImpl;
@useResult
$Res call({
 int id, String text
});




}
/// @nodoc
class _$PersonaReviseOpCopyWithImpl<$Res>
    implements $PersonaReviseOpCopyWith<$Res> {
  _$PersonaReviseOpCopyWithImpl(this._self, this._then);

  final PersonaReviseOp _self;
  final $Res Function(PersonaReviseOp) _then;

/// Create a copy of PersonaOp
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? text = null,}) {
  return _then(PersonaReviseOp(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
