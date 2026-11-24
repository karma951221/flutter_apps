import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/repository/schedule_preferences.dart';

part 'schedule_state.freezed.dart';

/// 일정 화면의 상태. 날짜는 모두 자정(날짜만)이다.
@freezed
class ScheduleState with _$ScheduleState {
  @override
  final ScheduleView view;

  /// 보이는 기간의 기준일 — 월은 그 달 1일, 주는 그 주 첫날, 일은 고른 날.
  @override
  final DateTime anchor;
  @override
  final DateTime selectedDay;

  /// 화면이 보이거나 앱이 돌아올 때 다시 읽은 오늘.
  @override
  final DateTime today;

  /// 한 주의 시작 요일(`DateTime.sunday` · `DateTime.monday`).
  @override
  final int weekStart;

  /// 목록 보기가 보이는 첫날. 지난 일정을 더 읽으면 앞으로 간다.
  @override
  final DateTime listFrom;

  /// 지금 보기의 범위와 겹치는 회차(숨긴 분류 제외), 시작 순.
  @override
  final List<Occurrence> occurrences;

  /// 분류 id → 분류. 없어진 분류는 `EventCategoryLookup.of` 로 찾는다.
  @override
  final Map<String, EventCategory> categories;

  /// 일정이 하나라도 있는지(범위 밖 · 숨긴 분류 포함). 첫 사용 안내가 쓴다.
  @override
  final bool hasEvents;

  /// 알림이 붙은 안 끝난 일정이 있는지(범위 밖 · 숨긴 분류 포함). 알림 권한 안내가 쓴다.
  @override
  final bool hasReminders;

  /// 일정이 든 숨긴 분류의 수(범위 밖 포함). 보이지 않는 일정이 있다는 안내가 쓴다.
  @override
  final int hiddenCategories;

  /// 미리 알림을 걸지 못했는지 — 다음에 걸릴 때까지.
  @override
  final bool remindersFailed;
  @override
  final bool loading;

  /// 한 번이라도 읽었는지. 그 뒤로는 읽는 동안에도 지난 내용을 보인다.
  @override
  final bool loaded;
  @override
  final Failure? failure;

  const ScheduleState({
    required this.view,
    required this.anchor,
    required this.selectedDay,
    required this.today,
    required this.weekStart,
    required this.listFrom,
    this.occurrences = const [],
    this.categories = const {},
    this.hasEvents = true,
    this.hasReminders = false,
    this.hiddenCategories = 0,
    this.remindersFailed = false,
    this.loading = true,
    this.loaded = false,
    this.failure,
  });

  /// 목록 보기가 보이는 끝(포함하지 않음) — 오늘부터 1년.
  DateTime get listTo => DateTime(today.year + 1, today.month, today.day);
}
