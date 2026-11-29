import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/location/entity/record_interval.dart';
import 'package:walk/data/location/background_location_access.dart';
import 'package:core/core.dart';
import 'package:walk/domain/location/entity/map_style.dart';
import 'package:walk/domain/location/entity/record_mode.dart';
import 'package:walk/domain/location/entity/record_retention.dart';
import 'package:walk/domain/location/recorder/location_recorder.dart';
import 'package:walk/domain/location/recorder/recorder_status.dart';
import 'package:walk/domain/location/repository/location_preferences.dart';
import 'package:walk/domain/location/repository/location_repository.dart';
import 'package:walk/domain/location/usecase/location_eraser.dart';
import 'package:walk/presentation/map/cubit/map_record_cubit.dart';
import 'package:walk/presentation/map/cubit/map_style_cubit.dart';
import 'package:walk/presentation/settings/page/map_settings_page.dart';

import '../../../support/fake_map_style_preferences.dart';
import '../settings_harness.dart';

class _MockRecorder extends Mock implements LocationRecorder {}

class _MockAccess extends Mock implements BackgroundLocationAccess {}

class _MockPrefs extends Mock implements LocationPreferences {}

class _MockEraser extends Mock implements LocationEraser {}

class _MockRepository extends Mock implements LocationRepository {}

