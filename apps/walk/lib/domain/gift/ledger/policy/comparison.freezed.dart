// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'comparison.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ComparisonRow {

 EventType get type; int? get year; List<GiftEntry> get given; List<GiftEntry> get received;
/// Create a copy of ComparisonRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ComparisonRowCopyWith<ComparisonRow> get copyWith => _$ComparisonRowCopyWithImpl<ComparisonRow>(this as ComparisonRow, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ComparisonRow&&(identical(other.type, type) || other.type == type)&&(identical(other.year, year) || other.year == year)&&const DeepCollectionEquality().equals(other.given, given)&&const DeepCollectionEquality().equals(other.received, received));
}


@override
int get hashCode => Object.hash(runtimeType,type,year,const DeepCollectionEquality().hash(given),const DeepCollectionEquality().hash(received));

@override
String toString() {
  return 'ComparisonRow(type: $type, year: $year, given: $given, received: $received)';
}


}

/// @nodoc
abstract mixin class $ComparisonRowCopyWith<$Res>  {
  factory $ComparisonRowCopyWith(ComparisonRow value, $Res Function(ComparisonRow) _then) = _$ComparisonRowCopyWithImpl;
@useResult
$Res call({
 EventType type, int? year, List<GiftEntry> given, List<GiftEntry> received
});




}
/// @nodoc
class _$ComparisonRowCopyWithImpl<$Res>
    implements $ComparisonRowCopyWith<$Res> {
  _$ComparisonRowCopyWithImpl(this._self, this._then);

  final ComparisonRow _self;
  final $Res Function(ComparisonRow) _then;

/// Create a copy of ComparisonRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? year = freezed,Object? given = null,Object? received = null,}) {
  return _then(ComparisonRow(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as EventType,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,given: null == given ? _self.given : given // ignore: cast_nullable_to_non_nullable
as List<GiftEntry>,received: null == received ? _self.received : received // ignore: cast_nullable_to_non_nullable
as List<GiftEntry>,
  ));
}

}


/// Adds pattern-matching-related methods to [ComparisonRow].
extension ComparisonRowPatterns on ComparisonRow {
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
mixin _$Counterpart {

 List<GiftEntry> get recent; int get more;
/// Create a copy of Counterpart
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CounterpartCopyWith<Counterpart> get copyWith => _$CounterpartCopyWithImpl<Counterpart>(this as Counterpart, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Counterpart&&const DeepCollectionEquality().equals(other.recent, recent)&&(identical(other.more, more) || other.more == more));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(recent),more);

@override
String toString() {
  return 'Counterpart(recent: $recent, more: $more)';
}


}

/// @nodoc
abstract mixin class $CounterpartCopyWith<$Res>  {
  factory $CounterpartCopyWith(Counterpart value, $Res Function(Counterpart) _then) = _$CounterpartCopyWithImpl;
@useResult
$Res call({
 List<GiftEntry> recent, int more
});




}
/// @nodoc
class _$CounterpartCopyWithImpl<$Res>
    implements $CounterpartCopyWith<$Res> {
  _$CounterpartCopyWithImpl(this._self, this._then);

  final Counterpart _self;
  final $Res Function(Counterpart) _then;

/// Create a copy of Counterpart
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? recent = null,Object? more = null,}) {
  return _then(Counterpart(
recent: null == recent ? _self.recent : recent // ignore: cast_nullable_to_non_nullable
as List<GiftEntry>,more: null == more ? _self.more : more // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Counterpart].
extension CounterpartPatterns on Counterpart {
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
