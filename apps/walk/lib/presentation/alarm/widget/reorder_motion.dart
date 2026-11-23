import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

/// `Column` 의 자식 하나를 감싸, 순서가 바뀌어 자리가 옮겨지면 옛 자리에서 새 자리로 짧게
/// 움직이며 그린다. `Column` 의 **직계 자식**이고 행마다 다른 key 가 있어야 한다.
///
/// 레이아웃 · 탭 · 접근성 위치는 처음부터 새 자리다 — 그리는 자리만 움직인다. 처음 그려지는 행은
/// 움직이지 않고, '애니메이션 줄이기'면 전환 없이 새 자리에 그린다.
class ReorderMotion extends StatefulWidget {
  const ReorderMotion({required this.child, required super.key});

  final Widget child;

  @override
  State<ReorderMotion> createState() => _ReorderMotionState();
}

class _ReorderMotionState extends State<ReorderMotion> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: AppMotion.medium, value: 1);
  late final _progress = CurveTween(curve: AppMotion.standard).animate(_controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _ReorderMotionBox(
    progress: _progress,
    enabled: AppMotion.enabled(context),
    onMoved: () {
      if (mounted) _controller.forward(from: 0);
    },
    child: widget.child,
  );
}

class _ReorderMotionBox extends SingleChildRenderObjectWidget {
  const _ReorderMotionBox({
    required this.progress,
    required this.enabled,
    required this.onMoved,
    super.child,
  });

  final Animation<double> progress;
  final bool enabled;
  final VoidCallback onMoved;

  @override
  RenderReorderMotion createRenderObject(BuildContext context) =>
      RenderReorderMotion(progress: progress, enabled: enabled, onMoved: onMoved);

  @override
  void updateRenderObject(BuildContext context, RenderReorderMotion renderObject) => renderObject
    ..enabled = enabled
    ..onMoved = onMoved;
}

/// [ReorderMotion] 의 그리기. 부모가 정한 자리가 바뀐 것은 그릴 때 알 수 있다 — 그 프레임은 옛
/// 자리에 그리고(새 자리가 한 프레임 번쩍이지 않게), 다음 프레임부터 [progress] 를 따라 움직인다.
class RenderReorderMotion extends RenderProxyBox {
  RenderReorderMotion({
    required Animation<double> progress,
    required this.enabled,
    required this.onMoved,
  }) : _progress = progress;

  final Animation<double> _progress;
  bool enabled;

  /// 자리가 바뀌어 [_progress] 를 처음부터 돌려야 할 때(그린 뒤에 부른다).
  VoidCallback onMoved;

  /// 마지막으로 그린 프레임의 자리(`Column` 기준).
  Offset? _last;

  /// 움직임을 시작할 때 새 자리에서 옛 자리까지.
  Offset _from = Offset.zero;

  /// 자리가 바뀐 프레임 — 아직 [_progress] 가 돌기 전이다.
  bool _starting = false;

  Offset get _shift => _starting ? _from : _from * (1 - _progress.value);

  Offset get _laidOut => (parentData! as BoxParentData).offset;

  @visibleForTesting
  Offset get debugPaintedOffset => _laidOut + _shift;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _progress.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final at = _laidOut;
    final last = _last;
    _last = at;
    if (last != null && last != at) {
      _from = enabled ? last + _shift - at : Offset.zero;
      if (enabled && !_starting) {
        _starting = true;
        SchedulerBinding.instance.addPostFrameCallback((_) {
          _starting = false;
          onMoved();
        });
      }
    }
    super.paint(context, offset + _shift);
  }
}
