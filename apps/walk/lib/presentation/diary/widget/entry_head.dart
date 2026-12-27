import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/diary/entity/diary_entry.dart';
import '../../../domain/diary/entity/story.dart';
import '../format/diary_format.dart';
import 'story_avatar.dart';

/// 카드 머리 · 동작 시트 제목의 '오늘 · 오후 3:00'.
String entryWhen(BuildContext context, DiaryEntry entry, DateTime now) {
  final l10n = AppLocalizations.of(context);
  final at = entry.occurredAt;
  return '${DiaryFormat.dayHeader(l10n, at, now)} · ${DiaryFormat.time(context, at)}';
}

/// 카드 머리: 날짜 · 시각, 아래 장소 · 스토리 이름('일상'이 아닐 때, 누르면 [onStory]). 피드 카드 · 상세가 함께 쓴다.
class EntryHead extends StatelessWidget {
  const EntryHead({
    required this.entry,
    required this.now,
    required this.story,
    required this.onStory,
    super.key,
  });

  final DiaryEntry entry;
  final DateTime now;
  final Story? story;
  final VoidCallback? onStory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final story = this.story;
    final storyTitle = story == null || story.id == Story.dailyId
        ? null
        : storyDisplayTitle(l10n, story);
    final place = entry.location?.placeName;
    final when = entryWhen(context, entry, now);
    final small = theme.textTheme.labelSmall;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            when,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
          if ((place != null && place.isNotEmpty) || storyTitle != null)
            Row(
              children: [
                if (place != null && place.isNotEmpty)
                  Flexible(
                    child: Text(
                      place,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: small?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                if (place != null && place.isNotEmpty && storyTitle != null)
                  const SizedBox(width: AppSpacing.sm),
                if (storyTitle != null)
                  Flexible(
                    child: InkWell(
                      onTap: onStory,
                      child: Text(
                        storyTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: small?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
