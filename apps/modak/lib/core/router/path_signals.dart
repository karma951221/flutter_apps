import 'package:flutter/foundation.dart';

/// 화면이 다시 보일 때 알리는 신호 — 경로마다 하나.
///
/// 라우터가 위치가 바뀔 때마다 [onLocationChanged] 를 부르고, 새 위치가 지난 위치와 다르면
/// 그 경로의 신호를 울린다. 그래서 탭을 다시 고르거나(`StatefulShellRoute` 가 살려 둔 탭),
/// 위에 올린 화면을 닫고 돌아오면 아래 화면이 알 수 있다. 화면은 이 신호에 다시 읽기를 건다.
class PathSignals {
  final _signals = <String, _Signal>{};
  String? _last;

  /// [path] 에 (다시) 들어올 때 울리는 신호.
  Listenable of(String path) => _signals.putIfAbsent(path, _Signal.new);

  /// 지금 위치(경로만). 같은 경로가 다시 오면(쿼리만 바뀌는 등) 울리지 않는다.
  void onLocationChanged(String path) {
    if (path == _last) return;
    _last = path;
    _signals[path]?.fire();
  }

  void dispose() {
    for (final signal in _signals.values) {
      signal.dispose();
    }
    _signals.clear();
  }
}

class _Signal extends ChangeNotifier {
  void fire() => notifyListeners();
}
