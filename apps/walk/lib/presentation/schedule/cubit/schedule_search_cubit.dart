import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/schedule/usecase/schedule_use_case.dart';
import 'schedule_search_state.dart';

/// 일정 검색(스펙 §5.1). 입력은 [debounce] 뒤에 찾고, 늦게 온 옛 답은 버린다.
///
/// 다른 화면(열어 본 상세)이 일정을 바꾸면([ScheduleUseCase.changes]) 지금 결과를 조용히 다시
/// 읽는다 — 목록을 비우거나 로딩을 켜지 않는다.
class ScheduleSearchCubit extends Cubit<ScheduleSearchState> {
  ScheduleSearchCubit(
    this._useCase, {
    Duration debounce = const Duration(milliseconds: 300),
  }) : _debounce = debounce,
       super(const ScheduleSearchState()) {
    _changes = _useCase.changes.listen((_) => _refresh());
  }

  final ScheduleUseCase _useCase;
  final Duration _debounce;
  late final StreamSubscription<void> _changes;
  Timer? _timer;

  /// 마지막으로 시작한 검색의 번호. 그보다 앞선 답은 버린다.
  int _sequence = 0;

  /// 같은 입력이면 아무것도 하지 않는다.
  void setQuery(String q) {
    if (q == state.query) return;
    _timer?.cancel();
    if (q.trim().isEmpty) {
      _sequence++; // 날아오는 답을 버린다.
      emit(
        state.copyWith(
          query: q,
          searched: '',
          results: const [],
          loading: false,
          failed: false,
        ),
      );
      return;
    }
    emit(state.copyWith(query: q, failed: false));
    _timer = Timer(_debounce, () => unawaited(_search(loading: true)));
  }

  /// 지금 입력으로 다시 찾는다.
  Future<void> retry() {
    _timer?.cancel();
    if (state.query.trim().isEmpty) return Future.value();
    return _search(loading: true);
  }

  /// 디바운스를 기다리는 중이 아니고 결과가 있는 검색어가 있을 때만.
  void _refresh() {
    if (_timer?.isActive ?? false) return;
    if (state.searched.isEmpty) return;
    unawaited(_search(loading: false));
  }

  Future<void> _search({required bool loading}) async {
    final sequence = ++_sequence;
    final term = state.query.trim();
    if (loading) emit(state.copyWith(loading: true, failed: false));
    try {
      final results = await _useCase.search(term);
      final categories = await _useCase.categories();
      if (isClosed || sequence != _sequence) return;
      emit(
        state.copyWith(
          searched: term,
          results: results,
          categories: {for (final c in categories) c.id: c},
          loading: false,
          failed: false,
        ),
      );
    } on Object catch (e, s) {
      log('search failed', name: 'schedule', error: e, stackTrace: s);
      if (isClosed || sequence != _sequence) return;
      emit(state.copyWith(loading: false, failed: true));
    }
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await _changes.cancel();
    return super.close();
  }
}
