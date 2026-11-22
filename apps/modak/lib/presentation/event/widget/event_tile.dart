import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/event/entity/modak_event.dart';
import '../../common/date_label.dart';

/// 불 지피기 한 줄(design.md §5) — 다가오는 불은 왼쪽에 불씨 색(`accent` = `tertiary`) 점,
/// 꺼진 불은 점 없이 흐리게 "꺼진 불". 모닥 상세 · 내 모닥이 같이 쓴다.
class EventTile extends StatelessWidget {
  const EventTile({
    required this.event,
    required this.onTap,
    this.now,
    super.key,
  });

  final ModakEvent event;
  final VoidCallback onTap;

  /// "다가오는" 판정 기준. 없으면 지금.
  final DateTime? now;

  static const canceledLabel = '꺼진 불';
  static const attendingLabel = '참여 중';

  /// 시작 전이고 꺼지지 않은 불.
  bool get isBurning =>
      !event.isCanceled && !event.hasStarted(now ?? DateTime.now());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dim = event.isCanceled;
    final count = event.capacity == null
        ? '${event.attendeeCount}명'
        : '${event.attendeeCount}/${event.capacity}명';
    final parts = [
      if (dim) canceledLabel,
      DateLabel.dateTime(event.startsAt),
      event.place,
      count,
    ];
    return AppListTile(
      onTap: onTap,
      leading: SizedBox.square(
        dimension: AppSpacing.lg,
        child: Center(
          child: isBurning
              ? DecoratedBox(
                  key: const Key('event-tile-ember'),
                  decoration: BoxDecoration(
                    color: scheme.tertiary,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox.square(dimension: AppSpacing.sm),
                )
              : null,
        ),
      ),
      title: Text(
        event.title,
        style: dim ? TextStyle(color: scheme.onSurfaceVariant) : null,
      ),
      subtitle: Text(
        parts.join(' · '),
        style: dim
            ? theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              )
            : null,
      ),
      trailing: event.attendingByMe && !dim
          ? Text(
              attendingLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.primary,
              ),
            )
          : null,
    );
  }
}
