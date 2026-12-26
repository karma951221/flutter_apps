import 'package:freezed_annotation/freezed_annotation.dart';

import '../../common/calendar_date.dart';
import 'gift_event.dart';
import 'person_ref.dart';

part 'event_draft.freezed.dart';

@freezed
class EventDraft with _$EventDraft {
  /// null 이면 새 행사.
  @override
  final String? id;
  @override
  final String typeId;
  @override
  final EventOwner owner;

  /// [owner] 가 [EventOwner.person] 일 때의 주인.
  @override
  final PersonRef? ownerPerson;
  @override
  final String title;
  @override
  final CalendarDate date;

  const EventDraft({
    this.id,
    required this.typeId,
    required this.owner,
    this.ownerPerson,
    this.title = '',
    required this.date,
  });
}
