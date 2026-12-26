import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 목록 안의 로딩. `AppLoading` 을 그대로 넣으면 끝없이 커지려다 오류가 난다.
class ListLoading extends StatelessWidget {
  const ListLoading({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: AppSpacing.xl * 3,
    child: AppLoading(delayed: true),
  );
}
