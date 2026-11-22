import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/auth/usecase/auth_use_case.dart';
import '../../../domain/group/entity/group_search_query.dart';
import '../../../domain/group/usecase/group_use_case.dart';
import 'explore_state.dart';

/// 모닥 찾기 — 관심사(하나) · 이름 · 동네 조건으로 20개씩 읽는다. 로그인 없이 쓴다.
@injectable
class ExploreCubit extends Cubit<ExploreState> {
  ExploreCubit(this._groups, this._auth) : super(const ExploreState());

  final GroupUseCase _groups;
  final AuthUseCase _auth;

  /// 조건이 바뀐 뒤 늦게 온 지난 결과가 새 목록을 덮지 않게 차례를 센다.
  int _generation = 0;

  /// 처음 — 관심사 칩과 첫 페이지를 함께 읽는다. 관심사를 못 읽어도 목록은 보인다.
  Future<void> start() async {
    final (interests, _) = await (_auth.interests(), _search(state.query)).wait;
    if (isClosed) return;
    if (interests case Ok(value: final list)) {
      emit(state.copyWith(interests: list));
    }
  }

  /// 관심사 칩 — 같은 칩을 다시 누르면 푼다.
  Future<void> selectInterest(String slug) {
    final current = state.query.interestSlug;
    return _search(
      state.query.copyWith(interestSlug: current == slug ? null : slug),
    );
  }

  /// 이름 · 동네 입력을 제출했을 때. 앞뒤 공백을 지우고 빈 칸은 조건에서 뺀다.
  Future<void> submitText({required String keyword, required String region}) {
    String? clean(String value) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }

    return _search(
      state.query.copyWith(keyword: clean(keyword), region: clean(region)),
    );
  }

  /// 다시 시도 · 당겨서 새로 고침.
  Future<void> retry() => _search(state.query);

  /// 다시 보일 때(모닥 상세에서 돌아옴 · 탭 다시 고름) — 지금 목록을 둔 채 첫 페이지를 다시 읽어
  /// 바꾼다. 실패하면 보이는 목록을 그대로 둔다. 첫 읽기 중이거나 실패 화면이면 아무것도 하지 않는다.
  Future<void> refresh() async {
    if (state.status != ExploreStatus.loaded) return;
    final generation = ++_generation;
    final query = state.query;
    final result = await _groups.search(query);
    if (isClosed || generation != _generation) return;
    if (result case Ok(value: final page)) {
      emit(
        state.copyWith(
          groups: page.items,
          nextCursor: page.nextCursor,
          isLoadingMore: false,
          loadMoreFailure: null,
        ),
      );
    }
  }

  /// 다음 페이지 다시 시도 — 지난 실패를 지우고 다시 부른다.
  Future<void> retryLoadMore() {
    emit(state.copyWith(loadMoreFailure: null));
    return loadMore();
  }

  Future<void> loadMore() async {
    final cursor = state.nextCursor;
    if (!state.canLoadMore || state.isLoadingMore || cursor == null) return;
    final generation = _generation;
    emit(state.copyWith(isLoadingMore: true));
    final result = await _groups.search(state.query, cursor: cursor);
    if (isClosed || generation != _generation) return;
    emit(switch (result) {
      Ok(value: final page) => state.copyWith(
        groups: [...state.groups, ...page.items],
        nextCursor: page.nextCursor,
        isLoadingMore: false,
      ),
      // 다음 페이지 실패는 목록을 지우지 않는다. 화면이 다시 시도를 보인다.
      Err(:final failure) => state.copyWith(
        isLoadingMore: false,
        loadMoreFailure: failure,
      ),
    });
  }

  Future<void> _search(GroupSearchQuery query) async {
    final generation = ++_generation;
    emit(
      state.copyWith(
        status: ExploreStatus.loading,
        query: query,
        groups: const [],
        nextCursor: null,
        isLoadingMore: false,
        failure: null,
        loadMoreFailure: null,
      ),
    );
    final result = await _groups.search(query);
    if (isClosed || generation != _generation) return;
    emit(switch (result) {
      Ok(value: final page) => state.copyWith(
        status: ExploreStatus.loaded,
        groups: page.items,
        nextCursor: page.nextCursor,
      ),
      Err(:final failure) => state.copyWith(
        status: ExploreStatus.failed,
        failure: failure,
      ),
    });
  }
}
