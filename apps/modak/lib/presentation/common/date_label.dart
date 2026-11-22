/// 화면에 보이는 날짜 · 시각 문구(v1 한국어). 기기 시간대(로컬)로 바꿔 적는다.
///
/// intl 로케일 데이터를 기다리지 않도록 직접 만든다 — 위젯 테스트가 로케일 초기화 없이 돈다.
abstract final class DateLabel {
  static const _weekdays = ['월', '화', '수', '목', '금', '토', '일'];

  /// `11월 22일 (일)`.
  static String day(DateTime value) {
    final local = value.toLocal();
    return '${local.month}월 ${local.day}일 (${_weekdays[local.weekday - 1]})';
  }

  /// `오후 3:05`.
  static String time(DateTime value) {
    final local = value.toLocal();
    final period = local.hour < 12 ? '오전' : '오후';
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    return '$period $hour:$minute';
  }

  /// `11월 22일 (일) 오후 3:05`.
  static String dateTime(DateTime value) => '${day(value)} ${time(value)}';

  /// 같은 날(로컬)인지.
  static bool isSameDay(DateTime a, DateTime b) {
    final x = a.toLocal();
    final y = b.toLocal();
    return x.year == y.year && x.month == y.month && x.day == y.day;
  }
}
