import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 도구 · 기록 탭의 상단 탭 — 앱바 제목 자리에 두는 텍스트 세그먼트.
///
/// 하단 탭이 이미 '도구' · '기록' 을 말하므로 앱바 제목을 두지 않고, 그 자리에서 상단 탭을 고른다.
/// 아이콘 · 밑줄 · 구분선 없이 고른 것만 옅은 알약(`secondaryContainer`)으로 채워 본문보다
/// 눈에 덜 띄게 한다. 앱바 actions(🔍 · ⋮)와 한 줄을 나눠 쓰고, 폭이 모자랄 때만 세 칸을 한꺼번에
/// 같은 비율로 줄인다(360dp · 글자 1.3배에서도 잘리지 않게).
///
/// 고른 칸은 [controller] 가 쥔다 — 몸통의 `TabBarView` 와 같은 컨트롤러를 넘긴다.
class TopTabs extends StatelessWidget {
  const TopTabs({required this.controller, required this.labels, super.key})
    : assert(labels.length > 0);

  final TabController controller;
  final List<String> labels;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    // 셋을 한 묶음으로 줄인다 — 칸마다 따로 줄이면 짧은 라벨이 남긴 자리를 긴 라벨이 못 쓰고
    // 글자 크기도 칸마다 달라진다.
    builder: (context, _) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < labels.length; i++)
            _Segment(
              label: labels[i],
              selected: controller.index == i,
              // 칸이 많으면 글자를 줄이기 전에 칸 여백부터 좁힌다.
              padding: labels.length > 4
                  ? AppSpacing.sm
                  : AppSpacing.sm + AppSpacing.xs,
              onTap: () => controller.animateTo(i),
            ),
        ],
      ),
    ),
  );
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.padding,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final double padding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final animate = AppMotion.enabled(context);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          // 알약은 낮아도 누르는 자리는 최소 터치 높이.
          constraints: const BoxConstraints(
            minHeight: kMinInteractiveDimension,
          ),
          child: Center(
            widthFactor: 1,
            child: AnimatedContainer(
              duration: animate ? AppMotion.short : Duration.zero,
              curve: AppMotion.standard,
              padding: EdgeInsets.symmetric(
                horizontal: padding,
                vertical: AppSpacing.xs + AppSpacing.xs / 2,
              ),
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                color: selected
                    ? scheme.secondaryContainer
                    : scheme.secondaryContainer.withValues(alpha: 0),
              ),
              child: DefaultTextStyle.merge(
                style: textTheme.labelLarge?.copyWith(
                  color: selected
                      ? scheme.onSecondaryContainer
                      : scheme.onSurfaceVariant,
                ),
                child: Text(label, maxLines: 1, softWrap: false),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
