import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/occurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/presentation/schedule/widget/day_layout.dart';

import '../../../support/schedule_fakes.dart';

void main() {
  final day = DateTime(2026, 11, 25);

  /// `9:30`(그날) · `-1 22:00`(전날) · `+1 1:00`(다음 날).
  DateTime at(String s) {
    final m = RegExp(r'^(?:([+-]\d+) )?(\d+):(\d+)$').firstMatch(s)!;
    return DateTime(
      day.year,
      day.month,
      day.day + int.parse(m[1] ?? '0'),
      int.parse(m[2]!),
      int.parse(m[3]!),
    );
  }

  /// id 가 `0` · `1` … 인 회차들. `시작>끝`.
  List<Occurrence> timed(List<String> spans) => [
    for (final (i, s) in spans.indexed)
      occurrence(
        eventContent(
          title: '$i',
          start: at(s.split('>').first),
          end: at(s.split('>').last),
        ),
        id: '$i',
      ),
  ];

  /// `id@열/열수 시작-끝(분)`.
  List<String> slots(List<Occurrence> all, [DateTime? on]) => [
    for (final s in layoutDay(all, on ?? day))
      '${s.occurrence.eventId}@${s.column}/${s.columns} ${s.start}-${s.end}',
  ];

  group('layoutDay', () {
    for (final (name, spans, expected)
        in <(String, List<String>, List<String>)>[
          ('하나면 온 폭', ['9:30>10:30'], ['0@0/1 570-630']),
          (
            '겹친 둘은 반반',
            ['9:00>10:00', '9:30>11:00'],
            ['0@0/2 540-600', '1@1/2 570-660'],
          ),
          (
            '맞닿은 것은 겹치지 않는다',
            ['9:00>10:00', '10:00>11:00'],
            ['0@0/1 540-600', '1@0/1 600-660'],
          ),
          (
            '묶음의 끝에 맞닿은 것은 새 묶음',
            ['9:00>10:00', '9:00>10:00', '10:00>11:00'],
            ['0@0/2 540-600', '1@1/2 540-600', '2@0/1 600-660'],
          ),
          (
            '이어 겹친 셋은 한 묶음 — 빈 열을 다시 쓰고 열 수는 함께',
            ['9:00>10:00', '9:30>11:00', '10:00>12:00'],
            ['0@0/2 540-600', '1@1/2 570-660', '2@0/2 600-720'],
          ),
          (
            '묶음이 끊기면 열 수도 따로',
            ['9:00>10:00', '9:00>10:00', '9:00>10:00', '12:00>13:00'],
            [
              '0@0/3 540-600',
              '1@1/3 540-600',
              '2@2/3 540-600',
              '3@0/1 720-780',
            ],
          ),
          (
            '같은 시작이면 긴 것이 앞 열',
            ['9:00>10:00', '9:00>12:00'],
            ['1@0/2 540-720', '0@1/2 540-600'],
          ),
          (
            '길이 0 은 최소 높이를 갖고 그 높이로 겹친다',
            ['9:00>9:00', '9:10>10:00', '9:30>9:30'],
            ['0@0/2 540-555', '1@1/2 550-600', '2@0/2 570-585'],
          ),
          (
            '아주 짧은 것도 최소 높이 — 보이는 높이가 맞닿으면 겹치지 않는다',
            ['9:00>9:05', '9:15>10:00'],
            ['0@0/1 540-555', '1@0/1 555-600'],
          ),
          (
            '하루 끝의 짧은 것은 그날 안으로 당긴다',
            ['23:58>23:58', '23:00>23:50'],
            ['1@0/2 1380-1430', '0@1/2 1425-1440'],
          ),
          ('자정에 시작', ['0:00>1:00'], ['0@0/1 0-60']),
          ('자정 정각의 길이 0 은 그날', ['0:00>0:00'], ['0@0/1 0-15']),
          ('앞날에서 넘어온 것은 0시부터', ['-1 23:00>1:30'], ['0@0/1 0-90']),
          ('다음 날로 넘어가면 24시까지', ['23:00>+1 1:30'], ['0@0/1 1380-1440']),
          ('자정 정각에 끝나면 24시까지', ['22:00>+1 0:00'], ['0@0/1 1320-1440']),
          ('앞날 자정 정각에 끝난 것은 없다', ['-1 22:00>0:00'], []),
          ('다음 날 자정 정각의 것은 없다', ['+1 0:00>+1 0:00'], []),
          ('앞날 · 다음 날 것은 없다', ['-1 9:00>-1 10:00', '+1 9:00>+1 10:00'], []),
          ('24시간짜리는 종일 칸으로', ['10:00>+1 10:00'], []),
          ('24시간보다 1분 짧으면 눈금에', ['10:00>+1 9:59'], ['0@0/1 600-1440']),
          ('끝이 시작보다 앞서도(깨진 값) 시작에 보인다', ['10:00>9:00'], ['0@0/1 600-615']),
        ]) {
      test(name, () => expect(slots(timed(spans)), expected));
    }

    test('종일은 없다', () {
      expect(
        slots([occurrence(eventContent(allDay: true, start: day))]),
        isEmpty,
      );
    });

    test('받은 차례가 달라도 같은 자리', () {
      final all = timed([
        '9:00>10:00',
        '9:00>10:00',
        '9:30>9:30',
        '9:45>12:00',
        '10:00>11:00',
        '9:00>10:00',
      ]);
      final expected = slots(all);
      for (var shift = 1; shift < all.length; shift++) {
        final rotated = [...all.skip(shift), ...all.take(shift)];
        expect(slots(rotated), expected);
        expect(slots(rotated.reversed.toList()), expected);
      }
    });

    test('한 열 안에서는 겹치지 않고, 한 묶음은 열 수가 같다', () {
      final all = timed([
        for (var i = 0; i < 60; i++)
          '${(i * 37) % 23}:${(i * 13) % 60}>${(i * 37) % 23 + (i % 3 == 0 ? 0 : 1)}:${(i * 13) % 60}',
      ]);
      final placed = layoutDay(all, day);
      expect(placed, hasLength(60));
      for (final a in placed) {
        expect(a.column, lessThan(a.columns));
        for (final b in placed) {
          if (identical(a, b)) continue;
          final overlaps = a.start < b.end && b.start < a.end;
          if (!overlaps) continue;
          expect(a.columns, b.columns);
          expect(a.column, isNot(b.column));
        }
      }
    });

    // TZ=America/New_York 로도 돌린다 — 3월 8일은 23시간, 11월 1일은 25시간이다.
    for (final date in [DateTime(2026, 3, 8), DateTime(2026, 11)]) {
      test('DST 날(${date.month}/${date.day})에도 벽시계 자리', () {
        final all = [
          for (final h in [5, 12, 23])
            occurrence(
              eventContent(
                start: DateTime(date.year, date.month, date.day, h),
                end: DateTime(date.year, date.month, date.day, h, 30),
              ),
              id: '$h',
            ),
        ];
        expect(slots(all, date), [
          '5@0/1 300-330',
          '12@0/1 720-750',
          '23@0/1 1380-1410',
        ]);
      });
    }

    test('DST 로 25시간인 날도 벽시계 24시간이면 종일 칸', () {
      for (final date in [DateTime(2026, 3, 8), DateTime(2026, 11)]) {
        EventContent span(int days, int h, int mi) => eventContent(
          start: DateTime(date.year, date.month, date.day),
          end: DateTime(date.year, date.month, date.day + days, h, mi),
        );
        expect(showsInAllDayStrip(span(1, 0, 0)), isTrue);
        expect(showsInAllDayStrip(span(0, 23, 59)), isFalse);
      }
    });
  });

  group('layoutAllDay', () {
    final week = [for (var i = 0; i < 7; i++) DateTime(2026, 11, 22 + i)];

    /// `시작일-끝일` (11월).
    List<Occurrence> allDay(List<(int, int)> spans) => [
      for (final (i, (from, to)) in spans.indexed)
        occurrence(
          eventContent(
            title: '$i',
            allDay: true,
            start: DateTime(2026, 11, from),
            end: DateTime(2026, 11, to),
          ),
          id: '$i',
        ),
    ];

    /// `id 열+폭 줄`.
    List<String> bars(List<Occurrence> all, [List<DateTime>? days]) => [
      for (final b in layoutAllDay(all, days ?? week))
        '${b.occurrence.eventId} ${b.column}+${b.span} ${b.row}',
    ];

    for (final (name, spans, expected)
        in <(String, List<(int, int)>, List<String>)>[
          ('하루', [(25, 25)], ['0 3+1 0']),
          ('며칠짜리는 한 막대', [(24, 26)], ['0 2+3 0']),
          ('앞뒤로 넘치면 보이는 주까지', [(20, 23), (27, 30)], ['0 0+2 0', '1 5+2 0']),
          (
            '겹치면 다음 줄, 비면 같은 줄',
            [(22, 24), (24, 25), (25, 26)],
            ['0 0+3 0', '1 2+2 1', '2 3+2 0'],
          ),
          ('같은 시작이면 긴 것이 윗줄', [(24, 24), (24, 26)], ['1 2+3 0', '0 2+1 1']),
          ('밖이면 없다', [(21, 21), (29, 30)], []),
        ]) {
      test(name, () => expect(bars(allDay(spans)), expected));
    }

    test('24시간 이상인 시각 일정도 — 자정 정각에 끝나면 그날은 뺀다', () {
      final all = [
        occurrence(
          eventContent(
            start: DateTime(2026, 11, 23, 10),
            end: DateTime(2026, 11, 25),
          ),
          id: 'a',
        ),
        occurrence(
          eventContent(
            start: DateTime(2026, 11, 23, 10),
            end: DateTime(2026, 11, 23, 12),
          ),
          id: 'b',
        ),
      ];
      expect(bars(all), ['a 1+2 0']);
    });

    test('하루 보기면 그날만', () {
      expect(bars(allDay([(24, 26), (26, 26)]), [day]), ['0 0+1 0']);
    });

    test('받은 차례가 달라도 같은 자리', () {
      final all = allDay([(24, 25), (24, 25), (22, 28), (25, 25)]);
      expect(bars(all.reversed.toList()), bars(all));
    });
  });
}
