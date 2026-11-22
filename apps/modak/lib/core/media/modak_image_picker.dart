import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:injectable/injectable.dart';

import '../../domain/common/entity/image_draft.dart';

/// 사진을 줄일 한도 — 짧은 변 [side] px 이하, [maxBytes] 이하.
class ImageBudget {
  const ImageBudget({required this.side, required this.maxBytes});

  final int side;
  final int maxBytes;

  /// 모닥 대표사진 — 버킷 한도 300KB(`modak-group-covers` file_size_limit 307200).
  /// 넉넉히 290KB 를 목표로 한다.
  static const cover = ImageBudget(side: 1080, maxBytes: 290 * 1024);

  /// 프로필 사진 — 동그랗게 작게 보인다. 버킷 한도(5MB)보다 훨씬 작게 둔다.
  static const avatar = ImageBudget(side: 512, maxBytes: 200 * 1024);
}

/// 앨범에서 한 장 골라 [ImageBudget] 안으로 줄인다. 화면(Cubit)이 이 계약만 알아 시험에서
/// 바꿔 끼운다.
abstract interface class ModakImagePicker {
  /// 고르지 않고 닫으면 Ok(null). 읽거나 줄이지 못하면 [FailureCode.imagePrepareFailed].
  Future<Result<ImageDraft?>> pickFromGallery(ImageBudget budget);
}

/// core [ImagePickerService] 로 고르고 `flutter_image_compress` 로 줄인다. 한도를 넘으면
/// 품질을 낮추고, 그래도 넘으면 크기를 줄여 다시 압축한다.
///
/// 형식: Android 는 WebP, 그 밖은 JPEG — flutter_image_compress 가 iOS 에서 WebP 를 인코딩하지
/// 못한다(core `ImagePickerService.prepare` 와 같은 판단). 대표사진 버킷은 둘 다 받는다.
@LazySingleton(as: ModakImagePicker)
class GalleryImagePicker implements ModakImagePicker {
  GalleryImagePicker(this._picker);

  final ImagePickerService _picker;

  static const _qualities = [82, 70, 58, 46];
  static const _scales = [1.0, 0.75, 0.5];

  static const _prepareFailure = Failure.unknown(
    message: '사진을 준비하지 못했습니다',
    failureCode: FailureCode.imagePrepareFailed,
  );

  @override
  Future<Result<ImageDraft?>> pickFromGallery(ImageBudget budget) async {
    try {
      final file = await _picker.pickImage();
      if (file == null) return const Ok(null);
      final original = await file.readAsBytes();
      final draft = await compress(original, budget);
      return draft == null ? const Err(_prepareFailure) : Ok(draft);
    } catch (error) {
      debugPrint('[modak] 사진 준비 실패: $error');
      return const Err(_prepareFailure);
    }
  }

  /// 한도 안에 드는 첫 결과. 끝까지 못 맞추면 null.
  static Future<ImageDraft?> compress(
    Uint8List original,
    ImageBudget budget,
  ) async {
    final webp = defaultTargetPlatform == TargetPlatform.android;
    final format = webp ? CompressFormat.webp : CompressFormat.jpeg;
    for (final scale in _scales) {
      final side = (budget.side * scale).round();
      for (final quality in _qualities) {
        final bytes = await FlutterImageCompress.compressWithList(
          original,
          // 짧은 변이 side 가 되도록 줄인다(더 작으면 그대로). EXIF 회전은 픽셀에 적용된다.
          minWidth: side,
          minHeight: side,
          quality: quality,
          format: format,
        );
        if (bytes.isNotEmpty && bytes.length <= budget.maxBytes) {
          return ImageDraft(
            bytes: bytes,
            contentType: webp ? 'image/webp' : 'image/jpeg',
            extension: webp ? 'webp' : 'jpg',
          );
        }
      }
    }
    return null;
  }
}
