import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/auth/usecase/auth_use_case.dart';
import '../../../domain/safety/usecase/safety_use_case.dart';
import 'blocked_users_state.dart';

/// 차단한 사람 — 차단 id 목록을 읽고 각 사람의 닉네임을 붙인다.
@injectable
class BlockedUsersCubit extends Cubit<BlockedUsersState> {
  BlockedUsersCubit(this._safety, this._auth)
    : super(const BlockedUsersState.loading());

  final SafetyUseCase _safety;
  final AuthUseCase _auth;

  Future<void> load() async {
    emit(const BlockedUsersState.loading());
    final ids = await _safety.blockedUserIds();
    if (isClosed) return;
    switch (ids) {
      case Err(:final failure):
        emit(BlockedUsersState.failed(failure));
      case Ok(value: final set):
        final sorted = set.toList()..sort();
        final profiles = await Future.wait(sorted.map(_auth.fetchProfile));
        if (isClosed) return;
        emit(
          BlockedUsersState.loaded([
            for (final (i, id) in sorted.indexed)
              switch (profiles[i]) {
                Ok(value: final p) => BlockedUser(
                  userId: id,
                  nickname: p.nickname,
                  avatarUrl: p.avatarUrl,
                ),
                // 닉네임을 못 읽어도 차단은 풀 수 있게 줄은 남긴다.
                Err() => BlockedUser(userId: id),
              },
          ]),
        );
    }
  }

  /// 차단을 푼다. 실패하면 그 실패를 돌려준다(화면이 스낵바로 알린다).
  Future<Failure?> unblock(String userId) async {
    final current = state;
    if (current is! BlockedUsersLoaded || current.busyUserId != null) {
      return null;
    }
    emit(current.copyWith(busyUserId: userId));
    final result = await _safety.unblock(userId);
    if (isClosed) return null;
    switch (result) {
      case Ok():
        emit(
          BlockedUsersState.loaded([
            for (final u in current.users)
              if (u.userId != userId) u,
          ]),
        );
        return null;
      case Err(:final failure):
        emit(current.copyWith(busyUserId: null));
        return failure;
    }
  }
}
