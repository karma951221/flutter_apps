import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/event/entity/event_attendee.dart';
import '../../../domain/event/entity/modak_event.dart';

part 'event_detail_state.freezed.dart';

/// 불 상세 화면 상태(design.md §3 불 상세).
@freezed
sealed class EventDetailState with _$EventDetailState {
  const factory EventDetailState.loading() = EventDetailLoading;

  const factory EventDetailState.failed(Failure failure) = EventDetailFailed;

  /// [hasStarted] 는 읽은 시각 기준(`Clock`). [canCancel] 은 연 사람 · 모닥지기이고 아직
  /// 시작 전 · 꺼지지 않은 불. [busy] 는 참여 · 취소 · 불 끄기 중.
  const factory EventDetailState.loaded({
    required ModakEvent event,
    required List<EventAttendee> attendees,
    required bool hasStarted,
    required bool canCancel,
    @Default(false) bool busy,
  }) = EventDetailLoaded;
}

/// 불 상세의 주 버튼 — 화면과 시험이 같은 판정을 쓴다.
enum EventPrimaryAction {
  /// 버튼 없음 — 시작했거나 꺼진 불.
  none,

  /// "참여하기".
  attend,

  /// "참여 취소".
  leave,

  /// 비활성 "자리가 다 찼어요".
  full,
}

extension EventDetailLoadedAction on EventDetailLoaded {
  EventPrimaryAction get primaryAction {
    if (hasStarted || event.isCanceled) return EventPrimaryAction.none;
    if (event.attendingByMe) return EventPrimaryAction.leave;
    if (event.isFull) return EventPrimaryAction.full;
    return EventPrimaryAction.attend;
  }
}
