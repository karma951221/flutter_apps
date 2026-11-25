import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/occurrence.dart';

part 'schedule_search_state.freezed.dart';

/// 일정 검색 화면.
@freezed
class ScheduleSearchState with _$ScheduleSearchState {
  /// 입력칸 그대로(바로 바뀐다).
  @override
  final String query;

  /// 지금 [results] 가 가리키는 검색어 — [query] 를 다듬은 값으로, 디바운스 뒤 결과가 올 때 바뀐다.
  @override
  final String searched;

  /// 일정마다 한 회차. 다가오는 것이 날짜 순, 그다음 지난 것이 최신순.
  @override
  final List<Occurrence> results;

  /// 분류 id → 분류. 없어진 분류는 `EventCategoryLookup.of` 로 찾는다.
  @override
  final Map<String, EventCategory> categories;

  /// 지금 검색의 첫 결과를 아직 받지 못했다.
  @override
  final bool loading;

  /// 마지막 검색이 실패했다. 다시 시도하거나 입력을 바꾸면 푼다.
  @override
  final bool failed;

  const ScheduleSearchState({
    this.query = '',
    this.searched = '',
    this.results = const [],
    this.categories = const {},
    this.loading = false,
    this.failed = false,
  });
}
