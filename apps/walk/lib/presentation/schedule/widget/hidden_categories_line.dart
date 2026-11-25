import 'dart:math';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

/// 일정 화면 머리 아래의 한 줄 — 숨긴 분류에 일정이 있어 보이지 않는 것이 있다.
class HiddenCategoriesLine extends StatelessWidget {
  const HiddenCategoriesLine({
    required this.count,
    required this.onShow,
    super.key,
  });

  /// 일정이 든 숨긴 분류의 수.
  final int count;
  final VoidCallback onShow;

  /// [AppButton] compact 의 최소 높이.
  static const _buttonHeight = 40.0;

  /// 이 줄이 늘 차지하는 높이 — 시간 눈금이 머리를 고정할지 정할 때 뺀다.
  static double heightOf(BuildContext context) {
    final label = Theme.of(context).textTheme.labelLarge!;
    final line = MediaQuery.textScalerOf(
      context,
    ).scale(label.fontSize! * label.height!);
    return max(_buttonHeight, line);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: heightOf(context),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _fit(
              AppFootnote(
                l10n.walkScheduleHiddenCategories(count),
                padding: EdgeInsets.zero,
              ),
            ),
            _fit(
              AppButton.text(
                label: l10n.walkScheduleHiddenCategoriesShow,
                compact: true,
                onPressed: onShow,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 좁은 화면 · 큰 글씨에서도 한 줄이게, 넘칠 때만 줄인다.
  static Widget _fit(Widget child) => Flexible(
    child: FittedBox(fit: BoxFit.scaleDown, child: child),
  );
}
