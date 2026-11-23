import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:latlong2/latlong.dart';
import 'package:walk/domain/diary/entity/diary_entry.dart';
import 'package:walk/domain/diary/entity/entry_location.dart';
import 'package:walk/domain/location/entity/day_track.dart';
import 'package:walk/domain/location/entity/location_point.dart';
import 'package:walk/domain/location/entity/map_style.dart';
import 'package:walk/domain/location/entity/record_mode.dart';
import 'package:walk/domain/location/entity/timeline_item.dart';
import 'package:walk/domain/location/entity/timeline_stop.dart';
import 'package:walk/domain/location/entity/track_segment.dart';
import 'package:walk/domain/location/usecase/timeline_builder.dart';
import 'package:walk/domain/location/usecase/track_analyzer.dart';
import 'package:walk/presentation/map/widget/route_arrows.dart';
import 'package:walk/presentation/map/widget/route_lines.dart';
import 'package:walk/presentation/map/widget/route_palette.dart';
import 'package:walk/presentation/map/widget/stop_marker.dart';
import 'package:walk/presentation/map/widget/track_map.dart';

import '../../../support/stub_tile_provider.dart';

DayTrack _track(double lat) => DayTrack(
  segments: [
    TrackSegment(
      points: [
        for (var i = 0; i < 3; i++)
          LocationPoint(
            recordedAt: DateTime.utc(2026, 11, 8, 9, i),
            lat: lat + i * 0.001,
            lng: 127.0,
            mode: RecordMode.normal,
          ),
      ],
      mode: RecordMode.normal,
    ),
  ],
  stays: const [],
);

/// 사진 없는 글 기록.
DiaryEntry _entryAt(double lat) => DiaryEntry(
  id: 'e',
  storyId: 'daily',
  body: '본문',
  occurredAt: DateTime(2026, 11, 8, 12),
  createdAt: DateTime(2026, 11, 8, 12),
  updatedAt: DateTime(2026, 11, 8, 12),
  location: EntryLocation(lat: lat, lng: 127),
  media: const [],
  tags: const [],
);

