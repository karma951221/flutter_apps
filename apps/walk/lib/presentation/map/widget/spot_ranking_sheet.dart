import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/diary/entity/spot.dart';
import '../../diary/format/diary_format.dart';

/// 지도의 '기록 많은 곳'(스펙 2026-12-17) — 지금 보는 기간([periodLabel])에 일기 기록이 많은 장소 순위.
/// 행을 누르면 그 장소를 돌려준다(지도가 그리로 옮긴다).
class SpotRankingSheet extends StatelessWidget {
  const SpotRankingSheet({
    required this.spots,
    required this.periodLabel,
    required this.now,
    super.key,
  });

  /// 이미 기록 수 순이다.
  final List<SpotSummary> spots;
  final String periodLabel;
  final DateTime now;

  static Future<SpotSummary?> show(
    BuildContext context, {
    required List<SpotSummary> spots,
    required String periodLabel,
    required DateTime now,
  }) => showAppSheet<SpotSummary>(
    context: context,
    builder: (_) =>
        SpotRankingSheet(spots: spots, periodLabel: periodLabel, now: now),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSheetScaffold.draggable(
      title: l10n.walkMapSpotRanking,
      description: l10n.walkMapSpotRankingDescription(periodLabel),
      children: [
        if (spots.isEmpty)
          AppPlaceholder(
            icon: Icons.place_outlined,
            message: l10n.walkMapSpotRankingEmpty,
          ),
        for (final (index, s) in spots.indexed)
          AppListTile(
            key: ValueKey('spot-rank-${s.spot.id}'),
            leading: Text('${index + 1}'),
            title: Text(DiaryFormat.spotName(l10n, s.spot)),
            subtitle: Text(
              l10n.walkMapSpotSummary(
                s.count,
                DiaryFormat.dateRange(l10n, s.firstAt, s.lastAt, now),
              ),
            ),
            onTap: () => Navigator.of(context).pop(s),
          ),
      ],
    );
  }
}
