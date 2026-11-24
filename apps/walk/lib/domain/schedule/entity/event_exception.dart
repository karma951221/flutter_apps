import 'package:freezed_annotation/freezed_annotation.dart';

import 'schedule_event.dart';

part 'event_exception.freezed.dart';

/// 시리즈의 한 회차만 따로 둔 것. [occurrenceDay] 는 시리즈가 계산한 원래 시작 날짜.
/// [cancelled] 면 그 회차가 빠지고 [overrideContent] 는 비운다.
@freezed
class EventException with _$EventException {
  @override
  final String eventId;
  @override
  final DateTime occurrenceDay;
  @override
  final bool cancelled;
  @override
  final EventContent? overrideContent;
  @override
  final DateTime updatedAt;

  const EventException({
    required this.eventId,
    required this.occurrenceDay,
    required this.cancelled,
    this.overrideContent,
    required this.updatedAt,
  });
}
