import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/record/entity/direction.dart';
import '../../../../domain/gift/record/entity/record_entry.dart';
import '../../common/format.dart';

/// 기록 한 줄. 준 것과 받은 것은 아이콘과 글로 가른다 — 더하고 빼는 색(빨강 · 초록)은 쓰지 않는다.
class RecordTile extends StatelessWidget {
  const RecordTile({
    required this.entry,
    required this.onTap,
    this.showPerson = true,
    super.key,
  });

  final RecordEntry entry;
  final VoidCallback onTap;
  final bool showPerson;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final record = entry.record;
    final given = record.direction == Direction.given;
    return AppListTile(
      leading: Icon(
        given ? Icons.north_east : Icons.south_west,
        semanticLabel: record.direction.label(l10n),
      ),
      title: Text(
        showPerson
            ? '${entry.person.name} · ${entry.label(l10n)}'
            : entry.label(l10n),
      ),
      subtitle: Text(
        [
          record.direction.label(l10n),
          // 이름이 비면 제목이 곧 유형이라 되풀이하지 않는다.
          if (record.title != null) entry.type.label(l10n),
          ?record.reason,
          formatDate(l10n, record.occurredOn),
        ].join(' · '),
      ),
      trailing: switch (record.amount) {
        final amount? => Text(
          formatWon(l10n, amount),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        null => null,
      },
      onTap: onTap,
    );
  }
}
