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
