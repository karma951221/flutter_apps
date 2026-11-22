import 'package:freezed_annotation/freezed_annotation.dart';

part 'modak_event.freezed.dart';

/// 불 지피기(모닥 안 일정) — `modak_events_with_stats` 의 한 행(events plan "도메인").
@freezed
class ModakEvent with _$ModakEvent {
  @override
  final String id;
  @override
  final String groupId;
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
  @override
  final int attendeeCount;
  @override
  final bool attendingByMe;

  /// 연 사람. 탈퇴했으면 null.
  @override
  final String? hostId;
  @override
  final String? hostNickname;

  /// 꺼진 불(`canceled_at`). 목록에 남는다(events 결정 5).
  @override
  final bool isCanceled;

  const ModakEvent({
    required this.id,
    required this.groupId,
    required this.title,
    this.description,
    required this.startsAt,
    required this.place,
    this.capacity,
    required this.attendeeCount,
    required this.attendingByMe,
    this.hostId,
    this.hostNickname,
    required this.isCanceled,
  });

  bool get isFull {
    final limit = capacity;
    return limit != null && attendeeCount >= limit;
  }

  /// 서버와 같은 판정 — `starts_at <= now()` 면 시작했다(events 결정 4).
  bool hasStarted(DateTime now) => !startsAt.isAfter(now);
}
