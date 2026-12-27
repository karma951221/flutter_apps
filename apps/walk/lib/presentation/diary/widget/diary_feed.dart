import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';

import '../../../domain/diary/entity/diary_entry.dart';
import '../../../domain/diary/entity/story.dart';
import '../page/entry_detail_page.dart';
import '../page/story_page.dart';
import 'entry_action_sheet.dart';
import 'feed_view.dart';

/// 일기 탭 피드와 같은 동작(카드 → 상세, 스토리 이동, 길게 눌러 고치기 · 옮기기 · 장소 · 휴지통)을 가진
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
    onOpen: (entry) => unawaited(openEntryDetail(context, entry.id)),
    onOpenStory: (story) => unawaited(openStoryPage(context, story.id)),
    onAction: (entry, action) =>
        unawaited(runEntryAction(context, entry, action)),
  );
}
