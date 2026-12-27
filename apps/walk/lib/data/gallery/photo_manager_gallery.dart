import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../domain/diary/entity/entry_media.dart';
import '../../domain/gallery/gallery_library.dart';

/// `photo_manager`(Android MediaStore)로 읽는 앨범.
@LazySingleton(as: GalleryLibrary)
class PhotoManagerGallery implements GalleryLibrary {
  /// 화면이 들고 있는 [GalleryAlbum] · [GalleryAsset] 의 실체. [albums] 를 읽을 때 비운다.
  final _paths = <String, AssetPathEntity>{};
  final _assets = <String, AssetEntity>{};

  /// 위치 권한(`ACCESS_MEDIA_LOCATION`)까지 — 기록 위치를 사진의 GPS 로 채운다.
  static const _permission = PermissionRequestOption(
    androidPermission: AndroidPermission(
      type: RequestType.common,
      mediaLocation: true,
    ),
  );

  static GalleryAccess _accessOf(PermissionState state) => switch (state) {
    PermissionState.authorized => GalleryAccess.full,
    PermissionState.limited => GalleryAccess.limited,
    _ => GalleryAccess.denied,
  };

  @override
  Future<GalleryAccess> requestAccess() async => _accessOf(
    await PhotoManager.requestPermissionExtend(requestOption: _permission),
  );

  @override
  Future<GalleryAccess> currentAccess() async => _accessOf(
    await PhotoManager.getPermissionState(requestOption: _permission),
  );

  @override
  Future<List<GalleryAlbum>> albums({required bool videos}) async {
    final paths = await PhotoManager.getAssetPathList(
      type: videos ? RequestType.common : RequestType.image,
      filterOption: FilterOptionGroup(
        orders: const [OrderOption(type: OrderOptionType.createDate)],
      ),
    );
    _paths.clear();
    _assets.clear();
    final albums = <GalleryAlbum>[];
    for (final path in paths) {
      final count = await path.assetCountAsync;
      if (count == 0) continue;
      _paths[path.id] = path;
      albums.add(
        GalleryAlbum(
          id: path.id,
          name: path.name,
          count: count,
          isAll: path.isAll,
        ),
      );
    }
    return [...albums.where((a) => a.isAll), ...albums.where((a) => !a.isAll)];
  }

  @override
  Future<List<GalleryAsset>> assets(
    GalleryAlbum album, {
    required int start,
    required int end,
  }) async {
    final path = _paths[album.id];
    if (path == null) return const [];
    final list = await path.getAssetListRange(start: start, end: end);
    return [for (final asset in list) _toAsset(_assets[asset.id] = asset)];
  }

  static GalleryAsset _toAsset(AssetEntity asset) {
    final video = asset.type == AssetType.video;
    return GalleryAsset(
      id: asset.id,
      kind: video ? MediaKind.video : MediaKind.photo,
      duration: video ? asset.videoDuration : null,
    );
  }

  Future<AssetEntity?> _entity(GalleryAsset asset) async =>
      _assets[asset.id] ?? await AssetEntity.fromId(asset.id);

  @override
  Future<Uint8List?> thumbnail(GalleryAsset asset, {required int size}) async =>
      (await _entity(asset))?.thumbnailDataWithSize(ThumbnailSize.square(size));

  @override
  Future<String?> originalPath(GalleryAsset asset) async {
    try {
      return (await (await _entity(asset))?.originFile)?.path;
    } on Object {
      // 고르는 사이 지워졌거나 권한이 회수됐다.
      return null;
    }
  }

  @override
  Future<void> manageAccess() => PhotoManager.presentLimited();

  @override
  Future<void> openSettings() => PhotoManager.openSetting();
}
