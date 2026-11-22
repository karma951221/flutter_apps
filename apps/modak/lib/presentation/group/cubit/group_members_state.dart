import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/group/entity/group_member.dart';

part 'group_members_state.freezed.dart';

/// 멤버 목록.
@freezed
sealed class GroupMembersState with _$GroupMembersState {
  const factory GroupMembersState.loading() = GroupMembersLoading;

  /// [myUserId] 는 나(내 줄에는 동작이 없다). [isOwner] 면 내보내기를 보인다.
  /// [busyUserId] 는 지금 내보내거나 차단하는 중인 사람.
  const factory GroupMembersState.loaded({
    required List<GroupMember> members,
    String? myUserId,
    @Default(false) bool isOwner,
    String? busyUserId,
  }) = GroupMembersLoaded;

  const factory GroupMembersState.failed(Failure failure) = GroupMembersFailed;
}
