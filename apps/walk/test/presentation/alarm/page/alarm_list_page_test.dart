import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:mocktail/mocktail.dart';
import 'package:permission/permission.dart';
import 'package:walk/domain/alarm/entity/alarm.dart';
import 'package:walk/domain/alarm/entity/alarm_pause.dart';
import 'package:walk/domain/alarm/holiday/holiday_calendar.dart';
import 'package:walk/domain/alarm/holiday/holiday_calendar_access.dart';
import 'package:walk/domain/alarm/permission/alarm_permissions.dart';
import 'package:walk/domain/alarm/ring_log/ring_archive.dart';
import 'package:walk/domain/alarm/usecase/alarm_use_case.dart';
import 'package:walk/domain/alarm/usecase/ring_archiver.dart';
import 'package:walk/presentation/alarm/cubit/alarm_list_cubit.dart';
import 'package:walk/presentation/alarm/page/alarm_edit_page.dart';
import 'package:walk/presentation/alarm/page/alarm_history_page.dart';
import 'package:walk/presentation/alarm/page/alarm_list_page.dart';
import 'package:walk/presentation/alarm/widget/alarm_summary_card.dart';
import 'package:walk/presentation/alarm/widget/alarm_tile.dart';
import 'package:walk/presentation/alarm/widget/weekday_dots.dart';

class _MockUseCase extends Mock implements AlarmUseCase {}

class _MockRequester extends Mock implements PermissionRequester {}

class _MockCalendarAccess extends Mock implements HolidayCalendarAccess {}

class _MockRingArchive extends Mock implements RingArchive {}

class _MockRingArchiver extends Mock implements RingArchiver {}

/// [days] 의 날짜(자정)만 공휴일.
class _FakeHolidays implements HolidayCalendar {
  final days = <DateTime, String>{};

  @override
  String? nameOf(DateTime date) => days[DateTime(date.year, date.month, date.day)];

  @override
  HolidaySource get source => const HolidaySource.bundled(firstYear: 2026, lastYear: 2027);
}

class _MutableClock extends Clock {
  _MutableClock(this.value);
  DateTime value;
  @override
  DateTime now() => value;
}

class _FixedClock extends Clock {
  _FixedClock([DateTime? value]) : value = value ?? DateTime(2026, 9, 27, 23, 48); // 일요일
  final DateTime value;
  @override
  DateTime now() => value;
}

/// 분 경계 타이머가 부르는 [tick] 을 센다.
class _TickCountingCubit extends AlarmListCubit {
  _TickCountingCubit(super.useCase, super.permissions, super.clock, super.holidays);
  int ticks = 0;
  @override
  Future<void> tick() async => ticks++;
}

