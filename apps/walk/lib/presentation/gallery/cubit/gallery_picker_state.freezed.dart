// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'gallery_picker_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GalleryPickerState {

 GalleryStatus get status; bool get limitedAccess; List<GalleryAlbum> get albums; GalleryAlbum? get album; List<GalleryAsset> get assets; bool get reachedEnd; List<GalleryAsset> get selected; GalleryAsset? get focused; bool get confirming;
/// Create a copy of GalleryPickerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GalleryPickerStateCopyWith<GalleryPickerState> get copyWith => _$GalleryPickerStateCopyWithImpl<GalleryPickerState>(this as GalleryPickerState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GalleryPickerState&&(identical(other.status, status) || other.status == status)&&(identical(other.limitedAccess, limitedAccess) || other.limitedAccess == limitedAccess)&&const DeepCollectionEquality().equals(other.albums, albums)&&(identical(other.album, album) || other.album == album)&&const DeepCollectionEquality().equals(other.assets, assets)&&(identical(other.reachedEnd, reachedEnd) || other.reachedEnd == reachedEnd)&&const DeepCollectionEquality().equals(other.selected, selected)&&(identical(other.focused, focused) || other.focused == focused)&&(identical(other.confirming, confirming) || other.confirming == confirming));
}


@override
int get hashCode => Object.hash(runtimeType,status,limitedAccess,const DeepCollectionEquality().hash(albums),album,const DeepCollectionEquality().hash(assets),reachedEnd,const DeepCollectionEquality().hash(selected),focused,confirming);

@override
String toString() {
  return 'GalleryPickerState(status: $status, limitedAccess: $limitedAccess, albums: $albums, album: $album, assets: $assets, reachedEnd: $reachedEnd, selected: $selected, focused: $focused, confirming: $confirming)';
}


}

/// @nodoc
abstract mixin class $GalleryPickerStateCopyWith<$Res>  {
  factory $GalleryPickerStateCopyWith(GalleryPickerState value, $Res Function(GalleryPickerState) _then) = _$GalleryPickerStateCopyWithImpl;
@useResult
$Res call({
 GalleryStatus status, bool limitedAccess, List<GalleryAlbum> albums, GalleryAlbum? album, List<GalleryAsset> assets, bool reachedEnd, List<GalleryAsset> selected, GalleryAsset? focused, bool confirming
});




}
/// @nodoc
class _$GalleryPickerStateCopyWithImpl<$Res>
    implements $GalleryPickerStateCopyWith<$Res> {
  _$GalleryPickerStateCopyWithImpl(this._self, this._then);

  final GalleryPickerState _self;
  final $Res Function(GalleryPickerState) _then;

/// Create a copy of GalleryPickerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? limitedAccess = null,Object? albums = null,Object? album = freezed,Object? assets = null,Object? reachedEnd = null,Object? selected = null,Object? focused = freezed,Object? confirming = null,}) {
  return _then(GalleryPickerState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GalleryStatus,limitedAccess: null == limitedAccess ? _self.limitedAccess : limitedAccess // ignore: cast_nullable_to_non_nullable
as bool,albums: null == albums ? _self.albums : albums // ignore: cast_nullable_to_non_nullable
as List<GalleryAlbum>,album: freezed == album ? _self.album : album // ignore: cast_nullable_to_non_nullable
as GalleryAlbum?,assets: null == assets ? _self.assets : assets // ignore: cast_nullable_to_non_nullable
as List<GalleryAsset>,reachedEnd: null == reachedEnd ? _self.reachedEnd : reachedEnd // ignore: cast_nullable_to_non_nullable
as bool,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as List<GalleryAsset>,focused: freezed == focused ? _self.focused : focused // ignore: cast_nullable_to_non_nullable
as GalleryAsset?,confirming: null == confirming ? _self.confirming : confirming // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [GalleryPickerState].
extension GalleryPickerStatePatterns on GalleryPickerState {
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