void main() {
  setUp(() => getIt.registerFactory<TileProvider>(StubTileProvider.new));
  tearDown(() => getIt.reset());

  Future<void> pump(
    WidgetTester tester,
    DayTrack track, {
    double inset = 0,
    MapStyle style = MapStyle.simple,
    ThemeData? theme,
    bool faint = false,
    List<TimelineItem> timeline = const [],
    List<TimelineStop> stops = const [],
    Map<String, String> names = const {},
    ValueNotifier<DateTime?>? focus,
    List<DiaryEntry> entries = const [],
    Object fitKey = 'day',
  }) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TrackMap(
            track: track,
            // 지도 탭은 빌드마다 새 목록을 넘긴다.
            spots: [const LatLng(37.5, 127.0)],
            entries: entries,
            fitKey: fitKey,
            faint: faint,
            timeline: timeline,
            stops: stops,
            names: names,
            focus: focus,
            bottomInset: inset,
            style: style,
            onOpenEntry: (_) {},
          ),
        ),
      ),
    );
  }

  List<LatLng> drawnPoints(WidgetTester tester) => tester
      .widget<PolylineLayer>(find.byType(PolylineLayer))
      .polylines
      .first
      .points;

  testWidgets('같은 이동선으로 다시 그리면 선 좌표를 새로 만들지 않는다', (tester) async {
    final track = _track(37.5);
    await pump(tester, track);
    final first = drawnPoints(tester);

    // 시트 높이가 바뀌는 등 다른 이유로 다시 그린다.
    await pump(tester, track, inset: 100);

    expect(identical(drawnPoints(tester), first), isTrue);
  });

  testWidgets('이동선이 바뀌면 선 좌표를 다시 만든다', (tester) async {
    await pump(tester, _track(37.5));
    final first = drawnPoints(tester);

    await pump(tester, _track(37.6));

    expect(identical(drawnPoints(tester), first), isFalse);
    expect(drawnPoints(tester).first, const LatLng(37.6, 127.0));
  });

  group('같은 기간에 점이 늘면', () {
    MapCamera camera(WidgetTester tester) =>
        MapCamera.of(tester.element(find.byType(PolylineLayer)));

    bool onScreen(WidgetTester tester, LatLng p) {
      final o = camera(tester).latLngToScreenOffset(p);
      final size = camera(tester).nonRotatedSize;
      return o.dx >= 0 &&
          o.dy >= 0 &&
          o.dx <= size.width &&
          o.dy <= size.height;
    }

    testWidgets('새 점이 화면 밖이면 카메라를 다시 맞춘다', (tester) async {
      await pump(tester, _track(37.5));
      const far = LatLng(37.9, 127.0);
      expect(onScreen(tester, far), isFalse);

      await pump(tester, _track(37.9));
      await tester.pumpAndSettle();

      expect(onScreen(tester, far), isTrue);
    });

    testWidgets('새 점이 화면 안이면 카메라를 그대로 둔다', (tester) async {
      await pump(tester, _track(37.5));
      await tester.pumpAndSettle();
      final before = camera(tester).center;

      // 새로고침으로 같은 점의 새 이동선이 온다 — 모두 화면 안.
      await pump(tester, _track(37.5));
      await tester.pumpAndSettle();

      expect(camera(tester).center, before);
    });

    testWidgets('직접 지도를 옮긴 뒤에는 따라가지 않는다', (tester) async {
      await pump(tester, _track(37.5));
      await tester.drag(find.byType(FlutterMap), const Offset(0, 200));
      await tester.pumpAndSettle();
      final moved = camera(tester).center;

      await pump(tester, _track(37.9));
      await tester.pumpAndSettle();

      expect(camera(tester).center, moved);
    });
  });

  group('동선 색은 바탕 타일을 따른다', () {
    List<Polyline> lines(WidgetTester tester) =>
        tester.widget<PolylineLayer>(find.byType(PolylineLayer)).polylines;

    for (final (name, theme) in [
      ('밝은 테마', AppTheme.light()),
      ('어두운 테마', AppTheme.dark()),
    ]) {
      testWidgets('$name: 테두리 위에 처음 → 끝 색, 위성 · 어둡게는 더 밝다', (tester) async {
        await pump(tester, _track(37.5), theme: theme);
        final plain = lines(tester);
        final palette = RoutePalette.of(MapStyle.simple);
        expect(plain.first.color, palette.casing);
        expect(plain[1].color.b, greaterThan(plain[1].color.r));
        expect(plain.last.color.r, greaterThan(plain.last.color.b));

        for (final style in [MapStyle.satellite, MapStyle.dark]) {
          await pump(tester, _track(37.5), style: style, theme: theme);
          final bright = lines(tester);
          expect(
            bright[1].color.computeLuminance(),
            greaterThan(plain[1].color.computeLuminance()),
          );
          expect(
            bright.first.color.computeLuminance(),
            lessThan(plain.first.color.computeLuminance()),
          );
        }
      });
    }

    testWidgets('한 달은 한 색의 옅은 선 그대로 — 화살표 · 번호가 없다', (tester) async {
      await pump(tester, _track(37.5), faint: true);

      expect(lines(tester).single.color.a, lessThan(0.5));
      expect(find.byType(CircleLayer), findsOneWidget);
      expect(find.byType(RouteArrowLayer), findsNothing);
      expect(find.byType(StopMarkerLayer), findsNothing);
    });
  });

  group('머문 곳 번호 · 이동 강조', () {
    // 집 08:00~09:00 → 회사 09:42~18:00 → 집 18:40~19:40.
    LocationPoint p(int h, int m, double lat) => LocationPoint(
      recordedAt: DateTime(2026, 11, 8, h, m),
      lat: lat,
      lng: 127,
      mode: RecordMode.normal,
    );
    final day = TrackAnalyzer().analyze([
      p(8, 0, 37.500),
      p(9, 0, 37.500),
      p(9, 20, 37.515),
      p(9, 42, 37.530),
      p(18, 0, 37.530),
      p(18, 20, 37.515),
      p(18, 40, 37.500),
      p(19, 40, 37.500),
    ]);
    final timeline = buildTimeline(day);
    final toWork = timeline.whereType<TimelineMove>().first;
    late ValueNotifier<DateTime?> focus;

    setUp(() => focus = ValueNotifier(null));
    tearDown(() => focus.dispose());

    Future<void> pumpDay(
      WidgetTester tester, {
      List<DiaryEntry> entries = const [],
      Object fitKey = 'day',
    }) async {
      await pump(
        tester,
        day,
        timeline: timeline,
        stops: buildStops(day),
        names: const {'37.500,127.000': '집', '37.530,127.000': '회사'},
        focus: focus,
        entries: entries,
        fitKey: fitKey,
      );
      await tester.pumpAndSettle();
    }

    List<Polyline> lines(WidgetTester tester) =>
        tester.widget<PolylineLayer>(find.byType(PolylineLayer)).polylines;
    Iterable<double> alphas(WidgetTester tester) =>
        lines(tester).map((l) => l.color.a);

    testWidgets('번호 마커 · 다시 들른 곳은 합치고 · 출발과 도착을 표시한다', (tester) async {
      await pumpDay(tester);

      expect(find.text('출발·도착 1·3'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.byType(RouteArrowLayer), findsOneWidget);
      expect(
        tester.widget<RouteArrowLayer>(find.byType(RouteArrowLayer)).paths,
        hasLength(2),
      );
    });

    testWidgets('마커를 누르면 이름 · 시각, 다시 누르거나 빈 곳을 누르면 닫힌다', (tester) async {
      await pumpDay(tester);

      await tester.tap(find.text('2'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-stop-popup')), findsOneWidget);
      expect(find.text('회사'), findsOneWidget);
      expect(find.text('09:42 ~ 18:00 · 8시간 18분'), findsOneWidget);

      await tester.tap(find.text('2'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-stop-popup')), findsNothing);

      // 합친 마커는 들른 시각을 모두.
      await tester.tap(find.text('출발·도착 1·3'));
      await tester.pumpAndSettle();
      expect(find.text('집'), findsNWidgets(2));
      expect(find.text('18:40 ~ 19:40 · 1시간'), findsOneWidget);

      await tester.tapAt(const Offset(60, 700));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-stop-popup')), findsNothing);
    });

    testWidgets('이동을 강조하면 그 구간만 진하고 카메라가 맞춰진다', (tester) async {
      await pumpDay(tester);
      expect(alphas(tester).every((a) => a == 1), isTrue);
      final before = lines(tester).length;

      focus.value = toWork.start;
      await tester.pumpAndSettle();

      expect(alphas(tester), contains(RouteLines.dimAlpha));
      expect(lines(tester).length, isNot(before));
      // 양 끝 마커는 흐려지지 않는다.
      for (final label in ['2', '출발·도착 1·3']) {
        expect(
          tester
              .widget<Opacity>(
                find
                    .ancestor(
                      of: find.text(label),
                      matching: find.byType(Opacity),
                    )
                    .first,
              )
              .opacity,
          1,
        );
      }
      expect(
        tester.widget<RouteArrowLayer>(find.byType(RouteArrowLayer)).paths,
        hasLength(1),
      );
      final camera = MapCamera.of(tester.element(find.byType(PolylineLayer)));
      for (final path in toWork.paths) {
        for (final point in path) {
          final o = camera.latLngToScreenOffset(LatLng(point.lat, point.lng));
          expect((Offset.zero & camera.nonRotatedSize).contains(o), isTrue);
        }
      }
    });

    testWidgets('지도 빈 곳을 누르면 강조가 풀린다', (tester) async {
      await pumpDay(tester);
      focus.value = toWork.start;
      await tester.pumpAndSettle();

      await tester.tapAt(const Offset(60, 700));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(focus.value, isNull);
      expect(alphas(tester).every((a) => a == 1), isTrue);
    });

    testWidgets('지도를 끌어도 강조는 그대로다', (tester) async {
      await pumpDay(tester);
      focus.value = toWork.start;
      await tester.pumpAndSettle();

      await tester.dragFrom(const Offset(60, 700), const Offset(100, 0));
      await tester.pumpAndSettle();

      expect(focus.value, toWork.start);
    });

    testWidgets('강조하지 않은 다시 그리기에는 선 · 화살표를 새로 만들지 않는다', (tester) async {
      await pumpDay(tester);
      final first = lines(tester);
      final arrows = tester
          .widget<RouteArrowLayer>(find.byType(RouteArrowLayer))
          .paths;

      await tester.tap(find.text('2'));
      await tester.pumpAndSettle();

      expect(identical(lines(tester), first), isTrue);
      expect(
        identical(
          tester.widget<RouteArrowLayer>(find.byType(RouteArrowLayer)).paths,
          arrows,
        ),
        isTrue,
      );
    });

    testWidgets('기간이 바뀌면 강조 · 카드가 풀린다', (tester) async {
      await pumpDay(tester);
      focus.value = toWork.start;
      await tester.pumpAndSettle();

      await pumpDay(tester, fitKey: 'other');
      await tester.pumpAndSettle();

      expect(focus.value, isNull);
    });

    testWidgets('같은 자리 일기 핀을 가리지 않고, 둘 중 하나만 열린다', (tester) async {
      await pumpDay(tester, entries: [_entryAt(37.530)]);
      final pin = find.byKey(const ValueKey('map-pin-e'));
      final stop = find.text('2');
      expect(tester.getRect(pin).overlaps(tester.getRect(stop)), isFalse);

      await tester.tap(stop);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-stop-popup')), findsOneWidget);

      await tester.tap(pin);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-stop-popup')), findsNothing);
      expect(find.byKey(const ValueKey('map-pin-preview-e')), findsOneWidget);
    });
  });

  // 개인용 앱이라 사용자 결정으로 출처 표기를 뺐다(2026-11-16). 배포 · 공개하면 다시 넣는다.
  group('지도 출처 표기 없음', () {
    for (final style in MapStyle.values) {
      testWidgets('${style.name}: 출처 · flutter_map 글자가 없다', (tester) async {
        await pump(tester, _track(37.5), style: style);

        for (final text in [
          '©',
          'flutter_map',
          'OpenStreetMap',
          'OpenTopoMap',
          'Esri',
        ]) {
          expect(find.textContaining(text), findsNothing, reason: text);
        }
      });
    }
  });
}
