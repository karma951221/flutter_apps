import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/entity/recurrence.dart';
import '../../../domain/schedule/entity/schedule_event.dart';

part 'event_editor_state.freezed.dart';

enum EventEditorStatus {
  loading,
  ready,

  /// 고치려는 일정이 없거나 휴지통에 있다.
  gone,

  /// 일정을 읽지 못했다.
  failed,
}

/// 일정 작성 화면의 상태. [opened] 는 열었을 때, [draft] 는 지금 쓰는 내용이다.
@freezed
class EventEditorState with _$EventEditorState {
  @override
  final EventEditorStatus status;

  /// 새 일정(복제 포함)인지.
  @override
  final bool isNew;
  @override
  final EventContent opened;
  @override
  final EventContent draft;
  @override
  final Recurrence? openedRule;
  @override
  final Recurrence? draftRule;

  /// 날짜 · 시각 · 종일을 바꿀 수 없는지 — 반복 일정(읽을 수 없는 규칙 포함)이다. 시리즈의 날짜를
  /// 옮기면 규칙 · 지운 회차 · 따로 고친 회차와 어긋나는데, 함께 옮기는 것이 아직 없다.
  @override
  final bool timeLocked;

  /// 분류 id → 분류, 보이는 순서.
  @override
  final Map<String, EventCategory> categories;

  /// 시간이 겹치는 다른 일정 — 알리기만 한다.
  @override
  final List<Occurrence> overlaps;

  /// 저장하는 중이거나 저장을 마쳤다.
  @override
  final bool saving;

  /// 마지막 저장의 실패. 고치는 사이 지워졌으면 [NotFoundFailure].
  @override
  final Failure? failure;

  const EventEditorState({
    required this.status,
    required this.isNew,
    required this.opened,
    required this.draft,
    this.openedRule,
    this.draftRule,
    this.timeLocked = false,
    this.categories = const {},
    this.overlaps = const [],
    this.saving = false,
    this.failure,
  });

  bool get endBeforeStart => draft.end.isBefore(draft.start);

  bool get hasChanges =>
      changedFields(opened, draft).isNotEmpty || openedRule != draftRule;
}
