import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/feed/feed_failure.dart';
import '../../../domain/feed/feed_post.dart';

part 'bookmarks_state.freezed.dart';

/// 북마크한 글 목록.
@freezed
class BookmarksState with _$BookmarksState {
  /// 북마크 최신 순.
  @override
  final List<FeedPost> items;

  @override
  final bool loading;

  @override
  final FeedFailure? failure;

  const BookmarksState({
    this.items = const [],
    this.loading = true,
    this.failure,
  });
}
