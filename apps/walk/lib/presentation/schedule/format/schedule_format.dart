import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/entity/recurrence.dart';
import '../../diary/format/diary_format.dart';

/// 일정 화면 · 알림의 글 모양.
///
/// `…For` 는 BuildContext 없이 쓰는 핵심이다(네이티브 알림 글은 기기 언어로
/// `lookupAppLocalizations` 해서 만든다). `intl` 날짜 데이터가 그 언어로 초기화돼 있어야 한다.
/// context 를 받는 것은 기기의 24시간제 설정을 읽어 핵심에 넘기는 얇은 껍데기다.
abstract final class ScheduleFormat {
  static const _dash = '–';

  /// `10:00–11:00` · `종일` · 며칠에 걸치면 꼬리 `(2/3일)`. [day] 는 보여 줄 날(날짜만 본다).
  static String timeRange(BuildContext c, Occurrence o, DateTime day) =>
      timeRangeFor(
        AppLocalizations.of(c),
        o,
        day,
        is24Hour: MediaQuery.alwaysUse24HourFormatOf(c),
      );

  /// 알림 · 상세용 `오늘 19:00–21:00`.
  static String whenLine(BuildContext c, Occurrence o, DateTime now) =>
      whenLineFor(
        AppLocalizations.of(c),
        o,
        now,
        is24Hour: MediaQuery.alwaysUse24HourFormatOf(c),
      );

  static String timeRangeFor(
    AppLocalizations l,
    Occurrence o,
    DateTime day, {
    required bool is24Hour,
  }) {
    final span = _Span.of(o);
    final d = DateTime(day.year, day.month, day.day);
    final index =
        DateTime.utc(d.year, d.month, d.day)
            .difference(
              DateTime.utc(span.first.year, span.first.month, span.first.day),
            )
            .inDays +
        1;
    final tail = span.days > 1
        ? ' ${l.walkScheduleDayOf(index, span.days)}'
        : '';
    final content = o.content;
    if (content.allDay) return '${l.walkScheduleAllDay}$tail';

    String t(DateTime x) => _time(l, x, is24Hour);
    if (span.days == 1) {
      final range = content.end.isAfter(content.start)
          ? '${t(content.start)}$_dash${t(content.end)}'
          : t(content.start);
      return range;
    }
    final String body;
    if (d == span.first) {
      body = '${t(content.start)}$_dash';
    } else if (d == span.last) {
      body = '$_dash${t(content.end)}';
    } else {
      body = l.walkScheduleAllDay;
    }
    return '$body$tail';
  }

  static String whenLineFor(
    AppLocalizations l,
    Occurrence o,
    DateTime now, {
    required bool is24Hour,
  }) {
    final span = _Span.of(o);
    final content = o.content;
    String label(DateTime d) => dayLabel(l, d, now);
    if (span.days > 1) {
      if (content.allDay) {
        return '${label(span.first)} $_range ${label(span.last)}';
      }
      // 시각 일정의 끝 날짜는 `end` 자신의 날이다(정각 자정이면 마지막 날이 아니라 그 자정의 날).
      final endDay = DateTime(
        content.end.year,
        content.end.month,
        content.end.day,
      );
      return '${label(span.first)} ${_time(l, content.start, is24Hour)} '
          '$_range ${label(endDay)} ${_time(l, content.end, is24Hour)}';
    }
    final time = content.allDay
        ? l.walkScheduleAllDay
        : content.end.isAfter(content.start)
        ? '${_time(l, content.start, is24Hour)}$_dash${_time(l, content.end, is24Hour)}'
        : _time(l, content.start, is24Hour);
    return '${label(span.first)} $time';
  }

  static const _range = _dash;

  /// `매주 화, 목 · 12월 30일까지`. 요일 · 날이 비어 있는 규칙(시작일을 따른다)은
  /// [start] 가 있어야 그 요일 · 날을 적는다. [start] 가 없으면 `매주` · `매월` 까지만.
  /// 요일은 [weekStart](설정의 한 주의 시작)부터 — 규칙의 기준 주는 아무 요일이나 될 수 있다.
  static String recurrence(
    AppLocalizations l,
    Recurrence r, {
    DateTime? start,
    int weekStart = DateTime.monday,
  }) {
    final locale = l.localeName;
    final parts = <String>[];
    switch (r.freq) {
      case RecurFreq.daily:
        parts.add(l.walkScheduleEveryDay(r.interval));
      case RecurFreq.weekly:
        final days = r.weekdays.isNotEmpty
            ? [
                for (final d in weekdaysFrom(weekStart))
                  if (r.weekdays.contains(d)) d,
              ]
            : [if (start != null) start.weekday];
        final head = l.walkScheduleEveryWeek(r.interval);
        parts.add(
          days.isEmpty
              ? head
              : '$head ${l.walkScheduleOnWeekdays(days.map((d) => weekday(l, d)).join(l.walkScheduleWeekdaySeparator))}',
        );
      case RecurFreq.monthly:
        final head = l.walkScheduleEveryMonth(r.interval);
        final on = switch (r.monthly) {
          MonthlyByDay(:final day) => l.walkScheduleOnMonthDay(day),
          MonthlyByNthWeekday(:final nth, :final weekday) =>
            nth == -1
                ? l.walkScheduleOnLastWeekday(
                    ScheduleFormat.weekday(l, weekday),
                  )
                : l.walkScheduleOnNthWeekday(
                    '$nth',
                    ScheduleFormat.weekday(l, weekday),
                  ),
          MonthlyByLastDay() => l.walkScheduleOnLastDay,
          null => start == null ? null : l.walkScheduleOnMonthDay(start.day),
        };
        parts.add(on == null ? head : '$head $on');
      case RecurFreq.yearly:
        parts.add(l.walkScheduleEveryYear(r.interval));
    }
    final until = r.until;
    if (until != null) {
      final sameYear = start == null || start.year == until.year;
      final fmt = sameYear ? DateFormat.MMMd(locale) : DateFormat.yMMMd(locale);
      parts.add(l.walkScheduleUntil(fmt.format(until)));
    } else if (r.count != null) {
      parts.add(l.walkScheduleCount(r.count!));
    }
    return parts.join(' · ');
  }

