// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'translation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TranslateRect {

 double get left; double get top; double get right; double get bottom;
/// Create a copy of TranslateRect
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TranslateRectCopyWith<TranslateRect> get copyWith => _$TranslateRectCopyWithImpl<TranslateRect>(this as TranslateRect, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TranslateRect&&(identical(other.left, left) || other.left == left)&&(identical(other.top, top) || other.top == top)&&(identical(other.right, right) || other.right == right)&&(identical(other.bottom, bottom) || other.bottom == bottom));
}


@override
int get hashCode => Object.hash(runtimeType,left,top,right,bottom);

@override
String toString() {
  return 'TranslateRect(left: $left, top: $top, right: $right, bottom: $bottom)';
}


}

/// @nodoc
abstract mixin class $TranslateRectCopyWith<$Res>  {
  factory $TranslateRectCopyWith(TranslateRect value, $Res Function(TranslateRect) _then) = _$TranslateRectCopyWithImpl;
@useResult
$Res call({
 double left, double top, double right, double bottom
});




}
/// @nodoc
class _$TranslateRectCopyWithImpl<$Res>
    implements $TranslateRectCopyWith<$Res> {
  _$TranslateRectCopyWithImpl(this._self, this._then);

  final TranslateRect _self;
  final $Res Function(TranslateRect) _then;

/// Create a copy of TranslateRect
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? left = null,Object? top = null,Object? right = null,Object? bottom = null,}) {
  return _then(TranslateRect(
left: null == left ? _self.left : left // ignore: cast_nullable_to_non_nullable
as double,top: null == top ? _self.top : top // ignore: cast_nullable_to_non_nullable
as double,right: null == right ? _self.right : right // ignore: cast_nullable_to_non_nullable
as double,bottom: null == bottom ? _self.bottom : bottom // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [TranslateRect].
extension TranslateRectPatterns on TranslateRect {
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
mixin _$TranslationLine {

 String get orig; String get tr;
/// Create a copy of TranslationLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TranslationLineCopyWith<TranslationLine> get copyWith => _$TranslationLineCopyWithImpl<TranslationLine>(this as TranslationLine, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TranslationLine&&(identical(other.orig, orig) || other.orig == orig)&&(identical(other.tr, tr) || other.tr == tr));
}


@override
int get hashCode => Object.hash(runtimeType,orig,tr);



}

/// @nodoc
abstract mixin class $TranslationLineCopyWith<$Res>  {
  factory $TranslationLineCopyWith(TranslationLine value, $Res Function(TranslationLine) _then) = _$TranslationLineCopyWithImpl;
@useResult
$Res call({
 String orig, String tr
});




}
/// @nodoc
class _$TranslationLineCopyWithImpl<$Res>
    implements $TranslationLineCopyWith<$Res> {
  _$TranslationLineCopyWithImpl(this._self, this._then);

  final TranslationLine _self;
  final $Res Function(TranslationLine) _then;

/// Create a copy of TranslationLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orig = null,Object? tr = null,}) {
  return _then(_self.copyWith(
orig: null == orig ? _self.orig : orig // ignore: cast_nullable_to_non_nullable
as String,tr: null == tr ? _self.tr : tr // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TranslationLine].
extension TranslationLinePatterns on TranslationLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TranslationItem value)?  item,TResult Function( TranslationText value)?  text,TResult Function( TranslationSection value)?  section,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TranslationItem() when item != null:
return item(_that);case TranslationText() when text != null:
return text(_that);case TranslationSection() when section != null:
return section(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TranslationItem value)  item,required TResult Function( TranslationText value)  text,required TResult Function( TranslationSection value)  section,}){
final _that = this;
switch (_that) {
case TranslationItem():
return item(_that);case TranslationText():
return text(_that);case TranslationSection():
return section(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TranslationItem value)?  item,TResult? Function( TranslationText value)?  text,TResult? Function( TranslationSection value)?  section,}){
final _that = this;
switch (_that) {
case TranslationItem() when item != null:
return item(_that);case TranslationText() when text != null:
return text(_that);case TranslationSection() when section != null:
return section(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String orig,  String tr,  String reading,  String desc,  String price)?  item,TResult Function( String orig,  String tr)?  text,TResult Function( String orig,  String tr)?  section,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TranslationItem() when item != null:
return item(_that.orig,_that.tr,_that.reading,_that.desc,_that.price);case TranslationText() when text != null:
return text(_that.orig,_that.tr);case TranslationSection() when section != null:
return section(_that.orig,_that.tr);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String orig,  String tr,  String reading,  String desc,  String price)  item,required TResult Function( String orig,  String tr)  text,required TResult Function( String orig,  String tr)  section,}) {final _that = this;
switch (_that) {
case TranslationItem():
return item(_that.orig,_that.tr,_that.reading,_that.desc,_that.price);case TranslationText():
return text(_that.orig,_that.tr);case TranslationSection():
return section(_that.orig,_that.tr);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String orig,  String tr,  String reading,  String desc,  String price)?  item,TResult? Function( String orig,  String tr)?  text,TResult? Function( String orig,  String tr)?  section,}) {final _that = this;
switch (_that) {
case TranslationItem() when item != null:
return item(_that.orig,_that.tr,_that.reading,_that.desc,_that.price);case TranslationText() when text != null:
return text(_that.orig,_that.tr);case TranslationSection() when section != null:
return section(_that.orig,_that.tr);case _:
  return null;

}
}

}

