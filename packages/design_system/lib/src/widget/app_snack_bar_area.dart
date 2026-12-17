import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// 화면 맨 아래에 입력 줄 같은 바가 붙은 화면에서, 스낵바가 앉을 영역.
///
/// 바 **위** 영역(목록 · 대화)을 감싼다. 그러면 [AppSnackBar] 가 그 영역의 아래 끝 — 곧 바
/// 바로 위 — 에 뜬다. 바를 가리지 않으니 스낵바가 떠 있어도 계속 입력할 수 있다.
///
/// ```dart
/// Column(children: [
///   Expanded(child: AppSnackBarArea(child: messages)),
///   inputBar,
/// ])
/// ```
///
/// 영역 안의 context 로 띄운 것은 물론, **같은 라우트**의 바깥 context(앱바 동작 · 셸의 안내 등)로
/// 띄운 것도 이 영역이 지금 보이면(오프스테이지 · 가려진 탭이 아니면) 여기로 온다. 그 위에 뜬
/// 시트 · 다이얼로그(`PopupRoute`)에서 띄운 것도 — 대개 닫으며 알리는 것이라 — 아래 화면의 보이는
/// 영역으로 온다. 보이지 않거나 다른 화면(페이지 라우트)이면 평소대로 가장 가까운 `ScaffoldMessenger`
/// 를 쓴다 — 닫히는 화면의 영역으로 보내 스낵바를 잃지 않는다. 닫으며 알리는 화면은 그래서 영역을
/// 두지 않거나, 라우트 밖 context(`Navigator.of(context).context`)로 띄운다.
///
/// 속은 `ScaffoldMessenger` + 투명 `Scaffold` 다. 영역 안에서 `Scaffold.of` 는 이 Scaffold 를 찾는다.
class AppSnackBarArea extends StatefulWidget {
  const AppSnackBarArea({required this.child, super.key});

  final Widget child;

  /// [context] 에서 띄울 스낵바의 메신저 — 위 규칙대로 영역 또는 가장 가까운 메신저.
  static ScaffoldMessengerState messengerFor(BuildContext context) {
    final nearest = ScaffoldMessenger.of(context);
    // 이미 영역 안이면 그대로.
    if (_areas.any(
      (area) => identical(area._messenger.currentState, nearest),
    )) {
      return nearest;
    }
    final route = ModalRoute.of(context);
    if (route == null) return nearest;
    // 시트 · 다이얼로그(PopupRoute)에서 띄우면 그 아래 화면의 영역 — 대개 닫으며 알리는 것이다.
    final popup = route is PopupRoute;
    // 나중에 생긴 것(더 위 · 더 새것)부터.
    for (final area in _areas.reversed) {
      final messenger = area._messenger.currentState;
      final areaRoute = area._route;
      final sameScreen = popup
          ? areaRoute != null && areaRoute is! PopupRoute
          : identical(areaRoute, route);
      if (messenger != null && sameScreen && area._visible) return messenger;
    }
    return nearest;
  }

  /// 떠 있는 영역들의 지금 스낵바를 걷는다 — [AppSnackBar] 가 새로 띄우기 전에 부른다.
  static void hideCurrentInAreas() {
    for (final area in List.of(_areas)) {
      area._messenger.currentState?.hideCurrentSnackBar();
    }
  }

  static final _areas = <_AppSnackBarAreaState>[];

  @override
  State<AppSnackBarArea> createState() => _AppSnackBarAreaState();
}

class _AppSnackBarAreaState extends State<AppSnackBarArea> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  ModalRoute<Object?>? _route;

  /// TickerMode — 덮인 라우트 · `Visibility(maintainState:)` 로 숨긴 것은 꺼진다.
  bool _ticking = true;

  /// 이 영역이 지금 보이는지. `IndexedStack`(`Visibility`) · `Offstage` 로 숨긴 것도 본다.
  bool get _visible {
    if (!mounted || !_ticking || !Visibility.of(context)) return false;
    RenderObject? node = context.findRenderObject();
    while (node != null) {
      if (node is RenderOffstage && node.offstage) return false;
      node = node.parent;
    }
    return true;
  }

  @override
  void initState() {
    super.initState();
    AppSnackBarArea._areas.add(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    _ticking = TickerMode.valuesOf(context).enabled;
  }

  @override
  void dispose() {
    AppSnackBarArea._areas.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
    key: _messenger,
    // 바 위 영역이라 시스템 내비 · 키보드 여백은 바깥(바 · 바깥 Scaffold)이 맡는다 — 스낵바가
    // 그만큼 떠 있지 않게 아래 여백을 지운다.
    child: MediaQuery(
      data: MediaQuery.of(
        context,
      ).removePadding(removeBottom: true).removeViewInsets(removeBottom: true),
      child: Scaffold(
        primary: false,
        resizeToAvoidBottomInset: false,
        backgroundColor: Colors.transparent,
        body: widget.child,
      ),
    ),
  );
}
