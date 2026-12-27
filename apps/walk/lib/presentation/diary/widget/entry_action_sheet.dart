import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/diary/entity/diary_entry.dart';
import '../../common/row_actions_sheet.dart';
import '../page/entry_actions.dart';
import '../page/spot_actions.dart';
import 'entry_head.dart';

/// 기록 하나에 하는 일. [place] 는 좌표 있는 기록에만 보인다(장소 정리, 스펙 2026-12-17).
enum EntryAction { edit, move, place, trash }

/// 기록의 동작 시트 — 제목은 날짜 · 시각, 휴지통은 error 색. 고르지 않으면 null.
/// 피드 카드 길게 누르기 · 상세의 ⋮ 가 함께 쓴다.
Future<EntryAction?> pickEntryAction(
  BuildContext context,
  DiaryEntry entry,
  DateTime now,
) {
  final l10n = AppLocalizations.of(context);
  return showRowActions<EntryAction>(
    context,
    title: entryWhen(context, entry, now),
    actions: [
      RowAction(
        key: const Key('entry-action-edit'),
        value: EntryAction.edit,
        label: l10n.walkDiaryEntryEdit,
        icon: Icons.edit_outlined,
      ),
      RowAction(
        key: const Key('entry-action-move'),
        value: EntryAction.move,
        label: l10n.walkDiaryEntryMove,
        icon: Icons.drive_file_move_outline,
      ),
      if (entry.location?.hasCoordinates ?? false)
        RowAction(
          key: const Key('entry-action-place'),
          value: EntryAction.place,
          label: l10n.walkDiaryEntryPlace,
          icon: Icons.place_outlined,
        ),
      RowAction(
        key: const Key('entry-action-trash'),
        value: EntryAction.trash,
        label: l10n.walkDiaryEntryTrash,
        icon: Icons.delete_outline,
        isDestructive: true,
      ),
    ],
  );
}

/// 고른 동작을 한다.
Future<void> runEntryAction(
  BuildContext context,
  DiaryEntry entry,
  EntryAction action,
) => switch (action) {
  EntryAction.edit => editEntry(context, entry),
  EntryAction.move => moveEntry(context, entry),
  EntryAction.place => organizeEntryPlace(context, entry),
  EntryAction.trash => trashEntry(context, entry),
};
