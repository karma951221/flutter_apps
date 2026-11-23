import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/location/entity/stay.dart';
import '../../../domain/location/entity/timeline_item.dart';
import 'timeline_format.dart';

/// 지도 아래에서 끌어올리는 시트의 틀 — 손잡이 · 제목 · 행들. 부모 `Stack` 을 채운다.
///
/// 시트 바깥(위쪽 지도)은 터치를 지도에 그대로 넘긴다.
class MapSheet extends StatelessWidget {
  const MapSheet({
    required this.title,
    required this.children,
    required this.emptyMessage,
    this.controller,
    super.key,
  });

  static const minSize = 0.12;
  static const initialSize = 0.3;
  static const maxSize = 0.8;

  final String title;
  final List<Widget> children;
  final String emptyMessage;

  /// 시트 높이를 코드로 바꿀 때.
  final DraggableScrollableController? controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DraggableScrollableSheet(
      controller: controller,
      minChildSize: minSize,
      initialChildSize: initialSize,
      maxChildSize: maxSize,
      snap: true,
      builder: (context, controller) => Material(
        color: theme.colorScheme.surfaceContainerLow,
        elevation: 3,
        shape: appSheetShape,
        clipBehavior: Clip.antiAlias,
        child: ListTileTheme.merge(
          // 모달 시트(AppSheetScaffold)와 같은 좌우 여백 — 행 글자가 제목과 나란하다.
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xs,
          ),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            children: [
              const AppSheetHandle(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Text(title, style: theme.textTheme.titleLarge),
              ),
              if (children.isEmpty)
                AppFootnote(
                  emptyMessage,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xs,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                )
              else
                ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// 하루 · 스토리 보기의 시간순 머문 곳과 그 사이 이동.
///
/// 머문 곳 행을 누르면 [onTapStay] — 지도가 그 점으로 간다. 이동 행을 누르면 [focus] 에 그 이동의 시작
/// 시각을 넣어 지도가 그 구간만 강조하고(다시 누르면 null), 지도가 보이게 시트를 처음 높이로 내린다.
/// 기록이 끊긴 사이는 누를 수 없는 "기록 없음" 행이다.
class TimelineSheet extends StatefulWidget {
  const TimelineSheet({
    required this.items,
    required this.names,
    required this.focus,
    required this.onTapStay,
    this.live = false,
    this.openEnd,
    this.showDate = false,
    super.key,
  });

  final List<TimelineItem> items;

  /// `gridKey` → 이름.
  final Map<String, String> names;

  /// 강조한 이동의 시작 시각.
  final ValueNotifier<DateTime?> focus;
  final ValueChanged<Stay> onTapStay;

  /// 기록 중이라 마지막 줄이 지금까지다.
  final bool live;

  /// 아직 이어지는 머문 곳의 끝 시각 — "지금"으로 보인다.
  final DateTime? openEnd;

  /// 여러 날에 걸친 보기(스토리)면 시각 앞에 날짜를 붙인다.
  final bool showDate;

  @override
  State<TimelineSheet> createState() => _TimelineSheetState();
}

class _TimelineSheetState extends State<TimelineSheet> {
  final _sheet = DraggableScrollableController();

  @override
  void dispose() {
    _sheet.dispose();
    super.dispose();
  }

  void _toggle(TimelineMove move) {
    final focus = widget.focus;
    if (focus.value?.isAtSameMomentAs(move.start) ?? false) {
      focus.value = null;
      return;
    }
    focus.value = move.start;
    if (!_sheet.isAttached || _sheet.size <= MapSheet.initialSize) return;
    if (AppMotion.enabled(context)) {
      unawaited(
        _sheet.animateTo(
          MapSheet.initialSize,
          duration: AppMotion.medium,
          curve: AppMotion.standard,
        ),
      );
    } else {
      _sheet.jumpTo(MapSheet.initialSize);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<DateTime?>(
      valueListenable: widget.focus,
      builder: (context, focused, _) => MapSheet(
        title: l10n.walkMapTimelineTitle,
        emptyMessage: l10n.walkMapTimelineEmpty,
        controller: _sheet,
        children: [
          for (final (i, item) in widget.items.indexed)
            switch (item) {
              TimelineStay(:final visit) => _StayRow(
                visit: visit,
                name: visitName(widget.names, visit),
                ongoing:
                    widget.openEnd?.isAtSameMomentAs(visit.stay.end) ?? false,
                showDate: widget.showDate,
                onTap: () => widget.onTapStay(visit.stay),
              ),
              TimelineMove() => _MoveRow(
                move: item,
                title: moveTitle(
                  l10n,
                  item,
                  widget.names,
                  ongoing: widget.live && i == widget.items.length - 1,
                ),
                focused: focused?.isAtSameMomentAs(item.start) ?? false,
                showDate: widget.showDate,
                onTap: () => _toggle(item),
              ),
              TimelineGap(:final start, :final end) => _GapRow(
                start: start,
                end: end,
                showDate: widget.showDate,
              ),
            },
        ],
      ),
    );
  }
}

/// 행 앞 자리 폭 — 번호 · 아이콘이 나란하게. 시각 토큰이 아니라 이 목록의 모양이다.
const _leadingWidth = 32.0;

class _StayRow extends StatelessWidget {
  const _StayRow({
    required this.visit,
    required this.name,
    required this.ongoing,
    required this.showDate,
    required this.onTap,
  });

  final TimelineVisit visit;
  final String? name;
  final bool ongoing;
  final bool showDate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final stay = visit.stay;
    return AppListTile(
      key: ValueKey('timeline-stay-${visit.number}'),
      leading: SizedBox(
        width: _leadingWidth,
        child: Center(
          widthFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer,
              borderRadius: AppRadius.smAll,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs / 2,
              ),
              child: Text(
                '${visit.number}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
      title: Text(name ?? l10n.walkMapUnnamedPlace),
      subtitle: Text(
        l10n.walkMapStayDetail(
          formatTimeRange(
            l10n,
            stay.start,
            stay.end,
            showDate: showDate,
            ongoing: ongoing,
          ),
          formatStayDuration(l10n, stay.duration),
        ),
      ),
      onTap: onTap,
    );
  }
}

class _MoveRow extends StatelessWidget {
  const _MoveRow({
    required this.move,
    required this.title,
    required this.focused,
    required this.showDate,
    required this.onTap,
  });

  final TimelineMove move;
  final String title;

  /// 지도에서 강조 중.
  final bool focused;
  final bool showDate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final minutes = move.end.difference(move.start);
    return Semantics(
      selected: focused,
      child: Material(
        color: focused ? scheme.primaryContainer : scheme.surfaceContainerLow,
        child: AppListTile(
          key: ValueKey('timeline-move-${move.start.millisecondsSinceEpoch}'),
          leading: SizedBox(
            width: _leadingWidth,
            child: Icon(
              Icons.arrow_downward,
              color: focused ? scheme.primary : scheme.onSurfaceVariant,
            ),
          ),
          title: Text(title),
          subtitle: Text(
            l10n.walkMapMoveDetail(
              formatTimeRange(l10n, move.start, move.end, showDate: showDate),
              formatRouteDistance(l10n, move.meters),
              formatStayDuration(
                l10n,
                // 1분이 안 되는 이동도 0분으로 보이지 않게.
                minutes.inMinutes == 0 ? const Duration(minutes: 1) : minutes,
              ),
            ),
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}

class _GapRow extends StatelessWidget {
  const _GapRow({
    required this.start,
    required this.end,
    required this.showDate,
  });

  final DateTime start;
  final DateTime end;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return AppListTile(
      key: ValueKey('timeline-gap-${start.millisecondsSinceEpoch}'),
      leading: SizedBox(
        width: _leadingWidth,
        child: Icon(Icons.more_vert, color: muted),
      ),
      title: Text(l10n.walkMapGap, style: TextStyle(color: muted)),
      subtitle: Text(
        formatTimeRange(l10n, start, end, showDate: showDate),
        style: TextStyle(color: muted),
      ),
    );
  }
}
