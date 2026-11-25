import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../theme/schedule_colors.dart';
import 'category_dot.dart';

/// 분류 색 8개 중 하나를 고른다 — 네 개씩 두 줄.
class CategoryColorPicker extends StatelessWidget {
  const CategoryColorPicker({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final int selected;
  final ValueChanged<int> onChanged;

  static const _perRow = 4;

  /// 화면 낭독용 색 이름의 열쇠(`walkScheduleColorName`). 순서는 [ScheduleColors].
  static const _names = [
    'blue',
    'red',
    'green',
    'orange',
    'purple',
    'cyan',
    'pink',
    'olive',
  ];

  @override
  Widget build(BuildContext context) {
    // 범위 밖(옛 백업)은 화면에 보이는 대로 0번.
    final current = selected >= 0 && selected < ScheduleColors.count
        ? selected
        : 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var row = 0; row < ScheduleColors.count; row += _perRow)
          Row(
            children: [
              for (var i = row; i < row + _perRow; i++)
                Expanded(
                  child: Center(child: _swatch(context, i, i == current)),
                ),
            ],
          ),
      ],
    );
  }

  Widget _swatch(BuildContext context, int index, bool isSelected) {
    final colors = scheduleColorsOf(context);
    return Semantics(
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      label: AppLocalizations.of(context).walkScheduleColorName(_names[index]),
      child: InkResponse(
        onTap: () => onChanged(index),
        child: SizedBox.square(
          dimension: kMinInteractiveDimension,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.of(index),
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: AppSpacing.xl,
                child: isSelected
                    ? Icon(Icons.check, color: colors.onColor(index))
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
