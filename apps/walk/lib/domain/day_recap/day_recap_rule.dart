/// 하루 되짚기의 날짜 · 카드 규칙(스펙 2026-11-24 §9). 순수 함수.
abstract final class DayRecapRule {
  /// 이 시각 전이면 '어제'를 되짚는다(자정을 넘겨 쓰는 사람).
  static const dayStartsAtHour = 4;

  /// 카드를 보이기 시작하는 시각(저녁).
  static const cardFromHour = 20;

  /// [now] 에 되짚을 날(0시).
  static DateTime targetDay(DateTime now) {
    final shifted = now.hour < dayStartsAtHour
        ? DateTime(now.year, now.month, now.day - 1)
        : now;
    return DateTime(shifted.year, shifted.month, shifted.day);
  }

  /// [targetDay] 가 오늘이 아니라 어제인가.
  static bool isYesterday(DateTime now) => now.hour < dayStartsAtHour;

  /// 피드 맨 위 카드를 보일 때인가 — 저녁 8시 ~ 새벽 4시.
  static bool isCardTime(DateTime now) =>
      now.hour >= cardFromHour || now.hour < dayStartsAtHour;
}
