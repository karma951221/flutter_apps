/// 시각 없는 날짜. DB 에는 `yyyy-MM-dd` 글로 저장한다 — 시각까지 쓰면 시간대에 따라 하루가 밀린다.
class CalendarDate implements Comparable<CalendarDate> {
  /// 있을 수 없는 날짜(2월 30일 등)는 [ArgumentError].
  CalendarDate(this.year, this.month, this.day) {
    if (!isValid(year, month, day)) {
      throw ArgumentError('invalid date: $year-$month-$day');
    }
  }

  factory CalendarDate.fromDateTime(DateTime value) =>
      CalendarDate(value.year, value.month, value.day);

  /// `yyyy-MM-dd` 가 아니면 [FormatException].
  factory CalendarDate.parse(String iso) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(iso);
    if (match == null) throw FormatException('not a date', iso);
    final [year, month, day] = [
      for (var i = 1; i <= 3; i++) int.parse(match.group(i)!),
    ];
    if (!isValid(year, month, day)) throw FormatException('not a date', iso);
    return CalendarDate(year, month, day);
  }

  final int year;
  final int month;
  final int day;

  static bool isValid(int year, int month, int day) {
    if (year < 1 || year > 9999 || month < 1 || month > 12 || day < 1) {
      return false;
    }
    final value = DateTime.utc(year, month, day);
    return value.month == month && value.day == day;
  }

  /// 기기 시각대의 자정. 날짜 고르기에 넘길 때 쓴다.
  DateTime toLocalDateTime() => DateTime(year, month, day);

  /// [other] 가 뒤면 양수. UTC 로 센다 — 기기 시각으로 빼면 서머타임이 낀 구간에서 하루가 밀린다.
  int daysTo(CalendarDate other) => DateTime.utc(
    other.year,
    other.month,
    other.day,
  ).difference(DateTime.utc(year, month, day)).inDays;

  String toIso() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  @override
  int compareTo(CalendarDate other) => toIso().compareTo(other.toIso());

  @override
  bool operator ==(Object other) =>
      other is CalendarDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIso();
}
