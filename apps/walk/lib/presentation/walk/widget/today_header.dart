import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

/// 걷기 대시보드 맨 위의 오늘 묶음 — 위에 붙은 채, 내리면 [expanded](섹션 머리 + 목표 링 카드)에서
/// [compact](한 줄 막대)로 줄어든다.
///
/// 높이는 숫자로 정하지 않고 두 내용을 실제로 배치해 잰다. 잰 값은 [onExpandedExtent] ·
/// [onCompactExtent] 로 부모에게 알리고, 부모가 다음 프레임에 [expandedExtent] · [compactExtent] 로
/// 돌려준다(글자 크기 · 언어가 바뀌어도 맞는다). 두 내용은 늘 트리에 살아 있고 안 보이는 쪽은
/// `Offstage` 라, 다시 펼쳐도 카드가 처음부터 세어 올리지 않는다.
///
/// 줄어드는 동안 카드는 아래 가장자리를 붙인 채 위가 잘려 그냥 스크롤되는 것처럼 보이고, 마지막
/// [fadeExtent] 구간에서 카드와 막대가 교차한다. '애니메이션 줄이기'면 그 구간 가운데에서 바로 바뀐다.
class TodayHeaderDelegate extends SliverPersistentHeaderDelegate {
  TodayHeaderDelegate({
    required this.expandedExtent,
    required this.compactExtent,
    required this.expanded,
    required this.compact,
    required this.onExpandedExtent,
    required this.onCompactExtent,
  });

  final double expandedExtent;
  final double compactExtent;

  /// 펼친 내용. [settled] 는 카드 위쪽(목표 링)이 잘리지 않고 보이는지 — 축하 연출은 이때만 한다.
  final Widget Function(BuildContext context, bool settled) expanded;
  final Widget compact;
  final ValueChanged<double> onExpandedExtent;
  final ValueChanged<double> onCompactExtent;

  /// 막대 쪽 투명도를 감싼 위젯 키 — 테스트가 교차 정도를 본다.
  static const compactFadeKey = Key('walk-today-compact-fade');

  @override
  double get maxExtent => expandedExtent;

  @override
  double get minExtent => math.min(compactExtent, expandedExtent);

  /// 접히기까지 스크롤할 거리.
  double get collapseRange => maxExtent - minExtent;

  /// 접히기 직전 카드와 막대가 교차하는 구간.
  static double fadeExtent(double range) => math.min(AppSpacing.xl * 2, range);

  /// 막대가 얼마나 보이는지(0 펼침 ~ 1 접힘).
  static double compactness({
    required double shrinkOffset,
    required double range,
    required bool animate,
  }) {
    if (range <= 0) return 0;
    final fade = fadeExtent(range);
    final into = shrinkOffset - (range - fade);
    if (!animate) return into >= fade / 2 ? 1 : 0;
    return (into / fade).clamp(0, 1).toDouble();
  }

  /// 교차 구간 가운데서 스크롤이 멈추면 가까운 쪽 끝으로 붙일 위치. 붙일 필요가 없으면 null.
  /// 카드가 반쯤 비친 채 남지 않게 한다. 교차 구간 밖(카드만 잘린 상태)은 보통 스크롤처럼 둔다.
  static double? snapTarget(double pixels, double range) {
    if (range <= 0) return null;
    final fade = fadeExtent(range);
    final start = range - fade;
    if (pixels <= start || pixels >= range) return null;
    return pixels - start < fade / 2 ? start : range;
  }

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final t = compactness(
      shrinkOffset: shrinkOffset,
      range: collapseRange,
      animate: AppMotion.enabled(context),
    );
    // 링은 섹션 머리 · 카드 안 여백 아래에 있어, 이만큼 덜 잘렸으면 다 보인다.
    final settled = shrinkOffset <= AppSpacing.xl;
    // 접힌 막대 아래로 기록이 지나가므로 바탕을 칠한다.
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRect(
            child: OverflowBox(
              alignment: Alignment.bottomCenter,
              minHeight: 0,
              maxHeight: double.infinity,
              child: Visibility(
                visible: t < 1,
                maintainState: true,
                child: Opacity(
                  opacity: 1 - t,
                  child: _ExtentReporter(
                    onExtent: onExpandedExtent,
                    child: expanded(context, settled),
                  ),
                ),
              ),
            ),
          ),
          ClipRect(
            child: OverflowBox(
              alignment: Alignment.topCenter,
              minHeight: 0,
              maxHeight: double.infinity,
              child: Visibility(
                visible: t > 0,
                maintainState: true,
                child: Opacity(
                  key: compactFadeKey,
                  opacity: t,
                  child: _ExtentReporter(
                    onExtent: onCompactExtent,
                    child: compact,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(TodayHeaderDelegate oldDelegate) => true;
}

/// 자식의 배치 높이가 바뀌면 프레임이 끝난 뒤 알린다(배치 중에 부모를 다시 그리지 않게).
class _ExtentReporter extends SingleChildRenderObjectWidget {
  const _ExtentReporter({required this.onExtent, required super.child});

  final ValueChanged<double> onExtent;

  @override
  _RenderExtentReporter createRenderObject(BuildContext context) =>
      _RenderExtentReporter(onExtent);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderExtentReporter renderObject,
  ) => renderObject.onExtent = onExtent;
}

class _RenderExtentReporter extends RenderProxyBox {
  _RenderExtentReporter(this.onExtent);

  ValueChanged<double> onExtent;
  double? _reported;

  @override
  void performLayout() {
    super.performLayout();
    final height = size.height;
    if (height == _reported) return;
    _reported = height;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (attached) onExtent(height);
    });
  }
}