/// @nodoc


class TranslationItem implements TranslationLine {
  const TranslationItem({required this.orig, required this.tr, this.reading = '', this.desc = '', this.price = ''});
  

@override final  String orig;
@override final  String tr;
@JsonKey() final  String reading;
@JsonKey() final  String desc;
@JsonKey() final  String price;

/// Create a copy of TranslationLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TranslationItemCopyWith<TranslationItem> get copyWith => _$TranslationItemCopyWithImpl<TranslationItem>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TranslationItem&&(identical(other.orig, orig) || other.orig == orig)&&(identical(other.tr, tr) || other.tr == tr)&&(identical(other.reading, reading) || other.reading == reading)&&(identical(other.desc, desc) || other.desc == desc)&&(identical(other.price, price) || other.price == price));
}


@override
int get hashCode => Object.hash(runtimeType,orig,tr,reading,desc,price);



}

/// @nodoc
abstract mixin class $TranslationItemCopyWith<$Res> implements $TranslationLineCopyWith<$Res> {
  factory $TranslationItemCopyWith(TranslationItem value, $Res Function(TranslationItem) _then) = _$TranslationItemCopyWithImpl;
@override @useResult
$Res call({
 String orig, String tr, String reading, String desc, String price
});




}
/// @nodoc
class _$TranslationItemCopyWithImpl<$Res>
    implements $TranslationItemCopyWith<$Res> {
  _$TranslationItemCopyWithImpl(this._self, this._then);

  final TranslationItem _self;
  final $Res Function(TranslationItem) _then;

/// Create a copy of TranslationLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orig = null,Object? tr = null,Object? reading = null,Object? desc = null,Object? price = null,}) {
  return _then(TranslationItem(
orig: null == orig ? _self.orig : orig // ignore: cast_nullable_to_non_nullable
as String,tr: null == tr ? _self.tr : tr // ignore: cast_nullable_to_non_nullable
as String,reading: null == reading ? _self.reading : reading // ignore: cast_nullable_to_non_nullable
as String,desc: null == desc ? _self.desc : desc // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class TranslationText implements TranslationLine {
  const TranslationText({required this.orig, required this.tr});
  

@override final  String orig;
@override final  String tr;

/// Create a copy of TranslationLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TranslationTextCopyWith<TranslationText> get copyWith => _$TranslationTextCopyWithImpl<TranslationText>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TranslationText&&(identical(other.orig, orig) || other.orig == orig)&&(identical(other.tr, tr) || other.tr == tr));
}


@override
int get hashCode => Object.hash(runtimeType,orig,tr);



}

/// @nodoc
abstract mixin class $TranslationTextCopyWith<$Res> implements $TranslationLineCopyWith<$Res> {
  factory $TranslationTextCopyWith(TranslationText value, $Res Function(TranslationText) _then) = _$TranslationTextCopyWithImpl;
@override @useResult
$Res call({
 String orig, String tr
});




}
/// @nodoc
class _$TranslationTextCopyWithImpl<$Res>
    implements $TranslationTextCopyWith<$Res> {
  _$TranslationTextCopyWithImpl(this._self, this._then);

  final TranslationText _self;
  final $Res Function(TranslationText) _then;

/// Create a copy of TranslationLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orig = null,Object? tr = null,}) {
  return _then(TranslationText(
orig: null == orig ? _self.orig : orig // ignore: cast_nullable_to_non_nullable
as String,tr: null == tr ? _self.tr : tr // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class TranslationSection implements TranslationLine {
  const TranslationSection({required this.orig, this.tr = ''});
  

@override final  String orig;
@override@JsonKey() final  String tr;

/// Create a copy of TranslationLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TranslationSectionCopyWith<TranslationSection> get copyWith => _$TranslationSectionCopyWithImpl<TranslationSection>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TranslationSection&&(identical(other.orig, orig) || other.orig == orig)&&(identical(other.tr, tr) || other.tr == tr));
}


@override
int get hashCode => Object.hash(runtimeType,orig,tr);



}

/// @nodoc
abstract mixin class $TranslationSectionCopyWith<$Res> implements $TranslationLineCopyWith<$Res> {
  factory $TranslationSectionCopyWith(TranslationSection value, $Res Function(TranslationSection) _then) = _$TranslationSectionCopyWithImpl;
@override @useResult
$Res call({
 String orig, String tr
});




}
/// @nodoc
class _$TranslationSectionCopyWithImpl<$Res>
    implements $TranslationSectionCopyWith<$Res> {
  _$TranslationSectionCopyWithImpl(this._self, this._then);

  final TranslationSection _self;
  final $Res Function(TranslationSection) _then;

/// Create a copy of TranslationLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orig = null,Object? tr = null,}) {
  return _then(TranslationSection(
orig: null == orig ? _self.orig : orig // ignore: cast_nullable_to_non_nullable
as String,tr: null == tr ? _self.tr : tr // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$Translation {

 String get id; DateTime get createdAt; String get photoPath; TranslateRect get rect; String get targetLang; String get model; TranslationStatus get status; String? get srcLang; TranslationKind? get kind; String get title; String get currency; String get note; String? get conversationId; List<TranslationLine> get lines;
/// Create a copy of Translation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TranslationCopyWith<Translation> get copyWith => _$TranslationCopyWithImpl<Translation>(this as Translation, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Translation&&(identical(other.id, id) || other.id == id)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.photoPath, photoPath) || other.photoPath == photoPath)&&(identical(other.rect, rect) || other.rect == rect)&&(identical(other.targetLang, targetLang) || other.targetLang == targetLang)&&(identical(other.model, model) || other.model == model)&&(identical(other.status, status) || other.status == status)&&(identical(other.srcLang, srcLang) || other.srcLang == srcLang)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.note, note) || other.note == note)&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&const DeepCollectionEquality().equals(other.lines, lines));
}


@override
int get hashCode => Object.hash(runtimeType,id,createdAt,photoPath,rect,targetLang,model,status,srcLang,kind,title,currency,note,conversationId,const DeepCollectionEquality().hash(lines));



}

/// @nodoc
abstract mixin class $TranslationCopyWith<$Res>  {
  factory $TranslationCopyWith(Translation value, $Res Function(Translation) _then) = _$TranslationCopyWithImpl;
@useResult
$Res call({
 String id, DateTime createdAt, String photoPath, TranslateRect rect, String targetLang, String model, TranslationStatus status, String? srcLang, TranslationKind? kind, String title, String currency, String note, String? conversationId, List<TranslationLine> lines
});




}
/// @nodoc
class _$TranslationCopyWithImpl<$Res>
    implements $TranslationCopyWith<$Res> {
  _$TranslationCopyWithImpl(this._self, this._then);

  final Translation _self;
  final $Res Function(Translation) _then;

/// Create a copy of Translation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? createdAt = null,Object? photoPath = null,Object? rect = null,Object? targetLang = null,Object? model = null,Object? status = null,Object? srcLang = freezed,Object? kind = freezed,Object? title = null,Object? currency = null,Object? note = null,Object? conversationId = freezed,Object? lines = null,}) {
  return _then(Translation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,photoPath: null == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String,rect: null == rect ? _self.rect : rect // ignore: cast_nullable_to_non_nullable
as TranslateRect,targetLang: null == targetLang ? _self.targetLang : targetLang // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TranslationStatus,srcLang: freezed == srcLang ? _self.srcLang : srcLang // ignore: cast_nullable_to_non_nullable
as String?,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TranslationKind?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,conversationId: freezed == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String?,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<TranslationLine>,
  ));
}

}


/// Adds pattern-matching-related methods to [Translation].
extension TranslationPatterns on Translation {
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
