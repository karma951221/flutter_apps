import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart' hide DayPeriod;
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/location/entity/map_period.dart';
import '../../diary/widget/story_avatar.dart';

/// 지도 기간의 종류 — 기간 고르기 시트의 행 순서.
enum MapPeriodKind { day, month, story }

MapPeriodKind mapPeriodKind(MapPeriod period) => switch (period) {
  DayPeriod() => MapPeriodKind.day,
  MonthPeriod() => MapPeriodKind.month,
  StoryPeriod() => MapPeriodKind.story,
};

/// 기간 이름 — 기간 알약 라벨 · 스토리 뷰어 제목.
String mapPeriodLabel(AppLocalizations l10n, MapPeriod period) =>
    switch (period) {
      DayPeriod(:final date) => DateFormat.MMMEd(l10n.localeName).format(date),
      MonthPeriod(:final year, :final month) => DateFormat.yMMMM(
        l10n.localeName,
      ).format(DateTime(year, month)),
      StoryPeriod(:final story) => storyDisplayTitle(l10n, story),
    };

/// 기간 고르기 시트 — 오늘 · 한 달 · 스토리. 고른 종류 또는 null.
///
/// 지금 종류를 다시 골라도 돌려준다 — 지난 날을 보다가 '오늘'을 고르면 오늘로 돌아온다.
Future<MapPeriodKind?> showMapPeriodSheet(
  BuildContext context, {
  required MapPeriodKind current,
}) => showAppSheet<MapPeriodKind>(
  context: context,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    return AppSheetScaffold(
      title: l10n.walkMapPeriodTitle,
      children: [
        for (final (kind, icon, label) in [
          (MapPeriodKind.day, Icons.today_outlined, l10n.walkMapSegmentDay),
          (
            MapPeriodKind.month,
            Icons.calendar_month_outlined,
            l10n.walkMapSegmentMonth,
          ),
          (
            MapPeriodKind.story,
            Icons.auto_stories_outlined,
            l10n.walkMapSegmentStory,
          ),
        ])
          AppSelectTile(
            key: Key('map-period-${kind.name}'),
            leading: Icon(icon),
            title: Text(label),
            selected: kind == current,
            onTap: () => Navigator.pop(context, kind),
          ),
      ],
    );
  },
);

/// 지도 왼쪽 위에 떠 있는 기간 알약 ‹ 기간 ▾ › — 지도 위 줄을 따로 차지하지 않는다.
///
/// 하루 · 한 달은 ‹ › 로 한 칸씩 넘기고 미래로는 못 간다. 가운데 라벨을 누르면 기간 고르기
/// 시트([onPickKind] → [showMapPeriodSheet])다. 스토리는 ‹ › 없이 제목 ▾ 만 있다.
/// 라벨은 한 줄이고 넘치면 말줄임 — 폭은 부모가 정한 만큼까지만 쓴다.
class PeriodPill extends StatelessWidget {
  const PeriodPill({
    required this.period,
    required this.now,
    required this.onChanged,
    required this.onPickKind,
    super.key,
  });

  final MapPeriod period;
  final DateTime now;
  final ValueChanged<MapPeriod> onChanged;
  final VoidCallback onPickKind;

  /// 이전 · 다음 기간. 다음이 미래면 null.
  static ({MapPeriod? previous, MapPeriod? next}) neighbors(
    MapPeriod period,
    DateTime now,
  ) => switch (period) {
    DayPeriod(:final date) => (
      previous: MapPeriod.day(DateTime(date.year, date.month, date.day - 1)),
      next:
          DateTime(
            date.year,
            date.month,
            date.day,
          ).isBefore(DateTime(now.year, now.month, now.day))
          ? MapPeriod.day(DateTime(date.year, date.month, date.day + 1))
          : null,
    ),
    MonthPeriod(:final year, :final month) => (
      previous: _month(DateTime(year, month - 1)),
      next: DateTime(year, month).isBefore(DateTime(now.year, now.month))
          ? _month(DateTime(year, month + 1))
          : null,
    ),
    StoryPeriod() => (previous: null, next: null),
  };

  static MapPeriod _month(DateTime d) => MapPeriod.month(d.year, d.month);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final label = mapPeriodLabel(l10n, period);
    final story = period is StoryPeriod;
    final (:previous, :next) = neighbors(period, now);
    return Material(
      key: const Key('map-period-pill'),
      color: theme.colorScheme.surfaceContainerHigh,
      elevation: 3,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!story)
            IconButton(
              key: const Key('map-period-previous'),
              icon: const Icon(Icons.chevron_left),
              tooltip: l10n.walkMapPrevious,
              onPressed: previous == null ? null : () => onChanged(previous),
            ),
          Flexible(
            child: Tooltip(
              message: l10n.walkMapPeriodChange,
              child: InkWell(
                key: const Key('map-period-label'),
                onTap: onPickKind,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: kMinInteractiveDimension,
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: story ? AppSpacing.md : AppSpacing.xs,
                      end: story ? AppSpacing.sm : 0,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (!story)
            IconButton(
              key: const Key('map-period-next'),
              icon: const Icon(Icons.chevron_right),
              tooltip: l10n.walkMapNext,
              onPressed: next == null ? null : () => onChanged(next),
            ),
        ],
      ),
    );
  }
}
