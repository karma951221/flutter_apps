import 'feed_post.dart';
import 'feed_reaction.dart';

/// 글 목록과 내 반응 전부.
class FeedSnapshot {
  final List<FeedPost> posts;

  /// `FeedPost.key` → 반응.
  final Map<String, FeedReaction> reactions;

  const FeedSnapshot({required this.posts, required this.reactions});
}

/// 피드 저장소. 실패는 `FeedFailure` 를 던진다.
abstract interface class FeedRepository {
  /// 판단된 글(최근 순 [limit] 개) + 모든 반응.
  Future<FeedSnapshot> load({int limit = 200});

  Future<void> setLiked(FeedPost post, bool liked);

  Future<void> setBookmarked(FeedPost post, bool bookmarked);

  Future<void> markSeen(FeedPost post);

  /// 북마크한 글, 북마크 최신 순.
  Future<List<FeedPost>> bookmarks();

  /// 좋아요한 글 전부. `load` 가 최근 글만 주므로 취향 계산에 쓴다.
  Future<List<FeedPost>> likedPosts();
}
