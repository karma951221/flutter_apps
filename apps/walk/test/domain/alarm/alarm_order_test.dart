import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/alarm/alarm_order.dart';
import 'package:walk/domain/alarm/entity/alarm.dart';
import 'package:walk/domain/alarm/entity/alarm_pause.dart';

void main() {
  final now = DateTime(2026, 9, 28, 12); // 월요일 정오
  const everyDay = {...Weekday.values};

  List<int> order(
    List<Alarm> alarms, {
    Map<int, DateTime> nextAt = const {},
    DateTime? at,
    AlarmPause? pause,
  }) => [
    for (final a in alarmsInListOrder(alarms, nextAt: nextAt, now: at ?? now, pause: pause)) a.id,
  ];

  test('켜진 알람이 꺼진 알람보다 먼저 — 꺼진 쪽이 더 빨라도', () {
    const off = Alarm(id: 1, hour: 13, minute: 0, enabled: false);
    const on = Alarm(id: 2, hour: 11, minute: 0, repeat: everyDay);

    expect(order([off, on], nextAt: {2: DateTime(2026, 9, 29, 11)}), [2, 1]);
  });

  test('켜진 알람은 하루 중 시각이 아니라 남은 시간이 짧은 순', () {
    const tomorrowMorning = Alarm(id: 1, hour: 7, minute: 0, repeat: everyDay);
    const tonight = Alarm(id: 2, hour: 22, minute: 0, repeat: everyDay);
    const friday = Alarm(id: 3, hour: 6, minute: 0, repeat: {Weekday.fri});

    expect(
      order(
        [friday, tomorrowMorning, tonight],
        nextAt: {
          1: DateTime(2026, 9, 29, 7),
          2: DateTime(2026, 9, 28, 22),
          3: DateTime(2026, 10, 2, 6),
        },
      ),
      [2, 1, 3],
    );
  });

  test('스누즈 중인 알람은 규칙이 아니라 걸린 예약의 시각으로 선다', () {
    const snoozed = Alarm(id: 1, hour: 11, minute: 55, repeat: everyDay);
    const soon = Alarm(id: 2, hour: 12, minute: 30, repeat: everyDay);

    expect(
      order(
        [soon, snoozed],
        nextAt: {1: DateTime(2026, 9, 28, 12, 5), 2: DateTime(2026, 9, 28, 12, 30)},
      ),
      [1, 2],
    );
  });

  test('다음 회차를 건너뛴 알람은 그다음 예약의 시각으로 선다', () {
    final skipped = Alarm(
      id: 1,
      hour: 13,
      minute: 0,
      repeat: everyDay,
      skippedAt: DateTime(2026, 9, 28, 13),
    );
    const other = Alarm(id: 2, hour: 20, minute: 0, repeat: everyDay);

    expect(
      order([skipped, other], nextAt: {1: DateTime(2026, 9, 29, 13), 2: DateTime(2026, 9, 28, 20)}),
      [2, 1],
    );
  });

  test('켜졌지만 예약이 없는 알람(쉬는 기간 · 권한 없음)은 켜진 묶음 뒤, 꺼진 알람 앞', () {
    final pausedOut = Alarm(id: 1, hour: 13, minute: 0, oneShotAt: DateTime(2026, 9, 28, 13));
    const ringing = Alarm(id: 2, hour: 7, minute: 0, repeat: everyDay);
    const off = Alarm(id: 3, hour: 12, minute: 30, enabled: false);

    expect(
      order(
        [off, pausedOut, ringing],
        nextAt: {2: DateTime(2026, 10, 1, 7)},
        pause: AlarmPause(from: DateTime(2026, 9, 28), until: DateTime(2026, 9, 30)),
      ),
      [2, 1, 3],
    );
  });

  test('예약이 없는 켜진 알람끼리는 권한이 있다면 울릴 시각 순', () {
    const tonight = Alarm(id: 1, hour: 22, minute: 0, repeat: everyDay);
    const morning = Alarm(id: 2, hour: 7, minute: 0, repeat: everyDay);

    expect(order([morning, tonight]), [1, 2]);
  });

  test('꺼진 알람은 켰다면 울릴 다음 시각 순 — 한 번 알람은 지난 oneShotAt 이 아니라 다음 시각', () {
    const tonight = Alarm(id: 1, hour: 22, minute: 0, repeat: everyDay, enabled: false);
    final oneShot = Alarm(
      id: 2,
      hour: 7,
      minute: 0,
      enabled: false,
      oneShotAt: DateTime(2026, 9, 1, 7),
    );
    const friday = Alarm(id: 3, hour: 6, minute: 0, repeat: {Weekday.fri}, enabled: false);

    expect(order([friday, oneShot, tonight]), [1, 2, 3]);
  });

  test('꺼진 알람의 다음 시각은 쉬는 기간을 뺀다', () {
    const daily = Alarm(id: 1, hour: 13, minute: 0, repeat: everyDay, enabled: false);
    const friday = Alarm(id: 2, hour: 6, minute: 0, repeat: {Weekday.fri}, enabled: false);

    expect(
      order([
        daily,
        friday,
      ], pause: AlarmPause(from: DateTime(2026, 9, 28), until: DateTime(2026, 10, 1))),
      [2, 1], // 쉬지 않으면 daily 가 오늘 13:00 으로 먼저. 쉬면 둘 다 금요일(10-2)
    );
  });

  test('다음 시각을 알 수 없는 꺼진 알람은 뒤에서 하루 중 시각 순', () {
    // 쉬는 기간이 모든 회차를 덮는다.
    const late_ = Alarm(id: 1, hour: 20, minute: 0, repeat: everyDay, enabled: false);
    const early = Alarm(id: 2, hour: 6, minute: 0, repeat: everyDay, enabled: false);
    final long = AlarmPause(from: DateTime(2026, 9, 28), until: DateTime(2026, 12, 31));

    expect(order([late_, early], pause: long), [2, 1]);
  });

  test('같으면 id 순', () {
    const a = Alarm(id: 1, hour: 7, minute: 0, repeat: everyDay);
    const b = Alarm(id: 2, hour: 7, minute: 0, repeat: everyDay);
    const offA = Alarm(id: 3, hour: 7, minute: 0, enabled: false);
    const offB = Alarm(id: 4, hour: 7, minute: 0, enabled: false);
    final at = DateTime(2026, 9, 29, 7);

    expect(order([offB, b, offA, a], nextAt: {1: at, 2: at}), [1, 2, 3, 4]);
  });

  test('기준 시각이 지나면 꺼진 알람의 순서가 바뀐다', () {
    const one = Alarm(id: 1, hour: 13, minute: 0, enabled: false);
    const two = Alarm(id: 2, hour: 22, minute: 0, enabled: false);

    expect(order([one, two]), [1, 2]);
    expect(order([one, two], at: DateTime(2026, 9, 28, 13)), [2, 1]);
  });

  test('받은 목록은 바꾸지 않는다', () {
    const off = Alarm(id: 1, hour: 13, minute: 0, enabled: false);
    const on = Alarm(id: 2, hour: 11, minute: 0, repeat: everyDay);
    final input = [off, on];

    order(input);
    expect(input, [off, on]);
  });
}
