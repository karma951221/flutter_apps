import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/diary/entity/diary_entry.dart';
import '../../../domain/diary/entity/entry_filter.dart';
import '../../../domain/diary/entity/story.dart';
import '../../../domain/diary/view/diary_folders.dart';
import '../../../domain/diary/view/diary_view_mode.dart';
import '../../../domain/diary/view/diary_view_preferences.dart';
import '../page/filtered_entries_page.dart';
import '../page/story_page.dart';
import '../widget/story_avatar.dart';
import 'month_entries_page.dart';

/// 일기 폴더 보기: 달 · 스토리 · 장소 · 태그로 묶은 폴더 목록. 누르면 그 폴더의 기록.
class DiaryFolderView extends StatefulWidget {
  const DiaryFolderView({
    required this.entries,
    required this.stories,
    super.key,
  });

  final List<DiaryEntry> entries;
  final Map<String, Story> stories;

  @override
  State<DiaryFolderView> createState() => _DiaryFolderViewState();
}

class _DiaryFolderViewState extends State<DiaryFolderView> {
  DiaryViewPreferences? get _prefs => getIt.isRegistered<DiaryViewPreferences>()
      ? getIt<DiaryViewPreferences>()
      : null;

  late DiaryFolderGroup _group = _prefs?.folderGroup ?? DiaryFolderGroup.month;

  void _setGroup(DiaryFolderGroup g) {
    setState(() => _group = g);
    unawaited(_prefs?.setFolderGroup(g));
  }

  String _groupLabel(AppLocalizations l10n, DiaryFolderGroup g) => switch (g) {
    DiaryFolderGroup.month => l10n.walkDiaryFolderByMonth,
    DiaryFolderGroup.story => l10n.walkDiaryFolderByStory,
    DiaryFolderGroup.place => l10n.walkDiaryFolderByPlace,
    DiaryFolderGroup.tag => l10n.walkDiaryFolderByTag,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final folders = DiaryFolders.group(widget.entries, _group);
    final lastFormat = DateFormat.yMMMd(l10n.localeName);
    final monthFormat = DateFormat.MMMM(l10n.localeName);

    String title(DiaryFolder f) => switch (_group) {
      DiaryFolderGroup.month => monthFormat.format(f.month!),
      DiaryFolderGroup.story => switch (widget.stories[f.key]) {
        final story? => storyDisplayTitle(l10n, story),
        null => f.key,
      },
      DiaryFolderGroup.place => f.key,
      DiaryFolderGroup.tag => '#${f.key}',
    };

    IconData icon() => switch (_group) {
      DiaryFolderGroup.month => Icons.folder_outlined,
      DiaryFolderGroup.story => Icons.auto_stories_outlined,
      DiaryFolderGroup.place => Icons.place_outlined,
      DiaryFolderGroup.tag => Icons.tag,
    };

    void open(DiaryFolder f) => unawaited(switch (_group) {
      DiaryFolderGroup.month => openMonthEntries(context, f.month!),
      DiaryFolderGroup.story => openStoryPage(context, f.key),
      DiaryFolderGroup.place => openFilteredEntries(
        context,
        EntryFilter.place(f.key),
      ),
      DiaryFolderGroup.tag => openFilteredEntries(
        context,
        EntryFilter.tag(f.key),
      ),
    });

    Widget tile(DiaryFolder f) => AppListTile(
      key: Key('diary-folder-${f.key}'),
      leading: Icon(icon()),
      title: Text(title(f), maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        l10n.walkDiaryFolderSubtitle(f.count, lastFormat.format(f.last)),
      ),
      onTap: () => open(f),
    );

    final children = <Widget>[];
    if (_group == DiaryFolderGroup.month) {
      int? year;
      for (final f in folders) {
        if (f.month!.year != year) {
          year = f.month!.year;
          children.add(AppSectionHeader(l10n.walkDiaryFolderYear(year)));
        }
        children.add(tile(f));
      }
    } else {
      children.addAll(folders.map(tile));
    }

    return ListView(
      key: const Key('diary-folders'),
      padding: const EdgeInsets.only(bottom: AppSpacing.xl * 2),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final g in DiaryFolderGroup.values)
                ChoiceChip(
                  key: Key('diary-folder-group-${g.name}'),
                  label: Text(_groupLabel(l10n, g)),
                  selected: g == _group,
                  onSelected: (_) => _setGroup(g),
                ),
            ],
          ),
        ),
        if (folders.isEmpty)
          AppFootnote(l10n.walkDiaryFolderEmpty)
        else
          ...children,
      ],
    );
  }
}
