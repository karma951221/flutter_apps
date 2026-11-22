import 'package:freezed_annotation/freezed_annotation.dart';

import 'group_role.dart';

part 'group_member.freezed.dart';

/// 모닥 멤버 — `modak_members_with_profile` 의 한 행.
@freezed
class GroupMember with _$GroupMember {
  @override
  final String userId;
  @override
  final String nickname;
  @override
  final String? avatarUrl;
  @override
  final GroupRole role;
  @override
  final DateTime joinedAt;

  /// 내가 차단한 사람 — 목록에서 흐리게 보인다(기획서 §7).
  @override
  final bool blockedByMe;

  const GroupMember({
    required this.userId,
    required this.nickname,
    this.avatarUrl,
    required this.role,
    required this.joinedAt,
    this.blockedByMe = false,
  });
}
