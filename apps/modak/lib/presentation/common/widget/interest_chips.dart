import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/profile/entity/interest.dart';

/// 관심사 칩 묶음(여럿 고르기). [max] 개를 고르면 나머지 칩은 잠긴다. 하나만 고르는 자리
/// (찾기 · 모닥 만들기)는 [selected] 에 하나만 넣고 [onToggle] 에서 바꿔 끼운다.
///
/// design_system 에 칩 공통 위젯이 없어 `FilterChip` 을 직접 쓴다 — 시작하기 · 프로필 고치기 ·
/// 모닥 만들기가 같은 모양을 쓰도록 여기 한 곳에 둔다.
class InterestChips extends StatelessWidget {
  const InterestChips({
    required this.interests,
    required this.selected,
    required this.onToggle,
    this.max,
    this.enabled = true,
    this.horizontal = false,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final List<Interest> interests;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  /// 고를 수 있는 최대 개수. null 이면 제한 없음.
  final int? max;
  final bool enabled;

  /// true 면 한 줄 가로 스크롤(찾기 머리). false 면 여러 줄로 감싼다.
  final bool horizontal;

  /// 가로 스크롤일 때 양 끝 여백.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final full = max != null && selected.length >= max!;
    final chips = [
      for (final interest in interests)
        FilterChip(
          key: Key('interest-${interest.slug}'),
          label: Text(interest.label),
          selected: selected.contains(interest.slug),
          onSelected: enabled && (selected.contains(interest.slug) || !full)
              ? (_) => onToggle(interest.slug)
              : null,
        ),
    ];
    if (horizontal) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: padding,
        child: Row(
          children: [
            for (final (i, chip) in chips.indexed) ...[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              chip,
            ],
          ],
        ),
      );
    }
    return Padding(
      padding: padding,
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: chips,
      ),
    );
  }
}
