import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/data/location/background_location_access.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/location/entity/record_mode.dart';
import 'package:walk/domain/location/recorder/recorder_status.dart';
import 'package:walk/domain/profile/profile.dart';
import 'package:walk/domain/settings/entity/app_settings.dart';
import 'package:walk/presentation/diary/media_picker.dart';
import 'package:walk/presentation/lock/widget/lock_secret_input.dart';
import 'package:walk/presentation/profile/page/profile_page.dart';
import 'package:walk/presentation/schedule/page/schedule_settings_page.dart';
import 'package:walk/presentation/settings/page/alarm_settings_page.dart';
import 'package:walk/presentation/settings/page/chat_settings_page.dart';
import 'package:walk/presentation/settings/page/map_settings_page.dart';
import 'package:walk/presentation/settings/page/settings_tab.dart';

import '../settings_harness.dart';

class _MockPicker extends Mock implements MediaPicker {}

void main() {
  final h = SettingsHarness();

  setUpAll(() {
    SettingsHarness.registerFallbacks();
    registerFallbackValue(RecordMode.normal);
  });
  setUp(h.setUp);
  tearDown(h.tearDown);

  Future<void> pump(WidgetTester tester) =>
      h.pump(tester, const SettingsTab(active: true));

  double top(WidgetTester tester, Finder f) => tester.getTopLeft(f).dy;
  Finder row(String name) => find.byKey(Key('settings-$name'));

  testWidgets('제목 · 섹션 순서: 프로필 → 화면 → 잠금 → 데이터 → 연결 → 위치 → 기능별 → 앱 정보', (
    tester,
  ) async {
    await pump(tester);

    expect(find.widgetWithText(AppBar, '설정'), findsOneWidget);
    expect(find.byIcon(Icons.more_vert), findsNothing);
    final order = [
      row('profile'),
      find.text('화면'),
      row('diary-lock'),
      row('open-backup'),
      row('open-chat'),
      row('location-record'),
      row('open-map'),
      row('open-diary'),
      row('open-alarm'),
      row('open-schedule'),
      row('open-walk'),
      row('licenses'),
    ];
    for (var i = 0; i < order.length - 1; i++) {
      expect(
        top(tester, order[i]),
        lessThan(top(tester, order[i + 1])),
        reason: '$i',
      );
    }
    expect(find.text('API 키 · 연결'), findsOneWidget);
    expect(find.text('앱 정보'), findsOneWidget);
  });

  testWidgets('앱 색: 색마다 이름 있는 동그라미, 고른 것에 체크, 누르면 바뀐다', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    for (final p in AppPalette.values) {
      expect(row('palette-${p.name}'), findsOneWidget);
      expect(
        tester.getSize(row('palette-${p.name}')).shortestSide,
        greaterThanOrEqualTo(48),
      );
    }
    Finder check(String name) => find.descendant(
      of: row('palette-$name'),
      matching: find.byIcon(Icons.check),
    );
    expect(check('green'), findsOneWidget);
    expect(find.bySemanticsLabel('보라'), findsOneWidget);

    await tester.tap(row('palette-violet'));
    await tester.pumpAndSettle();
    expect(h.palette.state, AppPalette.violet);
    expect(check('violet'), findsOneWidget);
    expect(check('green'), findsNothing);
    semantics.dispose();
  });

  testWidgets('프로필이 없으면 "프로필 만들기", 있으면 이름 · 소개', (tester) async {
    await pump(tester);
    expect(find.text('프로필 만들기'), findsOneWidget);

    h.profileRepo.profile = const Profile(name: '하늘', bio: '걷는 사람');
    h.profile.load();
    await tester.pumpAndSettle();
    expect(find.text('하늘'), findsOneWidget);
    expect(find.text('걷는 사람'), findsOneWidget);
  });

  testWidgets('프로필 행을 누르면 편집 화면', (tester) async {
    getIt.registerSingleton<MediaPicker>(_MockPicker());
    await pump(tester);
    await tester.tap(row('profile'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfilePage), findsOneWidget);
  });

  testWidgets('AI 연결 부제는 연결 상태', (tester) async {
    await pump(tester);
    expect(
      find.descendant(of: row('open-chat'), matching: find.text('연결 안 됨')),
      findsOneWidget,
    );

    h.chatSettings
      ..key = 'sk-ant-1234567890'
      ..vendor = ChatVendor.anthropic;
    await h.connections.load();
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: row('open-chat'), matching: find.text('Claude')),
      findsOneWidget,
    );
  });

  group('위치 기록 스위치', () {
    Finder recordSwitch() =>
        find.byKey(const Key('settings-location-record-switch'));
    bool switchOn(WidgetTester tester) =>
        tester.widget<Switch>(recordSwitch()).value;
    bool switchEnabled(WidgetTester tester) =>
        tester.widget<Switch>(recordSwitch()).onChanged != null;

    setUp(() {
      when(() => h.locationRecorder.start(any())).thenAnswer((_) async {});
      when(h.locationRecorder.stop).thenAnswer((_) async {});
      when(
        h.locationAccess.request,
      ).thenAnswer((_) async => AlwaysAccess.granted);
    });

    testWidgets('부제는 기록 상태(기록 주기 포함), 지도 설정 행은 따로 남는다', (tester) async {
      await pump(tester);
      expect(
        find.descendant(of: row('location-record'), matching: find.text('꺼짐')),
        findsOneWidget,
      );
      expect(switchOn(tester), isFalse);
      expect(
        find.descendant(of: row('open-map'), matching: find.text('지도 설정')),
        findsOneWidget,
      );

      when(h.locationRecorder.status).thenAnswer(
        (_) async => const RecorderStatus.running(
          RecordMode.dense,
          stillDetection: false,
          intervalSec: 10,
        ),
      );
      await h.mapRecord.load();
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: row('location-record'),
          matching: find.text('켜짐 · 10초마다'),
        ),
        findsOneWidget,
      );
      expect(switchOn(tester), isTrue);

      // 직접 정한 주기도 프리셋에 맞추지 않고 그대로.
      when(h.locationRecorder.status).thenAnswer(
        (_) async => const RecorderStatus.running(
          RecordMode.dense,
          stillDetection: false,
          intervalSec: 150,
        ),
      );
      await h.mapRecord.load();
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: row('location-record'),
          matching: find.text('켜짐 · 2분 30초마다'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('켜면 지도와 같은 흐름 — 이유 설명 → 권한 → 평소 모드로 시작', (tester) async {
      await pump(tester);
      when(h.locationRecorder.status).thenAnswer(
        (_) async => const RecorderStatus.running(
          RecordMode.normal,
          stillDetection: false,
        ),
      );

      await tester.tap(row('location-record'));
      await tester.pumpAndSettle();
      expect(find.text('위치를 항상 허용해 주세요'), findsOneWidget);
      await tester.tap(find.text('계속'));
      await tester.pumpAndSettle();

      verify(h.locationAccess.request).called(1);
      verify(() => h.locationRecorder.start(RecordMode.normal)).called(1);
      expect(switchOn(tester), isTrue);
      expect(h.mapRecord.state.status, isA<RecorderRunning>());
    });

    testWidgets('이유 설명을 취소하면 묻지도 켜지도 않는다', (tester) async {
      await pump(tester);
      await tester.tap(row('location-record'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();

      verifyNever(h.locationAccess.request);
      verifyNever(() => h.locationRecorder.start(any()));
      expect(switchOn(tester), isFalse);
    });

    testWidgets('권한을 거부하면 [설정 열기] 오류 스낵바, 스위치는 꺼진 채', (tester) async {
      when(
        h.locationAccess.request,
      ).thenAnswer((_) async => AlwaysAccess.denied);
      await pump(tester);
      await tester.tap(row('location-record'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('계속'));
      await tester.pumpAndSettle();

      expect(find.text('위치 권한이 없어 기록을 켜지 못했어요'), findsOneWidget);
      verifyNever(() => h.locationRecorder.start(any()));
      expect(switchOn(tester), isFalse);
    });

    testWidgets('켜져 있으면 끄기는 확인 없이 바로 멈춘다', (tester) async {
      when(h.locationRecorder.status).thenAnswer(
        (_) async => const RecorderStatus.running(
          RecordMode.normal,
          stillDetection: false,
        ),
      );
      await pump(tester);
      expect(switchOn(tester), isTrue);

      await tester.tap(row('location-record'));
      await tester.pumpAndSettle();

      verify(h.locationRecorder.stop).called(1);
      expect(switchOn(tester), isFalse);
      expect(
        find.descendant(of: row('location-record'), matching: find.text('꺼짐')),
        findsOneWidget,
      );
    });

    testWidgets('끄다 서비스가 던지면 오류 스낵바, 스위치는 켜진 채', (tester) async {
      when(h.locationRecorder.status).thenAnswer(
        (_) async => const RecorderStatus.running(
          RecordMode.normal,
          stillDetection: false,
        ),
      );
      when(
        h.locationRecorder.stop,
      ).thenThrow(PlatformException(code: 'stop_failed'));
      await pump(tester);

      await tester.tap(row('location-record'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('위치 기록을 끄지 못했어요. 잠시 뒤 다시 시도해 주세요'), findsOneWidget);
      expect(switchOn(tester), isTrue);
      expect(switchEnabled(tester), isTrue);
    });

    testWidgets('권한을 잃어 멈췄으면 켠 채 "멈춤", 누르면 끄지 않고 다시 켜는 흐름', (tester) async {
      when(h.locationRecorder.status).thenAnswer(
        (_) async => const RecorderStatus.blocked(RecordMode.normal),
      );
      await pump(tester);
      expect(switchOn(tester), isTrue);
      expect(
        find.descendant(
          of: row('location-record'),
          matching: find.text('멈춤 · 권한 필요'),
        ),
        findsOneWidget,
      );

      await tester.tap(row('location-record'));
      await tester.pumpAndSettle();
      expect(find.text('위치를 항상 허용해 주세요'), findsOneWidget);
      await tester.tap(find.text('계속'));
      await tester.pumpAndSettle();

      verifyNever(h.locationRecorder.stop);
      verify(h.locationAccess.request).called(1);
      verify(() => h.locationRecorder.start(RecordMode.normal)).called(1);
    });

    testWidgets('바꾸는 동안 스위치는 꺼진다(비활성)', (tester) async {
      when(h.locationRecorder.status).thenAnswer(
        (_) async => const RecorderStatus.running(
          RecordMode.normal,
          stillDetection: false,
        ),
      );
      final stopping = Completer<void>();
      when(h.locationRecorder.stop).thenAnswer((_) => stopping.future);
      await pump(tester);
      expect(switchEnabled(tester), isTrue);

      await tester.tap(row('location-record'));
      await tester.pump();
      expect(switchEnabled(tester), isFalse);

      stopping.complete();
      await tester.pumpAndSettle();
      expect(switchEnabled(tester), isTrue);
      expect(switchOn(tester), isFalse);
    });

    testWidgets('잠겨 있어도 스위치는 잠금 화면 없이 바뀐다', (tester) async {
      when(h.locationRecorder.status).thenAnswer(
        (_) async => const RecorderStatus.running(
          RecordMode.normal,
          stillDetection: false,
        ),
      );
      await h.lockWithPin();
      await pump(tester);

      await tester.tap(row('location-record'));
      await tester.pumpAndSettle();

      expect(find.byType(LockSecretInput), findsNothing);
      verify(h.locationRecorder.stop).called(1);
    });
  });

  testWidgets('테마를 고르면 저장한다', (tester) async {
    await pump(tester);

    await tester.tap(find.text('다크'));
    await tester.pumpAndSettle();

    expect(h.theme.state, AppThemeMode.dark);
    expect(
      find.descendant(
        of: find.byKey(const Key('settings-theme-dark')),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
    verify(
      () => h.settings.save(const AppSettings(themeMode: AppThemeMode.dark)),
    ).called(1);
  });

  testWidgets('알람 설정은 바로 열리고, 돌아오면 설정 탭', (tester) async {
    await pump(tester);

    await tester.tap(row('open-alarm'));
    await tester.pumpAndSettle();
    expect(find.byType(AlarmSettingsPage), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsTab), findsOneWidget);
  });

  testWidgets('일정 설정은 일기가 잠겨 있어도 바로 열리고, 돌아오면 설정 탭', (tester) async {
    await h.lockWithPin();
    await pump(tester);

    await tester.tap(row('open-schedule'));
    await tester.pumpAndSettle();
    expect(find.byType(ScheduleSettingsPage), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsTab), findsOneWidget);
  });

  testWidgets('잠겨 있으면 AI 연결 · 위치 기록은 잠금 화면을 거친다', (tester) async {
    await h.lockWithPin();
    await pump(tester);

    await tester.tap(row('open-chat'));
    await tester.pumpAndSettle();
    expect(find.byType(LockSecretInput), findsOneWidget);
    expect(find.byType(ChatSettingsPage), findsNothing);

    await h.diaryLock.submit('1234');
    await tester.pumpAndSettle();
    expect(find.byType(ChatSettingsPage), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(row('open-map'));
    await tester.pumpAndSettle();
    expect(find.byType(MapSettingsPage), findsOneWidget);
  });

  testWidgets('다시 보이면 잠금 · 연결 상태를 다시 읽는다', (tester) async {
    await pump(tester);
    h.chatSettings.key = 'sk-ant-1234567890';
    await h.pump(tester, const SettingsTab(active: false));
    await h.pump(tester, const SettingsTab(active: true));
    expect(
      find.descendant(of: row('open-chat'), matching: find.text('Claude')),
      findsOneWidget,
    );
  });

  testWidgets('오픈소스 라이선스', (tester) async {
    await pump(tester);
    await tester.ensureVisible(row('licenses'));
    await tester.tap(row('licenses'));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
  });
}
