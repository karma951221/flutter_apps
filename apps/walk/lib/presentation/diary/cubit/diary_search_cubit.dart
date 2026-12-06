import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/diary/entity/entry_filter.dart';
import '../../../domain/diary/repository/diary_repository.dart';
import 'diary_search_state.dart';

/// 일기 검색(스펙 §6.4). 입력은 [debounce] 뒤에 글 · 스토리 · 해시태그 · 장소를 함께 조회한다.
///
/// 빈(공백만 있는) 입력이면 조회하지 않고 결과를 비운다. 결과는 저장소 스트림을 구독하므로
/// 기록 추가 · 휴지통 · 복원이 바로 반영되고, 입력이 바뀌면 옛 구독을 끊어 늦은 응답이 섞이지
/// 않는다. 네 묶음의 첫 결과가 모두 와야 [DiarySearchState.searched] 가 바뀐다 — 묶음이 하나씩
/// 튀어나오지 않게.
class DiarySearchCubit extends Cubit<DiarySearchState> {
  DiarySearchCubit(
    this._repo, {
    required String dailyTitle,
    Duration debounce = const Duration(milliseconds: 300),
  }) : _dailyTitle = dailyTitle,
       _debounce = debounce,
       super(const DiarySearchState());

  final DiaryRepository _repo;

  /// 기본 스토리(제목이 빈 문자열로 저장돼 있다)를 찾을 이름.
  final String _dailyTitle;
  final Duration _debounce;

  /// 함께 조회하는 묶음 수.
  static const _parts = 4;

  Timer? _timer;
  final List<StreamSubscription<Object?>> _subs = [];

  /// 지금 조회에서 첫 결과가 온 묶음(0 글 · 1 스토리 · 2 태그 · 3 장소).
  final Set<int> _arrived = {};

  /// 첫 결과가 온 묶음을 모아 두는 상태 — 넷이 다 모이면 한 번에 내보낸다.
  DiarySearchState? _staged;

  /// 같은 입력이면 아무것도 하지 않는다.
  void setQuery(String q) {
    if (q == state.query) return;
    emit(state.copyWith(query: q));
    _timer?.cancel();
    _timer = Timer(_debounce, _search);
  }

  void _search() {
    _timer?.cancel();
    _cancelSubs();
    final term = state.query.trim();
    if (term.isEmpty) {
      _arrived.clear();
      _staged = null;
      emit(
        state.copyWith(
          searched: '',
          tags: const [],
          places: const [],
          stories: const [],
          bodyResults: const [],
          loading: false,
          failed: false,
        ),
      );
      return;
    }
    emit(state.copyWith(loading: true, failed: false));
    _arrived.clear();
    _staged = state;
    _subs.addAll([
      _repo
          .watchEntries(EntryFilter.body(term))
          .listen(
            (r) => _found(0, term, (s) => s.copyWith(bodyResults: r)),
            onError: _onError,
          ),
      _repo
          .watchStoryMatches(term, dailyTitle: _dailyTitle)
          .listen(
            (r) => _found(1, term, (s) => s.copyWith(stories: r)),
            onError: _onError,
          ),
      _repo
          .watchTagCounts(query: term)
          .listen(
            (r) => _found(2, term, (s) => s.copyWith(tags: r)),
            onError: _onError,
          ),
      _repo
          .watchPlaceCounts(query: term)
          .listen(
            (r) => _found(3, term, (s) => s.copyWith(places: r)),
            onError: _onError,
          ),
    ]);
  }

  /// 묶음 하나의 결과. 첫 결과가 다 모이기 전에는 [_staged] 에만 쌓고, 그 뒤로는 바로 내보낸다.
  void _found(
    int part,
    String term,
    DiarySearchState Function(DiarySearchState) apply,
  ) {
    final staged = _staged;
    if (staged == null) {
      emit(apply(state));
      return;
    }
    final next = apply(staged);
    _arrived.add(part);
    if (_arrived.length < _parts) {
      _staged = next;
      return;
    }
    _staged = null;
    emit(next.copyWith(query: state.query, searched: term, loading: false));
  }

  void _onError(Object _) {
    _cancelSubs();
    _staged = null;
    _arrived.clear();
    emit(state.copyWith(loading: false, failed: true));
  }

  void _cancelSubs() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    _subs.clear();
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await Future.wait([for (final s in _subs) s.cancel()]);
    return super.close();
  }
}
