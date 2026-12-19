import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:injectable/injectable.dart';

import '../../domain/translate/translate_photo_store.dart';
import '../../domain/translate/translation.dart';

/// 번역 사진 — `<문서>/translate/<id>.jpg`(설계 §7).
///
/// 들여올 때 `flutter_image_compress` 로 EXIF 회전을 굽고 EXIF(위치 포함)를 버린다(일기 사진과 같은 방식).
/// 그래서 저장본의 픽셀 방향이 곧 화면 방향이고, 영역(0~1)은 이 저장본 기준이다.
/// 자르기는 `dart:ui` 로 그려 PNG 로 받은 뒤 JPEG 로 다시 압축한다.
@LazySingleton(as: TranslatePhotoStore)
class FileTranslatePhotoStore implements TranslatePhotoStore {
  FileTranslatePhotoStore(@Named('appDocs') Directory docs)
    : _root = Directory('${docs.path}/translate');

  final Directory _root;

  File _file(String id) => File('${_root.path}/$id.jpg');

  @override
  Future<String> import(String sourcePath, String id) async {
    await _root.create(recursive: true);
    final size = await _sizeOf(await File(sourcePath).readAsBytes());
    final long = math.max(size.width, size.height);
    final scale = long <= storeMaxSide ? 1.0 : storeMaxSide / long;
    // 플러그인의 minWidth/minHeight 는 짧은 변 기준이라 같은 값을 둘 다에 준다(일기 PluginMediaProcessor 참고).
    final shortSide = (math.min(size.width, size.height) * scale).floor();
    final target = _file(id);
    final out = await FlutterImageCompress.compressAndGetFile(
      sourcePath,
      target.path,
      minWidth: shortSide,
      minHeight: shortSide,
      quality: 88,
      format: CompressFormat.jpeg,
      keepExif: false,
      autoCorrectionAngle: true,
    );
    if (out == null) throw StateError('translate photo import failed');
    return target.path;
  }

  @override
  Future<Uint8List> crop(
    String photoPath,
    TranslateRect rect, {
    required int maxSide,
    required int quality,
  }) async {
    final bytes = await File(photoPath).readAsBytes();
    final image = await _decode(bytes);
    try {
      final r = rect.normalized();
      final src = ui.Rect.fromLTRB(
        r.left * image.width,
        r.top * image.height,
        r.right * image.width,
        r.bottom * image.height,
      );
      final long = math.max(src.width, src.height);
      final scale = long <= maxSide ? 1.0 : maxSide / long;
      final w = math.max(1, (src.width * scale).round());
      final h = math.max(1, (src.height * scale).round());
      final recorder = ui.PictureRecorder();
      ui.Canvas(recorder).drawImageRect(
        image,
        src,
        ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
        ui.Paint()..filterQuality = ui.FilterQuality.medium,
      );
      final picture = recorder.endRecording();
      final cropped = await picture.toImage(w, h);
      picture.dispose();
      final png = await cropped.toByteData(format: ui.ImageByteFormat.png);
      cropped.dispose();
      if (png == null) throw StateError('translate crop failed');
      return FlutterImageCompress.compressWithList(
        png.buffer.asUint8List(),
        minWidth: w,
        minHeight: h,
        quality: quality,
        format: CompressFormat.jpeg,
      );
    } finally {
      image.dispose();
    }
  }

  @override
  Future<Uint8List> shrink(String photoPath, {required int maxSide}) =>
      crop(photoPath, TranslateRect.full, maxSide: maxSide, quality: 80);

  @override
  Future<void> delete(String id) async {
    final f = _file(id);
    if (await f.exists()) await f.delete();
  }

  @override
  Future<int> totalBytes() async {
    if (!await _root.exists()) return 0;
    var total = 0;
    await for (final e in _root.list()) {
      if (e is File) total += await e.length();
    }
    return total;
  }

  static Future<ui.Image> _decode(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  static Future<({int width, int height})> _sizeOf(Uint8List bytes) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    final size = (width: descriptor.width, height: descriptor.height);
    descriptor.dispose();
    buffer.dispose();
    return size;
  }
}
