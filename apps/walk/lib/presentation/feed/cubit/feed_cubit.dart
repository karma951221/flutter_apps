import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/feed/feed_failure.dart';
import '../../../domain/feed/feed_post.dart';
import '../../../domain/feed/feed_ranker.dart';
import '../../../domain/feed/feed_reaction.dart';
import '../../../domain/feed/feed_repository.dart';
import 'feed_message.dart';
import 'feed_state.dart';

/// 피드 탭. 순서는 `load` 때 한 번 정하고, 좋아요는 다음 `load` 부터 반영한다.
class FeedCubit extends Cubit<FeedState> {
  FeedCubit(
    this._repo, {
    FeedRanker ranker = const FeedRanker(),
    int Function()? seed,
    this.seenDelay = const Duration(seconds: 1),
  }) : _ranker = ranker,
       _seed = seed ?? (() => DateTime.now().millisecondsSinceEpoch),
       super(const FeedState());

  /// 남은 장이 이 수 이하이면 뒤에 더 붙인다.
  static const prefetchRemaining = 5;

  final FeedRepository _repo;
  final FeedRanker _ranker;
  final int Function() _seed;

  /// 한 장에 이만큼 머물러야 "봤다" 로 남긴다.
  final Duration seenDelay;

  final _messages = StreamController<FeedMessage>.broadcast();
  final _pending = <String>{};
  Timer? _seenTimer;
  bool _loadingMore = false;
  bool _exhausted = false;

  /// `load` 마다 올라간다. 늦게 돌아온 이전 세대의 결과는 버린다.
  int _generation = 0;

  /// 탭이 화면에 보이는지. 셸이 탭을 살려 두므로(IndexedStack) 숨은 탭은 "봤다" 를 남기지 않는다.
  bool _visible = true;

  /// `load` 를 한 번이라도 불렀는지. 처음 보일 때만 스스로 읽는다.
  bool _started = false;

  /// 좋아요 · 북마크 실패 같은 일회성 안내.
  Stream<FeedMessage> get messages => _messages.stream;

  /// 탭이 보이거나 숨을 때 셸이 부른다. 처음 보이면 읽고, 숨으면 본 글 타이머를 멈추며,
  /// 다시 보이면 지금 장의 타이머를 처음부터 다시 잰다.
  void setVisible(bool visible) {
    if (_visible == visible && (_started || !visible)) return;
    _visible = visible;
    if (!visible) {
      _seenTimer?.cancel();
      return;
    }
    if (!_started) {
      unawaited(load());
      return;
    }
    if (state.loading) return;
    _scheduleSeen(state.index);
    // 떠나 있던 사이 새 글이 모였을 수 있다 — 다 봤다는 판단을 풀고, 끝 가까이면 바로 확인한다.
    _exhausted = false;
    if (state.queue.length - 1 - state.index <= prefetchRemaining) {
      unawaited(_loadMore());
    }
  }

  Future<void> load() async {
    _started = true;
    _seenTimer?.cancel();
    _exhausted = false;
    _loadingMore = false;
    final generation = ++_generation;
    emit(state.copyWith(loading: true, failure: null));
    try {
      final (queue, reactions) = await _fetch();
      if (isClosed || generation != _generation) return;
      emit(
        FeedState(queue: queue, reactions: reactions, loading: false, index: 0),
      );
      _scheduleSeen(0);
    } on FeedFailure catch (f) {
      if (isClosed || generation != _generation) return;
      emit(state.copyWith(loading: false, failure: f));
    }
  }

  /// 저장소 → 순서. 좋아요한 글은 후보가 아니라 취향 계산에만 쓰인다.
  Future<(List<FeedPost>, Map<String, FeedReaction>)> _fetch() async {
    final likedFuture = _likedOrEmpty(); // 안 던지므로 먼저 띄워 병렬로 돈다.
    final snapshot = await _repo.load();
    final liked = await likedFuture;
    final byKey = {for (final p in snapshot.posts) p.key: p};
    for (final p in liked) {
      byKey.putIfAbsent(p.key, () => p);
    }
    final queue = _ranker.rank(
      byKey.values.toList(),
      snapshot.reactions,
      seed: _seed(),
    );
    return (queue, snapshot.reactions);
  }

