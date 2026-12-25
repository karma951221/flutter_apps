import '../../common/calendar_date.dart';
import '../../record/entity/direction.dart';
import '../entity/event_choice.dart';
import '../entity/event_type.dart';
import '../entity/gift_event.dart';

/// 장례 · 명절은 한 해에 두 번 있을 수 있어 연도 대신 날짜 거리로 가른다.
const _nearDays = 31;

/// 줬으면 그 사람의 행사, 받았으면 내 행사다. 명절은 방향과 상관없이 주인이 없다.
EventOwner ownerFor(Direction direction, String typeId) {
  if (BuiltinEventTypes.isOwnerless(typeId)) return EventOwner.none;
  return direction == Direction.given ? EventOwner.person : EventOwner.me;
}

/// 새 기록을 붙일 행사. 여럿이면 날짜가 가까운 것, 그다음 나중에 만든 것.
GiftEvent? findMatchingEvent(
  List<GiftEvent> events, {
  required Direction direction,
  required String? personId,
  required String typeId,
  required CalendarDate date,
}) {
  final owner = ownerFor(direction, typeId);
  // 주인을 지운 행사(ownerPersonId == null)에 붙지 않게 먼저 거른다.
  if (owner == EventOwner.person && personId == null) return null;

  int distance(GiftEvent e) => e.occurredOn.daysTo(date).abs();

  final matches = [
    for (final e in events)
      if (e.typeId == typeId &&
          e.owner == owner &&
          (owner != EventOwner.person || e.ownerPersonId == personId) &&
          _isSameOccasion(typeId, e.occurredOn, date))
        e,
  ];
  if (matches.isEmpty) return null;
  return matches.reduce((best, e) {
    final closer = distance(e).compareTo(distance(best));
    if (closer != 0) return closer < 0 ? e : best;
    return e.createdAt.isAfter(best.createdAt) ? e : best;
  });
}

/// 서로 다른 일이 합쳐지면 날짜가 틀리게 남으므로, 모르는 유형은 같은 날만 묶는다.
bool _isSameOccasion(String typeId, CalendarDate a, CalendarDate b) =>
    switch (typeId) {
      BuiltinEventTypes.wedding ||
      BuiltinEventTypes.birthday ||
      BuiltinEventTypes.firstBirthday => a.year == b.year,
      BuiltinEventTypes.funeral ||
      BuiltinEventTypes.holiday => a.daysTo(b).abs() <= _nearDays,
      _ => a == b,
    };

/// 유형 · 방향 · 사람을 바꾼 뒤의 선택. 풀리면 지금 행사의 날짜로 [AutoEvent].
///
/// [currentEvent] 는 화면의 행사 줄이 보이는 행사다. [NewEvent] 는 아직 저장 전이므로
/// 바꾸기 전 방향 · 사람으로 만든 모습을 넘긴다 — 주인을 알아야 풀지 말지 정한다.
EventChoice choiceAfterChange(
  EventChoice current, {
  required GiftEvent? currentEvent,
  required bool typeOrDirectionChanged,
  required String? previousPersonId,
  required String? personId,
}) {
  final date = switch (current) {
    AutoEvent() => null,
    ExistingEvent() => currentEvent?.occurredOn,
    NewEvent(:final date) => date,
  };
  if (date == null) return current;

  // 내 행사에 적던 것은 사람을 바꿔도 내 행사다.
  final ownerChanged =
      previousPersonId != null &&
      previousPersonId != personId &&
      currentEvent?.owner == EventOwner.person &&
      currentEvent?.ownerPersonId == previousPersonId;
  return typeOrDirectionChanged || ownerChanged
      ? EventChoice.auto(date)
      : current;
}
