import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:l10n/l10n.dart';
import 'package:latlong2/latlong.dart';

import '../../../domain/diary/entity/diary_entry.dart';
import '../../../domain/diary/entity/spot.dart';
import '../../diary/format/diary_format.dart';
import '../../diary/widget/entry_media_view.dart';

/// 화면에서 [radius] 픽셀 안에 드는 것끼리 묶는다(탐욕적 — 앞에서부터 첫 묶음의 대표와 비교).
/// 묶음의 첫 원소가 대표다. 순서는 들어온 순서를 따른다.
List<List<T>> clusterByDistance<T>(
  List<T> items,
  Offset Function(T item) project, {
  required double radius,
}) {
  final clusters = <({Offset at, List<T> items})>[];
  for (final item in items) {
    final at = project(item);
    final near = clusters
        .where((c) => (c.at - at).distance <= radius)
        .firstOrNull;
    if (near == null) {
      clusters.add((at: at, items: [item]));
    } else {
      near.items.add(item);
    }
  }
  return [for (final c in clusters) c.items];
}

/// 장소 묶음 하나 또는 묶음 없는 기록 하나 — 화면 거리로 묶기 전의 단위.
class _PinGroup {
  _PinGroup(this.at, this.entries, {this.spot});

  final LatLng at;
  final List<DiaryEntry> entries;
  final SpotSummary? spot;
}

/// 지도 위 일기 핀. `FlutterMap` 의 자식이어야 한다 — 지금 카메라로 같은 자리 핀을 묶는다.
///
/// 장소 묶음(스펙 2026-12-17): [spots] 에 든 장소의 기록은 장소 가운데의 핀 하나로 모이고(기록 많은 곳),
/// 기록 수가 많을수록 핀이 크고 진하다. 화면에서 겹치는 핀(낮은 줌의 가까운 장소들 · 묶음 없는 기록)은
/// 예전처럼 화면 거리로 한 번 더 묶는다.
///
/// 장소 하나뿐인 핀을 누르면 [onOpenSpot] 에 장소 id 를 넘긴다([onOpenSpot] 이 없으면 미리보기). 그 밖의
/// 핀은 사진 없이 개수(하나면 작은 점)만 보인다. 누르면 [onSelect] 에 묶음 대표(이른 기록) id 를
/// 넘기고, [selected] 인 묶음 위에 정사각 사진 미리보기 띠를 띄운다. 띠의 칸을 누르면 [onOpen] 에
/// 그 기록을 넘긴다. 열린 핀을 다시 누르면 [onSelect] 에 null 을 넘긴다(닫기).
///
/// 줌이 바뀌어 묶음이 달라져도 [selected] 기록이 든 묶음에 미리보기가 붙는다.
class EntryPinLayer extends StatelessWidget {
  const EntryPinLayer({
    required this.entries,
    required this.onOpen,
    this.spots = const [],
    this.onOpenSpot,
    this.selected,
    this.onSelect,
    super.key,
  });

  /// 좌표가 있는 기록들.
  final List<DiaryEntry> entries;
  final ValueChanged<DiaryEntry> onOpen;

  /// 이 기간의 장소 묶음(기록 수). 비어 있으면 기록마다 핀이다.
  final List<SpotSummary> spots;
  final ValueChanged<String>? onOpenSpot;

  /// 미리보기를 띄운 묶음의 기록 id(대표가 아니어도 된다).
  final String? selected;
  final ValueChanged<String?>? onSelect;

  /// 핀이 받는 탭 영역. 시각 토큰이 아니라 이 위젯의 크기다.
  static const pinSize = 40.0;

  /// 미리보기 칸 한 변 · 한 번에 보이는 칸 수. 넘치면 띠가 옆으로 스크롤된다.
  static const previewSize = 64.0;
  static const _previewVisible = 4;

