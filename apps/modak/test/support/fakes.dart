import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:modak/domain/common/entity/image_draft.dart';
import 'package:modak/core/splash/splash_seen_store.dart';

/// 시각을 고정한 시계.
class FixedClock extends Clock {
  FixedClock(this.value);

  DateTime value;

  @override
  DateTime now() => value;
}

/// [Result] 의 값을 꺼낸다. 실패면 시험을 실패시킨다.
T valueOf<T>(Result<T> result) => switch (result) {
  Ok(:final value) => value,
  Err(:final failure) => throw StateError('expected Ok, got $failure'),
};

/// [Result] 의 실패 코드. 성공이면 null.
FailureCode? codeOf(Result<Object?> result) => switch (result) {
  Err(:final failure) => failure.failureCode,
  Ok() => null,
};

/// [Result] 의 실패. 성공이면 null.
Failure? failureOf(Result<Object?> result) => switch (result) {
  Err(:final failure) => failure,
  Ok() => null,
};

/// 기억을 메모리에만 두는 스플래시 저장소.
class MemorySplashSeenStore implements SplashSeenStore {
  MemorySplashSeenStore({this.seen = false});

  bool seen;

  @override
  Future<bool> hasSeen() async => seen;

  @override
  Future<void> markSeen() async => seen = true;
}

/// 줄이기가 끝난 가짜 사진.
ImageDraft testImage({String extension = 'webp'}) => ImageDraft(
  bytes: Uint8List.fromList(const [1, 2, 3]),
  contentType: extension == 'webp' ? 'image/webp' : 'image/jpeg',
  extension: extension,
);
