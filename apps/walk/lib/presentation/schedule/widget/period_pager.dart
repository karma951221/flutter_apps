import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 기간(달 · 주 · 하루)마다 한 쪽인 [PageView]. 좌우로 밀면 넘긴다.
///
/// 보이는 쪽은 밖에서 쥔다([page]). 밀어서 바뀌면 [onPageChanged] 로 알리고, 밖에서 바뀌면
/// 그 쪽으로 넘어간다(이때는 알리지 않는다).
class PeriodPager extends StatefulWidget {
  const PeriodPager({
    required this.page,
    required this.onPageChanged,
    required this.itemBuilder,
    super.key,
  });

  final int page;
  final ValueChanged<int> onPageChanged;
  final IndexedWidgetBuilder itemBuilder;

  @override
  State<PeriodPager> createState() => _PeriodPagerState();
}

class _PeriodPagerState extends State<PeriodPager> {
  // 쪽은 [PeriodPager.page] 가 정한다 — 스크롤 저장소가 지난 쪽을 되살리지 않게 한다.
  late final _controller = PageController(
    initialPage: widget.page,
    keepPage: false,
  );

  /// 밖에서 바뀐 쪽으로 넘어가는 중이면 그 이동의 번호. 이동 중에 지나치는 쪽은 알리지 않는다.
  int? _moving;
  int _moveCount = 0;

  @override
  void didUpdateWidget(PeriodPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page != widget.page) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// [PeriodPager.page] 로 간다. 밀어서 바뀐 것이면 이미 그 쪽이다.
  Future<void> _follow() async {
    if (!mounted || !_controller.hasClients) return;
    final target = widget.page;
    final page = _controller.page ?? target.toDouble();
    if (_moving == null && page.round() == target) return;
    final move = ++_moveCount;
    _moving = move;
    if ((page - target).abs() <= 1 && AppMotion.enabled(context)) {
      await _controller.animateToPage(
        target,
        duration: AppMotion.medium,
        curve: AppMotion.standard,
      );
    } else {
      _controller.jumpToPage(target);
    }
    // 더 새로운 이동이 이어받았으면 그 이동이 끝낸다.
    if (_moving == move) _moving = null;
  }

  void _report(int page) {
    if (_moving != null) return;
    if (page != widget.page) widget.onPageChanged(page);
  }

  /// 이동 중에 손으로 되돌려 놓으면 쪽이 바뀌었다는 알림이 없다 — 멈춘 자리로 맞춘다.
  bool _onScrollEnd(ScrollEndNotification n) {
    final page = _controller.page;
    if (page != null && page == page.roundToDouble()) _report(page.round());
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollEndNotification>(
        onNotification: _onScrollEnd,
        child: PageView.builder(
          controller: _controller,
          onPageChanged: _report,
          itemBuilder: widget.itemBuilder,
        ),
      );
}
