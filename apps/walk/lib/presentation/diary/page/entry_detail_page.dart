import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/diary/entity/diary_entry.dart';
import '../../../domain/diary/entity/entry_filter.dart';
import '../../../domain/diary/entity/story.dart';
import '../../../domain/diary/repository/diary_repository.dart';
import '../viewer/story_viewer_page.dart';
import '../widget/entry_action_sheet.dart';
import '../widget/entry_head.dart';
import '../widget/entry_media_view.dart';
import '../widget/entry_meta.dart';
import '../widget/story_avatar.dart';
import 'diary_route.dart';
import 'filtered_entries_page.dart';
import 'story_page.dart';

/// 기록 하나의 상세를 연다(일기 잠금 아래).
Future<void> openEntryDetail(BuildContext context, String entryId) =>
    pushDiaryRoute<void>(
      context,
      page: (_) => EntryDetailPage(entryId: entryId),
    );

/// 기록 하나 — 사진 · 글 전체 · 해시태그. 피드 카드에서 뺀 수정 버튼 · 해시태그가 여기 있다.
/// 사진을 누르면 전체 화면 뷰어. 기록이 바뀌면 따라 바뀌고, 사라지면(휴지통) 닫힌다.
class EntryDetailPage extends StatefulWidget {
  const EntryDetailPage({required this.entryId, super.key});

  final String entryId;

  @override
  State<EntryDetailPage> createState() => _EntryDetailPageState();
}

class _EntryDetailPageState extends State<EntryDetailPage> {
  StreamSubscription<List<DiaryEntry>>? _entries;
  StreamSubscription<List<Story>>? _storyChanges;
  DiaryEntry? _entry;
  List<Story> _stories = const [];
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    final repo = getIt<DiaryRepository>();
    _entries = repo
        .watchEntries(const EntryFilter.all())
        .listen(_onEntries, onError: (Object _) => _fail());
    _storyChanges = repo.watchStories().listen(
      (stories) => setState(() => _stories = stories),
      // 스토리 이름만 빠진다.
      onError: (Object _) {},
    );
  }

  @override
  void dispose() {
    unawaited(_entries?.cancel());
    unawaited(_storyChanges?.cancel());
    super.dispose();
  }

  void _onEntries(List<DiaryEntry> all) {
    final entry = all.where((e) => e.id == widget.entryId).firstOrNull;
    if (entry != null) {
      setState(() => _entry = entry);
      return;
    }
    // 위에 뷰어 · 고치기가 얹혀 있을 수 있어 이 화면만 걷는다.
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    if (route.isCurrent) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).removeRoute(route);
    }
  }

  void _fail() => setState(() => _failed = true);

  Story? get _story =>
      _stories.where((s) => s.id == _entry?.storyId).firstOrNull;

  void _openViewer(DiaryEntry entry) {
    final story = _story;
    unawaited(
      openStoryViewer(
        context,
        ViewerSource.entries(
          [entry.id],
          story == null
              ? ''
              : storyDisplayTitle(AppLocalizations.of(context), story),
        ),
        entryId: entry.id,
        // 한 기록만 보는 뷰어 — 저절로 넘기지 않고 진행 막대도 두지 않는다(R-F3).
        autoAdvance: false,
      ),
    );
  }

  Future<void> _openActions(DiaryEntry entry) async {
    final action = await pickEntryAction(context, entry, getIt<Clock>().now());
    if (action != null && mounted) {
      await runEntryAction(context, entry, action);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entry = _entry;
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (entry != null) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: l10n.walkDiaryEntryEdit,
              onPressed: () =>
                  unawaited(runEntryAction(context, entry, EntryAction.edit)),
            ),
            IconButton(
              icon: const Icon(Icons.more_vert),
              tooltip: l10n.commonMoreActions,
              onPressed: () => unawaited(_openActions(entry)),
            ),
          ],
        ],
      ),
      body: _failed
          ? AppPlaceholder(
              icon: Icons.error_outline,
              message: l10n.walkDiaryLoadError,
            )
          : entry == null
          ? const AppLoading(delayed: true)
          : _body(entry),
    );
  }

  Widget _body(DiaryEntry entry) {
    final story = _story;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: [
        EntryHead(
          entry: entry,
          now: getIt<Clock>().now(),
          story: story,
          onStory: story == null
              ? null
              : () => unawaited(openStoryPage(context, story.id)),
        ),
        if (entry.media.isNotEmpty)
          InkWell(
            onTap: () => _openViewer(entry),
            child: AspectRatio(
              aspectRatio: MediaPager.feedAspect,
              child: MediaPager(media: entry.media),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              if (entry.body.isNotEmpty)
                Text(entry.body, style: Theme.of(context).textTheme.bodyLarge),
              if (entry.tags.isNotEmpty)
                EntryTags(
                  tags: entry.tags,
                  onTap: (tag) => unawaited(
                    openFilteredEntries(context, EntryFilter.tag(tag)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
