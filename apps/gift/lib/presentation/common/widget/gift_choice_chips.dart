import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 하나를 고르는 칩 묶음. [scrollable] 이면 한 줄로 두고 옆으로 민다(필터).
class GiftChoiceChips<T> extends StatelessWidget {
  const GiftChoiceChips({
    required this.options,
    required this.selected,
    required this.onSelected,
    this.trailing,
    this.scrollable = false,
    super.key,
  });

  final List<({T value, String label})> options;
  final T selected;
  final ValueChanged<T> onSelected;

  /// 맨 끝에 붙는 다른 칩("+ 새 유형").
  final Widget? trailing;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final chips = [
      for (final option in options)
        ChoiceChip(
          label: Text(option.label),
          selected: option.value == selected,
          showCheckmark: false,
          onSelected: (_) => onSelected(option.value),
        ),
      ?trailing,
    ];
    if (!scrollable) {
      return Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: chips,
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(spacing: AppSpacing.sm, children: chips),
    );
  }
}
