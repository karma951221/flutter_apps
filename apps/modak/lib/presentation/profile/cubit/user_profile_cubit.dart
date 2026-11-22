import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/auth/usecase/auth_use_case.dart';
import '../../../domain/safety/usecase/safety_use_case.dart';
import 'user_profile_state.dart';

/// 사람 프로필 — 닉네임 · 소개 · 동네 · 관심사를 읽고, 차단을 보낸다.
@injectable
class UserProfileCubit extends Cubit<UserProfileState> {
  UserProfileCubit(this._auth, this._safety)
    : super(const UserProfileState.loading());

  final AuthUseCase _auth;
  final SafetyUseCase _safety;

  late String _userId;

  Future<void> load(String userId) async {
    _userId = userId;
    emit(const UserProfileState.loading());
    final (profile, interests) = await (
      _auth.fetchProfile(userId),
      _auth.interests(),
    ).wait;
    if (isClosed) return;
    switch (profile) {
      case Err(:final failure):
        emit(UserProfileState.failed(failure));
      case Ok(value: final p):
        // 관심사 이름을 못 읽으면 관심사 줄만 비운다.
        final labels = switch (interests) {
          Ok(value: final list) => {for (final i in list) i.slug: i.label},
          Err() => const <String, String>{},
        };
        emit(
          UserProfileState.loaded(
            profile: p,
            interestLabels: [for (final slug in p.interests) ?labels[slug]],
            isMe: _auth.currentUserId == userId,
          ),
        );
    }
  }

  /// 차단. 성공하면 null — 화면이 닫힌다(그때까지 메뉴는 잠가 둔다).
  Future<Failure?> block() async {
    final current = state;
    if (current is! UserProfileLoaded || current.isBlocking || current.isMe) {
      return null;
    }
    emit(current.copyWith(isBlocking: true));
    final result = await _safety.block(_userId);
    if (isClosed) return null;
    switch (result) {
      case Ok():
        return null;
      case Err(:final failure):
        emit(current.copyWith(isBlocking: false));
        return failure;
    }
  }
}
