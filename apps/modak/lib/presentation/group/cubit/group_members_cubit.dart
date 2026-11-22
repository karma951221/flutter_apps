import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/auth/usecase/auth_use_case.dart';
import '../../../domain/group/entity/group_role.dart';
import '../../../domain/group/usecase/group_use_case.dart';
import '../../../domain/safety/usecase/safety_use_case.dart';
import 'group_members_state.dart';

/// 멤버 목록 — 모닥지기가 먼저, 나머지는 들어온 순서. 모닥지기는 내보내기, 누구나 차단.
@injectable
class GroupMembersCubit extends Cubit<GroupMembersState> {
  GroupMembersCubit(this._groups, this._safety, this._auth)
    : super(const GroupMembersState.loading());

  final GroupUseCase _groups;
  final SafetyUseCase _safety;
  final AuthUseCase _auth;

  late String _groupId;

  Future<void> load(String groupId) async {
    _groupId = groupId;
    emit(const GroupMembersState.loading());
    final members = await _groups.members(groupId);
    if (isClosed) return;
    switch (members) {
      case Err(:final failure):
        emit(GroupMembersState.failed(failure));
      case Ok(value: final list):
        final me = _auth.currentUserId;
        final sorted = [...list]
          ..sort((a, b) {
            if (a.role != b.role) return a.role == GroupRole.owner ? -1 : 1;
            return a.joinedAt.compareTo(b.joinedAt);
          });
        emit(
          GroupMembersState.loaded(
            members: sorted,
            myUserId: me,
            isOwner: sorted.any(
              (m) => m.userId == me && m.role == GroupRole.owner,
            ),
          ),
        );
    }
  }

  /// 내보내기(모닥지기만). 성공하면 그 줄을 지운다.
  Future<Failure?> kick(String userId) => _act(
    userId,
    () => _groups.kick(_groupId, userId),
    (current) => current.copyWith(
      members: [
        for (final m in current.members)
          if (m.userId != userId) m,
      ],
    ),
  );

  /// 차단. 성공하면 그 줄을 흐리게(차단함) 바꾼다.
  Future<Failure?> block(String userId) => _act(
    userId,
    () => _safety.block(userId),
    (current) => current.copyWith(
      members: [
        for (final m in current.members)
          m.userId == userId ? m.copyWith(blockedByMe: true) : m,
      ],
    ),
  );

  Future<Failure?> _act(
    String userId,
    Future<Result<void>> Function() run,
    GroupMembersLoaded Function(GroupMembersLoaded current) onSuccess,
  ) async {
    final current = state;
    if (current is! GroupMembersLoaded || current.busyUserId != null) {
      return null;
    }
    emit(current.copyWith(busyUserId: userId));
    final result = await run();
    if (isClosed) return null;
    switch (result) {
      case Ok():
        emit(onSuccess(current).copyWith(busyUserId: null));
        return null;
      case Err(:final failure):
        emit(current.copyWith(busyUserId: null));
        return failure;
    }
  }
}
