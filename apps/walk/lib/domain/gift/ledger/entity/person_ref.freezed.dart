// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'person_ref.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PersonRef {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonRef);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PersonRef()';
}


}

/// @nodoc
class $PersonRefCopyWith<$Res>  {
$PersonRefCopyWith(PersonRef _, $Res Function(PersonRef) __);
}


/// Adds pattern-matching-related methods to [PersonRef].
extension PersonRefPatterns on PersonRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ExistingPerson value)?  existing,TResult Function( ContactPerson value)?  contact,TResult Function( NamedPerson value)?  named,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ExistingPerson() when existing != null:
return existing(_that);case ContactPerson() when contact != null:
return contact(_that);case NamedPerson() when named != null:
return named(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ExistingPerson value)  existing,required TResult Function( ContactPerson value)  contact,required TResult Function( NamedPerson value)  named,}){
final _that = this;
switch (_that) {
case ExistingPerson():
return existing(_that);case ContactPerson():
return contact(_that);case NamedPerson():
return named(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ExistingPerson value)?  existing,TResult? Function( ContactPerson value)?  contact,TResult? Function( NamedPerson value)?  named,}){
final _that = this;
switch (_that) {
case ExistingPerson() when existing != null:
return existing(_that);case ContactPerson() when contact != null:
return contact(_that);case NamedPerson() when named != null:
return named(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( Person person)?  existing,TResult Function( String name,  String? phone,  String? fillPersonId)?  contact,TResult Function( String name)?  named,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ExistingPerson() when existing != null:
return existing(_that.person);case ContactPerson() when contact != null:
return contact(_that.name,_that.phone,_that.fillPersonId);case NamedPerson() when named != null:
return named(_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( Person person)  existing,required TResult Function( String name,  String? phone,  String? fillPersonId)  contact,required TResult Function( String name)  named,}) {final _that = this;
switch (_that) {
case ExistingPerson():
return existing(_that.person);case ContactPerson():
return contact(_that.name,_that.phone,_that.fillPersonId);case NamedPerson():
return named(_that.name);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( Person person)?  existing,TResult? Function( String name,  String? phone,  String? fillPersonId)?  contact,TResult? Function( String name)?  named,}) {final _that = this;
switch (_that) {
case ExistingPerson() when existing != null:
return existing(_that.person);case ContactPerson() when contact != null:
return contact(_that.name,_that.phone,_that.fillPersonId);case NamedPerson() when named != null:
return named(_that.name);case _:
  return null;

}
}

}

/// @nodoc


class ExistingPerson implements PersonRef {
  const ExistingPerson(this.person);
  

 final  Person person;

/// Create a copy of PersonRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExistingPersonCopyWith<ExistingPerson> get copyWith => _$ExistingPersonCopyWithImpl<ExistingPerson>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExistingPerson&&(identical(other.person, person) || other.person == person));
}


@override
int get hashCode => Object.hash(runtimeType,person);

@override
String toString() {
  return 'PersonRef.existing(person: $person)';
}


}

/// @nodoc
abstract mixin class $ExistingPersonCopyWith<$Res> implements $PersonRefCopyWith<$Res> {
  factory $ExistingPersonCopyWith(ExistingPerson value, $Res Function(ExistingPerson) _then) = _$ExistingPersonCopyWithImpl;
@useResult
$Res call({
 Person person
});


$PersonCopyWith<$Res> get person;

}
/// @nodoc
class _$ExistingPersonCopyWithImpl<$Res>
    implements $ExistingPersonCopyWith<$Res> {
  _$ExistingPersonCopyWithImpl(this._self, this._then);

  final ExistingPerson _self;
  final $Res Function(ExistingPerson) _then;

/// Create a copy of PersonRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? person = null,}) {
  return _then(ExistingPerson(
null == person ? _self.person : person // ignore: cast_nullable_to_non_nullable
as Person,
  ));
}

/// Create a copy of PersonRef
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonCopyWith<$Res> get person {
  
  return $PersonCopyWith<$Res>(_self.person, (value) {
    return _then(_self.copyWith(person: value));
  });
}
}

/// @nodoc


class ContactPerson implements PersonRef {
  const ContactPerson({required this.name, this.phone, this.fillPersonId});
  

 final  String name;
 final  String? phone;
 final  String? fillPersonId;

/// Create a copy of PersonRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactPersonCopyWith<ContactPerson> get copyWith => _$ContactPersonCopyWithImpl<ContactPerson>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactPerson&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.fillPersonId, fillPersonId) || other.fillPersonId == fillPersonId));
}


@override
int get hashCode => Object.hash(runtimeType,name,phone,fillPersonId);

@override
String toString() {
  return 'PersonRef.contact(name: $name, phone: $phone, fillPersonId: $fillPersonId)';
}


}

/// @nodoc
abstract mixin class $ContactPersonCopyWith<$Res> implements $PersonRefCopyWith<$Res> {
  factory $ContactPersonCopyWith(ContactPerson value, $Res Function(ContactPerson) _then) = _$ContactPersonCopyWithImpl;
@useResult
$Res call({
 String name, String? phone, String? fillPersonId
});




}
/// @nodoc
class _$ContactPersonCopyWithImpl<$Res>
    implements $ContactPersonCopyWith<$Res> {
  _$ContactPersonCopyWithImpl(this._self, this._then);

  final ContactPerson _self;
  final $Res Function(ContactPerson) _then;

/// Create a copy of PersonRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,Object? phone = freezed,Object? fillPersonId = freezed,}) {
  return _then(ContactPerson(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,fillPersonId: freezed == fillPersonId ? _self.fillPersonId : fillPersonId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class NamedPerson implements PersonRef {
  const NamedPerson(this.name);
  

 final  String name;

/// Create a copy of PersonRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NamedPersonCopyWith<NamedPerson> get copyWith => _$NamedPersonCopyWithImpl<NamedPerson>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NamedPerson&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode => Object.hash(runtimeType,name);

@override
String toString() {
  return 'PersonRef.named(name: $name)';
}


}

/// @nodoc
abstract mixin class $NamedPersonCopyWith<$Res> implements $PersonRefCopyWith<$Res> {
  factory $NamedPersonCopyWith(NamedPerson value, $Res Function(NamedPerson) _then) = _$NamedPersonCopyWithImpl;
@useResult
$Res call({
 String name
});




}
/// @nodoc
class _$NamedPersonCopyWithImpl<$Res>
    implements $NamedPersonCopyWith<$Res> {
  _$NamedPersonCopyWithImpl(this._self, this._then);

  final NamedPerson _self;
  final $Res Function(NamedPerson) _then;

/// Create a copy of PersonRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,}) {
  return _then(NamedPerson(
null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
