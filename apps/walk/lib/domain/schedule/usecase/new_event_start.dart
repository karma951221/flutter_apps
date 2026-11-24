/// 새 일정의 기본 시작(스펙 §5.1) — [selectedDay] 가 오늘이면 다음 정각(밤 11시 뒤면 다음 날 0시),
/// 아니면 그날 오전 9시. 길이는 1시간(작성 화면이 정한다).
DateTime newEventStart(DateTime selectedDay, DateTime now) {
  final isToday =
      selectedDay.year == now.year &&
      selectedDay.month == now.month &&
      selectedDay.day == now.day;
  return isToday
      ? DateTime(now.year, now.month, now.day, now.hour + 1)
      : DateTime(selectedDay.year, selectedDay.month, selectedDay.day, 9);
}
