import 'dart:async';

import 'package:walk/domain/feed/feed_failure.dart';
import 'package:walk/domain/feed/feed_post.dart';
import 'package:walk/domain/feed/feed_reaction.dart';
import 'package:walk/domain/feed/feed_repository.dart';

FeedPost fakeFeedPost(
  int no, {
  double funny = 0.8,
  List<String> types = const ['드립'],
  List<String> tags = const [],
}) => FeedPost(
  sourceId: 'dc_best',
  postNo: '$no',
  title: '글 $no',
  board: '잡갤',
  url: Uri.parse('https://m.dcinside.com/board/dcbest/$no'),
  postedAt: DateTime.utc(2026, 12, 8).subtract(Duration(minutes: no)),
  upvotes: 1,
  commentCount: 0,
  bodyText: '',
  imageUrls: const [],
  bestComments: const [],
  funny: funny,
  types: types,
  tags: tags,
  reason: null,
);

/// 메모리 위 [FeedRepository]. 호출을 기록하고, `failure` 로 실패시키며,
/// `gate` 로 쓰기 응답을 붙들어 둘 수 있다.
class FakeFeedRepository implements FeedRepository {
  List<FeedPost> posts;
  Map<String, FeedReaction> reactions;
  List<FeedPost> liked;
  List<FeedPost> bookmarked;

  FakeFeedRepository({
    this.posts = const [],
    this.reactions = const {},
    this.liked = const [],
    this.bookmarked = const [],
  });

  /// 설정되어 있으면 모든 호출이 이것을 던진다.
  FeedFailure? failure;

  /// 설정되어 있으면 쓰기(좋아요 · 북마크)만 이것을 던진다.
  FeedFailure? writeFailure;

  /// 설정되어 있으면 쓰기 응답이 이 future 가 끝날 때까지 미뤄진다.
  Future<void>? gate;

  /// 설정되어 있으면 `load` 가 이 목록의 첫 completer 를 소비해 그 결과를 기다린다.
  final loadGates = <Completer<FeedSnapshot>>[];

  int loadCalls = 0;
  final likedCalls = <(FeedPost, bool)>[];
  final bookmarkCalls = <(FeedPost, bool)>[];
  final seen = <FeedPost>[];

  @override
  Future<FeedSnapshot> load({int limit = 200}) async {
    loadCalls++;
    if (loadGates.isNotEmpty) return loadGates.removeAt(0).future;
    if (failure != null) throw failure!;
    return FeedSnapshot(posts: posts, reactions: reactions);
  }

  @override
  Future<void> setLiked(FeedPost post, bool value) async {
    likedCalls.add((post, value));
    await gate;
    if (writeFailure != null) throw writeFailure!;
  }

  @override
  Future<void> setBookmarked(FeedPost post, bool value) async {
    bookmarkCalls.add((post, value));
    await gate;
    if (writeFailure != null) throw writeFailure!;
    // 성공한 쓰기는 `bookmarks()` 에 반영된다(최신이 앞).
    bookmarked = [
      if (value) post,
      for (final p in bookmarked)
        if (p.key != post.key) p,
    ];
  }

  @override
  Future<void> markSeen(FeedPost post) async {
    seen.add(post);
  }

  @override
  Future<List<FeedPost>> bookmarks() async {
    if (failure != null) throw failure!;
    return bookmarked;
  }

  @override
  Future<List<FeedPost>> likedPosts() async {
    if (failure != null) throw failure!;
    return liked;
  }
}
