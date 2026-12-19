import 'dart:io';

import 'package:exif/exif.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/diary/draft/photo_meta.dart';
import '../../../domain/diary/media/photo_meta_reader.dart';

/// `exif`(순수 Dart)로 원본의 `DateTimeOriginal` 과 GPS 좌표를 읽는다(스펙 2026-12-17 — 기록에 위치가 없을 때
/// 첫 사진의 자리를 기록 위치로 쓴다). 파일을 고치거나 값을 저장하지 않는다.
///
/// 촬영 시각은 EXIF 관례대로 기기 시간대의 벽시계 시각으로 읽는다(시간대 태그는 보지 않는다).
@LazySingleton(as: PhotoMetaReader)
class ExifPhotoMetaReader implements PhotoMetaReader {
  const ExifPhotoMetaReader();

  @override
  Future<PhotoMeta?> read(String path) async {
    try {
      final tags = await readExifFromFile(File(path), details: false);
      final takenAt = _dateTime(tags['EXIF DateTimeOriginal']?.printable);
      final lat = gpsDegrees(
        tags['GPS GPSLatitude']?.values.toList(),
        tags['GPS GPSLatitudeRef']?.printable,
        max: 90,
      );
      final lng = gpsDegrees(
        tags['GPS GPSLongitude']?.values.toList(),
        tags['GPS GPSLongitudeRef']?.printable,
        max: 180,
      );
      final located = lat != null && lng != null;
      if (takenAt == null && !located) return null;
      return PhotoMeta(
        takenAt: takenAt,
        lat: located ? lat : null,
        lng: located ? lng : null,
      );
    } catch (_) {
      return null;
    }
  }

  /// EXIF GPS 의 [도, 분, 초](Ratio)와 방향(N/S · E/W) → 십진 도. 비었거나 범위를 벗어나거나
  /// (0, 0)(GPS 를 못 잡은 기기가 채우는 값)이면 null.
  static double? gpsDegrees(
    List<Object?>? parts,
    String? ref, {
    required double max,
  }) {
    if (parts == null || parts.length != 3) return null;
    double? part(Object? v) => switch (v) {
      final Ratio r when r.denominator != 0 => r.toDouble(),
      final num n => n.toDouble(),
      _ => null,
    };
    final [d, m, s] = [for (final p in parts) part(p)];
    if (d == null || m == null || s == null) return null;
    var value = d + m / 60 + s / 3600;
    if (value == 0 || value > max) return null;
    final r = ref?.trim().toUpperCase();
    if (r == 'S' || r == 'W') value = -value;
    return value;
  }

  static final _exifDate = RegExp(
    r'^(\d{4}):(\d{2}):(\d{2}) (\d{2}):(\d{2}):(\d{2})',
  );

  /// `yyyy:MM:dd HH:mm:ss`. 0 으로 채운 값 · 범위를 벗어난 값은 null.
  static DateTime? _dateTime(String? raw) {
    final m = _exifDate.firstMatch(raw?.trim() ?? '');
    if (m == null) return null;
    final [y, mo, d, h, mi, s] = [
      for (var i = 1; i <= 6; i++) int.parse(m[i]!),
    ];
    if (y == 0 || mo < 1 || mo > 12 || d < 1 || d > 31) return null;
    if (h > 23 || mi > 59 || s > 59) return null;
    final value = DateTime(y, mo, d, h, mi, s);
    // 2월 30일처럼 넘어가면 버린다.
    if (value.month != mo || value.day != d) return null;
    return value;
  }
}
