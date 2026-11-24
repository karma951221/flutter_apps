import 'package:freezed_annotation/freezed_annotation.dart';

import 'wall_clock.dart';

part 'recurrence.freezed.dart';

enum RecurFreq { daily, weekly, monthly, yearly }

/// 매월 반복의 날 고르기. 없는 날(31일 등)의 회차는 건너뛴다.
@freezed
sealed class MonthlyBy with _$MonthlyBy {
  /// 매월 [day]일(1~31).
  const factory MonthlyBy.day(int day) = MonthlyByDay;

  /// 매월 [nth]번째(1~4, 마지막 = -1) [weekday] 요일(DateTime.monday..sunday).
  const factory MonthlyBy.nthWeekday(int nth, int weekday) =
      MonthlyByNthWeekday;

  /// 매월 마지막 날.
  const factory MonthlyBy.lastDay() = MonthlyByLastDay;
}

/// RFC 5545 RRULE 의 부분집합(스펙 §6.1). 앱은 이 부분집합만 만든다.
///
/// [weekdays] 는 매주일 때만 쓴다(비면 시작일의 요일). [monthly] 는 매월일 때만 쓰고
/// 비면 시작일의 일. 매년은 시작일의 월일. [until] 은 날짜이고 포함한다.
/// [weekStart] 는 격주 이상의 기준 주 — 만들 때는 설정값, 날짜를 옮기면 함께 밀려 아무 요일이나 된다.
@freezed
class Recurrence with _$Recurrence {
  @override
  final RecurFreq freq;
  @override
  final int interval;
  @override
  final Set<int> weekdays;
  @override
  final MonthlyBy? monthly;
  @override
  final int weekStart;
  @override
  final DateTime? until;
  @override
  final int? count;

  const Recurrence({
    required this.freq,
    this.interval = 1,
    this.weekdays = const {},
    this.monthly,
    this.weekStart = DateTime.sunday,
    this.until,
    this.count,
  });

  /// 예: `FREQ=WEEKLY;INTERVAL=2;BYDAY=TU,TH;WKST=SU;UNTIL=20261230`.
  /// `INTERVAL` 은 1 이면 적지 않는다.
  String toRRule() {
    final parts = <String>[
      'FREQ=${switch (freq) {
        RecurFreq.daily => 'DAILY',
        RecurFreq.weekly => 'WEEKLY',
        RecurFreq.monthly => 'MONTHLY',
        RecurFreq.yearly => 'YEARLY',
      }}',
    ];
    if (interval != 1) parts.add('INTERVAL=$interval');
    if (freq == RecurFreq.weekly && weekdays.isNotEmpty) {
      final days = weekdays.toList()..sort();
      parts.add('BYDAY=${days.map((d) => _dayCodes[d - 1]).join(',')}');
    }
    if (freq == RecurFreq.monthly) {
      switch (monthly) {
        case MonthlyByDay(:final day):
          parts.add('BYMONTHDAY=$day');
        case MonthlyByNthWeekday(:final nth, :final weekday):
          parts.add('BYDAY=$nth${_dayCodes[weekday - 1]}');
        case MonthlyByLastDay():
          parts.add('BYMONTHDAY=-1');
        case null:
          break;
      }
    }
    parts.add('WKST=${_dayCodes[weekStart - 1]}');
    final u = until;
    if (u != null) {
      parts.add('UNTIL=${formatWallDate(u).replaceAll('-', '')}');
    } else if (count != null) {
      parts.add('COUNT=$count');
    }
    return parts.join(';');
  }

  /// [start] 와 같거나 뒤에서 규칙에 맞는 첫 날의 같은 시각(스펙 §6.1). 간격은 새 시작부터 센다.
  DateTime normalizeStart(DateTime start) {
    DateTime on(int y, int m, int d) =>
        DateTime(y, m, d, start.hour, start.minute);
    switch (freq) {
      case RecurFreq.daily || RecurFreq.yearly:
        return start;
      case RecurFreq.weekly:
        for (var i = 0; i < DateTime.daysPerWeek; i++) {
          final t = on(start.year, start.month, start.day + i);
          if (weekdays.contains(t.weekday)) return t;
        }
        return start;
      case RecurFreq.monthly:
        final by = monthly;
        if (by == null) return start;
        // 맞는 날이 없는 달은 잇달아 오지 않는다.
        for (var i = 0; i <= 2; i++) {
          final first = DateTime.utc(start.year, start.month + i);
          final day = monthlyDay(by, first.year, first.month);
          if (day != null && (i > 0 || day >= start.day)) {
            return on(first.year, first.month, day);
          }
        }
        return start;
    }
  }

  /// 부분집합 밖이거나 읽을 수 없으면 null(던지지 않는다).
  static Recurrence? tryParse(String s) {
    try {
      return _parse(s);
    } on Object {
      return null;
    }
  }
}

