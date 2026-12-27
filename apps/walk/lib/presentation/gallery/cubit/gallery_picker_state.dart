import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/gallery/gallery_library.dart';

part 'gallery_picker_state.freezed.dart';

enum GalleryStatus { loading, ready, denied, failed }

@freezed
class GalleryPickerState with _$GalleryPickerState {
  @override
  final GalleryStatus status;

  /// 일부 사진만 허용했다.
  @override
  final bool limitedAccess;
  @override
  final List<GalleryAlbum> albums;
  @override
  final GalleryAlbum? album;

  /// 지금 앨범에서 읽은 것(최신순).
  @override
  final List<GalleryAsset> assets;
  @override
  final bool reachedEnd;

  /// 고른 순서. 앨범을 바꿔도 남는다.
  @override
  final List<GalleryAsset> selected;

  /// 위에 크게 보이는 것.
  @override
  final GalleryAsset? focused;

  /// 원본을 가져오는 중.
  @override
  final bool confirming;

  const GalleryPickerState({
    this.status = GalleryStatus.loading,
    this.limitedAccess = false,
    this.albums = const [],
    this.album,
    this.assets = const [],
    this.reachedEnd = false,
    this.selected = const [],
    this.focused,
    this.confirming = false,
  });
}
