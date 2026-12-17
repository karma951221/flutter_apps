import 'package:core/core.dart';

/// 일기 규칙 위반의 종류. `Failure.validation(field: DiaryFailure.x.name)` 로 실어 보낸다.
enum DiaryFailure {
  emptyEntry,
  futureTime,
  tooManyMedia,
  videoTooLong,
  defaultStoryLocked,
  endBeforeStart,
  storyClosed,
  notFound,
  mediaProcessing,

  /// 장소 묶음 이름이 비었다(스펙 2026-12-17).
  emptySpotName;

  Failure toFailure() => Failure.validation(field: name);
}