void main() {
  setUpAll(() {
    registerFallbackValue((alarm: const Alarm(hour: 0, minute: 0), snoozed: const <SnoozedRing>[]));
  });

  const weekday = Alarm(
    id: 1,
    hour: 7,
    minute: 0,
    label: '출근',
    repeat: {Weekday.mon, Weekday.tue, Weekday.wed, Weekday.thu, Weekday.fri},
  );
  const off = Alarm(id: 2, hour: 9, minute: 30, enabled: false);
  late _MockUseCase useCase;
  late _MockRequester notification;
  late _MockRequester exactAlarm;
  late AlarmPermissions permissions;
  late AlarmListCubit cubit;
  late _FakeHolidays holidays;

  setUp(() {
    useCase = _MockUseCase();
    notification = _MockRequester();
    exactAlarm = _MockRequester();
    permissions = AlarmPermissions(
      notification: notification,
      exactAlarm: exactAlarm,
      fullScreenIntent: _MockRequester(),
    );
    for (final r in [notification, exactAlarm]) {
      when(r.check).thenAnswer((_) async => PermissionStatus.granted);
      when(r.ensure).thenAnswer((_) async => PermissionStatus.granted);
    }
    when(() => useCase.nextRings()).thenAnswer((_) async => {});
    final calendar = _MockCalendarAccess();
    when(calendar.ensureIfReminding).thenAnswer((_) async {});
    getIt
      ..registerSingleton<HolidayCalendarAccess>(calendar)
      ..registerSingleton<AlarmUseCase>(useCase)
      ..registerSingleton<AlarmPermissions>(permissions)
      ..registerSingleton<Clock>(_FixedClock());
    holidays = _FakeHolidays();
    cubit = AlarmListCubit(useCase, permissions, _FixedClock(), holidays);
  });
  tearDown(() async {
    await cubit.close();
    await getIt.reset();
  });

  Future<void> pump(WidgetTester tester, {VoidCallback? onOpenSettings}) async {
    await cubit.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // 앱바는 도구 탭이 그린다 — 같은 행동(쉬기 · 기록)을 얹은 앱바로 감싼다.
        home: BlocProvider.value(
          value: cubit,
          child: Scaffold(
            appBar: AppBar(
              actions: [
                const AlarmPauseAction(),
                Builder(
                  builder: (context) => IconButton(
                    tooltip: '울림 기록',
                    icon: const Icon(Icons.history),
                    onPressed: () => openAlarmHistory(context),
                  ),
                ),
              ],
            ),
            // ＋ 는 셸 Scaffold 에 있다 — 같은 자리에 둔다.
            floatingActionButton: const AlarmNewButton(),
            body: AlarmListPage(onOpenSettings: onOpenSettings ?? () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('알람이 없으면 안내만 보이고 요약 카드는 숨긴다', (tester) async {
    when(() => useCase.list()).thenAnswer((_) async => []);
    await pump(tester);

    expect(find.text('알람이 없어요'), findsOneWidget);
    expect(find.byType(AlarmSummaryCard), findsNothing);
    expect(find.text('알람이 울리지 않을 수 있어요'), findsNothing);
  });

  testWidgets('행에 ⋮ 없이 길게 누르기 메뉴를 목록 아래 한 줄로 알리고, 길게 누르면 그 알람의 시트', (tester) async {
    when(() => useCase.list()).thenAnswer((_) async => [weekday]);
    await pump(tester);

    expect(find.byIcon(Icons.more_vert), findsNothing);
    expect(find.byKey(const Key('alarm-long-press-hint')), findsOneWidget);

    await tester.longPress(find.text('오전 7:00'));
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    expect(find.descendant(of: sheet, matching: find.text('복제')), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text('삭제')), findsOneWidget);
  });

  testWidgets('알람이 없으면 길게 누르기 안내도 없다', (tester) async {
    when(() => useCase.list()).thenAnswer((_) async => []);
    await pump(tester);

    expect(find.byKey(const Key('alarm-long-press-hint')), findsNothing);
  });

  testWidgets('요약 카드는 가장 먼저 울릴 알람의 남은 시간 · 날 · 시각 · 라벨', (tester) async {
    when(() => useCase.list()).thenAnswer((_) async => [weekday, off]);
    when(() => useCase.nextRings()).thenAnswer((_) async => {1: DateTime(2026, 9, 28, 7)});
    await pump(tester);

    expect(find.text('다음 알람'), findsOneWidget);
    expect(find.text('7시간 12분 뒤'), findsOneWidget); // 카드만 — 반복 행은 요일 점
    expect(find.text('내일 (월) 오전 7:00 · 출근'), findsOneWidget);
  });

  testWidgets('시각이 같으면 id 가 작은 알람의 라벨, 라벨이 없으면 생략', (tester) async {
    final at = DateTime(2026, 9, 28, 7);
    when(() => useCase.list()).thenAnswer(
      (_) async => [
        const Alarm(id: 3, hour: 7, minute: 0, label: '셋'),
        const Alarm(id: 2, hour: 7, minute: 0),
      ],
    );
    when(() => useCase.nextRings()).thenAnswer((_) async => {3: at, 2: at});
    await pump(tester);

    expect(find.text('내일 (월) 오전 7:00'), findsOneWidget);
  });

  testWidgets('알람이 모두 꺼져 있으면 카드에 한 줄만', (tester) async {
    when(() => useCase.list()).thenAnswer((_) async => [off]);
    await pump(tester);

    expect(find.text('켜진 알람이 없어요'), findsOneWidget);
    expect(find.text('다음 알람'), findsNothing);
  });

  testWidgets('켜진 알람인데 예약이 없으면(권한 거부) 배너가 카드 위, 카드는 예약 없음 · 권한 안내, 행 셋째 줄 없음', (tester) async {
    when(() => useCase.list()).thenAnswer((_) async => [weekday, off]);
    when(() => useCase.nextRings()).thenAnswer((_) async => {});
    when(exactAlarm.check).thenAnswer((_) async => PermissionStatus.denied);
    await pump(tester);

    final banner = find.text('알람이 울리지 않을 수 있어요');
    final card = find.byType(AlarmSummaryCard);
    expect(banner, findsOneWidget);
    expect(tester.getTopLeft(banner).dy, lessThan(tester.getTopLeft(card).dy));
    expect(find.descendant(of: card, matching: find.text('예약된 알람이 없어요')), findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('권한을 확인하세요')), findsOneWidget);
    expect(find.text('켜진 알람이 없어요'), findsNothing);
    expect(find.text('다음 알람'), findsNothing);
    expect(
      find.descendant(of: find.byType(AlarmTile), matching: find.textContaining('뒤')),
      findsNothing,
    );
  });

  testWidgets('행은 둥근 카드 — 반복은 제목 · 요약 · 요일 점, 한 번은 모래시계 줄, 행 사이 간격', (tester) async {
    final soon = Alarm(id: 4, hour: 1, minute: 13, oneShotAt: DateTime(2026, 9, 28, 1, 13));
    when(() => useCase.list()).thenAnswer((_) async => [weekday, off, soon]);
    // 꺼진 알람은 use case 가 키를 주지 않지만, 화면도 켜진 알람에만 남은 시간을 둔다.
    when(() => useCase.nextRings()).thenAnswer(
      (_) async => {
        1: DateTime(2026, 9, 28, 7),
        2: DateTime(2026, 9, 28, 9, 30),
        4: DateTime(2026, 9, 28, 1, 13),
      },
    );
    await pump(tester);

    final rows = find.byType(AlarmTile);
    Finder inRow(int i, Finder f) => find.descendant(of: rows.at(i), matching: f);
    // 켜진 알람이 남은 시간 순으로 먼저, 꺼진 알람이 아래.
    expect(inRow(0, find.text('한 번 · 1시간 25분 뒤')), findsOneWidget);
    expect(inRow(0, find.byIcon(Icons.hourglass_bottom)), findsOneWidget);
    expect(inRow(1, find.text('오전 7:00')), findsOneWidget);
    expect(inRow(1, find.text('출근 · 평일')), findsOneWidget);
    expect(inRow(1, find.byType(WeekdayDots)), findsOneWidget);
    expect(inRow(1, find.textContaining('뒤')), findsNothing);
    expect(inRow(2, find.text('오전 9:30')), findsOneWidget);
    expect(inRow(2, find.text('한 번')), findsOneWidget);
    expect(inRow(2, find.textContaining('뒤')), findsNothing);
    final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
    expect(switches.map((s) => s.value), [true, true, false]);
    expect(tester.getTopLeft(rows.at(1)).dy - tester.getBottomLeft(rows.at(0)).dy, AppSpacing.sm);
  });

  testWidgets('켜면 use case 를 부르고 스낵바를 띄우며 카드 · 행 시간이 함께 바뀐다', (tester) async {
    final on = off.copyWith(enabled: true, oneShotAt: DateTime(2026, 9, 28, 9, 30));
    when(() => useCase.list()).thenAnswer((_) async => [off]);
    when(() => useCase.toggle(2, enabled: true)).thenAnswer((_) async {
      when(() => useCase.list()).thenAnswer((_) async => [on]);
      when(() => useCase.nextRings()).thenAnswer((_) async => {2: DateTime(2026, 9, 28, 9, 30)});
      return on;
    });
    await pump(tester);
    expect(find.text('켜진 알람이 없어요'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    verify(() => useCase.toggle(2, enabled: true)).called(1);
    verify(notification.ensure).called(1);
    expect(find.text('9시간 42분 뒤에 울려요'), findsOneWidget);
    expect(find.text('켜진 알람이 없어요'), findsNothing);
    expect(find.text('9시간 42분 뒤'), findsOneWidget);
    expect(find.text('한 번 · 9시간 42분 뒤'), findsOneWidget);
    expect(find.text('내일 (월) 오전 9:30'), findsOneWidget);
  });

  testWidgets('끄면 카드가 다음 알람으로 넘어가고 그 행의 남은 시간이 사라진다', (tester) async {
    const late = Alarm(id: 3, hour: 8, minute: 0, label: '회의', repeat: {Weekday.mon});
    when(() => useCase.list()).thenAnswer((_) async => [weekday, late]);
    when(
      () => useCase.nextRings(),
    ).thenAnswer((_) async => {1: DateTime(2026, 9, 28, 7), 3: DateTime(2026, 9, 28, 8)});
    when(() => useCase.toggle(1, enabled: false)).thenAnswer((_) async {
      when(() => useCase.list()).thenAnswer((_) async => [weekday.copyWith(enabled: false), late]);
      when(() => useCase.nextRings()).thenAnswer((_) async => {3: DateTime(2026, 9, 28, 8)});
      return weekday.copyWith(enabled: false);
    });
    await pump(tester);
    expect(find.text('내일 (월) 오전 7:00 · 출근'), findsOneWidget);

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();

    expect(find.text('내일 (월) 오전 8:00 · 회의'), findsOneWidget);
    expect(find.text('7시간 12분 뒤'), findsNothing);
    expect(find.text('8시간 12분 뒤'), findsOneWidget);
  });

  testWidgets('스위치 저장이 실패하면 스위치가 돌아오고 오류 스낵바', (tester) async {
    when(() => useCase.list()).thenAnswer((_) async => [off]);
    when(() => useCase.toggle(2, enabled: true)).thenThrow(StateError('x'));
    await pump(tester);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(find.text('알람을 저장하지 못했어요'), findsOneWidget);
    expect(find.textContaining('뒤에 울려요'), findsNothing);
  });

  testWidgets('자정 tick 에서 카드의 내일이 오늘로 바뀐다', (tester) async {
    final clock = _MutableClock(DateTime(2026, 9, 27, 23, 59)); // 일요일
    await getIt.unregister<Clock>();
    getIt.registerSingleton<Clock>(clock);
    await cubit.close();
    cubit = AlarmListCubit(useCase, permissions, clock, holidays);
    when(() => useCase.list()).thenAnswer((_) async => [weekday]);
    when(() => useCase.nextRings()).thenAnswer((_) async => {1: DateTime(2026, 9, 28, 7)});
    await pump(tester);
    expect(find.text('내일 (월) 오전 7:00 · 출근'), findsOneWidget);
    expect(find.text('7시간 1분 뒤'), findsOneWidget);

    clock.value = DateTime(2026, 9, 28);
    await cubit.tick();
    await tester.pump();

    expect(find.text('오늘 (월) 오전 7:00 · 출근'), findsOneWidget);
    expect(find.text('7시간 뒤'), findsOneWidget);
  });

  testWidgets('행을 누르면 그 알람으로 편집을 열고, 저장 결과로 이 탭에 스낵바', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    when(() => useCase.list()).thenAnswer((_) async => [weekday, off]);
    when(() => useCase.nextRings()).thenAnswer((_) async => {1: DateTime(2026, 9, 28, 7)});
    registerFallbackValue(Alarm.draft());
    when(() => useCase.save(any())).thenAnswer((i) async => i.positionalArguments.single as Alarm);
    await pump(tester);

    await tester.tap(find.text('오전 7:00'));
    await tester.pumpAndSettle();
    expect(find.text('알람 수정'), findsOneWidget);
    expect(find.widgetWithText(TextField, '출근'), findsOneWidget);

    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    final saved = verify(() => useCase.save(captureAny())).captured.single as Alarm;
    expect(saved.id, 1);
    expect(find.byType(AlarmEditPage), findsNothing);
    // 일요일 23:48 → 월요일 07:00. ＋ 를 가진 Scaffold 의 맨 아래에 뜨고 ＋ 는 그 위로 비킨다.
    expect(find.widgetWithText(SnackBar, '7시간 12분 뒤에 울려요'), findsOneWidget);
    final snack = tester.getRect(
      find.descendant(of: find.byType(AppSnackBarCard), matching: find.byType(Material)).first,
    );
    final fab = tester.getRect(find.byType(FloatingActionButton));
    expect(fab.overlaps(snack), isFalse, reason: '$fab ∩ $snack');
    expect(fab.bottom, lessThan(snack.top));
  });

  group('건너뛰기', () {
    final skipped = weekday.copyWith(skippedAt: DateTime(2026, 9, 28, 7));

    testWidgets('반복 알람 행을 길게 누르면 시트 → 다음 알람 건너뛰기 → 건너뜀 칩', (tester) async {
      when(() => useCase.list()).thenAnswer((_) async => [weekday]);
      when(() => useCase.nextRings()).thenAnswer((_) async => {1: DateTime(2026, 9, 28, 7)});
      when(() => useCase.skipNext(1)).thenAnswer((_) async {
        when(() => useCase.list()).thenAnswer((_) async => [skipped]);
        when(() => useCase.nextRings()).thenAnswer((_) async => {1: DateTime(2026, 9, 29, 7)});
        return skipped;
      });
      await pump(tester);
      expect(find.text('건너뜀'), findsNothing);

      await tester.longPress(find.text('오전 7:00'));
      await tester.pumpAndSettle();
      expect(find.text('다음 알람 건너뛰기'), findsOneWidget);
      expect(find.text('내일 (월) 오전 7:00'), findsWidgets);

      await tester.tap(find.text('다음 알람 건너뛰기'));
      await tester.pumpAndSettle();

      verify(() => useCase.skipNext(1)).called(1);
      expect(find.text('다음 알람 건너뛰기'), findsNothing);
      expect(find.text('건너뜀'), findsOneWidget);
    });

    testWidgets('건너뛴 알람을 길게 누르면 건너뛰기 취소', (tester) async {
      when(() => useCase.list()).thenAnswer((_) async => [skipped]);
      when(() => useCase.unskip(1)).thenAnswer((_) async => weekday);
      await pump(tester);

      await tester.longPress(find.text('오전 7:00'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('건너뛰기 취소'));
      await tester.pumpAndSettle();

      verify(() => useCase.unskip(1)).called(1);
      verifyNever(() => useCase.skipNext(any()));
    });

    testWidgets('모든 알람 행을 길게 누를 수 있다(한 번 · 꺼진 반복 포함)', (tester) async {
      when(
        () => useCase.list(),
      ).thenAnswer((_) async => [off, weekday.copyWith(id: 5, hour: 8, enabled: false)]);
      await pump(tester);

      final tiles = tester.widgetList<AlarmTile>(find.byType(AlarmTile)).toList();
      expect([for (final t in tiles) (t.alarm.id, t.onLongPress != null)], [(5, true), (2, true)]);
    });

    testWidgets('시트를 그냥 닫으면 아무것도 하지 않는다', (tester) async {
      when(() => useCase.list()).thenAnswer((_) async => [weekday]);
      await pump(tester);

      await tester.longPress(find.text('오전 7:00'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      verifyNever(() => useCase.skipNext(any()));
      verifyNever(() => useCase.unskip(any()));
    });

    testWidgets('건너뛰기가 실패하면 오류 스낵바', (tester) async {
      when(() => useCase.list()).thenAnswer((_) async => [weekday]);
      when(() => useCase.skipNext(1)).thenThrow(StateError('x'));
      await pump(tester);

      await tester.longPress(find.text('오전 7:00'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('다음 알람 건너뛰기'));
      await tester.pumpAndSettle();

      expect(find.text('알람을 저장하지 못했어요'), findsOneWidget);
    });

    testWidgets('다음 울림이 24시간 안 공휴일이면 공휴일 칩, 누르면 건너뛰기 시트', (tester) async {
      holidays.days[DateTime(2026, 9, 28)] = '대체공휴일';
      when(() => useCase.list()).thenAnswer((_) async => [weekday]);
      when(() => useCase.nextRings()).thenAnswer((_) async => {1: DateTime(2026, 9, 28, 7)});
      when(() => useCase.skipNext(1)).thenAnswer((_) async => skipped);
      await pump(tester);

      await tester.tap(find.text('공휴일'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('다음 알람 건너뛰기'));
      await tester.pumpAndSettle();

      verify(() => useCase.skipNext(1)).called(1);
      expect(find.byType(AlarmEditPage), findsNothing);
    });
  });

  group('알람 메뉴', () {
    testWidgets('[복제] 는 같은 설정의 새 알람 편집을 열고, 저장하면 새 알람으로 · 스낵바', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final skipped = weekday.copyWith(skippedAt: DateTime(2026, 9, 28, 7));
      when(() => useCase.list()).thenAnswer((_) async => [skipped]);
      registerFallbackValue(Alarm.draft());
      when(
        () => useCase.save(any()),
      ).thenAnswer((i) async => (i.positionalArguments.single as Alarm).copyWith(id: 7));
      await pump(tester);

      await tester.longPress(find.text('오전 7:00'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('복제'));
      await tester.pumpAndSettle();

      expect(find.byType(AlarmEditPage), findsOneWidget);
      expect(find.text('반복 알람'), findsOneWidget); // 새 알람 제목
      expect(find.widgetWithText(TextField, '출근'), findsOneWidget);
      verifyNever(() => useCase.save(any()));

      await tester.tap(find.text('저장'));
      await tester.pumpAndSettle();

      final saved = verify(() => useCase.save(captureAny())).captured.single as Alarm;
      expect(saved, weekday.copyWith(id: Alarm.unsavedId));
      expect(find.byType(AlarmEditPage), findsNothing);
      expect(find.widgetWithText(SnackBar, '7시간 12분 뒤에 울려요'), findsOneWidget);
    });

    testWidgets('한 번 알람의 [복제] 는 새 한 번 알람 편집(0분 뒤)', (tester) async {
      when(() => useCase.list()).thenAnswer(
        (_) async => [off.copyWith(label: '약', oneShotAt: DateTime(2026, 9, 27, 9, 30))],
      );
      await pump(tester);

      await tester.longPress(find.text('오전 9:30'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('복제'));
      await tester.pumpAndSettle();

      expect(find.text('한 번 알람'), findsOneWidget);
      expect(find.text('0분 뒤'), findsOneWidget);
      expect(find.widgetWithText(TextField, '약'), findsOneWidget);
    });

    testWidgets('아직 오지 않은 한 번 알람의 [복제] 는 같은 날짜 · 시각으로 연다', (tester) async {
      when(() => useCase.list()).thenAnswer(
        (_) async => [off.copyWith(label: '약', oneShotAt: DateTime(2026, 9, 28, 9, 30))],
      );
      await pump(tester);

      await tester.longPress(find.text('오전 9:30'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('복제'));
      await tester.pumpAndSettle();

      expect(find.text('한 번 알람'), findsOneWidget);
      expect(find.text('내일 (월) 오전 9:30에 울림'), findsOneWidget);
      expect(find.text('0분 뒤'), findsNothing);
    });

    Future<void> deleteRow(WidgetTester tester, String time) async {
      await tester.longPress(find.text(time));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();
    }

    /// 저장된 목록을 흉내 낸다 — delete · restore 가 [list] 에 반영된다.
    List<Alarm> stubStore(List<Alarm> initial) {
      final stored = [...initial];
      when(() => useCase.list()).thenAnswer((_) async => [...stored]);
      when(() => useCase.delete(any())).thenAnswer((call) async {
        final id = call.positionalArguments.single as int;
        final alarm = stored.firstWhere((a) => a.id == id);
        stored.remove(alarm);
        return (alarm: alarm, snoozed: const <SnoozedRing>[]);
      });
      when(() => useCase.restore(any())).thenAnswer((call) async {
        final (:alarm, snoozed: _) = call.positionalArguments.single as DeletedAlarm;
        stored.add(alarm);
        return (alarm: alarm, scheduled: true);
      });
      return stored;
    }

    testWidgets('[삭제] 는 확인 없이 바로 지우고 되돌리기 스낵바를 띄운다', (tester) async {
      stubStore([weekday, off]);
      await pump(tester);

      await deleteRow(tester, '오전 9:30');

      expect(find.text('알람을 삭제할까요?'), findsNothing);
      verify(() => useCase.delete(2)).called(1);
      expect(find.text('오전 9:30'), findsNothing);
      expect(find.text('알람을 삭제했어요'), findsOneWidget);
      expect(find.text('되돌리기'), findsOneWidget);
    });

    testWidgets('[되돌리기] 는 지운 알람을 그대로 되돌린다', (tester) async {
      stubStore([weekday, off]);
      await pump(tester);

      await deleteRow(tester, '오전 9:30');
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();

      verify(() => useCase.restore((alarm: off, snoozed: const <SnoozedRing>[]))).called(1);
      expect(find.text('오전 9:30'), findsOneWidget);
      expect(find.text('알람을 되돌렸어요'), findsOneWidget);
    });

    /// 행을 눌러 연 편집 화면에서 지운다(앱바 ⋮ → 삭제).
    Future<void> deleteInEdit(WidgetTester tester, String time) async {
      await tester.tap(find.text(time));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: find.byType(AlarmEditPage), matching: find.byTooltip('더보기')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();
      expect(find.byType(AlarmEditPage), findsNothing);
      // 셸은 위에 얹힌 화면이 걷히면 다시 읽는다.
      await cubit.load();
      await tester.pumpAndSettle();
    }

    Future<void> tallScreen(WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
    }

    testWidgets('편집 화면에서 지워도 목록에 같은 스낵바가 뜨고 되돌릴 수 있다', (tester) async {
      await tallScreen(tester);
      final stored = stubStore([weekday, off]);
      await pump(tester);

      await deleteInEdit(tester, '오전 7:00');
      expect(find.text('오전 7:00'), findsNothing);
      expect(find.widgetWithText(SnackBar, '알람을 삭제했어요'), findsOneWidget);

      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();

      expect(stored, [off, weekday]);
      expect(find.text('오전 7:00'), findsOneWidget);
    });

    testWidgets('편집 화면과 목록에서 이어 지우면 함께 되돌린다', (tester) async {
      await tallScreen(tester);
      final stored = stubStore([weekday, off]);
      await pump(tester);

      await deleteInEdit(tester, '오전 7:00');
      await deleteRow(tester, '오전 9:30');
      expect(find.text('알람 2개를 삭제했어요'), findsOneWidget);
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();

      expect(stored.map((a) => a.id), unorderedEquals([1, 2]));
    });

    testWidgets('마지막 알람을 지워 빈 화면이 돼도 되돌릴 수 있다', (tester) async {
      stubStore([off]);
      await pump(tester);

      await deleteRow(tester, '오전 9:30');
      expect(find.text('알람이 없어요'), findsOneWidget);
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();

      expect(find.text('오전 9:30'), findsOneWidget);
    });

    testWidgets('연달아 지우면 개수를 세고, 한 번에 모두 되돌린다', (tester) async {
      final stored = stubStore([weekday, off]);
      await pump(tester);

      await deleteRow(tester, '오전 9:30');
      await deleteRow(tester, '오전 7:00');
      expect(find.text('알람 2개를 삭제했어요'), findsOneWidget);

      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();

      expect(stored.map((a) => a.id), unorderedEquals([1, 2]));
      expect(find.text('오전 7:00'), findsOneWidget);
      expect(find.text('오전 9:30'), findsOneWidget);
      expect(find.text('알람 2개를 되돌렸어요'), findsOneWidget);
    });

    testWidgets('스낵바는 시간이 지나면 닫히고, 그 뒤에 지운 것은 따로 센다', (tester) async {
      final stored = stubStore([weekday, off]);
      await pump(tester);

      await deleteRow(tester, '오전 9:30');
      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();
      expect(find.text('되돌리기'), findsNothing);

      await deleteRow(tester, '오전 7:00');
      expect(find.text('알람을 삭제했어요'), findsOneWidget);
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();

      expect(stored, [weekday]);
    });

    testWidgets('X 로 닫으면 다음 삭제는 따로 센다', (tester) async {
      stubStore([weekday, off]);
      await pump(tester);

      await deleteRow(tester, '오전 9:30');
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      await deleteRow(tester, '오전 7:00');

      expect(find.text('알람을 삭제했어요'), findsOneWidget);
    });

    testWidgets('되돌리기가 실패하면 오류 · 다시 시도로 되돌린다', (tester) async {
      final stored = stubStore([weekday, off]);
      await pump(tester);

      await deleteRow(tester, '오전 9:30');
      when(() => useCase.restore(any())).thenThrow(StateError('x'));
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();
      expect(find.text('알람을 되돌리지 못했어요'), findsOneWidget);

      when(() => useCase.restore(any())).thenAnswer((_) async {
        stored.add(off);
        return (alarm: off, scheduled: true);
      });
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();

      expect(find.text('오전 9:30'), findsOneWidget);
      expect(find.text('알람을 되돌렸어요'), findsOneWidget);
    });

    testWidgets('되돌리지 못한 알람은 다음에 지운 알람과 함께 되돌릴 수 있다', (tester) async {
      final stored = stubStore([weekday, off]);
      await pump(tester);

      await deleteRow(tester, '오전 9:30');
      when(() => useCase.restore(any())).thenThrow(StateError('x'));
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();
      await deleteRow(tester, '오전 7:00');
      expect(find.text('알람 2개를 삭제했어요'), findsOneWidget);

      when(() => useCase.restore(any())).thenAnswer((call) async {
        final (:alarm, snoozed: _) = call.positionalArguments.single as DeletedAlarm;
        stored.add(alarm);
        return (alarm: alarm, scheduled: true);
      });
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();

      expect(stored.map((a) => a.id), unorderedEquals([1, 2]));
    });

    testWidgets('되돌리는 사이 또 지우면 그 되돌리기 스낵바를 밀어내지 않는다', (tester) async {
      final stored = stubStore([weekday, off]);
      await pump(tester);
      final restoring = Completer<RestoredAlarm>();
      when(() => useCase.restore(any())).thenAnswer((_) => restoring.future);

      await deleteRow(tester, '오전 9:30');
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();
      await deleteRow(tester, '오전 7:00');
      stored.add(off);
      restoring.complete((alarm: off, scheduled: true));
      await tester.pumpAndSettle();

      expect(find.text('오전 9:30'), findsOneWidget);
      expect(find.text('알람을 삭제했어요'), findsOneWidget);
      expect(find.text('되돌리기'), findsOneWidget);
    });

    testWidgets('되돌렸지만 예약하지 못했으면 오류 스낵바', (tester) async {
      stubStore([weekday]);
      await pump(tester);

      await deleteRow(tester, '오전 7:00');
      when(
        () => useCase.restore(any()),
      ).thenAnswer((_) async => (alarm: weekday, scheduled: false));
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();

      expect(find.text('알람은 되돌렸지만 예약하지 못했어요. 앱을 다시 열면 다시 예약해요'), findsOneWidget);
    });

    testWidgets('되돌리는 사이 시각이 지났으면 꺼진 채 되돌렸다고 알린다', (tester) async {
      final oneShot = Alarm(id: 3, hour: 23, minute: 49, oneShotAt: DateTime(2026, 9, 27, 23, 49));
      stubStore([oneShot]);
      await pump(tester);

      await deleteRow(tester, '오후 11:49');
      when(
        () => useCase.restore(any()),
      ).thenAnswer((_) async => (alarm: oneShot.copyWith(enabled: false), scheduled: true));
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();

      expect(find.text('울릴 시각이 지난 알람은 꺼진 채로 되돌렸어요'), findsOneWidget);
    });

    testWidgets('삭제가 실패하면 오류 스낵바', (tester) async {
      when(() => useCase.list()).thenAnswer((_) async => [off]);
      when(() => useCase.delete(2)).thenThrow(StateError('x'));
      await pump(tester);

      await tester.longPress(find.text('오전 9:30'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();

      expect(find.text('알람을 저장하지 못했어요'), findsOneWidget);
      expect(find.text('되돌리기'), findsNothing);
    });
  });

  testWidgets('켜면 행이 켜진 묶음의 제자리로 올라가고 행 상태가 섞이지 않는다', (tester) async {
    const evening = Alarm(id: 3, hour: 20, minute: 0, repeat: {...Weekday.values});
    const early = Alarm(id: 4, hour: 5, minute: 0, repeat: {...Weekday.values}, enabled: false);
    final eveningAt = DateTime(2026, 9, 28, 20);
    when(() => useCase.list()).thenAnswer((_) async => [early, evening]);
    when(() => useCase.nextRings()).thenAnswer((_) async => {3: eveningAt});
    when(() => useCase.toggle(4, enabled: true)).thenAnswer((_) async {
      final on = early.copyWith(enabled: true);
      when(() => useCase.list()).thenAnswer((_) async => [on, evening]);
      when(
        () => useCase.nextRings(),
      ).thenAnswer((_) async => {3: eveningAt, 4: DateTime(2026, 9, 28, 5)});
      return on;
    });
    await pump(tester);

    List<int> rows() {
      final tiles = tester.widgetList<AlarmTile>(find.byType(AlarmTile)).toList();
      return [for (final t in tiles) t.alarm.id];
    }

    expect(rows(), [3, 4]);
    final element = tester.element(
      find.byWidgetPredicate((w) => w is AlarmTile && w.alarm.id == 4),
    );
    await tester.tap(find.byType(Switch).last);
    await tester.pumpAndSettle();

    expect(rows(), [4, 3]);
    expect(
      tester.element(find.byWidgetPredicate((w) => w is AlarmTile && w.alarm.id == 4)),
      same(element),
    );
    expect(tester.widgetList<Switch>(find.byType(Switch)).map((s) => s.value), [true, true]);
  });

  testWidgets('openAlarmHistory 는 기록 화면을 연다', (tester) async {
    when(() => useCase.list()).thenAnswer((_) async => [weekday]);
    final archive = _MockRingArchive();
    final archiver = _MockRingArchiver();
    when(() => archiver.archive()).thenAnswer((_) async {});
    when(
      () => archive.read(
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async => []);
    getIt
      ..registerSingleton<RingArchiver>(archiver)
      ..registerSingleton<RingArchive>(archive);
    await pump(tester);

    await tester.tap(find.byTooltip('울림 기록'));
    await tester.pumpAndSettle();

    expect(find.byType(AlarmHistoryPage), findsOneWidget);
    expect(find.text('아직 기록이 없어요'), findsOneWidget);
  });

  group('쉬는 기간', () {
    // 기준 시각은 일 9-27 23:48.
    final today = AlarmPause(from: DateTime(2026, 9, 27), until: DateTime(2026, 9, 27));

    testWidgets('[알람 쉬기](AlarmPauseAction) → 시트 → 오늘만 → 저장 · 카드 위 배너', (tester) async {
      when(() => useCase.list()).thenAnswer((_) async => [weekday]);
      when(() => useCase.setPause(today)).thenAnswer((_) async {
        when(() => useCase.pause()).thenAnswer((_) async => today);
      });
      await pump(tester);
      expect(find.text('그만 쉬기'), findsNothing);

      await tester.tap(find.byTooltip('알람 쉬기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('오늘만'));
      await tester.pumpAndSettle();

      verify(() => useCase.setPause(today)).called(1);
      expect(find.text('오늘 (일)까지 알람을 쉬어요'), findsOneWidget);
      expect(find.text('그만 쉬기'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('그만 쉬기')).dy,
        lessThan(tester.getTopLeft(find.byType(AlarmSummaryCard)).dy),
      );
    });

    testWidgets('쉬는 중의 알람 메뉴는 기간 뒤 실제로 울릴 회차를 건너뛰기로 보인다', (tester) async {
      final monday = AlarmPause(from: DateTime(2026, 9, 28), until: DateTime(2026, 9, 28));
      when(() => useCase.list()).thenAnswer((_) async => [weekday]);
      when(() => useCase.nextRings()).thenAnswer((_) async => {1: DateTime(2026, 9, 29, 7)});
      when(() => useCase.pause()).thenAnswer((_) async => monday);
      await pump(tester);

      await tester.longPress(find.text('오전 7:00'));
      await tester.pumpAndSettle();

      final sheet = find.byType(BottomSheet);
      expect(find.descendant(of: sheet, matching: find.text('다음 알람 건너뛰기')), findsOneWidget);
      expect(
        find.descendant(of: sheet, matching: find.textContaining('9월 29일 (화)')),
        findsOneWidget,
      );
      expect(find.descendant(of: sheet, matching: find.text('내일 (월) 오전 7:00')), findsNothing);
    });

    testWidgets('시작이 뒤면 시작 · 끝을 함께 보인다', (tester) async {
      when(() => useCase.list()).thenAnswer((_) async => [weekday]);
      when(() => useCase.pause()).thenAnswer(
        (_) async => AlarmPause(from: DateTime(2026, 9, 28), until: DateTime(2026, 10, 2)),
      );
      await pump(tester);

      expect(find.text('내일 (월)부터 10월 2일 (금)까지 알람을 쉬어요'), findsOneWidget);
    });

    testWidgets('쉬는 기간이 모든 회차를 덮어 예약이 없으면 권한 안내 대신 예약 없음만', (tester) async {
      when(() => useCase.list()).thenAnswer((_) async => [weekday]);
      when(() => useCase.nextRings()).thenAnswer((_) async => {});
      when(() => useCase.pause()).thenAnswer(
        (_) async => AlarmPause(from: DateTime(2026, 9, 27), until: DateTime(2026, 10, 31)),
      );
      await pump(tester);

      expect(find.text('예약된 알람이 없어요'), findsOneWidget);
      expect(find.text('권한을 확인하세요'), findsNothing);
    });

    testWidgets('쉬는 기간 때문에 예약이 없는 알람 행에 쉬는 중을 보인다', (tester) async {
      final pausedOneShot = Alarm(
        id: 3,
        hour: 23,
        minute: 58,
        oneShotAt: DateTime(2026, 9, 27, 23, 58),
      );
      when(() => useCase.list()).thenAnswer((_) async => [weekday, pausedOneShot]);
      when(() => useCase.nextRings()).thenAnswer((_) async => {});
      when(() => useCase.pause()).thenAnswer(
        (_) async => AlarmPause(from: DateTime(2026, 9, 27), until: DateTime(2026, 10, 31)),
      );
      await pump(tester);

      final rows = find.byType(AlarmTile);
      expect(find.descendant(of: rows.at(1), matching: find.text('쉬는 중')), findsOneWidget);
      expect(find.descendant(of: rows.at(0), matching: find.text('한 번 · 쉬는 중')), findsOneWidget);
    });

    testWidgets('쉬는 중에 그 기간 안의 한 번 알람을 저장하면 울리지 않는다고 스낵바', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      registerFallbackValue(Alarm.draft());
      when(() => useCase.list()).thenAnswer((_) async => [weekday]);
      when(() => useCase.pause()).thenAnswer((_) async => today);
      when(
        () => useCase.save(any()),
      ).thenAnswer((i) async => (i.positionalArguments.single as Alarm).copyWith(id: 3));
      await pump(tester);

      await tester.tap(find.byTooltip('알람 추가'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('한 번'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+5분'));
      await tester.pump();
      await tester.tap(find.text('저장'));
      await tester.pumpAndSettle();

      expect(find.byType(AlarmEditPage), findsNothing);
      expect(find.widgetWithText(SnackBar, '쉬는 기간이라 울리지 않아요'), findsOneWidget);
      expect(find.textContaining('뒤에 울려요'), findsNothing);
    });

    testWidgets('알람이 없어도 쉬는 중이면 배너', (tester) async {
      when(() => useCase.list()).thenAnswer((_) async => []);
      when(() => useCase.pause()).thenAnswer((_) async => today);
      await pump(tester);

      expect(find.text('오늘 (일)까지 알람을 쉬어요'), findsOneWidget);
    });

    testWidgets('[그만 쉬기] 는 기간을 지우고 배너를 걷는다', (tester) async {
      when(() => useCase.list()).thenAnswer((_) async => [weekday]);
      when(() => useCase.pause()).thenAnswer((_) async => today);
      when(() => useCase.setPause(null)).thenAnswer((_) async {
        when(() => useCase.pause()).thenAnswer((_) async => null);
      });
      await pump(tester);

      await tester.tap(find.text('그만 쉬기'));
      await tester.pumpAndSettle();

      verify(() => useCase.setPause(null)).called(1);
      expect(find.text('오늘 (일)까지 알람을 쉬어요'), findsNothing);
    });

    testWidgets('시트를 그냥 닫으면 저장하지 않는다', (tester) async {
      registerFallbackValue(today);
      when(() => useCase.list()).thenAnswer((_) async => [weekday]);
      await pump(tester);

      await tester.tap(find.byTooltip('알람 쉬기'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      verifyNever(() => useCase.setPause(any()));
    });

    testWidgets('저장이 실패하면 오류 스낵바', (tester) async {
      when(() => useCase.list()).thenAnswer((_) async => [weekday]);
      when(() => useCase.setPause(today)).thenThrow(StateError('x'));
      await pump(tester);

      await tester.tap(find.byTooltip('알람 쉬기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('오늘만'));
      await tester.pumpAndSettle();

      expect(find.text('알람을 저장하지 못했어요'), findsOneWidget);
    });
  });

  testWidgets('꺼진 알람 행은 흐리게, 켜진 행은 그대로', (tester) async {
    when(() => useCase.list()).thenAnswer((_) async => [weekday, off]);
    await pump(tester);

    final disabled = Theme.of(
      tester.element(find.byType(AlarmListPage)),
    ).colorScheme.onSurfaceVariant;
    Color? colorOf(String text) => tester.widget<Text>(find.text(text)).style?.color;
    expect(colorOf('오전 9:30'), disabled);
    expect(colorOf('한 번'), disabled);
    expect(colorOf('오전 7:00'), isNot(disabled));
    expect(colorOf('출근 · 평일'), isNot(disabled));
  });

  testWidgets('요약 카드는 누를 수 없다', (tester) async {
    when(() => useCase.list()).thenAnswer((_) async => [weekday]);
    when(() => useCase.nextRings()).thenAnswer((_) async => {1: DateTime(2026, 9, 28, 7)});
    await pump(tester);

    final card = find.byType(AlarmSummaryCard);
    expect(
      find.descendant(
        of: card,
        matching: find.byWidgetPredicate((w) => w is InkWell || w is GestureDetector),
      ),
      findsNothing,
    );
    await tester.tap(find.text('다음 알람'));
    await tester.pumpAndSettle();
    expect(find.byType(AlarmEditPage), findsNothing);
  });

  group('분 경계 타이머', () {
    late _TickCountingCubit spy;
    late ValueNotifier<bool> visible;

    Future<void> pumpSpy(WidgetTester tester) async {
      await getIt.unregister<Clock>();
      final clock = _FixedClock(DateTime(2026, 9, 27, 23, 48, 20));
      getIt.registerSingleton<Clock>(clock);
      when(() => useCase.list()).thenAnswer((_) async => [weekday]);
      spy = _TickCountingCubit(useCase, permissions, clock, holidays);
      await spy.load();
      visible = ValueNotifier(true);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<AlarmListCubit>.value(
            value: spy,
            child: ValueListenableBuilder(
              valueListenable: visible,
              builder: (_, enabled, child) => TickerMode(enabled: enabled, child: child!),
              child: AlarmListPage(onOpenSettings: () {}),
            ),
          ),
        ),
      );
    }

    tearDown(() async {
      await spy.close();
      visible.dispose();
    });

    testWidgets('다음 분 0초에 한 번, 그 뒤 1분마다 tick', (tester) async {
      await pumpSpy(tester);
      expect(spy.ticks, 0);

      await tester.pump(const Duration(seconds: 39));
      expect(spy.ticks, 0);
      await tester.pump(const Duration(seconds: 1)); // 23:49:00
      expect(spy.ticks, 1);
      await tester.pump(const Duration(seconds: 59));
      expect(spy.ticks, 1);
      await tester.pump(const Duration(seconds: 1)); // 23:50:00
      expect(spy.ticks, 2);
      await tester.pump(const Duration(minutes: 3));
      expect(spy.ticks, 5);
    });

    testWidgets('가려져 있으면 건너뛰고, 다시 보이면 바로 tick', (tester) async {
      await pumpSpy(tester);
      visible.value = false;
      await tester.pump();

      await tester.pump(const Duration(minutes: 2));
      expect(spy.ticks, 0);

      visible.value = true;
      await tester.pump();
      expect(spy.ticks, 1);
      await tester.pump(const Duration(minutes: 1));
      expect(spy.ticks, 2);
    });
  });

  testWidgets('목록을 읽지 못하면 계속 돌지 않고 오류 안내, 다시 시도하면 다시 읽는다', (tester) async {
    when(() => useCase.list()).thenThrow(const FormatException('corrupt'));
    await pump(tester);

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('알람을 불러오지 못했어요'), findsOneWidget);

    when(() => useCase.list()).thenAnswer((_) async => [weekday]);
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();

    expect(find.text('알람을 불러오지 못했어요'), findsNothing);
    expect(find.text('출근 · 평일'), findsOneWidget);
  });

  testWidgets('권한이 없으면 경고 배너, 누르면 알람 설정으로', (tester) async {
    when(() => useCase.list()).thenAnswer((_) async => [weekday]);
    when(exactAlarm.check).thenAnswer((_) async => PermissionStatus.denied);
    var opened = false;
    await pump(tester, onOpenSettings: () => opened = true);

    await tester.tap(find.text('알람이 울리지 않을 수 있어요'));
    expect(opened, isTrue);
  });

  testWidgets('FAB → 종류 시트 → 한 번이면 한 번 알람 편집', (tester) async {
    when(() => useCase.list()).thenAnswer((_) async => []);
    await pump(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('어떤 알람을 만들까요'), findsOneWidget);
    await tester.tap(find.text('한 번'));
    await tester.pumpAndSettle();

    expect(find.byType(AlarmEditPage), findsOneWidget);
    expect(find.text('한 번 알람'), findsOneWidget);
    expect(find.text('0분 뒤'), findsOneWidget);
  });

  testWidgets('FAB → 종류 시트 → 반복이면 평일로 시작하는 반복 알람 편집', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    when(() => useCase.list()).thenAnswer((_) async => []);
    await pump(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('반복'));
    await tester.pumpAndSettle();

    expect(find.text('반복 알람'), findsOneWidget);
    expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '평일')).selected, isTrue);
  });

  testWidgets('FAB 으로 만든 알람을 저장하면 남은 시간 스낵바가 맨 아래에 뜨고 FAB 은 비킨다', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    when(() => useCase.list()).thenAnswer((_) async => []);
    registerFallbackValue(Alarm.draft());
    when(
      () => useCase.save(any()),
    ).thenAnswer((i) async => (i.positionalArguments.single as Alarm).copyWith(id: 9));
    await pump(tester);
    final fabBefore = tester.getRect(find.byType(FloatingActionButton));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('반복'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(find.byType(AlarmEditPage), findsNothing);
    final snack = tester.getRect(
      find.descendant(of: find.byType(AppSnackBarCard), matching: find.byType(Material)).first,
    );
    final fab = tester.getRect(find.byType(FloatingActionButton));
    expect(fab.overlaps(snack), isFalse, reason: '$fab ∩ $snack');
    expect(fab.top, lessThan(fabBefore.top));
    // 스낵바는 FAB 이 있던 자리(화면 맨 아래)에 앉는다 — FAB 위 허공이 아니다.
    expect(snack.bottom, greaterThan(fabBefore.top));
  });

  testWidgets('종류 시트를 그냥 닫으면 편집을 열지 않는다', (tester) async {
    when(() => useCase.list()).thenAnswer((_) async => []);
    await pump(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text('어떤 알람을 만들까요'), findsNothing);
    expect(find.byType(AlarmEditPage), findsNothing);
  });
}
