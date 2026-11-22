import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/event/entity/modak_event.dart';
import '../../theme/modak_theme.dart';

/// 다가오는 불 한 줄(내 모닥 · 모닥 상세) — 왼쪽 불씨 점으로 "타고 있음"을 보이고, 꺼진 불은
/// 점 없이 흐리게 그린다(design.md §5).
class UpcomingEventTile extends StatelessWidget {
  const UpcomingEventTile({
    required this.event,
    required this.onTap,
    this.groupName,
    super.key,
  });

  final ModakEvent event;
  final VoidCallback onTap;

  /// 여러 모닥의 불을 모아 보일 때(내 모닥) 어느 모닥인지.
  final String? groupName;

  /// "11월 23일 (토) 오후 7:00".
  static String whenLabel(DateTime startsAt) =>
      DateFormat('M월 d일 (E) a h:mm', 'ko').format(startsAt.toLocal());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final canceled = event.isCanceled;
    final muted = canceled ? scheme.onSurfaceVariant : null;
    final people = event.capacity == null
        ? '${event.attendeeCount}명'
        : '${event.attendeeCount}/${event.capacity}명';
    final details = [
      ?groupName,
      whenLabel(event.startsAt),
      event.place,
      if (canceled) '불이 꺼졌어요' else people,
    ];
    return AppListTile(
      leading: SizedBox.square(
        dimension: ModakSize.emberDot,
        child: canceled
            ? null
            : DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.tertiary,
                  shape: BoxShape.circle,
                ),
              ),
      ),
      title: Text(
        event.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: muted == null ? null : TextStyle(color: muted),
      ),
      subtitle: Text(
        details.join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: onTap,
    );
  }
}
