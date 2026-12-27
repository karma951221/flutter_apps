import 'package:core/core.dart';

import '../../person/entity/person.dart';
import '../entity/event_type.dart';
import '../entity/gift_entry.dart';
import '../entity/gift_event.dart';
import '../entity/ledger.dart';

/// 기록 하나와 함께 생기거나 바뀌는 것. 모두 되거나 모두 안 된다.
typedef EntryWrite = ({
  Person? newPerson,
  Person? updatedPerson,
  GiftEvent? newEvent,
  GiftEntry entry,
});

typedef EventWrite = ({
  Person? newPerson,
  Person? updatedPerson,
  GiftEvent event,
});

/// 사람을 지우며 이름을 굳혀 남길 행사와 함께 지울 행사.
typedef PersonRemoval = ({
  String personId,
  List<GiftEvent> keptEvents,
  List<String> deletedEventIds,
});

/// 쓰기는 저마다 한 트랜잭션이다. 가리키는 것이 없으면 `targetNotFound`.
///
/// 기록이 옮겨지거나 지워져 빈 행사는 이름이 없을 때만 함께 지운다.
abstract interface class LedgerRepository {
  /// 사람은 이름순, 유형은 보이는 순서, 행사와 기록은 새것부터.
  Stream<Result<Ledger>> watch();
  Future<Result<Ledger>> get();
  Future<Result<void>> saveEntry(EntryWrite write);
  Future<Result<void>> deleteEntry(String id);
  Future<Result<void>> saveEvent(EventWrite write);

  /// 기록도 함께 지워진다.
  Future<Result<void>> deleteEvent(String id);
  Future<Result<void>> deletePerson(PersonRemoval removal);

  /// 유형 목록을 통째로 바꾼다. 행사가 쓰는 유형을 빼지 않는 것은 부르는 쪽이 지킨다.
  Future<Result<void>> saveTypes(List<EventType> types);
}
