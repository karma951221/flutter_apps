import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:permission/permission.dart';
import 'package:walk/domain/alarm/entity/alarm.dart';
import 'package:walk/domain/alarm/entity/alarm_pause.dart';
import 'package:walk/domain/alarm/holiday/holiday_calendar.dart';
import 'package:walk/domain/alarm/permission/alarm_permissions.dart';
import 'package:walk/domain/alarm/usecase/alarm_use_case.dart';
import 'package:walk/presentation/alarm/cubit/alarm_list_cubit.dart';
import 'package:walk/presentation/alarm/cubit/alarm_list_state.dart';
import 'package:walk/presentation/alarm/cubit/alarm_save_result.dart';

class _MockUseCase extends Mock implements AlarmUseCase {}

class _MockRequester extends Mock implements PermissionRequester {}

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

void main() {
  final now = DateTime(2026, 9, 27, 23, 48); // 일요일
  const seven = Alarm(id: 1, hour: 7, minute: 0, repeat: {Weekday.mon});
  const off = Alarm(id: 2, hour: 8, minute: 0, enabled: false);
  late _MockUseCase useCase;
  late _MockRequester notification;
  late _MockRequester exactAlarm;
  late AlarmPermissions permissions;
  late _MutableClock clock;
  late _FakeHolidays holidays;
  final sevenAt = DateTime(2026, 9, 28, 7);

  AlarmListCubit build() => AlarmListCubit(useCase, permissions, clock, holidays);

  AlarmListState loaded(
    List<Alarm> alarms, {
    Map<int, DateTime>? nextAt,
    DateTime? at,
    bool canRing = true,
    Map<int, String> holidayNames = const {},
    AlarmPause? pause,
  }) => AlarmListState.loaded(
    alarms: alarms,
    nextAt: nextAt ?? {1: sevenAt},
    now: at ?? now,
    canRing: canRing,
    holidays: holidayNames,
    pause: pause,
  );

  setUp(() {
    useCase = _MockUseCase();
    clock = _MutableClock(now);
    holidays = _FakeHolidays();
    notification = _MockRequester();
    exactAlarm = _MockRequester();
    permissions = AlarmPermissions(
      notification: notification,
      exactAlarm: exactAlarm,
      fullScreenIntent: _MockRequester(),
    );
    when(() => useCase.list()).thenAnswer((_) async => [seven, off]);
    when(() => useCase.nextRings()).thenAnswer((_) async => {1: sevenAt});
    when(() => notification.check()).thenAnswer((_) async => PermissionStatus.granted);
    when(() => exactAlarm.check()).thenAnswer((_) async => PermissionStatus.granted);
    when(() => notification.ensure()).thenAnswer((_) async => PermissionStatus.granted);
    when(() => exactAlarm.ensure()).thenAnswer((_) async => PermissionStatus.granted);
  });

  test('처음은 loading', () {
    expect(build().state, const AlarmListState.loading());
  });

  blocTest<AlarmListCubit, AlarmListState>(
    'load 는 목록 · 알람별 다음 울림 · 기준 시각 · 권한을 담는다',
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => [
      loaded([seven, off]),
    ],
  );

  blocTest<AlarmListCubit, AlarmListState>(
    '켜진 알람이 없으면 nextAt 은 비고, 권한이 없으면 canRing false',
    build: () {
      when(() => useCase.nextRings()).thenAnswer((_) async => {});
      when(() => exactAlarm.check()).thenAnswer((_) async => PermissionStatus.denied);
      return build();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      loaded([seven, off], nextAt: {}, canRing: false),
    ],
  );

  group('공휴일 칩', () {
    blocTest<AlarmListCubit, AlarmListState>(
      '다음 울림이 24시간 안 공휴일인 반복 알람은 그 이름을 담는다',
      build: () {
        holidays.days[DateTime(2026, 9, 28)] = '대체공휴일';
        return build();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        loaded([seven, off], holidayNames: {1: '대체공휴일'}),
      ],
    );

    blocTest<AlarmListCubit, AlarmListState>(
      '24시간보다 멀면 담지 않고, 다가오면 tick 에서 담는다',
      build: () {
        holidays.days[DateTime(2026, 10, 5)] = '공휴일';
        when(() => useCase.nextRings()).thenAnswer((_) async => {1: DateTime(2026, 10, 5, 7)});
        return build();
      },
      act: (cubit) async {
        await cubit.load();
        clock.value = DateTime(2026, 10, 4, 7);
        await cubit.tick();
      },
      expect: () => [
        loaded([seven, off], nextAt: {1: DateTime(2026, 10, 5, 7)}),
        loaded(
          [seven, off],
          nextAt: {1: DateTime(2026, 10, 5, 7)},
          at: DateTime(2026, 10, 4, 7),
          holidayNames: {1: '공휴일'},
        ),
      ],
    );

    blocTest<AlarmListCubit, AlarmListState>(
      'tick 도 쉬는 기간을 보고 — 기간 안 공휴일 회차는 다가와도 담지 않는다',
      build: () {
        holidays.days[DateTime(2026, 10, 5)] = '공휴일';
        when(() => useCase.nextRings()).thenAnswer((_) async => {1: DateTime(2026, 10, 12, 7)});
        when(() => useCase.pause()).thenAnswer(
          (_) async => AlarmPause(from: DateTime(2026, 10, 5), until: DateTime(2026, 10, 5)),
        );
        return build();
      },
      act: (cubit) async {
        await cubit.load();
        clock.value = DateTime(2026, 10, 4, 7);
        await cubit.tick();
      },
      expect: () => [
        loaded(
          [seven, off],
          nextAt: {1: DateTime(2026, 10, 12, 7)},
          pause: AlarmPause(from: DateTime(2026, 10, 5), until: DateTime(2026, 10, 5)),
        ),
        loaded(
          [seven, off],
          nextAt: {1: DateTime(2026, 10, 12, 7)},
          at: DateTime(2026, 10, 4, 7),
          pause: AlarmPause(from: DateTime(2026, 10, 5), until: DateTime(2026, 10, 5)),
        ),
      ],
    );

    blocTest<AlarmListCubit, AlarmListState>(
      '스누즈된 울림이 공휴일이어도 규칙의 다음 회차(건너뛰기가 고를 회차)가 아니면 칩이 없다',
      build: () {
        // 월요일(공휴일) 07:00 을 07:10 으로 스누즈했다. 규칙의 다음 회차는 다음 주 월요일.
        clock.value = DateTime(2026, 9, 28, 7, 2);
        holidays.days[DateTime(2026, 9, 28)] = '추석';
        when(() => useCase.nextRings()).thenAnswer((_) async => {1: DateTime(2026, 9, 28, 7, 10)});
        return build();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        loaded(
          [seven, off],
          nextAt: {1: DateTime(2026, 9, 28, 7, 10)},
          at: DateTime(2026, 9, 28, 7, 2),
        ),
      ],
    );

    blocTest<AlarmListCubit, AlarmListState>(
      '건너뛴 공휴일 회차에도 칩을 둔다(시트가 건너뛰기 취소를 보인다)',
      build: () {
        holidays.days[DateTime(2026, 9, 28)] = '대체공휴일';
        when(
          () => useCase.list(),
        ).thenAnswer((_) async => [seven.copyWith(skippedAt: sevenAt), off]);
        when(() => useCase.nextRings()).thenAnswer((_) async => {1: DateTime(2026, 10, 5, 7)});
        return build();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        loaded(
          [seven.copyWith(skippedAt: sevenAt), off],
          nextAt: {1: DateTime(2026, 10, 5, 7)},
          holidayNames: {1: '대체공휴일'},
        ),
      ],
    );

    blocTest<AlarmListCubit, AlarmListState>(
      '한 번 알람은 공휴일 칩이 없다(공휴일 미리 알림도 건너뛰기도 반복 알람만)',
      build: () {
        holidays.days[DateTime(2026, 9, 28)] = '대체공휴일';
        when(() => useCase.list()).thenAnswer((_) async => [off.copyWith(enabled: true)]);
        when(() => useCase.nextRings()).thenAnswer((_) async => {2: DateTime(2026, 9, 28, 8)});
        return build();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        loaded([off.copyWith(enabled: true)], nextAt: {2: DateTime(2026, 9, 28, 8)}),
      ],
    );
  });

  group('건너뛰기', () {
    blocTest<AlarmListCubit, AlarmListState>(
      'skipNext 는 use case 로 건너뛰고 다시 읽는다',
      build: () {
        final skipped = seven.copyWith(skippedAt: sevenAt);
        when(() => useCase.skipNext(1)).thenAnswer((_) async {
          when(() => useCase.list()).thenAnswer((_) async => [skipped, off]);
          when(() => useCase.nextRings()).thenAnswer((_) async => {1: DateTime(2026, 10, 5, 7)});
          return skipped;
        });
        return build();
      },
      seed: () => loaded([seven, off]),
      act: (cubit) => cubit.skipNext(1),
      expect: () => [
        loaded([seven.copyWith(skippedAt: sevenAt), off], nextAt: {1: DateTime(2026, 10, 5, 7)}),
      ],
    );

    blocTest<AlarmListCubit, AlarmListState>(
      'unskip 은 use case 로 취소하고 다시 읽는다',
      build: () {
        when(
          () => useCase.list(),
        ).thenAnswer((_) async => [seven.copyWith(skippedAt: sevenAt), off]);
        when(() => useCase.unskip(1)).thenAnswer((_) async {
          when(() => useCase.list()).thenAnswer((_) async => [seven, off]);
          return seven;
        });
        return build();
      },
      act: (cubit) => cubit.unskip(1),
      expect: () => [
        loaded([seven, off]),
      ],
      verify: (_) => verify(() => useCase.unskip(1)).called(1),
    );

    blocTest<AlarmListCubit, AlarmListState>(
      '실패하면 다시 읽은 뒤 던진다',
      build: () {
        when(() => useCase.skipNext(1)).thenThrow(StateError('x'));
        return build();
      },
      act: (cubit) => expectLater(cubit.skipNext(1), throwsStateError),
      expect: () => [
        loaded([seven, off]),
      ],
    );
  });

  group('삭제', () {
    blocTest<AlarmListCubit, AlarmListState>(
      'delete 는 use case 로 지우고 다시 읽는다',
      build: () {
        when(() => useCase.delete(2)).thenAnswer((_) async {
          when(() => useCase.list()).thenAnswer((_) async => [seven]);
          return null;
        });
        return build();
      },
      seed: () => loaded([seven, off]),
      act: (cubit) => cubit.delete(2),
      expect: () => [
        loaded([seven]),
      ],
      verify: (_) => verify(() => useCase.delete(2)).called(1),
    );

    blocTest<AlarmListCubit, AlarmListState>(
      '실패하면 다시 읽은 뒤 던진다',
      build: () {
        when(() => useCase.delete(2)).thenThrow(StateError('x'));
        return build();
      },
      act: (cubit) => expectLater(cubit.delete(2), throwsStateError),
      expect: () => [
        loaded([seven, off]),
      ],
    );
  });

  group('되돌리기', () {
    const DeletedAlarm goneOff = (alarm: off, snoozed: []);
    const DeletedAlarm goneSeven = (alarm: seven, snoozed: []);

    test('delete 는 되돌릴 알람을 돌려준다', () async {
      when(() => useCase.delete(2)).thenAnswer((_) async => goneOff);
      final cubit = build();

      expect(await cubit.delete(2), goneOff);
      await cubit.close();
    });

    blocTest<AlarmListCubit, AlarmListState>(
      'restore 는 모두 되돌린 뒤 한 번 다시 읽는다',
      build: () {
        when(() => useCase.restore(goneOff)).thenAnswer((_) async => (alarm: off, scheduled: true));
        when(
          () => useCase.restore(goneSeven),
        ).thenAnswer((_) async => (alarm: seven, scheduled: true));
        return build();
      },
      seed: () => loaded([], nextAt: {}),
      act: (cubit) async {
        final outcome = await cubit.restore([goneOff, goneSeven]);
        expect(outcome.restored, 2);
        expect(outcome.expired, isFalse);
        expect(outcome.unscheduled, isFalse);
        expect(outcome.failed, isEmpty);
      },
      expect: () => [
        loaded([seven, off]),
      ],
    );

    blocTest<AlarmListCubit, AlarmListState>(
      '하나가 실패해도 나머지는 되돌리고, 실패한 것만 돌려준다',
      build: () {
        when(() => useCase.restore(goneOff)).thenThrow(StateError('x'));
        when(
          () => useCase.restore(goneSeven),
        ).thenAnswer((_) async => (alarm: seven, scheduled: true));
        when(() => useCase.list()).thenAnswer((_) async => [seven]);
        return build();
      },
      act: (cubit) async {
        final outcome = await cubit.restore([goneOff, goneSeven]);
        expect(outcome.restored, 1);
        expect(outcome.failed, [goneOff]);
      },
      expect: () => [
        loaded([seven]),
      ],
    );

    test('켜져 있던 알람이 꺼진 채 돌아오면 expired, 예약이 실패했으면 unscheduled', () async {
      when(
        () => useCase.restore(goneSeven),
      ).thenAnswer((_) async => (alarm: seven.copyWith(enabled: false), scheduled: true));
      when(() => useCase.restore(goneOff)).thenAnswer((_) async => (alarm: off, scheduled: false));
      final cubit = build();

      final expired = await cubit.restore([goneSeven]);
      expect((expired.expired, expired.unscheduled), (true, false));
      final unscheduled = await cubit.restore([goneOff]);
      expect((unscheduled.expired, unscheduled.unscheduled), (false, true));
      await cubit.close();
    });
  });

  group('순서', () {
    const evening = Alarm(id: 3, hour: 20, minute: 0, repeat: {...Weekday.values});
    const earlyOff = Alarm(id: 4, hour: 5, minute: 0, repeat: {...Weekday.values}, enabled: false);
    final eveningAt = DateTime(2026, 9, 28, 20);

    List<int> ids(AlarmListState state) => switch (state) {
      AlarmListLoaded(:final alarms) => [for (final a in alarms) a.id],
      _ => const [],
    };

    void stub(List<Alarm> alarms, Map<int, DateTime> nextAt) {
      when(() => useCase.list()).thenAnswer((_) async => alarms);
      when(() => useCase.nextRings()).thenAnswer((_) async => nextAt);
    }

    test('load 는 켜진 알람을 남은 시간 순으로 위에, 꺼진 알람을 아래에 둔다', () async {
      stub([earlyOff, seven, evening], {1: DateTime(2026, 10, 5, 7), 3: eveningAt});
      final cubit = build();
      await cubit.load();

      expect(ids(cubit.state), [3, 1, 4]);
      await cubit.close();
    });

    blocTest<AlarmListCubit, AlarmListState>(
      '켜면 저장을 기다리지 않고 울릴 시각의 자리로 바로 올라간다',
      build: () {
        stub([earlyOff, seven, evening], {1: sevenAt, 3: eveningAt});
        when(() => useCase.toggle(4, enabled: true)).thenAnswer((_) async {
          final on = earlyOff.copyWith(enabled: true);
          stub([on, seven, evening], {1: sevenAt, 3: eveningAt, 4: DateTime(2026, 9, 28, 5)});
          return on;
        });
        return build();
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.toggle(earlyOff, enabled: true);
      },
      expect: () => [
        isA<AlarmListLoaded>().having(ids, 'ids', [1, 3, 4]),
        isA<AlarmListLoaded>()
            .having(ids, 'ids', [4, 1, 3])
            .having((s) => s.nextAt.containsKey(4), '남은 시간은 저장 뒤', isFalse),
        isA<AlarmListLoaded>().having(ids, 'ids', [4, 1, 3]),
      ],
    );

    blocTest<AlarmListCubit, AlarmListState>(
      '끄면 바로 꺼진 묶음의 제자리로 내려가고, 저장이 실패하면 돌아온다',
      build: () {
        stub([earlyOff, seven, evening], {1: sevenAt, 3: eveningAt});
        when(() => useCase.toggle(1, enabled: false)).thenThrow(StateError('x'));
        return build();
      },
      act: (cubit) async {
        await cubit.load();
        await expectLater(cubit.toggle(seven, enabled: false), throwsStateError);
      },
      expect: () => [
        isA<AlarmListLoaded>().having(ids, 'ids', [1, 3, 4]),
        isA<AlarmListLoaded>().having(ids, 'ids', [3, 4, 1]),
        isA<AlarmListLoaded>().having(ids, 'ids', [1, 3, 4]),
      ],
    );

    blocTest<AlarmListCubit, AlarmListState>(
      '권한이 없어 예약되지 않을 알람은 켜도 켜진 묶음 뒤에 선다',
      build: () {
        when(() => exactAlarm.check()).thenAnswer((_) async => PermissionStatus.denied);
        stub([earlyOff, seven, evening], {1: sevenAt, 3: eveningAt});
        when(() => useCase.toggle(4, enabled: true)).thenAnswer((_) async {
          final on = earlyOff.copyWith(enabled: true);
          stub([on, seven, evening], {1: sevenAt, 3: eveningAt});
          return on;
        });
        return build();
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.toggle(earlyOff, enabled: true);
      },
      expect: () => [
        isA<AlarmListLoaded>().having(ids, 'ids', [1, 3, 4]),
        // 저장 뒤 다시 읽어도 같은 상태다.
        isA<AlarmListLoaded>().having((s) => s.alarms.last.enabled, '켜짐', isTrue).having(
          ids,
          'ids',
          [1, 3, 4],
        ),
      ],
    );

    test('쉬는 기간에 걸린 한 번 알람은 켜도 켜진 묶음 뒤에 바로 선다', () async {
      const oneShotOff = Alarm(id: 5, hour: 23, minute: 55, enabled: false);
      when(() => useCase.pause()).thenAnswer((_) async => AlarmPause.today(now));
      stub([oneShotOff, seven], {1: sevenAt});
      when(() => useCase.toggle(5, enabled: true)).thenAnswer((_) async => null);
      final cubit = build();
      await cubit.load();

      final done = cubit.toggle(oneShotOff, enabled: true);
      expect(ids(cubit.state), [1, 5]);
      await done;
      await cubit.close();
    });

    test('tick 에서 꺼진 알람의 다음 시각이 지나면 순서를 다시 매긴다(자정 넘김 포함)', () async {
      const midnightOff = Alarm(id: 5, hour: 0, minute: 0, enabled: false);
      stub([midnightOff, earlyOff], {});
      final cubit = build();
      await cubit.load();
      expect(ids(cubit.state), [5, 4]);

      clock.value = DateTime(2026, 9, 28);
      await cubit.tick();
      expect(ids(cubit.state), [4, 5]);
      await cubit.close();
    });
  });

  group('쉬는 기간', () {
    final pause = AlarmPause(from: DateTime(2026, 9, 28), until: DateTime(2026, 9, 30));

    blocTest<AlarmListCubit, AlarmListState>(
      'load 는 쉬는 기간을 담는다',
      build: () {
        when(() => useCase.pause()).thenAnswer((_) async => pause);
        return build();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        loaded([seven, off], pause: pause),
      ],
    );

    blocTest<AlarmListCubit, AlarmListState>(
      '쉬는 날의 공휴일 회차는 울리지 않으니 칩을 띄우지 않는다',
      build: () {
        holidays.days[DateTime(2026, 9, 28)] = '대체공휴일';
        when(() => useCase.pause()).thenAnswer((_) async => pause);
        return build();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        loaded([seven, off], pause: pause),
      ],
    );

    test('쉬는 중에 켜면 남은 시간은 기간 뒤 첫 회차까지다', () async {
      const daily = Alarm(id: 3, hour: 7, minute: 0, repeat: {...Weekday.values}, enabled: false);
      when(() => useCase.pause()).thenAnswer((_) async => pause);
      when(
        () => useCase.toggle(3, enabled: true),
      ).thenAnswer((_) async => daily.copyWith(enabled: true));
      final cubit = build();

      // 9-28 ~ 9-30 을 쉬므로 다음 울림은 10-1 07:00.
      expect(
        await cubit.toggle(daily, enabled: true),
        AlarmSaveResult.ringsIn(DateTime(2026, 10, 1, 7).difference(now)),
      );
      await cubit.close();
    });

    blocTest<AlarmListCubit, AlarmListState>(
      '쉬는 기간을 읽지 못하면 쉬지 않는 것으로 보인다',
      build: () {
        when(() => useCase.pause()).thenThrow(StateError('prefs'));
        return build();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        loaded([seven, off]),
      ],
    );

    blocTest<AlarmListCubit, AlarmListState>(
      'setPause 는 use case 로 저장하고 다시 읽는다',
      build: () {
        when(() => useCase.setPause(pause)).thenAnswer((_) async {
          when(() => useCase.pause()).thenAnswer((_) async => pause);
        });
        return build();
      },
      act: (cubit) => cubit.setPause(pause),
      expect: () => [
        loaded([seven, off], pause: pause),
      ],
      verify: (_) => verify(() => useCase.setPause(pause)).called(1),
    );

    blocTest<AlarmListCubit, AlarmListState>(
      'setPause(null) 로 그만 쉰다 · 실패하면 다시 읽은 뒤 던진다',
      build: () {
        when(() => useCase.pause()).thenAnswer((_) async => pause);
        when(() => useCase.setPause(null)).thenThrow(StateError('x'));
        return build();
      },
      act: (cubit) => expectLater(cubit.setPause(null), throwsStateError),
      expect: () => [
        loaded([seven, off], pause: pause),
      ],
    );
  });

  group('읽기 실패', () {
    blocTest<AlarmListCubit, AlarmListState>(
      '목록을 읽지 못하면 loading 에 머물지 않고 failure — load 는 던지지 않는다',
      build: () {
        when(() => useCase.list()).thenThrow(const FormatException('corrupt'));
        return build();
      },
      act: (cubit) => cubit.load(),
      expect: () => [const AlarmListState.failure()],
    );

    blocTest<AlarmListCubit, AlarmListState>(
      '권한 확인(canRing)이 예외여도 목록은 보이고, 울릴지 모르니 경고(canRing false)',
      build: () {
        when(() => notification.check()).thenThrow(StateError('plugin'));
        return build();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        loaded([seven, off], canRing: false),
      ],
    );

    blocTest<AlarmListCubit, AlarmListState>(
      '다음 울림을 읽지 못해도 목록은 보인다(nextAt 비움)',
      build: () {
        when(() => useCase.nextRings()).thenThrow(StateError('scheduler'));
        return build();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        loaded([seven, off], nextAt: {}),
      ],
    );

    blocTest<AlarmListCubit, AlarmListState>(
      '실패 뒤 다시 load 하면 목록으로 돌아온다',
      build: () {
        when(() => useCase.list()).thenThrow(const FormatException('corrupt'));
        return build();
      },
      act: (cubit) async {
        await cubit.load();
        when(() => useCase.list()).thenAnswer((_) async => [seven, off]);
        await cubit.load();
      },
      expect: () => [
        const AlarmListState.failure(),
        loaded([seven, off]),
      ],
    );
  });

  blocTest<AlarmListCubit, AlarmListState>(
    'load 는 쉬는 기간 때문에 예약이 없는 켜진 알람을 pausedOut 에 담는다',
    build: () {
      final pausedOneShot = Alarm(
        id: 3,
        hour: 23,
        minute: 58,
        oneShotAt: DateTime(2026, 9, 27, 23, 58),
      );
      when(() => useCase.list()).thenAnswer((_) async => [seven, off, pausedOneShot]);
      when(() => useCase.pause()).thenAnswer((_) async => AlarmPause.today(now));
      return build();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<AlarmListLoaded>().having((s) => s.pausedOut, 'pausedOut', {3}),
    ],
  );

  group('tick', () {
    blocTest<AlarmListCubit, AlarmListState>(
      '기준 시각만 옮기고 저장소 · 예약은 읽지 않는다',
      build: build,
      seed: () => loaded([seven, off]),
      act: (cubit) {
        clock.value = DateTime(2026, 9, 27, 23, 49);
        return cubit.tick();
      },
      expect: () => [
        loaded([seven, off], at: DateTime(2026, 9, 27, 23, 49)),
      ],
      verify: (_) {
        verifyNever(() => useCase.list());
        verifyNever(() => useCase.nextRings());
        verifyNever(() => notification.check());
      },
    );

    blocTest<AlarmListCubit, AlarmListState>(
      '울릴 시각이 지났으면 다시 읽어 다음 회차로 넘긴다',
      build: () {
        when(() => useCase.nextRings()).thenAnswer((_) async => {1: DateTime(2026, 10, 5, 7)});
        return build();
      },
      seed: () => loaded([seven, off]),
      act: (cubit) {
        clock.value = sevenAt;
        return cubit.tick();
      },
      expect: () => [
        loaded([seven, off], nextAt: {1: DateTime(2026, 10, 5, 7)}, at: sevenAt),
      ],
      verify: (_) => verify(() => useCase.nextRings()).called(1),
    );

    blocTest<AlarmListCubit, AlarmListState>(
      '쉬는 기간이 끝났으면(자정을 넘김) sync 해 기간을 지우고 다시 읽는다',
      build: () {
        when(() => useCase.sync()).thenAnswer((_) async {});
        when(() => useCase.pause()).thenAnswer((_) async => null);
        return build();
      },
      seed: () => loaded([seven, off], pause: AlarmPause.today(now)),
      act: (cubit) {
        clock.value = DateTime(2026, 9, 28);
        return cubit.tick();
      },
      expect: () => [
        loaded([seven, off], at: DateTime(2026, 9, 28)),
      ],
      verify: (_) {
        verify(() => useCase.sync()).called(1);
        verify(() => useCase.list()).called(1);
      },
    );

    blocTest<AlarmListCubit, AlarmListState>(
      '끝난 쉬는 기간의 sync 가 실패해도 다시 읽는다',
      build: () {
        when(() => useCase.sync()).thenThrow(Exception('sync'));
        when(() => useCase.pause()).thenAnswer((_) async => null);
        return build();
      },
      seed: () => loaded([seven, off], pause: AlarmPause.today(now)),
      act: (cubit) {
        clock.value = DateTime(2026, 9, 28);
        return cubit.tick();
      },
      expect: () => [
        loaded([seven, off], at: DateTime(2026, 9, 28)),
      ],
    );

    blocTest<AlarmListCubit, AlarmListState>(
      '쉬는 기간의 끝 날 안에서는 sync 하지 않는다',
      build: build,
      seed: () => loaded([seven, off], pause: AlarmPause.today(now)),
      act: (cubit) {
        clock.value = DateTime(2026, 9, 27, 23, 59);
        return cubit.tick();
      },
      expect: () => [
        loaded([seven, off], at: DateTime(2026, 9, 27, 23, 59), pause: AlarmPause.today(now)),
      ],
      verify: (_) => verifyNever(() => useCase.sync()),
    );

    blocTest<AlarmListCubit, AlarmListState>(
      '아직 읽지 않았으면(loading) 아무것도 하지 않는다',
      build: build,
      act: (cubit) => cubit.tick(),
      expect: () => <AlarmListState>[],
    );
  });

  blocTest<AlarmListCubit, AlarmListState>(
    '켜면 먼저 스위치를 반영하고, 저장 뒤 권한을 확인하고 남은 시간을 돌려준다',
    build: () {
      final on = off.copyWith(enabled: true, oneShotAt: DateTime(2026, 9, 28, 8));
      when(() => useCase.toggle(2, enabled: true)).thenAnswer((_) async {
        when(() => useCase.list()).thenAnswer((_) async => [seven, on]);
        when(
          () => useCase.nextRings(),
        ).thenAnswer((_) async => {1: sevenAt, 2: DateTime(2026, 9, 28, 8)});
        return on;
      });
      return build();
    },
    seed: () => loaded([seven, off]),
    act: (cubit) async {
      final untilRing = await cubit.toggle(off, enabled: true);
      expect(untilRing, const AlarmSaveResult.ringsIn(Duration(hours: 8, minutes: 12)));
    },
    expect: () => [
      // 스위치만 먼저 움직이고, 남은 시간(nextAt)은 저장 뒤 다시 읽을 때 바뀐다.
      loaded([seven, off.copyWith(enabled: true)]),
      loaded(
        [seven, off.copyWith(enabled: true, oneShotAt: DateTime(2026, 9, 28, 8))],
        nextAt: {1: sevenAt, 2: DateTime(2026, 9, 28, 8)},
      ),
    ],
    verify: (_) {
      verifyInOrder([
        () => useCase.toggle(2, enabled: true),
        () => notification.ensure(),
        () => exactAlarm.ensure(),
      ]);
    },
  );

  blocTest<AlarmListCubit, AlarmListState>(
    '켠 뒤 권한 확인이 예외여도 토글은 성공으로 끝난다',
    build: () {
      final on = off.copyWith(enabled: true, oneShotAt: DateTime(2026, 9, 28, 8));
      when(() => useCase.toggle(2, enabled: true)).thenAnswer((_) async {
        when(() => useCase.list()).thenAnswer((_) async => [seven, on]);
        when(
          () => useCase.nextRings(),
        ).thenAnswer((_) async => {1: sevenAt, 2: DateTime(2026, 9, 28, 8)});
        return on;
      });
      when(() => notification.ensure()).thenThrow(StateError('plugin'));
      return build();
    },
    seed: () => loaded([seven, off]),
    act: (cubit) async {
      expect(
        await cubit.toggle(off, enabled: true),
        const AlarmSaveResult.ringsIn(Duration(hours: 8, minutes: 12)),
      );
    },
    expect: () => [
      loaded([seven, off.copyWith(enabled: true)]),
      loaded(
        [seven, off.copyWith(enabled: true, oneShotAt: DateTime(2026, 9, 28, 8))],
        nextAt: {1: sevenAt, 2: DateTime(2026, 9, 28, 8)},
      ),
    ],
  );

  blocTest<AlarmListCubit, AlarmListState>(
    '끄면 권한을 묻지 않고 null',
    build: () {
      when(() => useCase.toggle(1, enabled: false)).thenAnswer((_) async {
        when(() => useCase.list()).thenAnswer((_) async => [seven.copyWith(enabled: false), off]);
        when(() => useCase.nextRings()).thenAnswer((_) async => {});
        return seven.copyWith(enabled: false);
      });
      return build();
    },
    seed: () => loaded([seven, off]),
    act: (cubit) async => expect(await cubit.toggle(seven, enabled: false), isNull),
    expect: () => [
      loaded([seven.copyWith(enabled: false), off]),
      loaded([seven.copyWith(enabled: false), off], nextAt: {}),
    ],
    verify: (_) {
      verifyNever(() => notification.ensure());
      verifyNever(() => exactAlarm.ensure());
    },
  );

  blocTest<AlarmListCubit, AlarmListState>(
    '저장이 실패하면 던지고 목록을 다시 읽어 스위치를 되돌린다',
    build: () {
      when(() => useCase.toggle(1, enabled: false)).thenThrow(StateError('x'));
      return build();
    },
    seed: () => loaded([seven, off]),
    act: (cubit) async {
      await expectLater(cubit.toggle(seven, enabled: false), throwsStateError);
    },
    expect: () => [
      loaded([seven.copyWith(enabled: false), off]),
      loaded([seven, off]),
    ],
  );

  blocTest<AlarmListCubit, AlarmListState>(
    '켜기가 실패해도 스위치를 되돌린다',
    build: () {
      when(() => useCase.toggle(2, enabled: true)).thenThrow(StateError('x'));
      return build();
    },
    seed: () => loaded([seven, off]),
    act: (cubit) async {
      await expectLater(cubit.toggle(off, enabled: true), throwsStateError);
    },
    expect: () => [
      loaded([seven, off.copyWith(enabled: true)]),
      loaded([seven, off]),
    ],
    verify: (_) => verifyNever(() => notification.ensure()),
  );

  blocTest<AlarmListCubit, AlarmListState>(
    '저장도 다시 읽기도 실패하면 저장 오류를 던지고, 낙관적 스위치 대신 failure 로 끝난다',
    build: () {
      when(() => useCase.toggle(1, enabled: false)).thenAnswer((_) async {
        when(() => useCase.list()).thenThrow(const FormatException('corrupt'));
        throw StateError('save');
      });
      return build();
    },
    seed: () => loaded([seven, off]),
    act: (cubit) async {
      await expectLater(cubit.toggle(seven, enabled: false), throwsStateError);
    },
    expect: () => [
      loaded([seven.copyWith(enabled: false), off]),
      const AlarmListState.failure(),
    ],
  );
}
