import 'dart:math' as math;

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../domain/diary/entity/diary_entry.dart';
import '../../../domain/diary/entity/spot.dart';
import '../../../domain/location/entity/day_track.dart';
import '../../../domain/location/entity/map_style.dart';
import '../../../domain/location/entity/timeline_item.dart';
import '../../../domain/location/entity/timeline_stop.dart';
import 'entry_pin.dart';
import 'route_arrows.dart';
import 'route_lines.dart';
import 'route_palette.dart';
import 'stop_marker.dart';

/// 한 기간의 동선 지도 — 이동선 · 머문 곳 · 일기 핀.
///
/// 하루 · 스토리: 처음에서 끝으로 색이 바뀌는 선([RouteLines], 자세히 구간은 굵게)에 진행 방향 화살표,
/// 머문 곳은 순번 마커([StopMarkerLayer]). [faint] 면(한 달) 한 색의 옅은 선을 겹쳐 그려 자주 다닌 길이
/// 진해지고, 자주 간 곳([spots])을 원으로 찍는다.
///
/// [focus] 는 강조할 이동의 시작 시각이다(타임라인의 이동 행). 값이 정해지면 그 이동만 진하게 그리고
/// 카메라를 맞춘다. 지도 빈 곳을 누르거나 기간이 바뀌면 null 로 푼다.
///
/// 이동선의 좌표 · 선 목록은 [track] 인스턴스가 바뀔 때만 다시 만든다 — 한 달 · 긴 스토리는 점이 많고,
/// 시트를 끌거나 칩 상태가 바뀌는 다시 그리기마다 만들면 버벅인다.
///
/// [fitKey] 가 바뀌고(다른 기간) 그릴 좌표가 생기면 카메라를 그 좌표들에 맞춘다. 같은 기간을
/// 다시 읽으면(복귀 · 새로고침) 새 좌표가 화면(시트 위) 밖으로 나갈 때만 다시 맞춘다 — 그 기간에
/// 사용자가 지도를 직접 옮겼거나 [TrackMapState.moveTo] 로 한 점에 갔으면 그대로 둔다.
class TrackMap extends StatefulWidget {
  const TrackMap({
    required this.track,
    required this.spots,
    required this.entries,
    required this.fitKey,
    required this.onOpenEntry,
    this.timeline = const [],
    this.stops = const [],
    this.names = const {},
    this.focus,
    this.showDate = false,
    this.faint = false,
    this.bottomInset = 0,
    this.topInset = 0,
    this.initialCamera,
    this.style = MapStyle.fallback,
    this.diarySpots = const [],
    this.onOpenSpot,
    super.key,
  });

  /// 비어 있으면 선 없이 지도만.
  final DayTrack track;

  /// 시간순 머문 곳 · 이동. 화살표와 강조에 쓴다.
  final List<TimelineItem> timeline;

  /// 번호 마커로 찍을 자리.
  final List<TimelineStop> stops;

  /// `gridKey` → 머문 곳 이름.
  final Map<String, String> names;

  /// 강조할 이동의 시작 시각. 이 위젯이 풀기도 한다.
  final ValueNotifier<DateTime?>? focus;

  /// 여러 날에 걸친 보기(스토리)면 마커의 시각에 날짜를 붙인다.
  final bool showDate;

  /// 원으로 찍을 곳(한 달의 자주 간 곳).
  final List<LatLng> spots;

  /// 핀으로 찍을 일기(좌표 있는 것).
  final List<DiaryEntry> entries;

  /// 이 기간의 일기 장소 묶음 — 묶인 기록은 장소마다 핀 하나(스펙 2026-12-17).
  final List<SpotSummary> diarySpots;

  /// 장소 핀을 눌렀을 때. null 이면 장소 핀도 미리보기를 띄운다.
  final ValueChanged<String>? onOpenSpot;
  final Object fitKey;
  final ValueChanged<DiaryEntry> onOpenEntry;
  final bool faint;

  /// 지도 아래쪽을 덮는 시트 높이. 카메라 맞춤을 그만큼 위로 올린다.
  final double bottomInset;

  /// 지도 위쪽을 덮는 컨트롤(기간 알약) 높이. 카메라 맞춤을 그만큼 아래로 내린다.
  final double topInset;

  /// 바탕 타일 모양.
  final MapStyle style;

