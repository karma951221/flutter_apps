/// 비용 화면의 묶음 단위. 날짜는 모두 로컬 달력 날짜(`DateTime(y, m, d)`)로만 셈한다 —
/// `Duration(days: 1)` 을 더하지 않으므로 서머타임이 있는 시간대에서도 경계가 자정에 맞는다.
enum ChatUsagePeriod {
  /// 최근 30일.
  day(30),

  /// 최근 12주, 월요일 시작.
  week(12),

  /// 최근 13개월 — 사용량 보관 기간과 같다.
  month(13);

  const ChatUsagePeriod(this.bucketCount);

  /// 그래프에 보이는 묶음 수(이번 묶음 포함).
  final int bucketCount;

  /// [date] 가 속한 묶음의 시작(로컬 자정).
  DateTime startOf(DateTime date) => switch (this) {
    day => DateTime(date.year, date.month, date.day),
    // DateTime.weekday: 월요일 1 … 일요일 7.
    week => DateTime(date.year, date.month, date.day - (date.weekday - 1)),
    month => DateTime(date.year, date.month),
  };

  /// [start] 에서 [count] 묶음 뒤의 시작. 음수면 앞으로.
  DateTime shift(DateTime start, int count) => switch (this) {
    day => DateTime(start.year, start.month, start.day + count),
    week => DateTime(start.year, start.month, start.day + 7 * count),
    month => DateTime(start.year, start.month + count),
  };

  /// [now] 기준 그래프 묶음의 시작들, 오래된 것부터. 마지막이 이번 묶음이다.
  List<DateTime> bucketStarts(DateTime now) {
    final current = startOf(now);
    return [for (var i = bucketCount - 1; i >= 0; i--) shift(current, -i)];
  }

  /// 세 단위 모두를 덮는 가장 이른 시각 — 한 번 읽어 단위를 바꿔도 다시 읽지 않는다.
  static DateTime earliestStart(DateTime now) {
    var earliest = now;
    for (final p in values) {
      final first = p.bucketStarts(now).first;
      if (first.isBefore(earliest)) earliest = first;
    }
    return earliest;
  }
}
