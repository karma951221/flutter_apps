import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/feed/feed_post.dart';
import 'best_comment_list.dart';
import 'feed_image.dart';

/// 피드의 한 장. 머리줄(갤 · 시각 · 첫 유형) · 제목은 위에 고정, 본문 → 이미지 → 베스트 댓글은
/// 카드 안에서 스크롤, 좋아요 · 북마크 · 원문은 아래에 고정. 두 번 톡 치면 좋아요.
class FeedCard extends StatelessWidget {
  const FeedCard({
    required this.post,
    required this.liked,
    required this.bookmarked,
    required this.onLike,
    required this.onDoubleTap,
    required this.onBookmark,
    required this.onOpenOriginal,
    this.imageBuilder = buildFeedImage,
    this.now,
    super.key,
  });

  final FeedPost post;
  final bool liked;
  final bool bookmarked;
  final VoidCallback onLike;

  /// 두 번 톡. 이미 좋아요면 그대로 둔다(부르는 쪽이 판단).
  final VoidCallback onDoubleTap;
  final VoidCallback onBookmark;
  final VoidCallback onOpenOriginal;
  final FeedImageBuilder imageBuilder;

  /// 시각을 "오늘이면 시:분, 아니면 월/일" 로 고를 때 쓰는 지금. 없으면 `DateTime.now()`.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.all(AppSpacing.md),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 아래 버튼 줄은 빼고 감싼다 — 감싸면 버튼 탭이 두 번 톡 판정만큼 늦어진다.
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onDoubleTap: onDoubleTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.xs,
                    ),
                    child: _Header(post: post, now: now),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: Text(post.title, style: theme.textTheme.titleLarge),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Expanded(
                    child: ListView(
                      // 짧은 카드는 스크롤이 없어 바깥 PageView 가 끌기를 받는다.
                      physics: const ClampingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      children: [
                        if (post.bodyText.trim().isNotEmpty) ...[
                          Text(
                            post.bodyText.trim(),
                            style: theme.textTheme.bodyLarge,
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        for (final url in post.imageUrls) ...[
                          imageBuilder(context, url),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        if (post.bestComments.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.sm),
                          BestCommentList(comments: post.bestComments),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppCountAction(
                  key: const Key('feed-like'),
                  icon: liked ? Icons.favorite : Icons.favorite_border,
                  count: post.upvotes,
                  tooltip: l10n.walkFunFeedLike,
                  isActive: liked,
                  animate: true,
                  onPressed: onLike,
                ),
                IconButton(
                  key: const Key('feed-bookmark'),
                  tooltip: l10n.walkFunFeedBookmark,
                  isSelected: bookmarked,
                  icon: Icon(
                    Icons.bookmark_border,
                    color: scheme.onSurfaceVariant,
                  ),
                  selectedIcon: Icon(Icons.bookmark, color: scheme.primary),
                  onPressed: onBookmark,
                ),
                IconButton(
                  key: const Key('feed-open'),
                  tooltip: l10n.walkFunFeedOpenOriginal,
                  icon: Icon(Icons.open_in_new, color: scheme.onSurfaceVariant),
                  onPressed: onOpenOriginal,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// `[갤] · 시각 · 유형 칩`.
class _Header extends StatelessWidget {
  const _Header({required this.post, required this.now});

  final FeedPost post;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final time = _time(context);
    final type = post.types.isEmpty ? null : post.types.first;
    return Row(
      children: [
        Flexible(
          child: Text(
            [if (post.board.isNotEmpty) post.board, ?time].join(' · '),
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (type != null) ...[
          const SizedBox(width: AppSpacing.sm),
          Chip(
            label: Text(type),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ],
    );
  }

  String? _time(BuildContext context) {
    final at = post.postedAt?.toLocal();
    if (at == null) return null;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final today = (now ?? DateTime.now()).toLocal();
    final sameDay =
        at.year == today.year && at.month == today.month && at.day == today.day;
    return sameDay
        ? DateFormat.Hm(locale).format(at)
        : DateFormat.Md(locale).format(at);
  }
}
