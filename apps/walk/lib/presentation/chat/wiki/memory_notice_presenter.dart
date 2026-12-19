import 'dart:async';

import '../../../domain/chat/memory/memory_notices.dart';

/// 자동 기억 결과([MemoryNotices])를 알릴 때를 고른다(2026-12-16). 셸이 소유한다.
///
/// 결과가 더해지면 [settle] 만큼 기다렸다가(여러 대화 · 일기 정리가 이어 끝나면 하나로 묶는다)
/// [canShow] 가 true 일 때만 모인 것을 꺼내 [show] 한다. 알리지 못한 결과는 남아 있다가 셸이
/// [poke] 할 때(돌아옴 · 얹힌 화면이 걷힘 · 잠금이 풀림 · 탭 이동) 알린다. 답하는 중 · 잠김 ·
/// 다른 화면이 얹힌 동안은 [canShow] 가 false 다.
class MemoryNoticePresenter {
  MemoryNoticePresenter(
    this._notices, {
    required this.canShow,
    required this.show,
    this.settle = const Duration(seconds: 2),
  });

  final MemoryNotices _notices;
  final bool Function() canShow;
  final void Function(MemorizeOutcome outcome) show;

  /// 결과가 더해진 뒤 알리기까지 기다리는 시간.
  final Duration settle;

  StreamSubscription<void>? _sub;
  Timer? _timer;

  void start() {
    _sub ??= _notices.changes.listen((_) {
      _timer?.cancel();
      _timer = Timer(settle, poke);
    });
  }

  /// 알릴 것이 있고 알릴 수 있으면 지금 알린다.
  void poke() {
    if (_notices.pending.isEmpty || !canShow()) return;
    _timer?.cancel();
    show(_notices.take());
  }

  void dispose() {
    _timer?.cancel();
    unawaited(_sub?.cancel());
    _sub = null;
  }
}
