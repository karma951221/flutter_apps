import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/diary/view/diary_view_mode.dart';

/// 일기 탭 맨 위 보기 전환 — 피드 · 달력 · 폴더.
class DiaryViewSwitch extends StatelessWidget {
  const DiaryViewSwitch({
    required this.mode,
    required this.onChanged,
    super.key,
  });

  final DiaryViewMode mode;
  final ValueChanged<DiaryViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<DiaryViewMode>(
          key: const Key('diary-view-switch'),
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: DiaryViewMode.feed,
              icon: const Icon(Icons.view_agenda_outlined),
              label: Text(l10n.walkDiaryViewFeed),
            ),
            ButtonSegment(
              value: DiaryViewMode.calendar,
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(l10n.walkDiaryViewCalendar),
            ),
            ButtonSegment(
              value: DiaryViewMode.folders,
              icon: const Icon(Icons.folder_outlined),
              label: Text(l10n.walkDiaryViewFolders),
            ),
          ],
          selected: {mode},
          onSelectionChanged: (s) => onChanged(s.single),
        ),
      ),
    );
  }
}