  /// 시각 있는 일정은 정각 · 분 · 시간 · 일 전, 종일은 당일 · 일 · 주 전.
  /// [minutes] 는 종일이면 `일수 × 1440`.
  static String reminder(
    AppLocalizations l,
    int minutes, {
    required bool allDay,
  }) {
    if (minutes <= 0) {
      return allDay
          ? l.walkScheduleReminderSameDay
          : l.walkScheduleReminderAtStart;
    }
    if (allDay && minutes % 10080 == 0) {
      return l.walkScheduleReminderWeeksBefore(minutes ~/ 10080);
    }
    if (minutes % 1440 == 0) {
      return l.walkScheduleReminderDaysBefore(minutes ~/ 1440);
    }
    if (minutes % 60 == 0) {
      return l.walkScheduleReminderHoursBefore(minutes ~/ 60);
    }
    return l.walkScheduleReminderMinutesBefore(minutes);
  }

  /// `2026년 11월` · `November 2026`.
  static String monthTitle(AppLocalizations l, DateTime month) =>
      DateFormat.yMMMM(l.localeName).format(month);

  /// 시간 눈금의 시각 — `09:00` · `오후 2시` · `2 PM`.
  static String hourFor(
    AppLocalizations l,
    int hour, {
    required bool is24Hour,
  }) => (is24Hour ? DateFormat.Hm(l.localeName) : DateFormat.j(l.localeName))
      .format(DateTime(2024, 1, 1, hour));

  static String _time(AppLocalizations l, DateTime t, bool is24Hour) =>
      (is24Hour ? DateFormat.Hm(l.localeName) : DateFormat.jm(l.localeName))
          .format(t);

  /// 날짜 머리 — `오늘` · `내일` · `어제` · `11월 27일 (금)`, 다른 해면 연도까지.
  static String dayLabel(AppLocalizations l, DateTime d, DateTime now) {
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    if (DiaryFormat.sameDay(d, tomorrow)) return l.walkScheduleTomorrow;
    return DiaryFormat.dayHeader(l, d, now);
  }

  /// `화`. 2024-01-01 이 월요일이라 1~7(월~일)을 그대로 쓴다.
  static String weekday(AppLocalizations l, int weekday) =>
      DateFormat.E(l.localeName).format(DateTime(2024, 1, weekday));

  /// `화요일`.
  static String weekdayLong(AppLocalizations l, int weekday) =>
      DateFormat.EEEE(l.localeName).format(DateTime(2024, 1, weekday));

  /// [weekStart] 부터의 일곱 요일(1~7).
  static List<int> weekdaysFrom(int weekStart) => [
    for (var i = 0; i < DateTime.daysPerWeek; i++)
      (weekStart - 1 + i) % DateTime.daysPerWeek + 1,
  ];
}

/// 회차가 걸치는 날들 — 종일 `end` 는 마지막 날 포함, 시각 있는 `end` 는 포함하지 않는 끝
/// (정각 자정에 끝나면 그 전날까지).
class _Span {
  final DateTime first;
  final DateTime last;
  final int days;

  const _Span._(this.first, this.last, this.days);

  factory _Span.of(Occurrence o) {
    final c = o.content;
    final first = DateTime(c.start.year, c.start.month, c.start.day);
    var last = DateTime(c.end.year, c.end.month, c.end.day);
    final midnightEnd =
        c.end.hour == 0 && c.end.minute == 0 && c.end.isAfter(c.start);
    if (!c.allDay && midnightEnd) {
      last = DateTime(last.year, last.month, last.day - 1);
    }
    if (last.isBefore(first)) last = first;
    // 달력 날수는 DST 에 흔들리지 않게 UTC 로 센다.
    final days =
        DateTime.utc(
          last.year,
          last.month,
          last.day,
        ).difference(DateTime.utc(first.year, first.month, first.day)).inDays +
        1;
    return _Span._(first, last, days);
  }
}
