import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'blocked_users_state.freezed.dart';

/// 차단한 사람 한 줄. 프로필을 못 읽었으면 [nickname] 이 null 이다(탈퇴 등).
@freezed
class BlockedUser with _$BlockedUser {
  @override
  final String userId;
  @override
  final String? nickname;
  @override
  final String? avatarUrl;

  const BlockedUser({required this.userId, this.nickname, this.avatarUrl});
}

@freezed
sealed class BlockedUsersState with _$BlockedUsersState {
  const factory BlockedUsersState.loading() = BlockedUsersLoading;

  /// [busyUserId] 는 지금 차단을 푸는 중인 사람.
  const factory BlockedUsersState.loaded(
    List<BlockedUser> users, {
    String? busyUserId,
  }) = BlockedUsersLoaded;

  const factory BlockedUsersState.failed(Failure failure) = BlockedUsersFailed;
}
