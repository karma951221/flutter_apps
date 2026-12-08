import 'package:freezed_annotation/freezed_annotation.dart';

part 'feed_post.freezed.dart';

/// 글에 달린 베스트 댓글 하나.
@freezed
class BestComment with _$BestComment {
  @override
  final String text;
  @override
  final int replies;

  const BestComment({required this.text, required this.replies});
}

/// AI 가 "웃긴가" 를 판정한 글 한 편.
@freezed
class FeedPost with _$FeedPost {
  @override
  final String sourceId;
  @override
  final String postNo;
  @override
  final String title;
  @override
  final String board;
  @override
  final Uri url;
  @override
  final DateTime? postedAt;
  @override
  final int upvotes;
  @override
  final int commentCount;
  @override
  final String bodyText;
  @override
  final List<String> imageUrls;
  @override
  final List<BestComment> bestComments;
  @override
  final double funny;
  @override
  final List<String> types;
  @override
  final List<String> tags;
  @override
  final String? reason;

  const FeedPost({
    required this.sourceId,
    required this.postNo,
    required this.title,
    required this.board,
    required this.url,
    required this.postedAt,
    required this.upvotes,
    required this.commentCount,
    required this.bodyText,
    required this.imageUrls,
    required this.bestComments,
    required this.funny,
    required this.types,
    required this.tags,
    required this.reason,
  });

  /// 반응과 짝짓는 열쇠.
  String get key => '$sourceId:$postNo';

  /// `lifelog_feed_posts` 한 행에서 읽는다. 판정 점수가 없으면 null.
  static FeedPost? fromRow(Map<String, dynamic> row) {
    final funny = (row['funny'] as num?)?.toDouble();
    final sourceId = row['source_id'];
    final postNo = row['post_no'];
    final title = row['title'];
    if (funny == null || sourceId == null || postNo == null || title == null) {
      return null;
    }
    return FeedPost(
      sourceId: '$sourceId',
      postNo: '$postNo',
      title: '$title',
      board: (row['board'] as String?) ?? '',
      url: Uri.tryParse((row['url'] as String?) ?? '') ?? Uri(),
      postedAt: DateTime.tryParse((row['posted_at'] as String?) ?? ''),
      upvotes: (row['upvotes'] as num?)?.toInt() ?? 0,
      commentCount: (row['comment_count'] as num?)?.toInt() ?? 0,
      bodyText: (row['body_text'] as String?) ?? '',
      imageUrls: _strings(row['image_urls']),
      bestComments: _comments(row['best_comments']),
      funny: funny,
      types: _strings(row['types']),
      tags: _strings(row['tags']),
      reason: row['reason'] as String?,
    );
  }

  static List<String> _strings(Object? v) => v is List
      ? [
          for (final e in v)
            if (e != null) '$e',
        ]
      : const [];

  static List<BestComment> _comments(Object? v) {
    if (v is! List) return const [];
    return [
      for (final e in v)
        if (e is Map && e['text'] is String)
          BestComment(
            text: e['text'] as String,
            replies: (e['replies'] as num?)?.toInt() ?? 0,
          ),
    ];
  }
}
