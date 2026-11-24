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
  final t = DateTime(y, mo, d, h, mi);
  if (t.year != y ||
      t.month != mo ||
      t.day != d ||
      t.hour != h ||
      t.minute != mi) {
    throw FormatException('wall clock', s);
  }
  return t;
}

DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

final _pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})(?:T(\d{2}):(\d{2}))?$');

String _p(int n, int w) => n.toString().padLeft(w, '0');
