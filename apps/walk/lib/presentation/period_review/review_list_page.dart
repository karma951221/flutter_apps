import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../domain/period_review/review_period.dart';
import '../../domain/period_review/review_writer.dart';
import '../diary/page/diary_route.dart';
import 'review_detail_page.dart';
import 'review_format.dart';

/// 돌아보기 목록을 일기 잠금 아래에 띄운다.
Future<void> openReviewList(BuildContext context) =>
    pushDiaryRoute<void>(context, page: (_) => const ReviewListPage());

/// 돌아보기 목록 — 주간 | 월간, 저절로 만들기 스위치, 끝난 기간(최근 12개)과 글 제목.
class ReviewListPage extends StatefulWidget {
  const ReviewListPage({super.key});

  /// 목록에 보이는 기간 수.
  static const periods = 12;

  @override
  State<ReviewListPage> createState() => _ReviewListPageState();
}

class _ReviewListPageState extends State<ReviewListPage> {
  final _writer = getIt<ReviewWriter>();
  late final StreamSubscription<void> _changes;
  var _kind = ReviewKind.week;

  @override
  void initState() {
    super.initState();
    _changes = _writer.store.changes.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    unawaited(_changes.cancel());
    super.dispose();
  }

  Future<void> _setAuto(bool on) async {
    final l10n = AppLocalizations.of(context);
    if (on) {
      final ok = await AppConfirmDialog.show(
        context,
        title: _kind == ReviewKind.week
            ? l10n.walkReviewAutoWeekly
            : l10n.walkReviewAutoMonthly,
        content: l10n.walkReviewAutoNotice,
        confirmLabel: l10n.walkReviewAutoTurnOn,
        isDestructive: false,
      );
      if (!ok) return;
    }
    await _writer.store.setAutoOn(_kind, on);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = getIt<Clock>().now();
    final store = _writer.store;
    final periods = ReviewPeriod.recentEnded(
      _kind,
      now,
      count: ReviewListPage.periods,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.walkReviewTitle)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: SegmentedButton<ReviewKind>(
              segments: [
                ButtonSegment(
                  value: ReviewKind.week,
                  label: Text(l10n.walkReviewWeekly),
                ),
                ButtonSegment(
                  value: ReviewKind.month,
                  label: Text(l10n.walkReviewMonthly),
                ),
              ],
              selected: {_kind},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _kind = s.single),
            ),
          ),
          AppSwitchTile(
            key: const Key('review-auto'),
            title: Text(
              _kind == ReviewKind.week
                  ? l10n.walkReviewAutoWeekly
                  : l10n.walkReviewAutoMonthly,
            ),
            subtitle: Text(l10n.walkReviewAutoHint),
            value: store.autoOn(_kind),
            onChanged: (v) => unawaited(_setAuto(v)),
          ),
          AppSectionHeader(l10n.walkReviewEndedHeader),
          for (final p in periods)
            Builder(
              builder: (context) {
                final review = store.find(p);
                return AppListTile(
                  key: Key('review-row-${p.key}'),
                  leading: Icon(
                    review == null
                        ? Icons.event_note_outlined
                        : Icons.insights_outlined,
                  ),
                  title: Text(reviewRelativeLabel(l10n, p, now)),
                  subtitle: Text(
                    review?.headline ?? l10n.walkReviewNotYet,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => unawaited(openReviewDetail(context, p)),
                );
              },
            ),
        ],
      ),
    );
  }
}
