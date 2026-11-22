import 'package:flutter/widgets.dart';

/// [signal] 이 울릴 때마다 [onSignal] 을 부른다 — 라우터가 "이 화면이 다시 보인다"를 알릴 때
/// 목록을 조용히 다시 읽는 데 쓴다. [signal] 이 없으면 아무것도 하지 않는다(위젯 테스트).
class RefreshOnSignal extends StatefulWidget {
  const RefreshOnSignal({
    required this.signal,
    required this.onSignal,
    required this.child,
    super.key,
  });

  final Listenable? signal;

  /// 위젯 아래의 `context` 로 부른다(위에서 내려 준 Cubit 을 읽을 수 있다).
  final void Function(BuildContext context) onSignal;
  final Widget child;

  @override
  State<RefreshOnSignal> createState() => _RefreshOnSignalState();
}

class _RefreshOnSignalState extends State<RefreshOnSignal> {
  @override
  void initState() {
    super.initState();
    widget.signal?.addListener(_handle);
  }

  @override
  void didUpdateWidget(RefreshOnSignal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.signal != widget.signal) {
      oldWidget.signal?.removeListener(_handle);
      widget.signal?.addListener(_handle);
    }
  }

  @override
  void dispose() {
    widget.signal?.removeListener(_handle);
    super.dispose();
  }

  void _handle() {
    if (mounted) widget.onSignal(context);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
