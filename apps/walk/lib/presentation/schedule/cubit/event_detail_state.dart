import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/entity/schedule_event.dart';

part 'event_detail_state.freezed.dart';

/// 일정 상세의 상태.
@freezed
sealed class EventDetailState with _$EventDetailState {
  const factory EventDetailState.loading() = EventDetailLoading;

  const factory EventDetailState.loaded({
    required ScheduleEvent event,

    /// 보이는 내용 — 따로 고친 회차면 그 회차의 것.
    required Occurrence occurrence,
    required EventCategory category,
  }) = EventDetailLoaded;

  /// 없거나 휴지통에 있다(지운 회차 포함).
  const factory EventDetailState.gone() = EventDetailGone;

  const factory EventDetailState.failed() = EventDetailFailed;
}
