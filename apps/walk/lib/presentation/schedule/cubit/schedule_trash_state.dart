import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/schedule_event.dart';

part 'schedule_trash_state.freezed.dart';

/// 휴지통 한 줄 — 일정(반복이면 시리즈)과 완전히 지워지기까지 남은 날.
typedef ScheduleTrashItem = ({ScheduleEvent event, int daysLeft});

/// 일정 휴지통의 상태.
@freezed
class ScheduleTrashState with _$ScheduleTrashState {
  /// 최근에 지운 것부터.
  @override
  final List<ScheduleTrashItem> items;

  /// 분류 id → 분류. 없어진 분류는 `EventCategoryLookup.of` 로 찾는다.
  @override
  final Map<String, EventCategory> categories;

  /// 아직 한 번도 읽지 못했다.
  @override
  final bool loading;

  /// 마지막 읽기가 실패했다.
  @override
  final bool failed;

  const ScheduleTrashState({
    this.items = const [],
    this.categories = const {},
    this.loading = true,
    this.failed = false,
  });
}
