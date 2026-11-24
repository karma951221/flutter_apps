import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

/// 도구 › 일정. 지금은 자리만 잡은 빈 화면이다 — 달력 · 목록은 뒤 태스크가 채운다.
class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key, required this.active});

  /// 셸에서 이 화면이 보이는지 — 도구 탭 › 일정이 골라져 있고 셸 위에 다른 라우트가 얹혀 있지 않을 때.
  final bool active;

  @override
  Widget build(BuildContext context) => Center(
    child: AppPlaceholder(
      icon: Icons.calendar_month_outlined,
      message: AppLocalizations.of(context).walkScheduleComingSoon,
    ),
  );
}
