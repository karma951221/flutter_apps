import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../presentation/session/cubit/session_cubit.dart';
import '../../presentation/session/cubit/session_state.dart';

/// [SessionCubit] 의 상태 변화를 go_router `refreshListenable` 로 잇는 어댑터.
/// 상태가 실제로 바뀔 때만 알린다(같은 프로필을 다시 읽어도 게이트는 다시 돌 필요가 없다).
class SessionRefresh extends ChangeNotifier {
  SessionRefresh(SessionCubit session) : _last = session.state {
    _subscription = session.stream.listen((state) {
      if (state == _last) return;
      _last = state;
      notifyListeners();
    });
  }

  late final StreamSubscription<SessionState> _subscription;
  SessionState _last;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// 로그인한 사람(`userId`)이 바뀔 때만 알린다 — 로그아웃 · 다른 계정 로그인. 프로필을 고친
/// 것만으로는 울리지 않는다. 셸이 살려 둔 탭(내 모닥)이 지난 사람의 목록을 들고 있지 않게 쓴다.
class SessionUserChange extends ChangeNotifier {
  SessionUserChange(SessionCubit session) : _last = _userOf(session.state) {
    _subscription = session.stream.listen((state) {
      // 아직 모르는 상태(앱 첫 순간 · 읽기 실패)는 사람이 바뀐 것으로 치지 않는다.
      if (state is SessionUnknown || state is SessionLoadFailed) return;
      final userId = _userOf(state);
      if (userId == _last) return;
      _last = userId;
      notifyListeners();
    });
  }

  late final StreamSubscription<SessionState> _subscription;
  String? _last;

  static String? _userOf(SessionState state) => switch (state) {
    SessionReady(:final profile) => profile.userId,
    SessionNeedsOnboarding(:final profile) => profile?.userId,
    _ => null,
  };

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