  /// 처음 카메라. 주면 좌표에 맞추지 않고 그 자리에서 연다(전체화면 ↔ 지도 탭 사이 카메라 유지).
  final MapCameraSpot? initialCamera;

  @override
  State<TrackMap> createState() => TrackMapState();
}

/// 지도 카메라의 가운데와 줌.
typedef MapCameraSpot = ({LatLng center, double zoom});

class TrackMapState extends State<TrackMap> {
  /// 좌표가 없을 때 보이는 곳(서울시청)과 줌.
  static const _fallbackCenter = LatLng(37.5665, 126.9780);
  static const _fallbackZoom = 11.0;
  static const _placeZoom = 16.0;

  /// 선 굵기 · 원 크기. 시각 토큰이 아니라 이 지도의 모양이다.
  static const _faintStroke = 3.0;
  static const _faintAlpha = 0.3;
  static const _spotRadius = 7.0;
  static const _spotRing = 2.0;

  /// 위성: 사진이 테마와 상관없이 어둡다 — 밝은 지붕 위를 위해 얇은 어두운 테두리.
  static const _satelliteBorder = 1.5;
  static const _satelliteBorderAlpha = 0.6;

  final _controller = MapController();

  /// OSM 타일. getIt 에서 받아 테스트가 stub 으로 바꾼다. TileLayer 가 dispose 할 때까지 같은 것을
  /// 쓴다 — build 마다 새로 받으면 바뀐 provider 는 dispose 되지 않는다.
  late final TileProvider _tileProvider = getIt<TileProvider>();

  Object? _fitted;

  /// 미리보기를 띄운 핀 묶음의 기록 id. 지도 빈 곳을 누르거나 기간이 바뀌면 닫는다.
  String? _selectedPin;

  /// 이름 · 시각 카드를 띄운 번호 마커의 자리 시각([TimelineStop.at]).
  DateTime? _selectedStop;

  /// 마지막 맞춤 뒤 사용자가 지도를 옮겼다(손 · [moveTo]). 그러면 같은 기간에 점이 늘어도 따라가지 않는다.
  bool _userMoved = false;

  /// 아래 메모를 만든 이동선. 같은 인스턴스면 다시 쓴다.
  DayTrack? _memoTrack;
  List<TimelineItem>? _memoTimeline;
  List<LatLng> _memoCoordinates = const [];
  RouteLines? _memoRoute;

  /// 마지막으로 만든 선 · 화살표와 그것을 정한 값들.
  Object? _linesKey;
  List<Polyline> _memoLines = const [];
  Object? _arrowsKey;
  List<ArrowPath> _memoArrows = const [];

  void _memoize() {
    final track = widget.track;
    if (!identical(widget.timeline, _memoTimeline)) {
      _memoTimeline = widget.timeline;
      _arrowsKey = null;
    }
    if (identical(track, _memoTrack)) return;
    _memoTrack = track;
    _linesKey = null;
    _arrowsKey = null;
    _memoCoordinates = List.unmodifiable([
      for (final s in track.segments)
        for (final p in s.points) LatLng(p.lat, p.lng),
    ]);
    _memoRoute = null;
  }

  RouteLines get _route {
    _memoize();
    return _memoRoute ??= RouteLines(widget.track);
  }

  /// 강조할 이동. 다시 읽어 사라졌으면 null.
  TimelineMove? get _focusedMove {
    final at = widget.focus?.value;
    if (at == null) return null;
    return widget.timeline
        .whereType<TimelineMove>()
        .where((m) => m.start.isAtSameMomentAs(at))
        .firstOrNull;
  }

  List<Polyline> _lines(ColorScheme scheme, TimelineMove? focus) {
    _memoize();
    final key = (
      widget.faint,
      widget.style,
      focus?.start,
      focus?.end,
      widget.faint ? scheme : null,
    );
    if (key == _linesKey) return _memoLines;
    _linesKey = key;
    if (!widget.faint) {
      return _memoLines = _route.build(
        RoutePalette.of(widget.style),
        focus: focus,
      );
    }
    final satellite = widget.style == MapStyle.satellite;
    return _memoLines = [
      for (final s in widget.track.segments)
        if (s.points.length > 1)
          Polyline(
            points: [for (final p in s.points) LatLng(p.lat, p.lng)],
            strokeWidth: _faintStroke,
            color: _faintColor(scheme).withValues(alpha: _faintAlpha),
            borderStrokeWidth: satellite ? _satelliteBorder : 0,
            borderColor: scheme.shadow.withValues(alpha: _satelliteBorderAlpha),
            strokeCap: StrokeCap.round,
            strokeJoin: StrokeJoin.round,
          ),
    ];
  }

