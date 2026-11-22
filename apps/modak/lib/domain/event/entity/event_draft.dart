import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_draft.freezed.dart';

/// 불 지피기 입력. 검증은 `EventInputPolicy`.
@freezed
class EventDraft with _$EventDraft {
  @override
  final String title;
  @override
  final String? description;
  @override
  final DateTime startsAt;
  @override
  final String place;

  /// 정원 없음은 null.
  @override
  final int? capacity;

  const EventDraft({
    required this.title,
    this.description,
    required this.startsAt,
    required this.place,
    this.capacity,
  });
}
