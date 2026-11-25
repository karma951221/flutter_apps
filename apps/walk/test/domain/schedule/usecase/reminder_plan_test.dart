import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_exception.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/usecase/reminder_plan.dart';

EventContent content({
  bool allDay = false,
  required DateTime start,
  DateTime? end,
  List<int> reminders = const [10],
  String title = '일정',
  String categoryId = 'c',
}) => EventContent(
  categoryId: categoryId,
  title: title,
  note: '',
  place: '',
  allDay: allDay,
  start: start,
  end: end ?? start.add(const Duration(hours: 2)),
  reminders: reminders,
);

ScheduleEvent event(
  EventContent c, {
  String id = 'e',
  DateTime? deletedAt,
  String? rule,
}) => ScheduleEvent(
  id: id,
  content: c,
  rule: rule == null ? null : Recurrence.tryParse(rule),
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  deletedAt: deletedAt,
);

ReminderPlan plan(
  List<ScheduleEvent> events,
  DateTime now, {
  Map<String, List<EventException>> exceptions = const {},
  int max = 100,
}) => planReminders(
  events: events,
  exceptions: exceptions,
  now: now,
  allDayMinuteOfDay: 540,
  max: max,
);

void main() {
  final now = DateTime(2026, 11, 25, 18, 55);

  test('future reminder is planned with key and times', () {
    final e = event(
      content(
        start: DateTime(2026, 11, 25, 19),
        end: DateTime(2026, 11, 25, 21),
        reminders: [4],
      ),
    );
    final p = plan([e], now);
    expect(p.due, isEmpty);
    expect(p.future.single.key, 'e|2026-11-25|4');
    expect(p.future.single.at, DateTime(2026, 11, 25, 18, 56));
    expect(p.future.single.end, DateTime(2026, 11, 25, 21));
  });

  test('past reminder at save goes to due', () {
    final e = event(content(start: DateTime(2026, 11, 25, 19)));
    final p = plan([e], now);
    expect(p.future, isEmpty);
    expect(p.due.single.at, DateTime(2026, 11, 25, 18, 50));
  });

  test('ended event is nowhere; end == now is excluded', () {
    final ended = event(
      content(
        start: DateTime(2026, 11, 25, 16),
        end: DateTime(2026, 11, 25, 18),
      ),
    );
    expect(plan([ended], now).due, isEmpty);
    final endsNow = event(content(start: DateTime(2026, 11, 25, 17), end: now));
    final p = plan([endsNow], now);
    expect(p.due, isEmpty);
    expect(p.future, isEmpty);
  });

  test('at == now goes to due', () {
    final e = event(content(start: DateTime(2026, 11, 25, 19, 5)));
    final p = plan([e], now);
    expect(p.due.single.at, now);
    expect(p.future, isEmpty);
  });

  test('at == now + 30 days included, one minute later excluded', () {
    final edge = event(content(start: DateTime(2026, 12, 25, 19, 5)), id: 'a');
    final over = event(content(start: DateTime(2026, 12, 25, 19, 6)), id: 'b');
    final p = plan([edge, over], now);
    expect(p.future.map((r) => r.eventId), ['a']);
  });

  test('timed: 1 day before keeps wall clock', () {
    final e = event(
      content(start: DateTime(2026, 11, 27, 19), reminders: [1440]),
    );
    expect(plan([e], now).future.single.at, DateTime(2026, 11, 26, 19));
  });

  test('all-day reminders use days and the minute of day', () {
    final e = event(
      content(
        allDay: true,
        start: DateTime(2026, 11, 27),
        end: DateTime(2026, 11, 27),
        reminders: [0, 1440, 10080],
      ),
    );
    final p = plan([e], now);
    expect(p.future.map((r) => r.at), [
      DateTime(2026, 11, 26, 9),
      DateTime(2026, 11, 27, 9),
    ]);
    expect(p.due.map((r) => r.at), [DateTime(2026, 11, 20, 9)]);
    expect(p.future.first.end, DateTime(2026, 11, 28));
  });

  test('all-day value not multiple of 1440 rounds down to days', () {
    final e = event(
      content(
        allDay: true,
        start: DateTime(2026, 11, 27),
        end: DateTime(2026, 11, 27),
        reminders: [1500, 1440],
      ),
    );
    final p = plan([e], now);
    expect(p.future.single.key, 'e|2026-11-27|1440');
  });

  test('all-day reminder a week before is found for far events', () {
    final e = event(
      content(
        allDay: true,
        start: DateTime(2026, 12, 30),
        end: DateTime(2026, 12, 30),
        reminders: [10080],
      ),
    );
    expect(plan([e], now).future.single.at, DateTime(2026, 12, 23, 9));
  });

  test('long custom reminder before a far event is found', () {
    final e = event(
      content(start: DateTime(2027, 1, 20, 10), reminders: [60 * 24 * 30]),
    );
    expect(plan([e], now).future.single.at, DateTime(2026, 12, 21, 10));
  });

  test('reminders: negatives ignored, duplicates collapse, first 5', () {
    final e = event(
      content(
        start: DateTime(2026, 11, 26, 19),
        reminders: [-5, 60, 5, 5, 10, 15, 30, 45, 90],
      ),
    );
    final p = plan([e], now);
    expect(p.future.map((r) => r.key.split('|').last), [
      '45',
      '30',
      '15',
      '10',
      '5',
    ]);
  });

  test('zero-length event closes one hour after start', () {
    final e = event(
      content(
        start: DateTime(2026, 11, 25, 19),
        end: DateTime(2026, 11, 25, 19),
        reminders: [10],
      ),
    );
    expect(plan([e], now).due.single.end, DateTime(2026, 11, 25, 20));
  });

  test('multi-day event already started still yields due', () {
    final e = event(
      content(
        start: DateTime(2026, 11, 20, 9),
        end: DateTime(2026, 11, 28, 9),
        reminders: [10],
      ),
    );
    expect(plan([e], now).due.single.end, DateTime(2026, 11, 28, 9));
  });

  test('deleted event and cancelled occurrence are excluded', () {
    final del = event(
      content(start: DateTime(2026, 11, 26, 19)),
      id: 'd',
      deletedAt: DateTime(2026, 11, 25),
    );
    final can = event(content(start: DateTime(2026, 11, 26, 19)), id: 'c');
    final ex = {
      'c': [
        EventException(
          eventId: 'c',
          occurrenceDay: DateTime(2026, 11, 26),
          cancelled: true,
          updatedAt: DateTime(2026),
        ),
      ],
    };
    final p = plan([del, can], now, exceptions: ex);
    expect(p.future, isEmpty);
    expect(p.due, isEmpty);
  });

  test(
    'overridden occurrence keeps original day in key, effective times in at',
    () {
      final e = event(content(start: DateTime(2026, 11, 26, 19)));
      final ex = {
        'e': [
          EventException(
            eventId: 'e',
            occurrenceDay: DateTime(2026, 11, 26),
            cancelled: false,
            overrideContent: content(
              start: DateTime(2026, 11, 27, 8),
              reminders: [10],
            ),
            updatedAt: DateTime(2026),
          ),
        ],
      };
      final r = plan([e], now, exceptions: ex).future.single;
      expect(r.key, 'e|2026-11-26|10');
      expect(r.at, DateTime(2026, 11, 27, 7, 50));
      expect(r.start, DateTime(2026, 11, 27, 8));
    },
  );

  test('hidden category is included', () {
    final e = event(
      content(start: DateTime(2026, 11, 26, 19), categoryId: 'hidden'),
    );
    expect(plan([e], now).future, hasLength(1));
  });

  test('101 reminders cap at 100; due not counted', () {
    final events = [
      for (var i = 0; i < 101; i++)
        event(
          content(start: DateTime(2026, 11, 26, 8).add(Duration(minutes: i))),
          id: 'e$i',
        ),
      event(content(start: DateTime(2026, 11, 25, 19)), id: 'due'),
    ];
    final p = plan(events, now);
    expect(p.future, hasLength(100));
    expect(p.due.single.eventId, 'due');
  });

  test('sorted by at, ties by start then key', () {
    final a = event(
      content(start: DateTime(2026, 11, 27, 10), reminders: [60]),
      id: 'a',
    );
    final b = event(
      content(start: DateTime(2026, 11, 27, 9), reminders: [0]),
      id: 'b',
    );
    final c = event(
      content(start: DateTime(2026, 11, 27, 9), reminders: [0]),
      id: 'a2',
    );
    final d = event(
      content(start: DateTime(2026, 11, 26, 9), reminders: [10]),
      id: 'z',
    );
    final p = plan([a, b, c, d], now);
    expect(p.future.map((r) => r.eventId), ['z', 'a2', 'b', 'a']);
  });

  for (final huge in [
    525601,
    144000000000,
    200000000000,
    1000000000000000,
    9223372036854775807,
  ]) {
    test('huge offset $huge is dropped and normal events still planned', () {
      final bad = event(
        content(start: DateTime(2026, 11, 26, 19), reminders: [huge]),
        id: 'bad',
      );
      final ok = event(
        content(start: DateTime(2026, 11, 26, 19), reminders: [10]),
        id: 'ok',
      );
      final p = plan([bad, ok], now);
      expect(p.future.map((r) => r.eventId), ['ok']);
    });
  }

  test('offset of exactly 365 days is kept', () {
    final e = event(
      content(start: DateTime(2026, 11, 26, 19), reminders: [525600]),
    );
    expect(plan([e], now).due.single.key, 'e|2026-11-26|525600');
  });

  test('zero-length event late yesterday is due just after midnight', () {
    final e = event(
      content(
        start: DateTime(2026, 11, 24, 23, 30),
        end: DateTime(2026, 11, 24, 23, 30),
        reminders: [10],
      ),
    );
    final p = plan([e], DateTime(2026, 11, 25, 0, 10));
    expect(p.due.single.end, DateTime(2026, 11, 25, 0, 30));
  });

  group('반복', () {
    // 10년 전에 시작한 매주 수요일 19시. 2026-11-25 는 수요일.
    final weekly = event(
      content(
        start: DateTime(2016, 11, 23, 19),
        end: DateTime(2016, 11, 23, 21),
      ),
      rule: 'FREQ=WEEKLY',
    );
    EventException ex(DateTime day, [EventContent? o]) => EventException(
      eventId: 'e',
      occurrenceDay: day,
      cancelled: o == null,
      overrideContent: o,
      updatedAt: DateTime(2026),
    );
    List<String> keys(List<PlannedReminder> l) => [for (final r in l) r.key];

    test('회차마다 — 오래전에 시작한 시리즈도', () {
      final p = plan([weekly], now);
      expect(keys(p.due), ['e|2026-11-25|10']);
      expect(keys(p.future), [
        'e|2026-12-02|10',
        'e|2026-12-09|10',
        'e|2026-12-16|10',
        'e|2026-12-23|10',
      ]);
      expect(p.future.first.at, DateTime(2026, 12, 2, 18, 50));
      expect(p.future.first.start, DateTime(2026, 12, 2, 19));
      expect(p.future.first.end, DateTime(2026, 12, 2, 21));
    });

    test('어제 밤에 시작해 아직 안 끝난 회차는 due', () {
      final overnight = event(
        content(
          start: DateTime(2016, 11, 23, 23),
          end: DateTime(2016, 11, 24, 2),
        ),
        rule: 'FREQ=DAILY',
      );
      final p = plan([overnight], DateTime(2026, 11, 25, 1));
      expect(keys(p.due), ['e|2026-11-24|10']);
      expect(p.due.single.end, DateTime(2026, 11, 25, 2));
    });

    test('COUNT · UNTIL 뒤에는 없다', () {
      for (final limit in ['COUNT=523', 'UNTIL=20261202']) {
        // 2026-12-02 가 524번째.
        final p = plan([
          event(weekly.content, rule: 'FREQ=WEEKLY;$limit'),
        ], now);
        expect(
          keys(p.future),
          limit == 'COUNT=523' ? isEmpty : ['e|2026-12-02|10'],
          reason: limit,
        );
      }
    });

    test('지운 회차 · 창 밖으로 옮긴 회차는 없고, 창 안으로 옮겨 온 회차는 있다', () {
      final p = plan(
        [weekly],
        now,
        exceptions: {
          'e': [
            ex(DateTime(2026, 12, 2)),
            // 밖으로.
            ex(DateTime(2026, 12, 9), content(start: DateTime(2027, 3, 1, 9))),
            // 먼 앞날 · 먼 지난날에서 안으로.
            ex(
              DateTime(2027, 6, 2),
              content(start: DateTime(2026, 12, 10, 9), reminders: [30]),
            ),
            ex(DateTime(2020, 1, 1), content(start: DateTime(2026, 12, 11, 9))),
            // 시리즈에 없는 날.
            ex(DateTime(2020, 1, 2), content(start: DateTime(2026, 12, 12, 9))),
          ],
        },
      );
      expect(keys(p.future), [
        'e|2027-06-02|30',
        'e|2020-01-01|10',
        'e|2026-12-16|10',
        'e|2026-12-23|10',
      ]);
    });

    test('회차가 많아도 가까운 100개', () {
      final daily = [
        for (var i = 0; i < 5; i++)
          event(
            content(start: DateTime(2016, 1, 1, 8 + i)),
            id: 'e$i',
            rule: 'FREQ=DAILY',
          ),
      ];
      final p = plan(daily, now);
      expect(p.future, hasLength(100));
      expect(p.future.first.at, DateTime(2026, 11, 26, 7, 50));
      expect(p.future.last.at, DateTime(2026, 12, 15, 11, 50));
    });
  });

  test('anyUpcomingReminder — COUNT 를 다 쓴 시리즈는 아니다', () {
    bool any(String rule) => anyUpcomingReminder(
      events: [event(content(start: DateTime(2026, 11, 20, 9)), rule: rule)],
      exceptions: const {},
      now: now,
    );
    expect(any('FREQ=DAILY;COUNT=5'), isFalse); // 11-24 까지
    expect(any('FREQ=DAILY;COUNT=6'), isTrue);
    expect(any('FREQ=MONTHLY;COUNT=2'), isTrue);
    expect(any('FREQ=YEARLY;INTERVAL=99;COUNT=2'), isTrue);
    expect(any('FREQ=DAILY;COUNT=1'), isFalse);
  });
}
