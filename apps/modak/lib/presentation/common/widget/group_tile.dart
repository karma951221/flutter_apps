import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/group/entity/group.dart';
import '../../theme/modak_theme.dart';

/// 모닥 목록 한 줄(내 모닥 · 찾기) — 대표사진 · 이름 · 관심사 · 동네 · 인원.
/// 꺼진 모닥은 "꺼진 모닥" 표시를 붙인다.
class GroupTile extends StatelessWidget {
  const GroupTile({required this.group, required this.onTap, super.key});

  static const closedLabel = '꺼진 모닥';

  final Group group;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return AppListTile(
      leading: GroupThumb(group: group),
      title: Text(group.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${group.interestLabel} · ${group.region} · '
        '${group.memberCount}/${group.memberLimit}명',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: group.isClosed ? Text(closedLabel, style: muted) : null,
      onTap: onTap,
    );
  }
}

/// 모닥 대표사진. 없으면 관심사 첫 글자를 `surfaceVariant` 위에 그린다(design.md §5).
class GroupThumb extends StatelessWidget {
  const GroupThumb({
    required this.group,
    this.size = ModakSize.groupThumb,
    super.key,
  });

  final Group group;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label = group.interestLabel.trim();
    final initial = Center(
      child: Text(
        label.isEmpty ? '' : String.fromCharCode(label.runes.first),
        style: theme.textTheme.titleMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
    final url = group.coverUrl;
    return ClipRRect(
      borderRadius: AppRadius.smAll,
      child: SizedBox.square(
        dimension: size,
        child: ColoredBox(
          color: scheme.surfaceContainerHighest,
          child: url == null
              ? initial
              : Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => initial,
                ),
        ),
      ),
    );
  }
}
