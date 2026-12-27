import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/diary/entity/diary_entry.dart';
import '../../../domain/diary/entity/story.dart';
import 'entry_action_sheet.dart';
import 'entry_head.dart';
import 'entry_media_view.dart';

/// 피드(스펙 2026-11-15 §F5, 일반 피드식): 기록마다 카드. 머리([EntryHead])는 날짜 · 시각 + 장소 ·
/// 스토리 이름(누르면 [onOpenStory]), 미디어는 4:5 칸에서 좌우로 넘기고(`1/n`) 영상은 썸네일 + ▶ 로만
/// 둔다. 긴 글은 [FeedView.foldedLines] 줄로 접어 "더 보기"로 펼친다. 카드 어디를 눌러도 [onOpen](상세).
/// 해시태그 · 수정 버튼은 상세에만 두고, 카드를 길게 누르면 동작 시트([pickEntryAction])다.
/// [header] 는 첫 칸으로 함께 스크롤한다.
class FeedView extends StatelessWidget {
  const FeedView({
    required this.entries,
    required this.now,
    required this.stories,
    required this.onOpen,
    this.onOpenStory,
    this.onAction,
    this.header,
    super.key,
  });

  /// 접힌 본문의 줄 수.
  static const foldedLines = 3;

  /// 최신순.
  final List<DiaryEntry> entries;
  final DateTime now;

  /// 스토리 id → 스토리. 없는 스토리면 머리에 스토리 이름을 두지 않는다.
  final Map<String, Story> stories;

  /// 카드를 눌렀다.
  final ValueChanged<DiaryEntry> onOpen;

  /// 머리의 스토리 이름을 눌렀다. null 이면 누를 수 없다.
  final ValueChanged<Story>? onOpenStory;

  /// 길게 눌러 동작을 골랐다. null 이면 시트를 두지 않는다.
  final void Function(DiaryEntry entry, EntryAction action)? onAction;

  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final header = this.header;
    final offset = header == null ? 0 : 1;
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      itemCount: entries.length + offset,
      itemBuilder: (context, i) {
        if (header != null && i == 0) return header;
        final entry = entries[i - offset];
        final story = stories[entry.storyId];
        final onOpenStory = this.onOpenStory;
        final onAction = this.onAction;
        return _FeedCard(
          key: ValueKey(entry.id),
          entry: entry,
          now: now,
          story: story,
          onOpen: () => onOpen(entry),
          onStory: story == null || onOpenStory == null
              ? null
              : () => onOpenStory(story),
          onAction: onAction == null ? null : (a) => onAction(entry, a),
        );
      },
    );
  }
}

class _FeedCard extends StatelessWidget {
  const _FeedCard({
    required this.entry,
    required this.now,
    required this.story,
    required this.onOpen,
    required this.onStory,
    required this.onAction,
    super.key,
  });

  final DiaryEntry entry;
  final DateTime now;
  final Story? story;
  final VoidCallback onOpen;
  final VoidCallback? onStory;
  final ValueChanged<EntryAction>? onAction;

  @override
  Widget build(BuildContext context) {
    final media = entry.media;
    final onAction = this.onAction;
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        onLongPressHint: onAction == null
            ? null
            : l10n.walkDiaryEntryActionsHint,
        child: InkWell(
          onTap: onOpen,
          onLongPress: onAction == null
              ? null
              : () => _openActions(context, onAction),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EntryHead(entry: entry, now: now, story: story, onStory: onStory),
              if (media.isNotEmpty)
                AspectRatio(
                  aspectRatio: MediaPager.feedAspect,
                  child: MediaPager(media: media),
                ),
              if (entry.body.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: _FoldedBody(text: entry.body),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openActions(
    BuildContext context,
    ValueChanged<EntryAction> onAction,
  ) async {
    final action = await pickEntryAction(context, entry, now);
    if (action != null) onAction(action);
  }
}

/// [FeedView.foldedLines] 줄을 넘는 본문은 접고 "더 보기"로 펼친다.
class _FoldedBody extends StatefulWidget {
  const _FoldedBody({required this.text});

  final String text;

  @override
  State<_FoldedBody> createState() => _FoldedBodyState();
}

class _FoldedBodyState extends State<_FoldedBody> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge;
    if (_expanded) return Text(widget.text, style: style);
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: FeedView.foldedLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();
        if (!overflows) return Text(widget.text, style: style);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.text,
              style: style,
              maxLines: FeedView.foldedLines,
              overflow: TextOverflow.ellipsis,
            ),
            AppButton.text(
              label: AppLocalizations.of(context).walkDiaryShowMore,
              onPressed: () => setState(() => _expanded = true),
            ),
          ],
        );
      },
    );
  }
}
