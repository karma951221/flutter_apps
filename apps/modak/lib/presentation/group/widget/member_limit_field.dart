import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/group/policy/group_input_policy.dart';

/// 정원 고르기 — 슬라이더로 크게, −/+ 로 한 명씩(3~100).
///
/// design_system 에 숫자 고르기 공통 위젯이 없어 `Slider` · `IconButton` 을 직접 쓴다.
/// 모닥 만들기 · 고치기 한 곳에서만 쓴다.
class MemberLimitField extends StatelessWidget {
  const MemberLimitField({
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.errorText,
    super.key,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final bool enabled;
  final String? errorText;

  static const _min = GroupInputPolicy.memberLimitMin;
  static const _max = GroupInputPolicy.memberLimitMax;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = errorText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          '정원',
          trailing: Text(
            '$value명',
            key: const Key('member-limit-value'),
            style: theme.textTheme.titleMedium,
          ),
        ),
        Row(
          children: [
            IconButton(
              key: const Key('member-limit-minus'),
              tooltip: '한 명 줄이기',
              icon: const Icon(Icons.remove),
              onPressed: enabled && value > _min
                  ? () => onChanged(value - 1)
                  : null,
            ),
            Expanded(
              child: Slider(
                key: const Key('member-limit-slider'),
                value: value.clamp(_min, _max).toDouble(),
                min: _min.toDouble(),
                max: _max.toDouble(),
                divisions: _max - _min,
                label: '$value명',
                onChanged: enabled ? (v) => onChanged(v.round()) : null,
              ),
            ),
            IconButton(
              key: const Key('member-limit-plus'),
              tooltip: '한 명 늘리기',
              icon: const Icon(Icons.add),
              onPressed: enabled && value < _max
                  ? () => onChanged(value + 1)
                  : null,
            ),
          ],
        ),
        if (error != null)
          Text(
            error,
            key: const Key('member-limit-error'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
      ],
    );
  }
}
