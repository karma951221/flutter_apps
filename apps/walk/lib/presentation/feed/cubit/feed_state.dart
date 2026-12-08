import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/feed/feed_failure.dart';
import '../../../domain/feed/feed_post.dart';
import '../../../domain/feed/feed_reaction.dart';

part 'feed_state.freezed.dart';

/// 피드 탭: 위아래로 넘기는 글 줄과 내 반응.
@freezed
class FeedState with _$FeedState {
  /// 보여 줄 순서대로 정렬된 글. 좋아요해도 이 순서는 바뀌지 않는다.
  @override
  final List<FeedPost> queue;

  /// `FeedPost.key` → 반응.
  @override
  final Map<String, FeedReaction> reactions;

  /// 첫 목록을 아직 받지 못했다.
  @override
  final bool loading;

  /// 목록을 읽지 못한 까닭. 없으면 null.
  @override
  final FeedFailure? failure;

  /// 지금 보고 있는 장.
  @override
  final int index;

  const FeedState({
    this.queue = const [],
    this.reactions = const {},
    this.loading = true,
    this.failure,
    this.index = 0,
  });
}
