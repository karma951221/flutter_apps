import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/diary/entity/diary_entry.dart';
import '../../../domain/diary/entity/spot.dart';
import '../../../domain/diary/repository/diary_repository.dart';
import '../../diary/format/diary_format.dart';
import '../../diary/page/spot_actions.dart';
import '../../diary/viewer/story_viewer_page.dart';

/// 지도의 장소 핀 · 기록 많은 곳 행을 눌렀을 때 — 장소 이름(이름 바꾸기), 기록 수 · 기간(전체 기간),
/// 자세한 주소, 그 장소의 기록 목록(누르면 뷰어). 이름을 바꾸거나 기록이 바뀌면 바로 다시 그린다.
Future<void> showSpotSheet(BuildContext context, {required String spotId}) =>
    showAppSheet<void>(
      context: context,
      builder: (_) => SpotSheet(
        spot: getIt<DiaryRepository>().watchSpot(spotId),
        entries: getIt<DiaryRepository>().watchSpotEntries(spotId),
        now: getIt<Clock>().now(),
      ),
    );

class SpotSheet extends StatelessWidget {
  const SpotSheet({
    required this.spot,
    required this.entries,
    required this.now,
    super.key,
  });

  final Stream<Spot?> spot;

  /// 최신순.
  final Stream<List<DiaryEntry>> entries;
  final DateTime now;

  void _open(
    BuildContext context,
    String title,
    List<DiaryEntry> all,
    DiaryEntry entry,
  ) {
    // 뷰어는 오래된 것부터 넘긴다.
    final ids = [for (final e in all.reversed) e.id];
    unawaited(
      openStoryViewer(
        context,
        ViewerSource.entries(ids, title),
        entryId: entry.id,
        autoAdvance: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<Spot?>(
      stream: spot,
      builder: (context, spotSnap) => StreamBuilder<List<DiaryEntry>>(
        stream: entries,
        builder: (context, entriesSnap) {
          final current = spotSnap.data;
          final list = entriesSnap.data;
          final title = current == null
              ? ''
              : DiaryFormat.spotName(l10n, current);
          final address = list
              ?.map((e) => e.location?.addressDetail)
              .nonNulls
              .firstOrNull;
          return AppSheetScaffold.draggable(
            title: title,
            initialSize: 0.5,
            description: list == null || list.isEmpty
                ? null
                : l10n.walkMapSpotSummary(
                    list.length,
                    DiaryFormat.dateRange(
                      l10n,
                      list.last.occurredAt,
                      list.first.occurredAt,
                      now,
                    ),
                  ),
            titleTrailing: current == null
                ? null
                : IconButton(
                    key: const Key('spot-sheet-rename'),
                    tooltip: l10n.walkDiarySpotRename,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => unawaited(renameSpot(context, current)),
                  ),
            children: [
              if (list == null || (current == null && !spotSnap.hasData))
                // 목록 안이라 높이를 정해 둔다 — AppLoading 은 받은 자리를 채운다.
                const SizedBox(
                  height: AppSpacing.xl * 3,
                  child: AppLoading(delayed: true),
                )
              else ...[
                if (address != null)
                  AppFootnote(l10n.walkDiarySpotAddress(address)),
                if (list.isEmpty)
                  AppPlaceholder(
                    icon: Icons.place_outlined,
                    message: l10n.walkMapSpotEntriesEmpty,
                  ),
                for (final e in list)
                  AppListTile(
                    key: ValueKey('spot-sheet-entry-${e.id}'),
                    leading: Icon(
                      e.media.isEmpty
                          ? Icons.edit_note_outlined
                          : Icons.photo_outlined,
                    ),
                    title: Text(
                      e.body.trim().isEmpty
                          ? DiaryFormat.dayHeader(l10n, e.occurredAt, now)
                          : e.body.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${DiaryFormat.dayHeader(l10n, e.occurredAt, now)} · '
                      '${DiaryFormat.time(context, e.occurredAt)}',
                    ),
                    onTap: () => _open(context, title, list, e),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