  /// 장소 묶음 단위로 모은다 — 기록 많은 장소가 앞(대표). 같은 수면 이른 기록이 앞.
  List<_PinGroup> _groups() {
    final byId = {for (final s in spots) s.spot.id: s};
    final sorted = [
      for (final e in entries)
        if (e.location?.hasCoordinates ?? false) e,
    ]..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    final spotGroups = <String, _PinGroup>{};
    final singles = <_PinGroup>[];
    for (final e in sorted) {
      final summary = byId[e.location?.spotId];
      if (summary == null) {
        singles.add(_PinGroup(_latLng(e), [e]));
        continue;
      }
      (spotGroups[summary.spot.id] ??= _PinGroup(
        LatLng(summary.spot.lat, summary.spot.lng),
        [],
        spot: summary,
      )).entries.add(e);
    }
    final groups = [...spotGroups.values, ...singles]
      ..sort((a, b) {
        final byCount = b.entries.length.compareTo(a.entries.length);
        if (byCount != 0) return byCount;
        return a.entries.first.occurredAt.compareTo(b.entries.first.occurredAt);
      });
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    final groups = _groups();
    final clusters = clusterByDistance(
      groups,
      (g) => camera.projectAtZoom(g.at),
      radius: pinSize,
    );
    final maxCount = groups.fold(
      1,
      (m, g) => g.spot == null ? m : math.max(m, g.entries.length),
    );
    List<DiaryEntry> entriesOf(List<_PinGroup> c) => [
      for (final g in c) ...g.entries,
    ];
    final open = selected == null
        ? null
        : clusters
              .where((c) => entriesOf(c).any((e) => e.id == selected))
              .firstOrNull;
    final openEntries = open == null ? null : entriesOf(open);
    final visible = math.min(openEntries?.length ?? 0, _previewVisible);
    const previewHeight = previewSize + AppSpacing.xs * 2 + pinSize / 2;
    // 핀이 지도 위쪽 끝에 붙어 있으면 띠가 지도 밖(머리 밑)으로 나간다 — 아래로 띄운다.
    final below =
        open != null &&
        camera.latLngToScreenOffset(open.first.at).dy < previewHeight;
    return MarkerLayer(
      markers: [
        for (final cluster in clusters)
          if (cluster case [
            _PinGroup(:final spot?, :final entries),
          ] when onOpenSpot != null)
            Marker(
              point: cluster.first.at,
              width: SpotPin.maxSize,
              height: SpotPin.maxSize,
              child: SpotPin(
                summary: spot,
                count: entries.length,
                intensity: SpotPin.intensityOf(entries.length, maxCount),
                onTap: () => onOpenSpot?.call(spot.spot.id),
              ),
            )
          else
            Marker(
              point: cluster.first.at,
              width: pinSize,
              height: pinSize,
              child: EntryPin(
                entry: cluster.first.entries.first,
                count: entriesOf(cluster).length,
                selected: identical(cluster, open),
                onTap: () => onSelect?.call(
                  identical(cluster, open)
                      ? null
                      : cluster.first.entries.first.id,
                ),
              ),
            ),
        // 핀보다 뒤에 두어 위에 그린다. 핀 위쪽(자리가 없으면 아래쪽)에 붙는다.
        if (open != null && openEntries != null)
          Marker(
            point: open.first.at,
            alignment: below ? Alignment.bottomCenter : Alignment.topCenter,
            width: visible * (previewSize + AppSpacing.xs) + AppSpacing.xs,
            height: previewHeight,
            child: Padding(
              padding: below
                  ? const EdgeInsets.only(top: pinSize / 2)
                  : const EdgeInsets.only(bottom: pinSize / 2),
              child: EntryPinPreview(entries: openEntries, onOpen: onOpen),
            ),
          ),
      ],
    );
  }

  static LatLng _latLng(DiaryEntry e) =>
      LatLng(e.location!.lat!, e.location!.lng!);
}

/// 장소 묶음 핀(기록 많은 곳) — 기록 수 배지. [intensity](0~1)가 클수록 크고 진하다.
class SpotPin extends StatelessWidget {
  const SpotPin({
    required this.summary,
    required this.count,
    required this.intensity,
    required this.onTap,
    super.key,
  });

  final SpotSummary summary;

  /// 이 기간에 지도에 그린 기록 수.
  final int count;
  final double intensity;
  final VoidCallback onTap;

  /// 배지 지름의 범위와 테두리. 시각 토큰이 아니라 이 위젯의 모양이다.
  static const minSize = 28.0;
  static const maxSize = 44.0;
  static const _ring = 2.0;