void main() {
  final h = SettingsHarness();
  late _MockRecorder recorder;
  late _MockAccess access;
  late _MockPrefs prefs;
  late _MockRepository repository;
  late MapRecordCubit cubit;
  late FakeMapStylePreferences stylePrefs;

  setUpAll(() {
    SettingsHarness.registerFallbacks();
    registerFallbackValue(DateTime(2026));
    registerFallbackValue(RecordMode.normal);
    registerFallbackValue(const RecordInterval.normal());
    registerFallbackValue(RecordRetention.never);
  });

  setUp(() async {
    await h.setUp();
    recorder = _MockRecorder();
    access = _MockAccess();
    prefs = _MockPrefs();
    repository = _MockRepository();
    when(() => prefs.retention).thenReturn(RecordRetention.never);
    when(() => prefs.setRetention(any())).thenAnswer((_) async {});
    when(recorder.status).thenAnswer((_) async => const RecorderStatus.off());
    when(() => recorder.start(any())).thenAnswer((_) async {});
    when(recorder.stop).thenAnswer((_) async {});
    when(() => recorder.setInterval(any())).thenAnswer((_) async {});
    when(access.check).thenAnswer((_) async => AlwaysAccess.denied);
    when(recorder.openBatterySettings).thenAnswer((_) async {});
    when(access.request).thenAnswer((_) async => AlwaysAccess.granted);
    when(access.hasActivityRecognition).thenAnswer((_) async => true);
    when(access.hasNotification).thenAnswer((_) async => true);
    when(access.openAppSettings).thenAnswer((_) async {});
    when(repository.deleteAll).thenAnswer((_) async {});
    when(recorder.clearInbox).thenAnswer((_) async {});
    when(repository.hasAnyPoint).thenAnswer((_) async => true);
    cubit = MapRecordCubit(recorder, access, prefs, repository);
    stylePrefs = h.mapStylePrefs;
  });

  tearDown(() async {
    await cubit.close();
    await h.tearDown();
  });

  Future<void> pump(WidgetTester tester) => h.pump(
    tester,
    BlocProvider.value(value: cubit, child: const MapSettingsPage()),
  );

  /// 기록 스위치를 누르고, 권한 이유 설명이 뜨면 [계속]을 누른다.
  Future<void> tapRecordSwitch(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('map-settings-record-switch')));
    await tester.pumpAndSettle();
    if (find.text('계속').evaluate().isNotEmpty) {
      await tester.tap(find.text('계속'));
      await tester.pumpAndSettle();
    }
  }

  Switch switchOf(WidgetTester tester, String key) =>
      tester.widget<Switch>(find.byKey(Key(key)));

  bool intervalEnabled(WidgetTester tester) => tester
      .widget<ListTile>(
        find.descendant(
          of: find.byKey(const Key('map-settings-interval')),
          matching: find.byType(ListTile),
        ),
      )
      .enabled;

  testWidgets('기본 상태: 기록 꺼짐, 기록 주기 비활성, 보관 기간 지우지 않음', (tester) async {
    await pump(tester);

    expect(switchOf(tester, 'map-settings-record-switch').value, isFalse);
    expect(intervalEnabled(tester), isFalse);
    expect(find.text('지우지 않음'), findsOneWidget);
  });

  group('권한을 묻기 전에 이유를 설명한다', () {
    testWidgets('항상 허용이 없으면 먼저 설명하고, 취소하면 묻지 않는다', (tester) async {
      await pump(tester);

      await tester.tap(find.byKey(const Key('map-settings-record-switch')));
      await tester.pumpAndSettle();

      expect(find.text('위치를 항상 허용해 주세요'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.textContaining('이 폰에만'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();

      verifyNever(access.request);
      verifyNever(() => recorder.start(any()));
      expect(switchOf(tester, 'map-settings-record-switch').value, isFalse);
    });

    testWidgets('계속을 누르면 권한을 묻는다', (tester) async {
      await pump(tester);

      await tester.tap(find.byKey(const Key('map-settings-record-switch')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('계속'));
      await tester.pumpAndSettle();

      verify(access.request).called(1);
      verify(() => recorder.start(RecordMode.normal)).called(1);
    });

    testWidgets('이미 항상 허용이면 설명 없이 바로 켠다', (tester) async {
      when(access.check).thenAnswer((_) async => AlwaysAccess.granted);
      await pump(tester);

      await tester.tap(find.byKey(const Key('map-settings-record-switch')));
      await tester.pumpAndSettle();

      expect(find.text('위치를 항상 허용해 주세요'), findsNothing);
      verify(() => recorder.start(RecordMode.normal)).called(1);
    });
  });

  testWidgets('기록 스위치를 켜면 평소 모드로 시작한다', (tester) async {
    await pump(tester);
    when(recorder.status).thenAnswer(
      (_) async =>
          const RecorderStatus.running(RecordMode.normal, stillDetection: true),
    );

    await tapRecordSwitch(tester);

    verify(() => recorder.start(RecordMode.normal)).called(1);
    expect(switchOf(tester, 'map-settings-record-switch').value, isTrue);
    expect(intervalEnabled(tester), isTrue);
  });

  testWidgets('끄다 서비스가 던지면 오류 스낵바, 스위치는 켜진 채', (tester) async {
    when(recorder.status).thenAnswer(
      (_) async =>
          const RecorderStatus.running(RecordMode.normal, stillDetection: true),
    );
    when(recorder.stop).thenThrow(PlatformException(code: 'stop_failed'));
    await cubit.load();
    await pump(tester);
    expect(switchOf(tester, 'map-settings-record-switch').value, isTrue);

    await tester.tap(find.byKey(const Key('map-settings-record-switch')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('위치 기록을 끄지 못했어요. 잠시 뒤 다시 시도해 주세요'), findsOneWidget);
    expect(switchOf(tester, 'map-settings-record-switch').value, isTrue);
  });

  testWidgets('항상 허용을 대화상자로 못 받으면 켜지 않고 안내한다', (tester) async {
    when(access.request).thenAnswer((_) async => AlwaysAccess.needsSettings);
    await pump(tester);

    await tapRecordSwitch(tester);

    verifyNever(() => recorder.start(any()));
    expect(switchOf(tester, 'map-settings-record-switch').value, isFalse);
    expect(find.textContaining('항상 허용'), findsWidgets);
  });

  testWidgets('기록 주기 행은 지금 주기를 보이고 시트에서 고르면 setInterval', (tester) async {
    when(recorder.status).thenAnswer(
      (_) async =>
          const RecorderStatus.running(RecordMode.normal, stillDetection: true),
    );
    await pump(tester);

    expect(
      find.descendant(
        of: find.byKey(const Key('map-settings-interval')),
        matching: find.text('평소'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('map-settings-interval')));
    await tester.pumpAndSettle();
    expect(find.text('기록 주기'), findsWidgets);
    for (final key in ['normal', '5', '10', '30', '60', 'custom']) {
      expect(find.byKey(Key('record-interval-$key')), findsOneWidget);
    }
    await tester.tap(find.byKey(const Key('record-interval-30')));
    await tester.pumpAndSettle();

    verify(
      () => recorder.setInterval(const RecordInterval.fixed(30)),
    ).called(1);
  });

  testWidgets('기록이 꺼져 있으면 기록 주기 행은 비활성', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('map-settings-interval')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('record-interval-s5')), findsNothing);
  });

  testWidgets('보관 기간 시트에서 1년을 고르면 저장한다', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('map-settings-retention')));
    await tester.pumpAndSettle();
    expect(find.text('3개월'), findsOneWidget);
    await tester.tap(find.text('1년'));
    await tester.pumpAndSettle();

    verify(() => prefs.setRetention(RecordRetention.oneYear)).called(1);
    expect(find.text('1년'), findsOneWidget);
  });

  testWidgets('신체 활동 권한이 없으면 정지 감지 꺼짐을 보이고 누르면 설정을 연다', (tester) async {
    when(access.hasActivityRecognition).thenAnswer((_) async => false);
    await pump(tester);

    expect(find.text('정지 감지 꺼짐 ›'), findsOneWidget);
    await tester.tap(find.byKey(const Key('map-settings-permission-activity')));
    await tester.pumpAndSettle();

    verify(access.openAppSettings).called(1);
  });

  testWidgets('권한을 잃어 blocked 면 켜 둔 채로 권한 필요를 보인다', (tester) async {
    when(
      recorder.status,
    ).thenAnswer((_) async => const RecorderStatus.blocked(RecordMode.normal));
    await pump(tester);

    expect(switchOf(tester, 'map-settings-record-switch').value, isTrue);
    expect(find.text('권한이 필요해 기록이 꺼져 있어요'), findsOneWidget);
    expect(find.text('허용 필요 ›'), findsOneWidget);
  });

  testWidgets('항상 허용 행은 실제 권한을 읽어 보인다', (tester) async {
    when(access.check).thenAnswer((_) async => AlwaysAccess.granted);
    await pump(tester);

    expect(find.text('허용됨'), findsWidgets);
    expect(
      find.descendant(
        of: find.byKey(const Key('map-settings-permission-always')),
        matching: find.text('허용됨'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('권한이 거부되면 켜지 못했다는 안내를 보인다', (tester) async {
    when(access.request).thenAnswer((_) async => AlwaysAccess.denied);
    await pump(tester);

    await tapRecordSwitch(tester);

    expect(find.text('위치 권한이 없어 기록을 켜지 못했어요'), findsOneWidget);
  });

  testWidgets('거부 안내에서 설정을 열 수 있다 — 두 번 거부하면 권한 창이 다시 뜨지 않는다', (tester) async {
    when(access.request).thenAnswer((_) async => AlwaysAccess.denied);
    when(access.openAppSettings).thenAnswer((_) async {});
    await pump(tester);

    await tapRecordSwitch(tester);
    await tester.tap(find.text('설정 열기'));
    await tester.pumpAndSettle();

    verify(access.openAppSettings).called(1);
  });

  testWidgets('거부한 뒤 다시 켜면 권한을 다시 묻는다', (tester) async {
    when(access.request).thenAnswer((_) async => AlwaysAccess.denied);
    await pump(tester);
    await tapRecordSwitch(tester);

    when(access.request).thenAnswer((_) async => AlwaysAccess.granted);
    await tapRecordSwitch(tester);

    verify(access.request).called(2);
    verify(() => recorder.start(RecordMode.normal)).called(1);
  });

  testWidgets('배터리 행은 배터리 설정을 연다', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('map-settings-battery')));
    await tester.pumpAndSettle();

    verify(recorder.openBatterySettings).called(1);
  });

  testWidgets('모두 지우기: 확인해야 지운다', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('map-settings-delete-all')));
    await tester.pumpAndSettle();
    expect(find.text('위치 기록을 모두 지울까요?'), findsOneWidget);
    verifyNever(repository.deleteAll);

    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();

    verifyInOrder([recorder.clearInbox, repository.deleteAll]);
    expect(find.text('위치 기록을 지웠어요'), findsOneWidget);
  });

  group('날짜 골라 지우기', () {
    late _MockEraser eraser;

    setUp(() {
      eraser = _MockEraser();
      when(() => eraser.eraseDays(any(), any())).thenAnswer((_) async => true);
      getIt.registerSingleton<LocationEraser>(eraser);
    });

    /// 이번 달 달력에서 [first] ~ [last] 일을 고르고 저장한다(시계는 2026-10-10).
    Future<void> pick(WidgetTester tester, String first, String last) async {
      await tester.tap(find.byKey(const Key('map-settings-erase-days')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(first).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(last).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('저장'));
      await tester.pumpAndSettle();
    }

    testWidgets('하루: 같은 날을 두 번 고르고 확인하면 그날만 지운다', (tester) async {
      await pump(tester);
      await pick(tester, '8', '8');

      expect(find.text('2026년 10월 8일 위치 기록을 지울까요?'), findsOneWidget);
      expect(find.textContaining('되돌릴 수 없어요'), findsOneWidget);
      expect(find.textContaining('일기 글과 사진의 위치는 그대로'), findsOneWidget);
      verifyNever(() => eraser.eraseDays(any(), any()));
      clearInteractions(repository);

      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();

      verify(
        () => eraser.eraseDays(DateTime(2026, 10, 8), DateTime(2026, 10, 8)),
      ).called(1);
      expect(find.text('2026년 10월 8일 위치 기록을 지웠어요'), findsOneWidget);
      verify(repository.hasAnyPoint).called(1); // 남은 기록이 있는지 다시 본다
    });

    testWidgets('기간을 고르면 문구에 기간이 나온다 · 취소하면 지우지 않는다', (tester) async {
      await pump(tester);
      await pick(tester, '7', '9');

      expect(
        find.text('2026년 10월 7일 ~ 2026년 10월 9일 위치 기록을 지울까요?'),
        findsOneWidget,
      );
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();

      verifyNever(() => eraser.eraseDays(any(), any()));
    });

    testWidgets('지울 것이 없으면 그렇게 알린다', (tester) async {
      when(() => eraser.eraseDays(any(), any())).thenAnswer((_) async => false);
      await pump(tester);
      await pick(tester, '8', '8');
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();

      expect(find.text('그 기간에는 위치 기록이 없어요'), findsOneWidget);
    });

    testWidgets('실패하면 오류 스낵바', (tester) async {
      when(
        () => eraser.eraseDays(any(), any()),
      ).thenAnswer((_) async => throw StateError('channel'));
      await pump(tester);
      await pick(tester, '8', '8');
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();

      expect(find.textContaining('위치 기록을 지우지 못했어요'), findsOneWidget);
    });
  });

  testWidgets('모두 지우기: 취소하면 지우지 않는다', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('map-settings-delete-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();

    verifyNever(repository.deleteAll);
  });

  testWidgets('지도 모양 행은 지금 모양(기본 단순)을 보인다', (tester) async {
    await pump(tester);

    final row = find.byKey(const Key('map-settings-style'));
    expect(row, findsOneWidget);
    expect(find.descendant(of: row, matching: find.text('단순')), findsOneWidget);
  });

  testWidgets('지도 모양 행 → 시트에서 고르면 바뀌고 저장된다', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('map-settings-style')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('map-style-dark')));
    await tester.pumpAndSettle();

    expect(getIt<MapStyleCubit>().state, MapStyle.dark);
    expect(stylePrefs.style, MapStyle.dark);
    expect(
      find.descendant(
        of: find.byKey(const Key('map-settings-style')),
        matching: find.text('어둡게'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('지도 모양 시트를 그냥 닫으면 그대로', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('map-settings-style')));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(getIt<MapStyleCubit>().state, MapStyle.simple);
  });
}
