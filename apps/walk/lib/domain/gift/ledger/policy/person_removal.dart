import '../entity/gift_event.dart';
import '../entity/ledger.dart';

/// [personId] 를 지울 때 남길 그 사람의 행사와 함께 지울 행사.
///
/// 확인 창이 알리는 개수와 실제로 지워지는 것이 어긋나지 않게 둘 다 이것을 쓴다.
/// 다른 사람의 기록이 있으면 남긴다. 없으면 그 사람의 행사는 이름이 있어도 지우고,
/// 그 밖의 행사는 자동으로 만든 것(이름 없음)만 지운다.
({List<GiftEvent> kept, List<GiftEvent> deleted}) eventsOnPersonRemoval(
  Ledger ledger,
  String personId,
) {
  final kept = <GiftEvent>[];
  final deleted = <GiftEvent>[];
  for (final event in ledger.events) {
    final isOwned = event.ownerPersonId == personId;
    if (ledger.entriesOf(event.id).any((e) => e.personId != personId)) {
      if (isOwned) kept.add(event);
    } else if (isOwned || event.title == null) {
      deleted.add(event);
    }
  }
  return (kept: kept, deleted: deleted);
}