  /// 기록 수 → 0~1. 로그 눈금이라 한두 곳에 몰려도 나머지가 다 작아지지 않는다. 가장 많은 곳이 1.
  static double intensityOf(int count, int maxCount) {
    if (maxCount <= 1 || count <= 1) return 0;
    return (math.log(count) / math.log(maxCount)).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fill = Color.lerp(
      scheme.primaryContainer,
      scheme.primary,
      intensity,
    )!;
    final ink = intensity > 0.5 ? scheme.onPrimary : scheme.onPrimaryContainer;
    final size = minSize + (maxSize - minSize) * intensity;
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l10n.walkMapSpotPin(
        DiaryFormat.spotName(l10n, summary.spot),
        count,
      ),
      child: GestureDetector(
        key: ValueKey('map-spot-${summary.spot.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              shape: BoxShape.circle,
              border: Border.all(color: scheme.surface, width: _ring),
            ),
            child: SizedBox.square(
              dimension: size,
              // 개수는 라벨에 이미 있다 — 읽기 프로그램이 두 번 읽지 않게.
              child: ExcludeSemantics(
                child: Center(
                  child: Text(
                    '$count',
                    style: theme.textTheme.labelMedium?.copyWith(color: ink),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 핀 하나 — 사진 없이 개수 배지. [count] 가 1 이면 작은 점에 사진 · 글 아이콘.
class EntryPin extends StatelessWidget {
  const EntryPin({
    required this.entry,
    required this.count,
    required this.onTap,
    this.selected = false,
    super.key,
  });

  final DiaryEntry entry;
  final int count;
  final VoidCallback onTap;

  /// 미리보기가 열린 핀 — 색을 뒤집어 어느 핀의 것인지 보인다.
  final bool selected;

  /// 배지 · 점 크기와 테두리. 시각 토큰이 아니라 이 위젯의 모양이다.
  static const _badge = 28.0;
  static const _dot = 22.0;
  static const _dotIcon = 14.0;
  static const _ring = 2.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fill = selected ? scheme.onPrimary : scheme.primary;
    final ink = selected ? scheme.primary : scheme.onPrimary;
    final single = count == 1;
    final face = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? scheme.primary : scheme.surface,
          width: _ring,
        ),
      ),
      child: SizedBox.square(
        dimension: single ? _dot : _badge,
        child: Center(
          child: single
              ? Icon(
                  entry.media.isEmpty ? Icons.edit_note : Icons.photo,
                  size: _dotIcon,
                  color: ink,
                )
              : Text(
                  '$count',
                  style: theme.textTheme.labelMedium?.copyWith(color: ink),
                ),
        ),
      ),
    );
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).walkMapPinCount(count),
      child: GestureDetector(
        key: ValueKey('map-pin-${entry.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(child: face),
      ),
    );
  }
}

/// 핀 위 미리보기 띠 — 정사각 사진(글 기록은 글 첫 줄) 칸. 칸을 누르면 [onOpen].
class EntryPinPreview extends StatelessWidget {
  const EntryPinPreview({
    required this.entries,
    required this.onOpen,
    super.key,
  });

  final List<DiaryEntry> entries;
  final ValueChanged<DiaryEntry> onOpen;

  /// 지도 위에 뜬 띠의 그림자 높이. 시각 토큰이 아니라 이 위젯의 모양이다.
  static const _elevation = 3.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      elevation: _elevation,
      borderRadius: AppRadius.smAll,
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(AppSpacing.xs / 2),
        child: Row(
          children: [
            for (final e in entries)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xs / 2),
                child: _PreviewTile(entry: e, onTap: () => onOpen(e)),
              ),
          ],
        ),
      ),
    );
  }
}

class _PreviewTile extends StatelessWidget {
  const _PreviewTile({required this.entry, required this.onTap});

  final DiaryEntry entry;
  final VoidCallback onTap;

  /// 글 칸의 줄 수.
  static const _lines = 3;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final media = entry.media.firstOrNull;
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).walkMapPinPreviewOpen,
      child: GestureDetector(
        key: ValueKey('map-pin-preview-${entry.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClipRRect(
          borderRadius: AppRadius.smAll,
          child: SizedBox.square(
            dimension: EntryPinLayer.previewSize,
            child: media != null
                ? EntryMediaView(media: media)
                : ColoredBox(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      child: entry.body.trim().isEmpty
                          ? Icon(
                              Icons.edit_note,
                              color: theme.colorScheme.onSurfaceVariant,
                            )
                          : Text(
                              entry.body.trim(),
                              maxLines: _lines,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall,
                            ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
