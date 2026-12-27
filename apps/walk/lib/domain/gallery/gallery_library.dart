import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../diary/entity/entry_media.dart';

part 'gallery_library.freezed.dart';

/// 휴대폰 사진 접근. [limited] 는 고른 사진만 허용(Android 14).
enum GalleryAccess { full, limited, denied }

/// 앨범 하나. [isAll] 이면 모든 사진(최근 항목).
@freezed
class GalleryAlbum with _$GalleryAlbum {
  @override
  final String id;
  @override
  final String name;
  @override
  final int count;
  @override
  final bool isAll;

  const GalleryAlbum({
    required this.id,
    required this.name,
    required this.count,
    this.isAll = false,
  });
}

/// 앨범 속 사진 · 영상 하나. [duration] 은 영상에만.
@freezed
class GalleryAsset with _$GalleryAsset {
  @override
  final String id;
  @override
  final MediaKind kind;
  @override
  final Duration? duration;

  const GalleryAsset({required this.id, required this.kind, this.duration});
}

/// 휴대폰 앨범 읽기. 앨범을 바꾸거나 지우지 않는다.
abstract interface class GalleryLibrary {
  /// 처음이면 권한을 묻는다.
  Future<GalleryAccess> requestAccess();

  /// 묻지 않고 지금 상태만.
  Future<GalleryAccess> currentAccess();

  /// 최근 항목이 맨 앞. 빈 앨범은 뺀다. [videos] 가 false 면 사진만.
  Future<List<GalleryAlbum>> albums({required bool videos});

  /// [album] 의 최신순 [start] 이상 [end] 미만. 끝에 닿으면 덜 온다.
  Future<List<GalleryAsset>> assets(
    GalleryAlbum album, {
    required int start,
    required int end,
  });

  /// 한 변 [size] 픽셀에 맞춘 미리 보기(JPEG). 못 만들면 null.
  Future<Uint8List?> thumbnail(GalleryAsset asset, {required int size});

  /// 원본 파일 경로(촬영 시각 · 위치 EXIF 그대로). Android 10 부터는 앱 캐시의 사본이라 다 쓰면
  /// `MediaPicker.release` 로 지운다. 그새 지워졌으면 null.
  Future<String?> originalPath(GalleryAsset asset);

  /// 보이는 사진을 더 고르게 한다([GalleryAccess.limited] 일 때).
  Future<void> manageAccess();

  Future<void> openSettings();
}
