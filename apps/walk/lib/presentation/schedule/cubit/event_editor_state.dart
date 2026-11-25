import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/entity/recurrence.dart';
import '../../../domain/schedule/entity/schedule_event.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import '../../../domain/schedule/usecase/series_edit.dart';

part 'event_editor_state.freezed.dart';

enum EventEditorStatus {
  loading,
  ready,

  /// 고치려는 일정이 없거나 휴지통에 있다.
  gone,

  /// 일정을 읽지 못했다.
  failed,
}

/// 저장한 회차 — 반복 일정이면 고친 뒤의 그 회차. 날은 원래 시작 날짜다.
typedef SavedEvent = ({String eventId, DateTime day});

/// 쓰면 벌어질 일 — 사라지는 회차의 수와, 말해야 하면 고치고 난 시리즈의 모습.
typedef SaveConsequence = ({DroppedCounts dropped, SeriesOutlook? outlook});

/// 저장하기의 결과.
@freezed
sealed class EventSaveOutcome with _$EventSaveOutcome {
  /// 저장했다. [undo] 는 되돌릴 수 있는 것(이 일정만 · 이후 모두 · 뒤 회차에서 반복을 바꾼 모두).
  const factory EventSaveOutcome.saved(
    SavedEvent saved, {
    AppliedSeriesEdit? undo,
  }) = EventSaved;

  /// 확인받을 것이 있다 — 쓰지 않았다. 확인받고 이것으로 다시 저장한다.
  const factory EventSaveOutcome.needsConfirm(SaveConsequence consequence) =
      EventSaveNeedsConfirm;

  /// 고치는 사이 지워졌다.
  const factory EventSaveOutcome.gone() = EventSaveGone;

  /// 고치는 사이 달라져 고른 범위로 쓸 수 없다 — 쓰지 않았다. 범위를 다시 고른다.
  const factory EventSaveOutcome.changed() = EventSaveChanged;

  const factory EventSaveOutcome.failed() = EventSaveFailed;

  /// 지금은 저장할 수 없다(저장하는 중 · 막힌 칸).
  const factory EventSaveOutcome.blocked() = EventSaveBlocked;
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

  /// 반복 칸에서 고른 규칙. [ruleEdited] 일 때만 뜻이 있다 — 날짜만 옮기면 규칙을 건드리지 않고
  /// 시리즈 편집이 옮긴다. 저장할 규칙은 [rule].
  @override
  final Recurrence? draftRule;
  @override
  final bool ruleEdited;

  /// 고치는 일정(저장된 것). 새 일정이면 null.
  @override
  final ScheduleEvent? series;

  /// 연 회차의 원래 시작 날짜. 새 일정이면 null.
  @override
  final DateTime? occurrenceDay;

  /// 이미 따로 고친 회차인지.
  @override
  final bool overridden;

  /// 설정의 한 주의 시작 — 새 매주 규칙의 기준 주와 요일 순서.
  @override
  final int weekStart;

  /// 분류 id → 분류, 보이는 순서.
  @override
  final Map<String, EventCategory> categories;

  /// 시간이 겹치는 다른 일정 — 알리기만 한다.
  @override
  final List<Occurrence> overlaps;

  /// 저장하는 중이거나 저장을 마쳤다.
  @override
  final bool saving;

  const EventEditorState({
    required this.status,
    required this.isNew,
    required this.opened,
    required this.draft,
    this.openedRule,
    this.draftRule,
    this.ruleEdited = false,
    this.series,
    this.occurrenceDay,
    this.overridden = false,
    this.weekStart = DateTime.sunday,
    this.categories = const {},
    this.overlaps = const [],
    this.saving = false,
  });

  /// 반복 일정을 고치는지(읽을 수 없는 규칙 포함).
  bool get repeats => series?.rule != null || ruleUnreadable;

  /// 규칙을 읽을 수 없는지 — 날짜 · 시각 · 종일 · 반복을 바꿀 수 없다.
  bool get ruleUnreadable => series?.rule == null && series?.rawRule != null;

  /// 반복 칸을 바꿀 수 없는지. 따로 고친 회차는 "이 일정만"이라 규칙을 쓸 데가 없을 수 있다.
  bool get ruleLocked => ruleUnreadable || overridden;

  /// 반복 칸을 건드리지 않고 "이후 모두 · 모두"로 저장하면 될 규칙 — 옮긴 날짜에 맞춘 것.
  Recurrence? get movedRule => switch (openedRule) {
    final rule? when repeats && !overridden => shiftRule(
      rule,
      oldDay: opened.start,
      newDay: draft.start,
    ),
    final rule => rule,
  };

  bool get ruleChanged => ruleEdited && draftRule != movedRule;

  /// 뒤 회차에서 반복을 바꿨는지. "모두"는 시리즈의 시작부터 새 규칙을 세므로 여기 보이는 날짜와
  /// 다를 수 있다 — 범위를 고르기 전에는 날짜를 말하지 않는다.
  bool get laterRuleChange =>
      repeats &&
      ruleChanged &&
      dayNumber(occurrenceDay!) != dayNumber(series!.content.start);

  /// 저장할 규칙 — 반복 칸이 보이는 것.
  Recurrence? get rule => ruleChanged ? draftRule : movedRule;

  /// 요일 · 날을 적지 않은 규칙이 따르는 날.
  DateTime get ruleStart => overridden ? series!.content.start : draft.start;

  /// 새 규칙에 맞춰 옮겨 저장할 시작([laterRuleChange] 면 "이후 모두"의 것). 이미 맞으면 null.
  DateTime? get movedStart {
    if (!ruleChanged) return null;
    final start = draftRule?.normalizeStart(draft.start);
    return start == null || dayNumber(start) == dayNumber(draft.start)
        ? null
        : start;
  }

  /// 시작을 [movedStart] 로 옮긴 내용.
  EventContent get normalizedDraft => switch (movedStart) {
    null => draft,
    final start => shiftDays(draft, dayNumber(start) - dayNumber(draft.start)),
  };

  bool get endBeforeStart => draft.end.isBefore(draft.start);

  /// 새 규칙이 첫 일정 전에 끝나는지.
  bool get untilBeforeStart =>
      ruleChanged &&
      switch (draftRule?.until) {
        null => false,
        final until => dayNumber(normalizedDraft.start) > dayNumber(until),
      };

  bool get canSave => !endBeforeStart && !untilBeforeStart;

  bool get hasChanges => changedFields(opened, draft).isNotEmpty || ruleChanged;

  /// 저장할 내용 — 빈 제목은 [untitled]. 건드리지 않은 글은 다듬지 않는다.
  EventContent content({required String untitled}) {
    final title = draft.title.trim();
    return draft.copyWith(
      title: !isNew && draft.title == opened.title
          ? draft.title
          : title.isEmpty
          ? untitled
          : title,
      place: !isNew && draft.place == opened.place
          ? draft.place
          : draft.place.trim(),
    );
  }

  /// 반복 일정에서 바꾼 것([content])을 저장할 수 있는 범위. 바꾼 것이 없거나 홑 일정이면 비었다.
  Set<EditScope> scopes({required String untitled}) {
    final series = this.series;
    final changed = changedFields(opened, content(untitled: untitled));
    if (series == null || !repeats || changed.isEmpty && !ruleChanged) {
      return const {};
    }
    return allowedScopes(
      series: series,
      occurrenceDay: occurrenceDay!,
      isOverridden: overridden,
      changed: changed,
      ruleChanged: ruleChanged,
    );
  }
}
