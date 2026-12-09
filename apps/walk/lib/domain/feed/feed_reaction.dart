import 'package:freezed_annotation/freezed_annotation.dart';

part 'feed_reaction.freezed.dart';

/// 글 하나에 대한 내 반응. [key] 는 `FeedPost.key`.
@freezed
class FeedReaction with _$FeedReaction {
  @override
  final String key;
  @override
  final bool liked;
  @override
  final bool bookmarked;
  @override
  final DateTime? seenAt;

  const FeedReaction({
    required this.key,
    required this.liked,
    required this.bookmarked,
    required this.seenAt,
  });

  static FeedReaction fromRow(Map<String, dynamic> row) => FeedReaction(
    key: '${row['source_id']}:${row['post_no']}',
    liked: row['liked'] == true,
    bookmarked: row['bookmarked'] == true,
    seenAt: DateTime.tryParse((row['seen_at'] as String?) ?? ''),
  );
}
