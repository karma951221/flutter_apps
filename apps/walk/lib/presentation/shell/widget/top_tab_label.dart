import 'package:flutter/material.dart';

/// 도구 · 기록 상단 탭의 라벨 — 360dp · 큰 글씨에서도 잘리지 않게, 넘칠 때만 줄인다.
class TopTabLabel extends StatelessWidget {
  const TopTabLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, maxLines: 1, softWrap: false),
  );
}
