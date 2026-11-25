import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../theme/schedule_colors.dart';

/// 분류 색 — 걷기 테마에 든 것. 테마에 없으면(설정 · 셸 테스트) 밝기에 맞는 기본.
ScheduleColors scheduleColorsOf(BuildContext context) {
  final theme = Theme.of(context);
  return theme.extension<ScheduleColors>() ??
      (theme.brightness == Brightness.dark
          ? ScheduleColors.dark
          : ScheduleColors.light);
}

/// 분류 이름. 기본 분류는 DB 에 이름이 비어 있어 화면 언어로 적는다.
String categoryLabel(AppLocalizations l10n, EventCategory category) =>
    category.isDefault && category.name.isEmpty
    ? l10n.walkScheduleDefaultCategory
    : category.name;

/// 일정 행 앞의 분류 색 띠. 화면 낭독은 분류 이름.
class CategoryDot extends StatelessWidget {
  const CategoryDot(this.category, {super.key});

  final EventCategory category;

  @override
  Widget build(BuildContext context) => Semantics(
    label: categoryLabel(AppLocalizations.of(context), category),
    child: SizedBox(
      width: AppSpacing.xs,
      height: AppSpacing.xl,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheduleColorsOf(context).of(category.color),
          borderRadius: AppRadius.smAll,
        ),
      ),
    ),
  );
}
