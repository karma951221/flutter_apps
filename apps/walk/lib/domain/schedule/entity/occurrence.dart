import 'package:freezed_annotation/freezed_annotation.dart';

import 'schedule_event.dart';

part 'occurrence.freezed.dart';

/// 펼친 한 회차. [occurrenceDay] 는 원래 시작 날짜, 실제 시각은 [content] 에 있다.
@freezed
class Occurrence with _$Occurrence {
  @override
  final String eventId;
  @override
  final DateTime occurrenceDay;
  @override
  final EventContent content;
  @override
  final bool repeats;
  @override
  final bool overridden;

  const Occurrence({
    required this.eventId,
    required this.occurrenceDay,
    required this.content,
    required this.repeats,
    required this.overridden,
  });
}
