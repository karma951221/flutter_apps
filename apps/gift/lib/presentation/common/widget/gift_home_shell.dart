import 'package:flutter/material.dart';

/// 아래 탭 셋(홈 · 사람 · 기록). 탭 전환은 라우터에 맡긴다.
class GiftHomeShell extends StatelessWidget {
  const GiftHomeShell({
    required this.currentIndex,
    required this.onSelect,
    required this.child,
    super.key,
  });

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
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: '홈',
        ),
        NavigationDestination(
          icon: Icon(Icons.people_outline),
          selectedIcon: Icon(Icons.people),
          label: '사람',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long),
          label: '기록',
        ),
      ],
    ),
  );
}
