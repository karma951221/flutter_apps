// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'persona_importer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PersonaSuggestResult {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonaSuggestResult);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PersonaSuggestResult()';
}


}

/// @nodoc
class $PersonaSuggestResultCopyWith<$Res>  {
$PersonaSuggestResultCopyWith(PersonaSuggestResult _, $Res Function(PersonaSuggestResult) __);
}


/// Adds pattern-matching-related methods to [PersonaSuggestResult].
extension PersonaSuggestResultPatterns on PersonaSuggestResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PersonaSuggestCandidates value)?  candidates,TResult Function( PersonaSuggestNotReady value)?  notReady,TResult Function( PersonaSuggestInvalidKey value)?  invalidKey,TResult Function( PersonaSuggestFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PersonaSuggestCandidates() when candidates != null:
return candidates(_that);case PersonaSuggestNotReady() when notReady != null:
return notReady(_that);case PersonaSuggestInvalidKey() when invalidKey != null:
return invalidKey(_that);case PersonaSuggestFailed() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PersonaSuggestCandidates value)  candidates,required TResult Function( PersonaSuggestNotReady value)  notReady,required TResult Function( PersonaSuggestInvalidKey value)  invalidKey,required TResult Function( PersonaSuggestFailed value)  failed,}){
final _that = this;
switch (_that) {
case PersonaSuggestCandidates():
return candidates(_that);case PersonaSuggestNotReady():
return notReady(_that);case PersonaSuggestInvalidKey():
return invalidKey(_that);case PersonaSuggestFailed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PersonaSuggestCandidates value)?  candidates,TResult? Function( PersonaSuggestNotReady value)?  notReady,TResult? Function( PersonaSuggestInvalidKey value)?  invalidKey,TResult? Function( PersonaSuggestFailed value)?  failed,}){
final _that = this;
switch (_that) {
case PersonaSuggestCandidates() when candidates != null:
return candidates(_that);case PersonaSuggestNotReady() when notReady != null:
return notReady(_that);case PersonaSuggestInvalidKey() when invalidKey != null:
return invalidKey(_that);case PersonaSuggestFailed() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( List<PersonaCandidate> candidates)?  candidates,TResult Function()?  notReady,TResult Function()?  invalidKey,TResult Function()?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PersonaSuggestCandidates() when candidates != null:
return candidates(_that.candidates);case PersonaSuggestNotReady() when notReady != null:
return notReady();case PersonaSuggestInvalidKey() when invalidKey != null:
return invalidKey();case PersonaSuggestFailed() when failed != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( List<PersonaCandidate> candidates)  candidates,required TResult Function()  notReady,required TResult Function()  invalidKey,required TResult Function()  failed,}) {final _that = this;
switch (_that) {
case PersonaSuggestCandidates():
return candidates(_that.candidates);case PersonaSuggestNotReady():
return notReady();case PersonaSuggestInvalidKey():
return invalidKey();case PersonaSuggestFailed():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( List<PersonaCandidate> candidates)?  candidates,TResult? Function()?  notReady,TResult? Function()?  invalidKey,TResult? Function()?  failed,}) {final _that = this;
switch (_that) {
case PersonaSuggestCandidates() when candidates != null:
return candidates(_that.candidates);case PersonaSuggestNotReady() when notReady != null:
return notReady();case PersonaSuggestInvalidKey() when invalidKey != null:
return invalidKey();case PersonaSuggestFailed() when failed != null:
return failed();case _:
  return null;

}
}

}

/// @nodoc


class PersonaSuggestCandidates implements PersonaSuggestResult {
  const PersonaSuggestCandidates(final  List<PersonaCandidate> candidates): _candidates = candidates;
  

 final  List<PersonaCandidate> _candidates;
 List<PersonaCandidate> get candidates {
  if (_candidates is EqualUnmodifiableListView) return _candidates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_candidates);
}


/// Create a copy of PersonaSuggestResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonaSuggestCandidatesCopyWith<PersonaSuggestCandidates> get copyWith => _$PersonaSuggestCandidatesCopyWithImpl<PersonaSuggestCandidates>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonaSuggestCandidates&&const DeepCollectionEquality().equals(other._candidates, _candidates));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_candidates));

@override
String toString() {
  return 'PersonaSuggestResult.candidates(candidates: $candidates)';
}


}

/// @nodoc
abstract mixin class $PersonaSuggestCandidatesCopyWith<$Res> implements $PersonaSuggestResultCopyWith<$Res> {
  factory $PersonaSuggestCandidatesCopyWith(PersonaSuggestCandidates value, $Res Function(PersonaSuggestCandidates) _then) = _$PersonaSuggestCandidatesCopyWithImpl;
@useResult
$Res call({
 List<PersonaCandidate> candidates
});




}
/// @nodoc
class _$PersonaSuggestCandidatesCopyWithImpl<$Res>
    implements $PersonaSuggestCandidatesCopyWith<$Res> {
  _$PersonaSuggestCandidatesCopyWithImpl(this._self, this._then);

  final PersonaSuggestCandidates _self;
  final $Res Function(PersonaSuggestCandidates) _then;

/// Create a copy of PersonaSuggestResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? candidates = null,}) {
  return _then(PersonaSuggestCandidates(
null == candidates ? _self._candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<PersonaCandidate>,
  ));
}


}

/// @nodoc


class PersonaSuggestNotReady implements PersonaSuggestResult {
  const PersonaSuggestNotReady();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonaSuggestNotReady);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PersonaSuggestResult.notReady()';
}


}




/// @nodoc


class PersonaSuggestInvalidKey implements PersonaSuggestResult {
  const PersonaSuggestInvalidKey();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonaSuggestInvalidKey);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PersonaSuggestResult.invalidKey()';
}


}




/// @nodoc


class PersonaSuggestFailed implements PersonaSuggestResult {
  const PersonaSuggestFailed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonaSuggestFailed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PersonaSuggestResult.failed()';
}


}




// dart format on
