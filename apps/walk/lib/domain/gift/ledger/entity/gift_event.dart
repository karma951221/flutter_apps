import 'package:freezed_annotation/freezed_annotation.dart';

import '../../common/calendar_date.dart';

part 'gift_event.freezed.dart';

/// 행사의 주인. DB 에는 이름으로 저장한다.
///
/// [person] 인데 사람 id 가 없을 수 있어 따로 둔다 — 주인을 지워도 내 행사가 되면 안 된다.
enum EventOwner { me, person, none }

@freezed
class GiftEvent with _$GiftEvent {
  @override
  final String id;
  @override
  final String typeId;
  @override
  final EventOwner owner;
  @override
  final String? ownerPersonId;

  /// 비면 주인 · 유형 · 날짜로 이름을 그때그때 만든다(언어를 바꾸면 따라 바뀐다).
  @override
  final String? title;
  @override
  final CalendarDate occurredOn;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  const GiftEvent({
    required this.id,
    required this.typeId,
    required this.owner,
    this.ownerPersonId,
    this.title,
    required this.occurredOn,
    required this.createdAt,
    required this.updatedAt,
  });
}
