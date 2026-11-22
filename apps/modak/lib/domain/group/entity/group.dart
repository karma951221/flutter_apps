import 'package:freezed_annotation/freezed_annotation.dart';

import 'group_role.dart';

part 'group.freezed.dart';

/// 모닥 — `modak_groups_with_stats` 의 한 행(groups plan "도메인").
@freezed
class Group with _$Group {
  @override
  final String id;
  @override
  final String name;
  @override
  final String? description;
  @override
  final String interestSlug;
  @override
  final String interestLabel;
  @override
  final String region;

  /// Storage 경로(`{group_id}/cover.webp`). 고치기(`update`)가 그대로 돌려보내야 해서 둔다.
  @override
  final String? coverPath;

  /// [coverPath] 의 공개 URL(`modak-group-covers` 버킷).
  @override
  final String? coverUrl;
  @override
  final int memberLimit;
  @override
  final int memberCount;
  @override
  final bool isMember;

  /// 멤버가 아니면 null.
  @override
  final GroupRole? myRole;

  /// 모닥지기가 탈퇴했으면 null.
  @override
  final String? ownerNickname;

  /// 모닥지기가 닫았다(`deleted_at`). 멤버에게만 보이고 읽기 전용이다.
  @override
  final bool isClosed;
  @override
  final DateTime createdAt;

  const Group({
    required this.id,
    required this.name,
    this.description,
    required this.interestSlug,
    required this.interestLabel,
    required this.region,
    this.coverPath,
    this.coverUrl,
    required this.memberLimit,
    required this.memberCount,
    required this.isMember,
    this.myRole,
    this.ownerNickname,
    required this.isClosed,
    required this.createdAt,
  });

  bool get isOwner => myRole == GroupRole.owner;

  bool get isFull => memberCount >= memberLimit;
}
