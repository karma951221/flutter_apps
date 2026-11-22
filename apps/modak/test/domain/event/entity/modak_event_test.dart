import 'package:flutter_test/flutter_test.dart';
import 'package:modak/domain/event/entity/modak_event.dart';

ModakEvent _event({int? capacity, int attendeeCount = 3, DateTime? startsAt}) =>
    ModakEvent(
      id: 'e1',
      groupId: 'g1',
      title: '러닝',
      startsAt: startsAt ?? DateTime(2026, 11, 23, 19),
      place: '한강',
      capacity: capacity,
      attendeeCount: attendeeCount,
      attendingByMe: false,
      isCanceled: false,
    );

void main() {
  test('정원이 없으면 가득 차지 않는다', () {
    expect(_event(attendeeCount: 999).isFull, isFalse);
  });

  test('참여 수가 정원에 닿으면 가득 찼다', () {
    expect(_event(capacity: 3, attendeeCount: 2).isFull, isFalse);
    expect(_event(capacity: 3).isFull, isTrue);
  });

  test('시작 시각과 같거나 지나면 시작했다(서버 starts_at <= now() 와 같다)', () {
    final startsAt = DateTime(2026, 11, 23, 19);
    final event = _event(startsAt: startsAt);

    expect(
      event.hasStarted(startsAt.subtract(const Duration(seconds: 1))),
      isFalse,
    );
    expect(event.hasStarted(startsAt), isTrue);
  });
}
