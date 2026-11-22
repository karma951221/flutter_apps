import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/group/entity/group.dart';
import '../../../domain/group/entity/group_search_query.dart';
import '../../../domain/profile/entity/interest.dart';

part 'explore_state.freezed.dart';

enum ExploreStatus {
  /// 첫 페이지를 읽는 중(조건을 바꿔도 여기로 돌아온다).
  loading,

  /// 첫 페이지를 읽었다(비었을 수도 있다).
  loaded,

  /// 첫 페이지 읽기 실패.
  failed,
}

/// 찾기 탭 — 조건 · 목록 · 다음 페이지.
@freezed
class ExploreState with _$ExploreState {
  @override
  final ExploreStatus status;

  /// 관심사 칩. 못 읽었으면 비어 있고 칩 줄을 숨긴다.
  @override
  final List<Interest> interests;
  @override
  final GroupSearchQuery query;
  @override
  final List<Group> groups;

  /// 다음 페이지 커서. null 이면 끝.
  @override
  final String? nextCursor;
  @override
  final bool isLoadingMore;

  /// 첫 페이지 실패([ExploreStatus.failed]).
  @override
  final Failure? failure;

  /// 다음 페이지 실패. 있으면 자동으로 더 부르지 않고 목록 끝에 다시 시도를 보인다.
  @override
  final Failure? loadMoreFailure;

  const ExploreState({
    this.status = ExploreStatus.loading,
    this.interests = const [],
    this.query = const GroupSearchQuery(),
    this.groups = const [],
    this.nextCursor,
    this.isLoadingMore = false,
    this.failure,
    this.loadMoreFailure,
  });

  bool get canLoadMore =>
      status == ExploreStatus.loaded &&
      nextCursor != null &&
      loadMoreFailure == null;
}
