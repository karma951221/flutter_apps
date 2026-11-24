/// 벽시계 글(스펙 §6.2): 시간대 없는 `yyyy-MM-ddTHH:mm` / `yyyy-MM-dd`.
String formatWallDate(DateTime d) =>
    '${_p(d.year, 4)}-${_p(d.month, 2)}-${_p(d.day, 2)}';

String formatWallClock(DateTime t) =>
    '${formatWallDate(t)}T${_p(t.hour, 2)}:${_p(t.minute, 2)}';

/// 날짜만 있는 글과 시각 있는 글을 둘 다 받는다. 로컬 DateTime, 초 0.
/// 형식이 틀리거나 없는 날짜(2월 31일)면 [FormatException].
DateTime parseWallClock(String s) {
  final m = _pattern.firstMatch(s);
  if (m == null) throw FormatException('wall clock', s);
  final y = int.parse(m[1]!);
  final mo = int.parse(m[2]!);
  final d = int.parse(m[3]!);
  final h = int.parse(m[4] ?? '0');
  final mi = int.parse(m[5] ?? '0');
  // 값 검증은 현지 시간대와 무관하게 UTC 로 한다(DST 로 없는 시각도 받는다).
  final u = DateTime.utc(y, mo, d, h, mi);
  if (u.year != y ||
      u.month != mo ||
      u.day != d ||
      u.hour != h ||
      u.minute != mi) {
    throw FormatException('wall clock', s);
  }
  // 현지에 없는 시각(DST 간극)은 Dart 가 다음 시각으로 옮긴다(스펙 §6.2).
  final t = DateTime(y, mo, d, h, mi);
  return t;
}

/// 두 벽시계 시각 사이의 길이([a] − [b]). DST 로 하루 길이가 달라도 시계에 보이는 길이다.
Duration wallDifference(DateTime a, DateTime b) =>
    _utcOf(a).difference(_utcOf(b));

/// 벽시계 [t] 에서 [d] 만큼 뒤.
DateTime addWall(DateTime t, Duration d) {
  final u = _utcOf(t).add(d);
  return DateTime(u.year, u.month, u.day, u.hour, u.minute);
}

DateTime _utcOf(DateTime t) =>
    DateTime.utc(t.year, t.month, t.day, t.hour, t.minute);

DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

/// [d] 에서 달력으로 [n] 일 뒤(자정).
DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// [t] 가 든 주의 첫날. [weekStart] 는 한 주의 시작 요일(1~7).
DateTime startOfWeek(DateTime t, int weekStart) => DateTime(
  t.year,
  t.month,
  t.day - (t.weekday - weekStart) % DateTime.daysPerWeek,
);

/// 1970-01-01 부터의 날수. 시각 · DST 와 상관없는 날짜 계산에 쓴다.
int dayNumber(DateTime t) =>
    DateTime.utc(t.year, t.month, t.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

/// [dayNumber] 의 반대. 로컬 날짜.
DateTime dayFromNumber(int n) => DateTime(1970, 1, 1 + n);

/// 벽시계 글로 적을 수 있는 마지막 날의 다음 날([dayNumber]). 끝없는 시리즈도 여기까지만 본다.
final endOfWallClock = dayNumber(DateTime.utc(10000));

final _pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})(?:T(\d{2}):(\d{2}))?$');

String _p(int n, int w) => n.toString().padLeft(w, '0');
