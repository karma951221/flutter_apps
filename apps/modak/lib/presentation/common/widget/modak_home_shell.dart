import 'package:flutter/material.dart';

/// 홈 셸 — 아래 탭 3개(내 모닥 · 찾기 · 나). 탭 화면은 [child] 로 받고, 탭 전환은
/// [onSelect] 로 라우터에 맡긴다(셸은 go_router 를 모른다).
class ModakHomeShell extends StatelessWidget {
  const ModakHomeShell({
    required this.currentIndex,
    required this.onSelect,
    required this.child,
    super.key,
  });

  /// 탭 순서. 라우터의 branch 순서와 같다.
  static const homeIndex = 0;
  static const exploreIndex = 1;
  static const meIndex = 2;

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: child,
    bottomNavigationBar: NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onSelect,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.local_fire_department_outlined),
          selectedIcon: Icon(Icons.local_fire_department),
          label: '내 모닥',
        ),
        NavigationDestination(
          icon: Icon(Icons.search_outlined),
          selectedIcon: Icon(Icons.search),
          label: '찾기',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: '나',
        ),
      ],
    ),
  );
}