  /// 취향용 보조 조회가 실패해도 피드는 보여 준다.
  Future<List<FeedPost>> _likedOrEmpty() async {
    try {
      return await _repo.likedPosts();
    } on FeedFailure {
      return const [];
    }
  }

  void onPageChanged(int index) {
    emit(state.copyWith(index: index));
    _scheduleSeen(index);
    if (state.queue.length - 1 - index <= prefetchRemaining) {
      unawaited(_loadMore());
    }
  }

  void _scheduleSeen(int index) {
    _seenTimer?.cancel();
    if (!_visible || index < 0 || index >= state.queue.length) return;
    final post = state.queue[index];
    _seenTimer = Timer(seenDelay, () async {
      try {
        await _repo.markSeen(post);
      } on FeedFailure {
        // 본 기록은 놓쳐도 된다.
      }
    });
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _exhausted || state.loading) return;
    _loadingMore = true;
    final generation = _generation;
    try {
      final (queue, reactions) = await _fetch();
      if (isClosed || generation != _generation) return;
      final have = {for (final p in state.queue) p.key};
      final fresh = [
        for (final p in queue)
          if (!have.contains(p.key)) p,
      ];
      if (fresh.isEmpty) {
        _exhausted = true;
        return;
      }
      // 진행 중인 낙관적 반응은 서버 값으로 덮지 않는다.
      final merged = {...reactions};
      for (final e in state.reactions.entries) {
        if (_pending.any((t) => t.endsWith('|${e.key}'))) {
          merged[e.key] = e.value;
        }
      }
      final oldLength = state.queue.length;
      emit(
        state.copyWith(queue: [...state.queue, ...fresh], reactions: merged),
      );
      // 끝 카드 자리에 붙은 글은 onPageChanged 가 불리지 않으니 여기서 잰다.
      if (state.index == oldLength) _scheduleSeen(state.index);
    } on FeedFailure {
      // 다음에 넘길 때 다시 시도한다.
    } finally {
      if (generation == _generation) _loadingMore = false;
    }
  }

  Future<void> toggleLike(FeedPost post) => _toggle(
    post,
    kind: 'like',
    read: (r) => r.liked,
    write: (r, v) => r.copyWith(liked: v),
    send: _repo.setLiked,
    failure: FeedMessage.likeFailed,
  );

  Future<void> toggleBookmark(FeedPost post) => _toggle(
    post,
    kind: 'bookmark',
    read: (r) => r.bookmarked,
    write: (r, v) => r.copyWith(bookmarked: v),
    send: _repo.setBookmarked,
    failure: FeedMessage.bookmarkFailed,
  );

  /// 낙관적으로 바꾸고, 실패하면 이 항목만 원래 값으로 되돌린다. 같은 글 · 같은 종류의
  /// 요청이 아직 가는 중이면 새 탭은 무시한다.
  Future<void> _toggle(
    FeedPost post, {
    required String kind,
    required bool Function(FeedReaction) read,
    required FeedReaction Function(FeedReaction, bool) write,
    required Future<void> Function(FeedPost, bool) send,
    required FeedMessage failure,
  }) async {
    final token = '$kind|${post.key}';
    if (!_pending.add(token)) return;
    final previous = read(state.reactions[post.key] ?? _blank(post));
    _setReaction(post, (r) => write(r, !previous));
    try {
      await send(post, !previous);
    } on FeedFailure {
      if (!isClosed) {
        _setReaction(post, (r) => write(r, previous));
        _messages.add(failure);
      }
    } finally {
      _pending.remove(token);
    }
  }

  FeedReaction _blank(FeedPost post) => FeedReaction(
    key: post.key,
    liked: false,
    bookmarked: false,
    seenAt: null,
  );

  void _setReaction(FeedPost post, FeedReaction Function(FeedReaction) update) {
    if (isClosed) return;
    final current = state.reactions[post.key] ?? _blank(post);
    emit(
      state.copyWith(
        reactions: {...state.reactions, post.key: update(current)},
      ),
    );
  }

  @override
  Future<void> close() {
    _seenTimer?.cancel();
    unawaited(_messages.close());
    return super.close();
  }
}
