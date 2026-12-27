import 'dart:typed_data';

import 'package:walk/domain/diary/entity/entry_media.dart';
import 'package:walk/domain/gallery/gallery_library.dart';

/// 메모리 앨범. 최근 항목(사진 [photos] 장 + 영상 1)과 카메라 앨범(2장).
class FakeGallery implements GalleryLibrary {
  FakeGallery({this.access = GalleryAccess.full, this.photos = 100});

  GalleryAccess access;
  int photos;
  int asks = 0;
  int manageCalls = 0;
  int settingsCalls = 0;
  bool? lastVideos;
  bool fail = false;
  final Set<String> missing = {};

  static const camera = GalleryAlbum(id: 'cam', name: 'Camera', count: 2);
  GalleryAlbum get recent =>
      GalleryAlbum(id: 'all', name: 'Recent', count: photos + 1, isAll: true);

  static GalleryAsset photo(int i) =>
      GalleryAsset(id: 'p$i', kind: MediaKind.photo);
  static const video = GalleryAsset(
    id: 'v',
    kind: MediaKind.video,
    duration: Duration(seconds: 75),
  );

  @override
  Future<GalleryAccess> requestAccess() async {
    asks++;
    return access;
  }

  @override
  Future<GalleryAccess> currentAccess() async => access;

  @override
  Future<List<GalleryAlbum>> albums({required bool videos}) async {
    if (fail) throw StateError('albums');
    lastVideos = videos;
    return [recent, camera];
  }

  @override
  Future<List<GalleryAsset>> assets(
    GalleryAlbum album, {
    required int start,
    required int end,
  }) async {
    final all = album.isAll
        ? [video, for (var i = 0; i < photos; i++) photo(i)]
        : [photo(1000), photo(1001)];
    return all.sublist(start.clamp(0, all.length), end.clamp(0, all.length));
  }

  @override
  Future<Uint8List?> thumbnail(GalleryAsset asset, {required int size}) async =>
      null;

  @override
  Future<String?> originalPath(GalleryAsset asset) async =>
      missing.contains(asset.id) ? null : '/cache/${asset.id}';

  @override
  Future<void> manageAccess() async => manageCalls++;

  @override
  Future<void> openSettings() async => settingsCalls++;
}
