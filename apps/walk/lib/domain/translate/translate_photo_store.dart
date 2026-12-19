import 'dart:typed_data';

import 'translation.dart';

/// 번역 사진 — 앱 폴더 사본과 보낼 사진(설계 §6 · §7).
abstract interface class TranslatePhotoStore {
  /// [sourcePath](카메라 · 앨범이 준 파일)를 앱 폴더에 [id] 로 들여온다 — EXIF 회전을 굽고, 긴 변
  /// [storeMaxSide] 로 줄이고, EXIF(위치 포함)를 버린 JPEG. 저장한 절대 경로를 돌려준다.
  Future<String> import(String sourcePath, String id);

  /// 저장한 사진을 [rect] 로 잘라 긴 변 [maxSide] · 품질 [quality] JPEG 로.
  Future<Uint8List> crop(
    String photoPath,
    TranslateRect rect, {
    required int maxSide,
    required int quality,
  });

  /// 사진을 [maxSide] 로 줄인 JPEG(이어서 묻기의 "사진 붙이기", D10a).
  Future<Uint8List> shrink(String photoPath, {required int maxSide});

  Future<void> delete(String id);

  /// 번역 사진이 차지하는 바이트.
  Future<int> totalBytes();
}

/// 앱 폴더 사본의 긴 변.
const storeMaxSide = 2048;

/// 보낼 사진 — 보통 · 데이터 절약(D7).
const sendMaxSide = 1568;
const sendQuality = 85;
const saverMaxSide = 1024;
const saverQuality = 75;
