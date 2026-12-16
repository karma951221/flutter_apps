import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/walk/entity/daily_activity.dart';
import '../../../domain/walk/entity/goal_progress.dart';
import '../format/walk_format.dart';
import 'step_goal_ring.dart';

/// 기록 그래프를 보려고 내려갔을 때 오늘 카드 대신 위에 남는 한 줄 — 작은 목표 링 · 오늘 걸음 ·
/// 목표와 백분율. 누르면 [onExpand] 로 카드를 다시 펼친다.
///
/// 글자는 한 줄씩만 쓴다(넘치면 말줄임). 글자 크기가 같으면 내용과 상관없이 높이가 같아,
/// 접힌 높이가 걸음 수에 따라 흔들리지 않는다.
class TodayCompactBar extends StatelessWidget {
  const TodayCompactBar({
    required this.activity,
    required this.goal,
    this.onExpand,
    super.key,
  });

  final DailyActivity activity;
  final int goal;
  final VoidCallback? onExpand;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final theme = Theme.of(context);
    final progress = GoalProgress(steps: activity.steps, goal: goal);
    final percent = (progress.ratio * 100).round();
    String steps(int n) => l10n.walkStepsCount(WalkFormat.steps(locale, n));

    return Semantics(
      container: true,
      button: true,
      label: l10n.walkGoalRingSemantics(
        steps(activity.steps),
        steps(goal),
        percent,
      ),
      onTapHint: l10n.walkTodayExpand,
      onTap: onExpand,
      excludeSemantics: true,
      // 카드 모양 · 바탕은 walk 테마가 정한다. 물결이 모서리를 넘지 않게 자른다.
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onExpand,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                StepGoalRing(
                  ratio: progress.ratio,
                  size: AppSpacing.xl,
                  strokeWidth: AppSpacing.xs,
                  padding: EdgeInsets.zero,
                  child: const SizedBox.shrink(),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        steps(activity.steps),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        l10n.walkTodayCompactGoal(steps(goal), percent),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  Icons.expand_more,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
