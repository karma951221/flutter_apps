import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../domain/period_review/period_review.dart';
import '../../domain/period_review/review_writer.dart';
import 'review_detail_page.dart';
import 'review_format.dart';

/// 일기 피드 맨 위 '지난주 돌아보기' 카드. 가장 최근에 끝난 주 · 달의 글이 있고 아직 열어 보지 않았을 때만.
///
/// 처음 그릴 때 저절로 만들기([ReviewWriter.runAuto])를 한 번 부른다 — 이 카드는 일기 잠금 게이트 안
/// 피드에 있어, 앱이 앞에 있고 잠금이 풀린 때에만 돈다. 하루 한 번 규칙은 [ReviewWriter] 가 지킨다.
class ReviewCard extends StatefulWidget {
  const ReviewCard({super.key});

  @override
  State<ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<ReviewCard> {
  ReviewWriter? _writer;
  StreamSubscription<void>? _changes;
  PeriodReview? _review;

  @override
  void initState() {
    super.initState();
    if (!getIt.isRegistered<ReviewWriter>()) return;
    final writer = _writer = getIt<ReviewWriter>();
    _review = writer.unseenLatest();
    _changes = writer.store.changes.listen((_) {
      if (mounted) setState(() => _review = writer.unseenLatest());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final locale = Localizations.localeOf(context).toLanguageTag();
      unawaited(writer.runAuto(locale: locale));
    });
  }

  @override
  void dispose() {
    unawaited(_changes?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final review = _review;
    if (_writer == null || review == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final label = reviewRelativeLabel(
      l10n,
      review.period,
      getIt<Clock>().now(),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Card(
        key: const Key('review-card'),
        child: AppListTile(
          leading: const Icon(Icons.insights_outlined),
          title: Text(l10n.walkReviewCardTitle(label)),
          subtitle: Text(
            review.headline,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => unawaited(openReviewDetail(context, review.period)),
          trailing: IconButton(
            key: const Key('review-card-dismiss'),
            icon: const Icon(Icons.close),
            tooltip: l10n.walkReviewCardDismiss,
            onPressed: () => unawaited(_writer!.store.markSeen(review.period)),
          ),
        ),
      ),
    );
  }
}
