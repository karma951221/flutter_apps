import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/diary/entity/diary_entry.dart';
import '../../../domain/diary/entity/spot.dart';
import '../../../domain/location/geo/geo_math.dart';
import '../format/diary_format.dart';

/// 장소 정리 시트에서 고른 것 — 옮길 장소 id, null 이면 따로 두기.
typedef EntryPlaceChoice = ({String? spotId});

/// 기록의 장소 정리(스펙 2026-12-17) — 자세한 주소, 가까운 장소 후보(거리순), 따로 두기.
/// 고르면 그것을, 닫으면 null 을 돌려준다. 좌표 있는 기록만 연다.
class EntryPlaceSheet extends StatelessWidget {
  const EntryPlaceSheet({required this.entry, required this.spots, super.key});

  final DiaryEntry entry;

  /// 모든 장소. 시트가 거리로 거른다.
  final List<Spot> spots;

  /// 이 거리 안의 장소만 후보로 보인다(지금 묶인 장소는 늘 보인다).
  static const candidateRadiusM = 1000.0;

  /// 후보 최대 개수.
  static const maxCandidates = 8;

  static Future<EntryPlaceChoice?> show(
    BuildContext context, {
    required DiaryEntry entry,
    required List<Spot> spots,
  }) => showAppSheet<EntryPlaceChoice>(
    context: context,
    builder: (_) => EntryPlaceSheet(entry: entry, spots: spots),
  );

  /// [entry] 에서 가까운 순의 후보와 거리(미터). 지금 묶인 장소는 멀어도 넣는다.
  static List<({Spot spot, double meters})> candidates(
    DiaryEntry entry,
    List<Spot> spots,
  ) {
    final lat = entry.location?.lat;
    final lng = entry.location?.lng;
    if (lat == null || lng == null) return const [];
    final current = entry.location?.spotId;
    final all = [
      for (final s in spots)
        (spot: s, meters: haversineMeters(lat, lng, s.lat, s.lng)),
    ]..sort((a, b) => a.meters.compareTo(b.meters));
    return [
      for (final (i, c) in all.indexed)
        if (c.spot.id == current ||
            (c.meters <= candidateRadiusM && i < maxCandidates))
          c,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final address = entry.location?.addressDetail;
    final current = entry.location?.spotId;
    final options = candidates(entry, spots);
    return AppSheetScaffold.draggable(
      title: l10n.walkDiaryEntryPlace,
      description: l10n.walkDiarySpotSheetDescription,
      initialSize: 0.5,
      children: [
        if (address != null) AppFootnote(l10n.walkDiarySpotAddress(address)),
        if (options.isEmpty) AppFootnote(l10n.walkDiarySpotNoneNearby),
        for (final o in options)
          AppSelectTile(
            key: ValueKey('entry-place-spot-${o.spot.id}'),
            leading: const Icon(Icons.place_outlined),
            title: Text(DiaryFormat.spotName(l10n, o.spot)),
            subtitle: Text(l10n.walkDiarySpotDistance(o.meters.round())),
            selected: o.spot.id == current,
            onTap: () => Navigator.of(context).pop((spotId: o.spot.id)),
          ),
        AppSelectTile(
          key: const Key('entry-place-detach'),
          leading: const Icon(Icons.location_off_outlined),
          title: Text(l10n.walkDiarySpotDetach),
          subtitle: Text(l10n.walkDiarySpotDetachDescription),
          selected: current == null,
          onTap: () => Navigator.of(context).pop((spotId: null)),
        ),
      ],
    );
  }
}
