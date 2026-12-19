import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/alarm/entity/alarm.dart';
import 'package:walk/presentation/alarm/widget/alarm_settings_section.dart';

const _alarm = Alarm(id: 1, hour: 7, minute: 0, repeat: {Weekday.mon});

void main() {
  late List<Object?> calls;

  setUp(() => calls = []);

  Future<void> pump(
    WidgetTester tester,
    Alarm alarm, {
    Locale locale = const Locale('ko'),
    Size size = const Size(800, 1600),
    bool enabled = true,
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ListView(
            children: [
              AlarmSettingsSection(
                alarm: alarm,
                enabled: enabled,
                onPickSound: () => calls.add('sound'),
                onVolumePercent: (v) => calls.add(('volume', v)),
                onFadeSeconds: (v) => calls.add(('fade', v)),
                onSilentWhenRingerMuted: (v) => calls.add(('silent', v)),
                onSnoozeMinutes: (v) => calls.add(('snooze', v)),
                onSnoozeLimit: (v) => calls.add(('limit', v)),
                onAutoStopMinutes: (v) => calls.add(('autoStop', v)),
                onRemindBefore: (v) => calls.add(('remind', v)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Finder rowOf(String name) => find.byKey(Key('alarm-setting-$name'));

  String subtitleOf(WidgetTester tester, String name) =>
      ((tester.widget<AppListTile>(rowOf(name)).subtitle! as Text).data)!;

  Finder inSheet(String text) =>
      find.descendant(of: find.byType(BottomSheet), matching: find.text(text));

  /// 행을 눌러 시트를 열고 [label] 을 고른다.
  Future<void> choose(WidgetTester tester, String row, String label) async {
    await tester.tap(rowOf(row));
    await tester.pumpAndSettle();
    await tester.tap(inSheet(label));
    await tester.pumpAndSettle();
  }

  testWidgets('두 묶음 머리와 행마다 지금 값을 보조 글로 보인다 — 펼치는 영역 · 스위치 · 슬라이더는 없다', (tester) async {
    await pump(tester, _alarm);

    expect(find.byType(AppSectionHeader), findsNWidgets(2));
    expect(find.text('소리'), findsOneWidget);
    expect(find.text('울림 설정'), findsOneWidget);
    expect(subtitleOf(tester, 'sound'), '시스템 기본');
    expect(subtitleOf(tester, 'volume'), '80%');
    expect(subtitleOf(tester, 'fade'), '끔');
    expect(subtitleOf(tester, 'silent-when-muted'), '끔');
    expect(subtitleOf(tester, 'snooze-interval'), '5분');
    expect(subtitleOf(tester, 'snooze-limit'), '무제한');
    expect(subtitleOf(tester, 'auto-stop'), '안 함');
    expect(subtitleOf(tester, 'remind-before'), '끔');
    expect(find.byType(ExpansionTile), findsNothing);
    expect(find.byType(Switch), findsNothing);
    expect(find.byType(Slider), findsNothing);
    expect(find.byType(SegmentedButton<int>), findsNothing);
  });

  testWidgets('보조 글은 알람 값을 따른다', (tester) async {
    await pump(
      tester,
      _alarm.copyWith(
        volumePercent: 50,
        fadeSeconds: 30,
        silentWhenRingerMuted: true,
        snoozeMinutes: 15,
        snoozeLimit: 3,
        autoStopMinutes: 10,
        remindBefore: true,
      ),
    );

    expect(subtitleOf(tester, 'volume'), '50%');
    expect(subtitleOf(tester, 'fade'), '30초');
    expect(subtitleOf(tester, 'silent-when-muted'), '켬');
    expect(subtitleOf(tester, 'snooze-interval'), '15분');
    expect(subtitleOf(tester, 'snooze-limit'), '3회');
    expect(subtitleOf(tester, 'auto-stop'), '10분');
    expect(subtitleOf(tester, 'remind-before'), '켬');
  });

  testWidgets('알람음 행은 onPickSound 를 부른다', (tester) async {
    await pump(tester, _alarm);

    await tester.tap(rowOf('sound'));
    await tester.pump();

    expect(calls, ['sound']);
  });

  testWidgets('설정 행을 누르면 바텀시트가 열려 선택지와 지금 값(체크)을 보인다', (tester) async {
    await pump(tester, _alarm.copyWith(snoozeMinutes: 10));

    await tester.tap(rowOf('snooze-interval'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(AppSheetScaffold), findsOneWidget);
    expect(inSheet('스누즈 간격'), findsOneWidget);
    final tiles = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(AppSelectTile),
    );
    expect(tiles, findsNWidgets(3));
    expect(
      [for (final t in tester.widgetList<AppSelectTile>(tiles)) t.selected],
      [false, true, false],
    );
  });

  testWidgets('켜고 끄는 행도 같은 시트 — 설명과 켬 · 끔', (tester) async {
    await pump(tester, _alarm);

    await tester.tap(rowOf('silent-when-muted'));
    await tester.pumpAndSettle();

    expect(inSheet('폰이 무음이나 진동 모드면 소리 없이 진동으로 울려요'), findsOneWidget);
    expect(inSheet('켬'), findsOneWidget);
    expect(inSheet('끔'), findsOneWidget);
  });

  testWidgets('고르면 시트가 닫히고 그 값으로 알린다(무제한 · 안 함은 null)', (tester) async {
    await pump(tester, _alarm.copyWith(snoozeLimit: 3, autoStopMinutes: 5, fadeSeconds: 30));

    await choose(tester, 'volume', '50%');
    await choose(tester, 'fade', '60초');
    await choose(tester, 'silent-when-muted', '켬');
    await choose(tester, 'snooze-interval', '10분');
    await choose(tester, 'snooze-limit', '무제한');
    await choose(tester, 'auto-stop', '안 함');
    await choose(tester, 'remind-before', '켬');

    expect(find.byType(BottomSheet), findsNothing);
    expect(calls, [
      ('volume', 50),
      ('fade', 60),
      ('silent', true),
      ('snooze', 10),
      ('limit', null),
      ('autoStop', null),
      ('remind', true),
    ]);
  });

  testWidgets('지금 값을 다시 고르거나 그냥 닫으면 알리지 않는다', (tester) async {
    await pump(tester, _alarm);

    await choose(tester, 'snooze-interval', '5분');
    await tester.tap(rowOf('auto-stop'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(calls, isEmpty);
  });

  testWidgets('저장 중(enabled false)이면 행을 눌러도 시트가 열리지 않는다', (tester) async {
    await pump(tester, _alarm, enabled: false);

    await tester.tap(rowOf('snooze-interval'));
    await tester.tap(rowOf('sound'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(calls, isEmpty);
  });

  for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
    testWidgets('320dp 에서 넘치지 않는다 — 행 · 시트 ($locale)', (tester) async {
      await pump(
        tester,
        _alarm.copyWith(autoStopMinutes: 15),
        locale: locale,
        size: const Size(320, 1200),
      );
      expect(tester.takeException(), isNull);

      await tester.tap(rowOf('volume'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
