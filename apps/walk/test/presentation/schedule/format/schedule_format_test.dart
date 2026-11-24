import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/schedule/entity/occurrence.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/presentation/schedule/format/schedule_format.dart';

Occurrence _occ(DateTime start, DateTime end, {bool allDay = false}) =>
    Occurrence(
      eventId: 'e',
      occurrenceDay: DateTime(start.year, start.month, start.day),
      content: EventContent(
        categoryId: 'c',
        title: 't',
        note: '',
        place: '',
        allDay: allDay,
        start: start,
        end: end,
        reminders: const [],
      ),
      repeats: false,
      overridden: false,
    );

void main() {
  final ko = lookupAppLocalizations(const Locale('ko'));
  final en = lookupAppLocalizations(const Locale('en'));
  final ja = lookupAppLocalizations(const Locale('ja'));
  final now = DateTime(2026, 11, 24, 8);

  setUpAll(() async {
    for (final l in ['ko', 'en', 'ja']) {
      await initializeDateFormatting(l);
    }
  });

  group('recurrence', () {
    test('매주 화목 · 날짜까지', () {
      final r = Recurrence(
        freq: RecurFreq.weekly,
        weekdays: {DateTime.thursday, DateTime.tuesday},
        until: DateTime(2026, 12, 30),
      );
      expect(ScheduleFormat.recurrence(ko, r), '매주 화, 목 · 12월 30일까지');
      expect(
        ScheduleFormat.recurrence(en, r),
        'Every week on Tue, Thu · until Dec 30',
      );
      expect(ScheduleFormat.recurrence(ja, r), '毎週 火、木 · 12月30日まで');
    });

    test('요일은 설정의 한 주의 시작부터 — 규칙의 기준 주와 상관없다', () {
      for (final wkst in [1, 3, 7]) {
        final r = Recurrence(
          freq: RecurFreq.weekly,
          weekdays: {DateTime.sunday, DateTime.monday, DateTime.thursday},
          weekStart: wkst,
        );
        expect(ScheduleFormat.recurrence(ko, r), '매주 월, 목, 일');
        expect(
          ScheduleFormat.recurrence(ko, r, weekStart: DateTime.sunday),
          '매주 일, 월, 목',
        );
      }
    });

    test('격주 · 매일 · 매년', () {
      expect(
        ScheduleFormat.recurrence(
          ko,
          Recurrence(
            freq: RecurFreq.weekly,
            interval: 2,
            weekdays: {DateTime.tuesday},
          ),
        ),
        '2주마다 화',
      );
      expect(
        ScheduleFormat.recurrence(
          en,
          Recurrence(
            freq: RecurFreq.weekly,
            interval: 2,
            weekdays: {DateTime.tuesday},
          ),
        ),
        'Every 2 weeks on Tue',
      );
      expect(
        ScheduleFormat.recurrence(ko, const Recurrence(freq: RecurFreq.daily)),
        '매일',
      );
      expect(
        ScheduleFormat.recurrence(
          en,
          const Recurrence(freq: RecurFreq.daily, interval: 3),
        ),
        'Every 3 days',
      );
      expect(
        ScheduleFormat.recurrence(ko, const Recurrence(freq: RecurFreq.yearly)),
        '매년',
      );
      expect(
        ScheduleFormat.recurrence(en, const Recurrence(freq: RecurFreq.yearly)),
        'Every year',
      );
    });

    test('빈 요일 · 빈 매월은 시작일을 따른다', () {
      final start = DateTime(2026, 11, 24); // 화
      expect(
        ScheduleFormat.recurrence(
          ko,
          const Recurrence(freq: RecurFreq.weekly),
          start: start,
        ),
        '매주 화',
      );
      expect(
        ScheduleFormat.recurrence(ko, const Recurrence(freq: RecurFreq.weekly)),
        '매주',
      );
      expect(
        ScheduleFormat.recurrence(
          ko,
          const Recurrence(freq: RecurFreq.monthly),
          start: start,
        ),
        '매월 24일',
      );
      expect(
        ScheduleFormat.recurrence(
          ko,
          const Recurrence(freq: RecurFreq.monthly),
        ),
        '매월',
      );
    });

    test('매월 n일 · n번째 요일 · 마지막 요일 · 마지막 날', () {
      Recurrence m(MonthlyBy by, {int interval = 1}) =>
          Recurrence(freq: RecurFreq.monthly, interval: interval, monthly: by);
      expect(ScheduleFormat.recurrence(ko, m(const MonthlyBy.day(5))), '매월 5일');
      expect(
        ScheduleFormat.recurrence(en, m(const MonthlyBy.day(5))),
        'Every month on day 5',
      );
      expect(
        ScheduleFormat.recurrence(
          ko,
          m(const MonthlyBy.nthWeekday(2, DateTime.tuesday)),
        ),
        '매월 2번째 화',
      );
      expect(
        ScheduleFormat.recurrence(
          en,
          m(const MonthlyBy.nthWeekday(3, DateTime.tuesday)),
        ),
        'Every month on the 3rd Tue',
      );
      expect(
        ScheduleFormat.recurrence(
          ko,
          m(const MonthlyBy.nthWeekday(-1, DateTime.friday)),
        ),
        '매월 마지막 금',
      );
      expect(
        ScheduleFormat.recurrence(ko, m(const MonthlyBy.lastDay())),
        '매월 마지막 날',
      );
      expect(
        ScheduleFormat.recurrence(
          en,
          m(const MonthlyBy.lastDay(), interval: 2),
        ),
        'Every 2 months on the last day',
      );
    });

    test('n회 · 영어 복수형', () {
      const r = Recurrence(freq: RecurFreq.daily, count: 10);
      expect(ScheduleFormat.recurrence(ko, r), '매일 · 10회');
      expect(ScheduleFormat.recurrence(en, r), 'Every day · 10 times');
      expect(
        ScheduleFormat.recurrence(
          en,
          const Recurrence(freq: RecurFreq.daily, count: 1),
        ),
        'Every day · 1 time',
      );
    });

    test('끝 날짜가 시작과 다른 해면 연도를 적는다', () {
      final r = Recurrence(freq: RecurFreq.daily, until: DateTime(2027, 1, 5));
      expect(
        ScheduleFormat.recurrence(ko, r, start: DateTime(2026, 11, 24)),
        '매일 · 2027년 1월 5일까지',
      );
    });
  });

  group('reminder', () {
    test('시각 있는 일정', () {
      String f(int m) => ScheduleFormat.reminder(ko, m, allDay: false);
      expect(f(0), '정각');
      expect(f(5), '5분 전');
      expect(f(30), '30분 전');
      expect(f(60), '1시간 전');
      expect(f(90), '90분 전');
      expect(f(120), '2시간 전');
      expect(f(1440), '1일 전');
      expect(f(2880), '2일 전');
    });

    test('종일 일정', () {
      String f(int m) => ScheduleFormat.reminder(ko, m, allDay: true);
      expect(f(0), '당일');
      expect(f(1440), '1일 전');
      expect(f(2880), '2일 전');
      expect(f(10080), '1주 전');
    });

    test('영어 복수형', () {
      String f(int m, {bool allDay = false}) =>
          ScheduleFormat.reminder(en, m, allDay: allDay);
      expect(f(0), 'At start time');
      expect(f(0, allDay: true), 'On the day');
      expect(f(5), '5 minutes before');
      expect(f(1), '1 minute before');
      expect(f(60), '1 hour before');
      expect(f(120), '2 hours before');
      expect(f(1440), '1 day before');
      expect(f(2880), '2 days before');
      expect(f(10080, allDay: true), '1 week before');
    });
  });

  test('monthTitle', () {
    expect(ScheduleFormat.monthTitle(ko, DateTime(2026, 11, 5)), '2026년 11월');
    expect(
      ScheduleFormat.monthTitle(en, DateTime(2026, 11, 5)),
      'November 2026',
    );
  });

  group('timeRange', () {
    final day = DateTime(2026, 11, 24);
    test('시각 있는 하루 일정 · 24시간', () {
      final o = _occ(DateTime(2026, 11, 24, 10), DateTime(2026, 11, 24, 11));
      expect(
        ScheduleFormat.timeRangeFor(ko, o, day, is24Hour: true),
        '10:00–11:00',
      );
    });

    test('끝이 시작과 같으면 시작 시각만', () {
      final o = _occ(DateTime(2026, 11, 24, 10), DateTime(2026, 11, 24, 10));
      expect(ScheduleFormat.timeRangeFor(ko, o, day, is24Hour: true), '10:00');
    });

    test('12시간제', () {
      final o = _occ(DateTime(2026, 11, 24, 19), DateTime(2026, 11, 24, 21));
      expect(
        ScheduleFormat.timeRangeFor(en, o, day, is24Hour: false),
        '7:00\u202fPM–9:00\u202fPM',
      );
    });

    test('종일 하루', () {
      final o = _occ(
        DateTime(2026, 11, 24),
        DateTime(2026, 11, 24),
        allDay: true,
      );
      expect(ScheduleFormat.timeRangeFor(ko, o, day, is24Hour: true), '종일');
      expect(
        ScheduleFormat.timeRangeFor(en, o, day, is24Hour: true),
        'All day',
      );
    });

    test('종일 며칠 — 꼬리는 dayIndex', () {
      final o = _occ(
        DateTime(2026, 11, 23),
        DateTime(2026, 11, 25),
        allDay: true,
      );
      expect(
        ScheduleFormat.timeRangeFor(
          ko,
          o,
          DateTime(2026, 11, 24),
          is24Hour: true,
        ),
        '종일 (2/3일)',
      );
      expect(
        ScheduleFormat.timeRangeFor(
          ko,
          o,
          DateTime(2026, 11, 23),
          is24Hour: true,
        ),
        '종일 (1/3일)',
      );
    });

    test('자정을 넘는 시각 일정', () {
      final o = _occ(DateTime(2026, 11, 24, 22), DateTime(2026, 11, 25, 2));
      expect(
        ScheduleFormat.timeRangeFor(
          ko,
          o,
          DateTime(2026, 11, 24),
          is24Hour: true,
        ),
        '22:00– (1/2일)',
      );
      expect(
        ScheduleFormat.timeRangeFor(
          ko,
          o,
          DateTime(2026, 11, 25),
          is24Hour: true,
        ),
        '–02:00 (2/2일)',
      );
    });

    test('정확히 자정에 끝나면 다음 날로 번지지 않는다', () {
      final o = _occ(DateTime(2026, 11, 24, 23), DateTime(2026, 11, 25));
      expect(
        ScheduleFormat.timeRangeFor(ko, o, day, is24Hour: true),
        '23:00–00:00',
      );
    });

    test('3일 이상 시각 일정의 가운데 날은 종일', () {
      final o = _occ(DateTime(2026, 11, 23, 20), DateTime(2026, 11, 25, 9));
      expect(
        ScheduleFormat.timeRangeFor(
          ko,
          o,
          DateTime(2026, 11, 24),
          is24Hour: true,
        ),
        '종일 (2/3일)',
      );
    });
  });

  group('whenLine', () {
    test('오늘 · 내일 · 어제 · 날짜', () {
      Occurrence at(DateTime d) => _occ(
        DateTime(d.year, d.month, d.day, 19),
        DateTime(d.year, d.month, d.day, 21),
      );
      String f(DateTime d) =>
          ScheduleFormat.whenLineFor(ko, at(d), now, is24Hour: true);
      expect(f(DateTime(2026, 11, 24)), '오늘 19:00–21:00');
      expect(f(DateTime(2026, 11, 25)), '내일 19:00–21:00');
      expect(f(DateTime(2026, 11, 23)), '어제 19:00–21:00');
      expect(f(DateTime(2026, 11, 28)), '11월 28일 (토) 19:00–21:00');
      expect(
        ScheduleFormat.whenLineFor(
          en,
          at(DateTime(2026, 11, 25)),
          now,
          is24Hour: true,
        ),
        'Tomorrow 19:00–21:00',
      );
    });

    test('종일', () {
      final o = _occ(
        DateTime(2026, 11, 24),
        DateTime(2026, 11, 24),
        allDay: true,
      );
      expect(ScheduleFormat.whenLineFor(ko, o, now, is24Hour: true), '오늘 종일');
    });

    test('여러 날은 시작 – 끝', () {
      final timed = _occ(DateTime(2026, 11, 24, 22), DateTime(2026, 11, 25, 2));
      expect(
        ScheduleFormat.whenLineFor(ko, timed, now, is24Hour: true),
        '오늘 22:00 – 내일 02:00',
      );
      final all = _occ(
        DateTime(2026, 11, 24),
        DateTime(2026, 11, 26),
        allDay: true,
      );
      expect(
        ScheduleFormat.whenLineFor(ko, all, now, is24Hour: true),
        '오늘 – 11월 26일 (목)',
      );
    });
  });

  group('whenLine 날짜 경계', () {
    String f(Occurrence o, DateTime n, {AppLocalizations? l}) =>
        ScheduleFormat.whenLineFor(l ?? ko, o, n, is24Hour: true);

    test('정각 자정에 끝나는 여러 날 일정은 끝의 진짜 날짜를 적는다', () {
      final o = _occ(DateTime(2026, 11, 24, 22), DateTime(2026, 11, 26));
      expect(f(o, now), '오늘 22:00 – 11월 26일 (목) 00:00');
    });

    test('같은 날 22:00–24:00 은 다른 날을 말하지 않는다', () {
      final o = _occ(DateTime(2026, 11, 24, 22), DateTime(2026, 11, 25));
      expect(f(o, now), '오늘 22:00–00:00');
    });

    test('다른 해의 now — 연도를 적는다', () {
      final o = _occ(DateTime(2026, 11, 24, 19), DateTime(2026, 11, 24, 21));
      expect(f(o, DateTime(2027, 1, 5)), '2026년 11월 24일 (화) 19:00–21:00');
    });

    test('월말 · 연말의 내일', () {
      Occurrence at(DateTime d) => _occ(
        DateTime(d.year, d.month, d.day, 9),
        DateTime(d.year, d.month, d.day, 10),
      );
      expect(
        f(at(DateTime(2026, 12, 1)), DateTime(2026, 11, 30, 8)),
        '내일 09:00–10:00',
      );
      expect(
        f(at(DateTime(2027, 1, 1)), DateTime(2026, 12, 31, 8)),
        '내일 09:00–10:00',
      );
      expect(
        f(at(DateTime(2027, 1, 1)), DateTime(2026, 12, 30, 8)),
        '2027년 1월 1일 (금) 09:00–10:00',
      );
    });

    test('어제 시작해 내일 끝나는 일정', () {
      final o = _occ(DateTime(2026, 11, 23, 22), DateTime(2026, 11, 25, 2));
      expect(f(o, now), '어제 22:00 – 내일 02:00');
      final all = _occ(
        DateTime(2026, 11, 23),
        DateTime(2026, 11, 25),
        allDay: true,
      );
      expect(f(all, now), '어제 – 내일');
    });
  });

  testWidgets('context 래퍼는 기기 24시간 설정을 따른다', (tester) async {
    late String line24;
    late String line12;
    final o = _occ(DateTime(2026, 11, 24, 19), DateTime(2026, 11, 24, 21));
    for (final is24 in [true, false]) {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(alwaysUse24HourFormat: is24),
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (c) {
                final s = ScheduleFormat.whenLine(c, o, now);
                if (is24) {
                  line24 = s;
                } else {
                  line12 = s;
                }
                return const SizedBox();
              },
            ),
          ),
        ),
      );
    }
    expect(line24, 'Today 19:00–21:00');
    // flutter_localizations 가 심는 en 날짜 데이터는 AM/PM 앞이 일반 공백이다.
    expect(line12.replaceAll('\u202f', ' '), 'Today 7:00 PM–9:00 PM');
  });

  test('hourFor — 시간 눈금의 시각', () {
    expect(ScheduleFormat.hourFor(ko, 9, is24Hour: true), '09:00');
    expect(ScheduleFormat.hourFor(ko, 14, is24Hour: false), '오후 2시');
    expect(
      ScheduleFormat.hourFor(en, 14, is24Hour: false).replaceAll('\u202f', ' '),
      '2 PM',
    );
    expect(ScheduleFormat.hourFor(ja, 14, is24Hour: true), '14:00');
  });
}
