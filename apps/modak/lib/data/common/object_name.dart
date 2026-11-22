import 'dart:math';

/// Storage 객체 이름 — 겹치지 않게 시각 + 임의 16진수. 서버의 대표사진 경로 검사
/// (`[A-Za-z0-9._-]+`)를 통과하는 글자만 쓴다.
abstract final class ObjectName {
  static final _random = Random.secure();

  static String random(String extension) {
    final hex = List.generate(
      8,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    return '${DateTime.now().microsecondsSinceEpoch}-$hex.$extension';
  }
}
