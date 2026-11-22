import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_attendee.freezed.dart';

/// 불 지피기 참여자.
@freezed
class EventAttendee with _$EventAttendee {
  @override
  final String userId;
  @override
  final String nickname;
  @override
  final String? avatarUrl;
  @override
  final DateTime joinedAt;

  const EventAttendee({
    required this.userId,
    required this.nickname,
    this.avatarUrl,
    required this.joinedAt,
  });
}
