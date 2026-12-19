import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/diary/entity/diary_entry.dart';
import '../../../domain/diary/entity/spot.dart';
import '../../../domain/diary/repository/diary_repository.dart';
import '../widget/entry_place_sheet.dart';
import '../widget/rename_spot_dialog.dart';

/// 장소 묶음 동작(스펙 2026-12-17) — 기록의 장소 정리 · 장소 이름 바꾸기. 피드 · 지도가 함께 쓴다.

/// 기록의 장소 정리 시트를 열어 고른 장소로 옮기거나 따로 둔다. 바꿨으면 true.
Future<bool> organizeEntryPlace(BuildContext context, DiaryEntry entry) async {
  final repo = getIt<DiaryRepository>();
  final l10n = AppLocalizations.of(context);
  final List<Spot> spots;
  try {
    spots = await repo.spots();
  } on Object {
    return false;
  }
  if (!context.mounted) return false;
  final choice = await EntryPlaceSheet.show(
    context,
    entry: entry,
    spots: spots,
  );
  if (choice == null ||
      choice.spotId == entry.location?.spotId ||
      !context.mounted) {
    return false;
  }
  final result = await repo.assignSpot(entry.id, choice.spotId);
  if (!context.mounted) return result is Ok;
  switch (result) {
    case Ok():
      AppSnackBar.show(
        context,
        message: l10n.walkDiarySpotMoved,
        type: AppSnackBarType.success,
      );
      return true;
    case Err():
      AppSnackBar.show(
        context,
        message: l10n.walkDiarySpotMoveFailed,
        type: AppSnackBarType.error,
      );
      return false;
  }
}

/// 장소 이름을 바꾼다 — 묶인 기록 모두의 보여 주는 이름이 바뀐다. 바꿨으면 true.
Future<bool> renameSpot(BuildContext context, Spot spot) async {
  final l10n = AppLocalizations.of(context);
  final name = await showRenameSpotDialog(context, current: spot.name ?? '');
  if (name == null || name == spot.name || !context.mounted) return false;
  final result = await getIt<DiaryRepository>().renameSpot(spot.id, name);
  if (!context.mounted) return result is Ok;
  switch (result) {
    case Ok():
      AppSnackBar.show(
        context,
        message: l10n.walkDiarySpotRenamed,
        type: AppSnackBarType.success,
      );
      return true;
    case Err():
      AppSnackBar.show(
        context,
        message: l10n.walkDiarySpotRenameFailed,
        type: AppSnackBarType.error,
      );
      return false;
  }
}
