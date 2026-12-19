import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/diary/entity/diary_entry.dart';
import '../../../domain/diary/entity/entry_filter.dart';
import '../../../domain/diary/entity/story.dart';
import '../page/entry_actions.dart';
import '../page/filtered_entries_page.dart';
import '../page/spot_actions.dart';
import '../page/story_page.dart';
import '../viewer/story_viewer_page.dart';
import 'feed_view.dart';
import 'story_avatar.dart';

/// 일기 탭 피드와 같은 동작(카드 → 한 기록 뷰어, 스토리 · 태그 이동, 길게 눌러 고치기 · 옮기기 · 장소 · 휴지통)을 가진
/// [FeedView]. 일기 탭 · 달력 보기 · 달 폴더 화면이 함께 쓴다.
class DiaryFeed extends StatelessWidget {
  const DiaryFeed({
    required this.entries,
    required this.stories,
    this.header,
    super.key,
  });

  final List<DiaryEntry> entries;

  /// id → 스토리(열린 것 · 지난 것 모두).
  final Map<String, Story> stories;
  final Widget? header;

  @override
  Widget build(BuildContext context) => FeedView(
    entries: entries,
    now: getIt<Clock>().now(),
    stories: stories,
    header: header,
    onOpen: (entry) => _open(context, entry),
    onOpenStory: (story) => unawaited(openStoryPage(context, story.id)),
    onTag: (tag) =>
        unawaited(openFilteredEntries(context, EntryFilter.tag(tag))),
    onAction: (entry, action) => unawaited(_act(context, entry, action)),
  );

  /// 그 기록만 전체 화면 뷰어로(손으로 넘기기). 머리 제목은 그 기록의 스토리 이름('일상' 포함).
  void _open(BuildContext context, DiaryEntry entry) {
    final story = stories[entry.storyId];
    final title = story == null
        ? ''
        : storyDisplayTitle(AppLocalizations.of(context), story);
    unawaited(
      openStoryViewer(
        context,
        ViewerSource.entries([entry.id], title),
        entryId: entry.id,
        // 한 기록만 보는 뷰어 — 저절로 넘기지 않고 진행 막대도 두지 않는다(R-F3).
        autoAdvance: false,
      ),
    );
  }

  Future<void> _act(
    BuildContext context,
    DiaryEntry entry,
    FeedEntryAction action,
  ) async {
    switch (action) {
      case FeedEntryAction.edit:
        await editEntry(context, entry);
      case FeedEntryAction.move:
        await moveEntry(context, entry);
      case FeedEntryAction.place:
        await organizeEntryPlace(context, entry);
      case FeedEntryAction.trash:
        await trashEntry(context, entry);
    }
  }
}
