import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/auth/usecase/auth_use_case.dart';
import '../../../domain/profile/entity/modak_profile.dart';
import 'session_state.dart';

/// 앱 전역 세션. `authStateChanges` 를 듣고, 로그인 때마다 `fetchMyProfile` 로 준비 여부를
/// 정한다. 라우터는 `SessionRefresh` 로 이 상태 변화를 받아 인증 게이트를 다시 돈다.
///
/// 앱에 하나만 있어야 해서 싱글턴이다. 앱 루트가 `BlocProvider.value` 로 내려 주고,
/// 나 탭 · 스플래시가 `context.watch` 로 읽는다.
@lazySingleton
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._auth) : super(const SessionState.unknown()) {
    _subscription = _auth.authStateChanges().listen(
      _onUser,
      onError: (Object _) {
        if (state is SessionUnknown) emit(const SessionState.signedOut());
      },
    );
  }

  final AuthUseCase _auth;
  late final StreamSubscription<String?> _subscription;

  /// 늦게 끝난 지난 읽기가 새 결과를 덮지 않게 차례를 센다.
  int _generation = 0;

  /// 지금 프로필(준비됐거나 시작하기 중이면).
  ModakProfile? get profile => switch (state) {
    SessionReady(:final profile) => profile,
    SessionNeedsOnboarding(:final profile) => profile,
    _ => null,
  };

  /// 프로필을 다시 읽는다 — 로그인 · 가입 · 시작하기 저장 · 프로필 고치기 뒤에 부른다.
  Future<void> refresh() => _onUser(_auth.currentUserId);

  /// 로그아웃. 상태는 `authStateChanges` 가 null 을 내면서 바뀐다.
  Future<Result<void>> signOut() async {
    final result = await _auth.signOut();
    // 스트림이 늦거나 끊겨도 화면이 로그인 상태에 남지 않게 바로 내린다.
    if (result is Ok<void> && !isClosed) {
      _generation++;
      emit(const SessionState.signedOut());
    }
    return result;
  }

  Future<void> _onUser(String? userId) async {
    final generation = ++_generation;
    if (userId == null) {
      emit(const SessionState.signedOut());
      return;
    }
    final result = await _auth.fetchMyProfile();
    if (isClosed || generation != _generation) return;
    switch (result) {
      case Ok(value: final profile?) when profile.ageConfirmed:
        emit(SessionState.ready(profile));
      case Ok(value: final profile?):
        emit(SessionState.needsOnboarding(profile));
      // 로그인했다는 신호 뒤인데 내 정보가 없다 — 세션이 그새 끝났다.
      case Ok(value: null):
        emit(const SessionState.signedOut());
      case Err(:final failure):
        // 이미 안에 있던 사람은 읽기 하나가 실패했다고 스플래시로 돌려보내지 않는다.
        if (state is SessionReady || state is SessionNeedsOnboarding) return;
        emit(SessionState.loadFailed(failure));
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
