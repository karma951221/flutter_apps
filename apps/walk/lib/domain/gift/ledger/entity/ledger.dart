import 'package:freezed_annotation/freezed_annotation.dart';

import '../../person/entity/person.dart';
import 'event_type.dart';
import 'gift_entry.dart';
import 'gift_event.dart';

part 'ledger.freezed.dart';

/// 한 번에 읽은 전체 스냅샷. 합계와 비교는 저장하지 않고 여기서 계산한다.
@freezed
class Ledger with _$Ledger {
  @override
  final List<Person> people;
  @override
  final List<EventType> types;
  @override
  final List<GiftEvent> events;
  @override
  final List<GiftEntry> entries;

  const Ledger({
    required this.people,
    required this.types,
    required this.events,
    required this.entries,
  });

  Person personOf(GiftEntry e) => people.firstWhere((p) => p.id == e.personId);

  GiftEvent eventOf(GiftEntry e) => events.firstWhere((v) => v.id == e.eventId);

  EventType typeOf(GiftEvent e) => types.firstWhere((t) => t.id == e.typeId);

  /// 남의 행사가 아니거나 주인을 지웠으면 null.
  Person? ownerOf(GiftEvent e) {
    if (e.owner != EventOwner.person) return null;
    for (final p in people) {
      if (p.id == e.ownerPersonId) return p;
    }
    return null;
  }

  /// 막 만든 [type] 을 넣는다. 다시 읽기 전에도 고를 수 있어야 한다.
  Ledger withType(EventType type) => types.any((t) => t.id == type.id)
      ? this
      : copyWith(types: [...types, type]);

  List<GiftEntry> entriesOf(String eventId) => [
    for (final e in entries)
      if (e.eventId == eventId) e,
  ];
}