  /// 화살표를 그릴 길 — 이동들(강조 중이면 그것만). 머문 곳 안의 잔떨림에는 그리지 않는다.
  List<ArrowPath> _arrows(TimelineMove? focus) {
    _memoize();
    final key = (focus?.start, focus?.end);
    if (key == _arrowsKey) return _memoArrows;
    _arrowsKey = key;
    return _memoArrows = [
      for (final m
          in focus == null
              ? widget.timeline.whereType<TimelineMove>()
              : [focus])
        for (final path in m.paths)
          (
            points: [for (final p in path) LatLng(p.lat, p.lng)],
            progress: [for (final p in path) _route.progressAt(p.recordedAt)],
          ),
    ];
  }

  /// 이동선의 모든 좌표.
  List<LatLng> get _trackCoordinates {
    _memoize();
    return _memoCoordinates;
  }

  @override
  void initState() {
    super.initState();
    if (_coordinates().isNotEmpty || widget.initialCamera != null) {
      _fitted = widget.fitKey;
    }
    // 이어받은 카메라는 사용자가 옮겨 둔 자리다 — 점이 늘어도 따라가지 않는다.
    if (widget.initialCamera != null) _userMoved = true;
    widget.focus?.addListener(_onFocus);
  }

  /// 강조가 바뀌면 다시 그리고, 새로 정해졌으면 그 이동에 카메라를 맞춘다.
  void _onFocus() {
    if (!mounted) return;
    setState(() {
      _selectedPin = null;
      _selectedStop = null;
    });
    final move = _focusedMove;
    if (move == null) return;
    _fit([
      for (final path in move.paths)
        for (final p in path) LatLng(p.lat, p.lng),
    ]);
    // 점이 늘어도 전체로 다시 맞추지 않는다.
    _userMoved = true;
  }

  /// 지금 카메라.
  MapCameraSpot get camera =>
      (center: _controller.camera.center, zoom: _controller.camera.zoom);

  /// 카메라를 그 자리로 옮긴다(전체화면에서 돌아올 때).
  void jumpTo(MapCameraSpot spot) {
    _userMoved = true;
    _controller.move(spot.center, spot.zoom);
  }

