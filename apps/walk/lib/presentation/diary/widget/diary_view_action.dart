import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/diary/view/diary_view_mode.dart';

/// 기록 탭 앱바의 일기 보기 버튼 — 아이콘이 지금 보기를 말하고, 누르면 피드 · 달력 · 폴더를 고른다.
class DiaryViewAction extends StatelessWidget {
  const DiaryViewAction({
    required this.mode,
    required this.onChanged,
    super.key,
  });

  final DiaryViewMode mode;
  final ValueChanged<DiaryViewMode> onChanged;

  static IconData _iconOf(DiaryViewMode mode) => switch (mode) {
    DiaryViewMode.feed => Icons.view_agenda_outlined,
    DiaryViewMode.calendar => Icons.calendar_month_outlined,
    DiaryViewMode.folders => Icons.folder_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String labelOf(DiaryViewMode mode) => switch (mode) {
      DiaryViewMode.feed => l10n.walkDiaryViewFeed,
      DiaryViewMode.calendar => l10n.walkDiaryViewCalendar,
      DiaryViewMode.folders => l10n.walkDiaryViewFolders,
    };
    return AppOverflowMenu<DiaryViewMode>(
      tooltip: l10n.walkDiaryViewTooltip,
      icon: _iconOf(mode),
      selected: mode,
      onSelected: onChanged,
      items: [
        for (final m in DiaryViewMode.values)
          AppOverflowMenuItem(value: m, label: labelOf(m), icon: _iconOf(m)),
      ],
    );
  }
}
