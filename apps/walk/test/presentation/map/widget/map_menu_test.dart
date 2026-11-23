import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/location/entity/day_track.dart';
import 'package:walk/domain/location/entity/map_period.dart';
import 'package:walk/domain/location/entity/stay.dart';
import 'package:walk/domain/location/usecase/location_eraser.dart';
import 'package:walk/presentation/map/cubit/map_record_cubit.dart';
import 'package:walk/presentation/map/cubit/map_record_state.dart';
import 'package:walk/presentation/map/cubit/map_view_cubit.dart';
import 'package:walk/presentation/map/cubit/map_view_state.dart';
import 'package:walk/presentation/map/widget/map_menu.dart';

class _MockRecord extends MockCubit<MapRecordState> implements MapRecordCubit {}

class _MockView extends MockCubit<MapViewState> implements MapViewCubit {}

class _MockEraser extends Mock implements LocationEraser {}

final _day = MapPeriod.day(DateTime(2026, 11, 8));

MapViewState _ready(MapPeriod period, {bool track = true}) =>
    MapViewState.ready(
      MapViewData(
        period: period,
        track: DayTrack(
          segments: const [],
          stays: [
            if (track)
              Stay(
                start: DateTime(2026, 11, 8, 9),
                end: DateTime(2026, 11, 8, 10),
                lat: 37.5,
                lng: 127,
                pointCount: 2,
              ),
          ],
        ),
        frequent: const [],
        entries: const [],
        stayNames: const {},
      ),
    );

void main() {
  late _MockRecord record;
  late _MockView view;
  late _MockEraser eraser;

  setUpAll(() => registerFallbackValue(DateTime(2026)));
  setUp(() {
    record = _MockRecord();
    view = _MockView();
    eraser = _MockEraser();
    when(view.refresh).thenAnswer((_) async {});
    when(record.load).thenAnswer((_) async {});
    when(() => view.isClosed).thenReturn(false);
    when(() => record.isClosed).thenReturn(false);
    when(() => eraser.eraseDays(any(), any())).thenAnswer((_) async => true);
    getIt.registerSingleton<LocationEraser>(eraser);
  });
  tearDown(getIt.reset);

  Future<void> pump(
    WidgetTester tester,
    MapViewState state, {
    bool unlocked = true,
  }) async {
    whenListen(view, const Stream<MapViewState>.empty(), initialState: state);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<MapRecordCubit>.value(value: record),
            BlocProvider<MapViewCubit>.value(value: view),
          ],
          child: Scaffold(
            appBar: AppBar(actions: [MapMenu(unlocked: unlocked)]),
          ),
        ),
      ),
    );
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
  }

  final item = find.text('이 날의 위치 기록 지우기');

  testWidgets('확인하면 그날만 지우고 지도 · 기록 상태를 다시 읽는다', (tester) async {
    await pump(tester, _ready(_day));
    await open(tester);
    await tester.tap(item);
    await tester.pumpAndSettle();

    expect(find.text('2026년 11월 8일 위치 기록을 지울까요?'), findsOneWidget);
    expect(find.textContaining('되돌릴 수 없어요'), findsOneWidget);
    verifyNever(() => eraser.eraseDays(any(), any()));

    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();

    verifyInOrder([
      () => eraser.eraseDays(DateTime(2026, 11, 8), DateTime(2026, 11, 8)),
      view.refresh,
      record.load,
    ]);
    expect(find.text('2026년 11월 8일 위치 기록을 지웠어요'), findsOneWidget);
  });

  testWidgets('취소하면 지우지 않고 다시 읽지도 않는다', (tester) async {
    await pump(tester, _ready(_day));
    await open(tester);
    await tester.tap(item);
    await tester.pumpAndSettle();
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();

    verifyNever(() => eraser.eraseDays(any(), any()));
    verifyNever(view.refresh);
  });

  for (final (name, state) in [
    ('기록이 없는 날', MapViewState.empty(_day)),
    ('일기 핀만 있는 날', _ready(_day, track: false)),
    ('한 달 보기', _ready(const MapPeriod.month(2026, 11))),
    ('읽는 중', MapViewState.loading(_day)),
  ]) {
    testWidgets('$name에는 지우기 항목이 없고 지도 설정만 있다', (tester) async {
      await pump(tester, state);
      await open(tester);

      expect(item, findsNothing);
      expect(find.text('지도 설정'), findsOneWidget);
    });
  }

  testWidgets('잠긴 동안은 ⋮ 자체가 없다', (tester) async {
    await pump(tester, _ready(_day), unlocked: false);

    expect(find.byIcon(Icons.more_vert), findsNothing);
  });
}