  @override
  void didUpdateWidget(TrackMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focus != oldWidget.focus) {
      oldWidget.focus?.removeListener(_onFocus);
      widget.focus?.addListener(_onFocus);
    }
    if (widget.fitKey != oldWidget.fitKey) {
      _selectedPin = null;
      _selectedStop = null;
      // 빌드 중에 알리면 타임라인이 빌드 중 setState 를 한다.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.focus?.value = null;
      });
    }
    final coordinates = _coordinates();
    if (coordinates.isEmpty) return;
    if (widget.fitKey != _fitted) {
      _fitted = widget.fitKey;
      // 빌드 중에 카메라를 옮기지 않는다.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fit(coordinates);
      });
      return;
    }
    if (_userMoved || !_sourcesChanged(oldWidget)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_userMoved && !_allVisible(coordinates)) {
        _fit(coordinates);
      }
    });
  }

  bool _sourcesChanged(TrackMap old) =>
      !identical(old.track, widget.track) ||
      !identical(old.entries, widget.entries);

  /// 모든 좌표가 위 컨트롤 · 아래 시트에 가리지 않은 화면 안에 있나.
  bool _allVisible(List<LatLng> coordinates) {
    final camera = _controller.camera;
    final size = camera.nonRotatedSize;
    final bottom = size.height - widget.bottomInset;
    return coordinates.every((p) {
      final o = camera.latLngToScreenOffset(p);
      return o.dx >= 0 &&
          o.dx <= size.width &&
          o.dy >= widget.topInset &&
          o.dy <= bottom;
    });
  }

  @override
  void dispose() {
    widget.focus?.removeListener(_onFocus);
    _controller.dispose();
    super.dispose();
  }

  /// 지도를 한 점으로 옮긴다(타임라인 · 자주 간 곳 행).
  void moveTo(double lat, double lng) {
    _userMoved = true;
    _controller.move(
      LatLng(lat, lng),
      math.max(_controller.camera.zoom, _placeZoom),
    );
  }

  List<LatLng> _coordinates() => [
    ..._trackCoordinates,
    ...widget.spots,
    for (final s in widget.stops) LatLng(s.lat, s.lng),
    ..._pinPoints(),
  ];

  /// 일기 핀 자리.
  List<LatLng> _pinPoints() => [
    for (final e in widget.entries)
      if (e.location case final l? when l.hasCoordinates)
        LatLng(l.lat!, l.lng!),
  ];

  EdgeInsets get _fitPadding => const EdgeInsets.all(AppSpacing.xl).copyWith(
    top: AppSpacing.xl + widget.topInset,
    bottom: AppSpacing.xl + widget.bottomInset,
  );

  void _fit(List<LatLng> coordinates) {
    _userMoved = false;
    if (_isSinglePlace(coordinates)) {
      _controller.move(coordinates.first, _placeZoom);
    } else {
      _controller.fitCamera(
        CameraFit.coordinates(coordinates: coordinates, padding: _fitPadding),
      );
    }
  }

  /// 단순 · 기본 · 어둡게는 OSM 기본 타일 하나 — 차이는 [_tileBuilderOf] 의 색 필터뿐이라 바꿔도
  /// 타일을 다시 받지 않는다.
  static const _osmUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  /// 지형: OpenTopoMap(자원봉사 서버, 최대 줌 17).
  static const _terrainUrl = 'https://{s}.tile.opentopomap.org/{z}/{x}/{y}.png';
  static const _terrainSubdomains = ['a', 'b', 'c'];

  /// 위성: Esri World Imagery. 서울은 줌 18까지 선명하다. 주소의 순서가 z/y/x 다.
  static const _satelliteUrl =
      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';

  static String _urlOf(MapStyle style) => switch (style) {
    MapStyle.simple || MapStyle.standard || MapStyle.dark => _osmUrl,
    MapStyle.terrain => _terrainUrl,
    MapStyle.satellite => _satelliteUrl,
  };

  /// 타일 서버가 가진 가장 큰 줌. 더 들어가면 이 줌 타일을 키워 그린다(빈 타일 대신).
  static int _maxNativeZoomOf(MapStyle style) => switch (style) {
    MapStyle.terrain => 17,
    MapStyle.satellite => 18,
    MapStyle.simple || MapStyle.standard || MapStyle.dark => 19,
  };

  /// 단순: 채도를 30% 로 줄이고 흰색과 35% 섞는다. 지도 위 동선 색이 바탕보다 진해 보이게.
  static final _simpleFilter = ColorFilter.matrix(_mutedMatrix(0.3, 0.35));

  /// 채도 [s](0 = 회색) 로 줄인 뒤 흰색과 [white] 만큼 섞는 색 행렬.
  static List<double> _mutedMatrix(double s, double white) {
    const lr = 0.2126, lg = 0.7152, lb = 0.0722;
    final k = 1 - white;
    final offset = 255 * white;
    List<double> row(double r, double g, double b) => [
      k * r,
      k * g,
      k * b,
      0,
      offset,
    ];
    return [
      ...row(lr * (1 - s) + s, lg * (1 - s), lb * (1 - s)),
      ...row(lr * (1 - s), lg * (1 - s) + s, lb * (1 - s)),
      ...row(lr * (1 - s), lg * (1 - s), lb * (1 - s) + s),
      0,
      0,
      0,
      1,
      0,
    ];
  }

  /// 어둡게: 회색으로 바꾼 뒤 밝기를 뒤집고(×0.8) 조금 띄운다. flutter_map 의 반전 + 색상 회전은
  /// 큰길이 갈색으로 남아 탁했다.
  static const _darkFilter = ColorFilter.matrix(<double>[
    -0.8 * 0.2126, -0.8 * 0.7152, -0.8 * 0.0722, 0, 0.8 * 255 + 12, //
    -0.8 * 0.2126, -0.8 * 0.7152, -0.8 * 0.0722, 0, 0.8 * 255 + 12, //
    -0.8 * 0.2126, -0.8 * 0.7152, -0.8 * 0.0722, 0, 0.8 * 255 + 12, //
    0, 0, 0, 1, 0,
  ]);

  static Widget _darkTileBuilder(
    BuildContext context,
    Widget tile,
    TileImage image,
  ) => ColorFiltered(colorFilter: _darkFilter, child: tile);

  static Widget _simpleTileBuilder(
    BuildContext context,
    Widget tile,
    TileImage image,
  ) => ColorFiltered(colorFilter: _simpleFilter, child: tile);

  /// 단순 · 어둡게만 필터를 씌운다.
  static TileBuilder? _tileBuilderOf(MapStyle style) => switch (style) {
    MapStyle.simple => _simpleTileBuilder,
    MapStyle.dark => _darkTileBuilder,
    MapStyle.standard || MapStyle.terrain || MapStyle.satellite => null,
  };

  static bool _isSinglePlace(List<LatLng> c) => c.every((p) => p == c.first);

  /// 한 달의 동선 · 자주 간 곳 색. 위성이면 테마 색 중 밝은 쪽(밝은 테마는 inversePrimary, 어두운 테마는 primary).
  Color _faintColor(ColorScheme scheme) {
    if (widget.style != MapStyle.satellite) return scheme.primary;
    final a = scheme.primary, b = scheme.inversePrimary;
    return a.computeLuminance() >= b.computeLuminance() ? a : b;
  }

  void _clearSelection() {
    if (_selectedPin != null || _selectedStop != null) {
      setState(() {
        _selectedPin = null;
        _selectedStop = null;
      });
    }
    widget.focus?.value = null;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = RoutePalette.of(widget.style);
    final focus = _focusedMove;
    final coordinates = _coordinates();
    final single = coordinates.isNotEmpty && _isSinglePlace(coordinates);
    final initial = widget.initialCamera;
    final pins = _pinPoints();
    return FlutterMap(
      mapController: _controller,
      options: MapOptions(
        initialCenter:
            initial?.center ?? coordinates.firstOrNull ?? _fallbackCenter,
        initialZoom:
            initial?.zoom ?? (coordinates.isEmpty ? _fallbackZoom : _placeZoom),
        initialCameraFit: initial != null || coordinates.isEmpty || single
            ? null
            : CameraFit.coordinates(
                coordinates: coordinates,
                padding: _fitPadding,
              ),
        onTap: (_, _) => _clearSelection(),
        onPositionChanged: (_, hasGesture) {
          if (hasGesture) _userMoved = true;
        },
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        // key 를 바꾸지 않는다 — 새 TileLayer 가 되면 옛것이 _tileProvider 를 dispose 한다.
        // URL 이 바뀌면 TileLayer 가 스스로 타일을 다시 읽는다.
        TileLayer(
          urlTemplate: _urlOf(widget.style),
          subdomains: widget.style == MapStyle.terrain
              ? _terrainSubdomains
              : const [],
          maxNativeZoom: _maxNativeZoomOf(widget.style),
          userAgentPackageName: 'com.karma.walk',
          tileProvider: _tileProvider,
          tileBuilder: _tileBuilderOf(widget.style),
        ),
        PolylineLayer(polylines: _lines(scheme, focus)),
        if (widget.faint)
          CircleLayer(
            circles: [
              for (final spot in widget.spots)
                CircleMarker(
                  point: spot,
                  radius: _spotRadius,
                  color: _faintColor(scheme),
                  borderColor: scheme.surface,
                  borderStrokeWidth: _spotRing,
                ),
            ],
          )
        else ...[
          RouteArrowLayer(paths: _arrows(focus), palette: palette),
          StopMarkerLayer(
            stops: widget.stops,
            palette: palette,
            names: widget.names,
            pins: pins,
            selected: _selectedStop,
            highlighted: focus == null
                ? null
                : {?focus.from?.number, ?focus.to?.number},
            onSelect: (at) => setState(() {
              _selectedStop = at;
              _selectedPin = null;
            }),
          ),
        ],
        EntryPinLayer(
          entries: widget.entries,
          spots: widget.diarySpots,
          onOpenSpot: widget.onOpenSpot,
          selected: _selectedPin,
          onSelect: (id) => setState(() {
            _selectedPin = id;
            _selectedStop = null;
          }),
          onOpen: widget.onOpenEntry,
        ),
        if (_selectedStop != null)
          StopPopupLayer(
            stops: widget.stops,
            names: widget.names,
            pins: pins,
            selected: _selectedStop,
            showDate: widget.showDate,
          ),
      ],
    );
  }
}