/// [by] 가 그 달에 고르는 날. 없는 날(30일 달의 31일)이면 null.
int? monthlyDay(MonthlyBy by, int year, int month) {
  final last = DateTime.utc(year, month + 1, 0);
  switch (by) {
    case MonthlyByDay(:final day):
      return day <= last.day ? day : null;
    case MonthlyByLastDay():
      return last.day;
    case MonthlyByNthWeekday(nth: -1, :final weekday):
      return last.day - (last.weekday - weekday) % 7;
    case MonthlyByNthWeekday(:final nth, :final weekday):
      final first = DateTime.utc(year, month);
      return 1 + (weekday - first.weekday) % 7 + 7 * (nth - 1);
  }
}

/// [day] 에서 시작하는 매월 반복의 고를 거리 — n일 · 1~4번째 요일 · 마지막 요일 · 마지막 날 가운데
/// 그날이 맞는 것.
List<MonthlyBy> monthlyChoices(DateTime day) {
  final lastDay = DateTime.utc(day.year, day.month + 1, 0).day;
  final nth = (day.day - 1) ~/ DateTime.daysPerWeek + 1;
  return [
    MonthlyBy.day(day.day),
    if (nth <= 4) MonthlyBy.nthWeekday(nth, day.weekday),
    if (day.day + DateTime.daysPerWeek > lastDay)
      MonthlyBy.nthWeekday(-1, day.weekday),
    if (day.day == lastDay) const MonthlyBy.lastDay(),
  ];
}

const _dayCodes = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];

Recurrence? _parse(String s) {
  final map = <String, String>{};
  for (final part in s.split(';')) {
    final eq = part.indexOf('=');
    if (eq <= 0) return null;
    final key = part.substring(0, eq);
    final value = part.substring(eq + 1);
    if (value.isEmpty || map.containsKey(key)) return null;
    map[key] = value;
  }
  const known = {
    'FREQ', 'INTERVAL', 'BYDAY', 'BYMONTHDAY', 'WKST', 'UNTIL', 'COUNT', //
  };
  if (!known.containsAll(map.keys)) return null;

  final freq = switch (map['FREQ']) {
    'DAILY' => RecurFreq.daily,
    'WEEKLY' => RecurFreq.weekly,
    'MONTHLY' => RecurFreq.monthly,
    'YEARLY' => RecurFreq.yearly,
    _ => null,
  };
  if (freq == null) return null;

  var interval = 1;
  if (map['INTERVAL'] case final v?) {
    final n = _int(v);
    if (n == null || n < 1 || n > 99) return null;
    interval = n;
  }

  var weekStart = DateTime.monday; // RFC 기본
  if (map['WKST'] case final v?) {
    weekStart = _dayCodes.indexOf(v) + 1;
    if (weekStart == 0) return null;
  }

  DateTime? until;
  int? count;
  if (map.containsKey('UNTIL') && map.containsKey('COUNT')) return null;
  if (map['UNTIL'] case final v?) {
    if (!RegExp(r'^\d{8}$').hasMatch(v)) return null;
    until = parseWallClock(
      '${v.substring(0, 4)}-${v.substring(4, 6)}-${v.substring(6, 8)}',
    );
  }
  if (map['COUNT'] case final v?) {
    final n = _int(v);
    if (n == null || n < 1) return null;
    count = n;
  }

  final byDay = map['BYDAY'];
  final byMonthDay = map['BYMONTHDAY'];
  var weekdays = <int>{};
  MonthlyBy? monthly;
  switch (freq) {
    case RecurFreq.daily || RecurFreq.yearly:
      if (byDay != null || byMonthDay != null) return null;
    case RecurFreq.weekly:
      if (byMonthDay != null) return null;
      if (byDay != null) {
        for (final code in byDay.split(',')) {
          final i = _dayCodes.indexOf(code);
          if (i < 0 || !weekdays.add(i + 1)) return null;
        }
      }
    case RecurFreq.monthly:
      if (byDay != null && byMonthDay != null) return null;
      if (byMonthDay != null) {
        final n = _int(byMonthDay);
        if (n == null) return null;
        if (n == -1) {
          monthly = const MonthlyBy.lastDay();
        } else if (n >= 1 && n <= 31) {
          monthly = MonthlyBy.day(n);
        } else {
          return null;
        }
      } else if (byDay != null) {
        final m = RegExp(
          r'^(-1|[1-4])(MO|TU|WE|TH|FR|SA|SU)$',
        ).firstMatch(byDay);
        if (m == null) return null;
        monthly = MonthlyBy.nthWeekday(
          int.parse(m[1]!),
          _dayCodes.indexOf(m[2]!) + 1,
        );
      }
  }

  return Recurrence(
    freq: freq,
    interval: interval,
    weekdays: weekdays,
    monthly: monthly,
    weekStart: weekStart,
    until: until,
    count: count,
  );
}

int? _int(String v) => RegExp(r'^-?\d+$').hasMatch(v) ? int.tryParse(v) : null;
