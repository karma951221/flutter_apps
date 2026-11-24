import '../entity/event_category.dart';
import '../entity/schedule_event.dart';
import '../entity/wall_clock.dart';

/// 새 일정의 길이.
const _newEventLength = Duration(hours: 1);

/// 시간 눈금에서 시작을 맞추는 단위.
const _slotMinutes = 30;

/// [start] 부터 1시간인 빈 일정. [reminder] 는 시각 있는 일정의 기본 알림(null = 없음).
EventContent newEventContent(DateTime start, {required int? reminder}) =>
    EventContent(
      categoryId: kDefaultCategoryId,
      title: '',
      note: '',
      place: '',
      allDay: false,
      start: start,
      end: addWall(start, _newEventLength),
      reminders: [?reminder],
    );

/// [day] 하루짜리 빈 종일 일정. [reminder] 는 종일 일정의 기본 알림(null = 없음).
EventContent newAllDayContent(DateTime day, {required int? reminder}) =>
    newEventContent(day, reminder: reminder).copyWith(allDay: true, end: day);

/// 시간 눈금에서 누른 자리([day] 자정부터 [minute]분)의 새 일정 시작 — 30분 단위로 내린다.
DateTime newEventSlot(DateTime day, int minute) => DateTime(
  day.year,
  day.month,
  day.day,
  0,
  minute.clamp(0, Duration.minutesPerDay - 1) ~/ _slotMinutes * _slotMinutes,
);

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
