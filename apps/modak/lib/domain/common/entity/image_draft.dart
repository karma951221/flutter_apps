import 'dart:typed_data';

/// 올릴 준비가 끝난(줄이고 압축한) 사진 — 모닥 대표사진 · 프로필 사진.
///
/// 바이트와 인코딩 결과만 들고 있어 domain 이 Flutter · Storage SDK 를 모른다(아키텍처 규칙 ⑤).
/// 형식은 플랫폼마다 다르다 — Android 는 WebP, 그 밖은 JPEG(core `ImagePickerService` 와 같은 이유).
class ImageDraft {
  const ImageDraft({
    required this.bytes,
    required this.contentType,
    required this.extension,
  });

  final Uint8List bytes;

  /// `image/webp` · `image/jpeg`. 버킷의 allowed_mime_types 와 맞아야 한다.
  final String contentType;

  /// 객체 이름에 붙일 확장자(`webp` · `jpg`).
  final String extension;
}
