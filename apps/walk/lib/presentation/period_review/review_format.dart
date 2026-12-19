import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../domain/period_review/review_period.dart';

/// 기간 이름 — 주는 `12월 7일 – 12월 13일`, 달은 `2026년 11월`.
String reviewPeriodLabel(AppLocalizations l10n, ReviewPeriod period) {
  final locale = l10n.localeName;
  return switch (period.kind) {
    ReviewKind.week =>
      '${DateFormat.MMMd(locale).format(period.start)} – '
          '${DateFormat.MMMd(locale).format(period.end)}',
    ReviewKind.month => DateFormat.yMMMM(locale).format(period.start),
  };
}

/// 피드 카드 · 목록의 짧은 이름 — 지난주 · 지난달, 그 전은 기간 이름.
String reviewRelativeLabel(
  AppLocalizations l10n,
  ReviewPeriod period,
  DateTime now,
) {
  final last = ReviewPeriod.recentEnded(period.kind, now).single;
  if (period == last) {
    return period.kind == ReviewKind.week
        ? l10n.walkReviewLastWeek
        : l10n.walkReviewLastMonth;
  }
  return reviewPeriodLabel(l10n, period);
}
