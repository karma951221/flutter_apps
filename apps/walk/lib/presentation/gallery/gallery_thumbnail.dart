import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../domain/gallery/gallery_library.dart';

/// 앨범 미리 보기. Flutter 이미지 캐시를 타서 되감아 올려도 다시 읽지 않는다.
class GalleryThumbnail extends StatelessWidget {
  const GalleryThumbnail({
    required this.library,
    required this.asset,
    required this.size,
    super.key,
  });

  final GalleryLibrary library;
  final GalleryAsset asset;

  /// 한 변(물리 픽셀).
  final int size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Image(
        image: _GalleryImage(library, asset, size),
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

@immutable
class _GalleryImage extends ImageProvider<_GalleryImage> {
  const _GalleryImage(this.library, this.asset, this.size);

  final GalleryLibrary library;
  final GalleryAsset asset;
  final int size;

  @override
  Future<_GalleryImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _GalleryImage key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(codec: _codec(decode), scale: 1);

  Future<ui.Codec> _codec(ImageDecoderCallback decode) async {
    final bytes = await library.thumbnail(asset, size: size);
    if (bytes == null) throw StateError('no thumbnail');
    return decode(await ui.ImmutableBuffer.fromUint8List(bytes));
  }

  @override
  bool operator ==(Object other) =>
      other is _GalleryImage &&
      other.asset.id == asset.id &&
      other.size == size;

  @override
  int get hashCode => Object.hash(asset.id, size);
}
