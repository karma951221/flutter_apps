import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/chat/chat_vendor.dart';
import '../../../domain/chat/usage_cost/chat_cost_dashboard.dart';
import '../../theme/chat_vendor_colors.dart';
import '../format/usage_cost_format.dart';

/// 기간별 추정 비용 막대 — 벤더별로 쌓는다(아래부터 벤더 enum 순서). 막대를 누르면 [onSelect].
///
/// 막대 높이는 그래프 안 가장 큰 기간 대비. 단가를 모르는 사용량은 높이가 없다(아래 줄이 "—" 로
/// 알린다). 세로축은 맨 위 금액 한 줄만, 가로축은 처음 · 끝 기간 이름만 둔다 — 값은 아래 벤더별 ·
/// 기능별 줄(표 보기)이 보여 준다. 전체 요약과 막대마다 스크린 리더 글이 있다.
class UsageCostChart extends StatelessWidget {
  const UsageCostChart({
    required this.buckets,
    required this.selected,
    required this.onSelect,
    required this.labelOf,
    required this.axisLabelOf,
    super.key,
  });

  final List<ChatCostBucket> buckets;
  final int selected;
  final ValueChanged<int> onSelect;

  /// 스크린 리더 · 요약용 기간 이름(예: 12월 17일 (목)).
  final String Function(ChatCostBucket) labelOf;

  /// 가로축의 짧은 이름(예: 12. 17.).
  final String Function(ChatCostBucket) axisLabelOf;

  /// 막대 영역 높이.
  static const chartHeight = AppSpacing.xl * 5;

  /// 쌓은 조각 사이 · 이웃 막대 사이 바탕 틈.
  static const _gap = 2.0;

  /// 아주 작은 금액도 보이게 하는 조각 최소 높이.
  static const _minSegment = 2.0;
  static const _barTop = Radius.circular(AppRadius.sm / 2);
  static const _indicatorHeight = 3.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = ChatVendorColors.of(context);
    final axisStyle = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    var maxIndex = 0;
    var total = 0.0;
    for (final (i, b) in buckets.indexed) {
      total += b.total.knownUsd;
      if (b.total.knownUsd > buckets[maxIndex].total.knownUsd) maxIndex = i;
    }
    final max = buckets.isEmpty ? 0.0 : buckets[maxIndex].total.knownUsd;
    final summary = buckets.isEmpty
        ? ''
        : l10n.walkChatCostChartSemantics(
            buckets.length.toString(),
            UsageCostFormat.usd(total, locale),
            labelOf(buckets[maxIndex]),
            UsageCostFormat.usd(max, locale),
          );

    return Semantics(
      container: true,
      label: summary,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: Text(
                UsageCostFormat.usd(max, locale),
                key: const Key('usage-cost-chart-max'),
                style: axisStyle,
                maxLines: 1,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              height: chartHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: scheme.outlineVariant, width: 0.5),
                    bottom: BorderSide(color: scheme.outline, width: 0.5),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, b) in buckets.indexed)
                      Expanded(
                        child: _Bar(
                          key: Key('usage-cost-bar-$i'),
                          bucket: b,
                          max: max,
                          colors: colors,
                          selected: i == selected,
                          semanticsLabel: l10n.walkChatCostBarSemantics(
                            labelOf(b),
                            b.total.isUnknown
                                ? UsageCostFormat.unknown
                                : UsageCostFormat.usd(b.total.knownUsd, locale),
                          ),
                          onTap: () => onSelect(i),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // 고른 막대 아래 표시.
            SizedBox(
              height: _indicatorHeight + _gap,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < buckets.length; i++)
                    Expanded(
                      child: i == selected
                          ? Container(
                              key: const Key('usage-cost-selected'),
                              height: _indicatorHeight,
                              margin: const EdgeInsets.symmetric(
                                horizontal: _gap / 2,
                              ),
                              color: scheme.primary,
                            )
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            if (buckets.isNotEmpty)
              ExcludeSemantics(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        axisLabelOf(buckets.first),
                        style: axisStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        axisLabelOf(buckets.last),
                        style: axisStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.bucket,
    required this.max,
    required this.colors,
    required this.selected,
    required this.semanticsLabel,
    required this.onTap,
    super.key,
  });

  final ChatCostBucket bucket;
  final double max;
  final ChatVendorColors colors;
  final bool selected;
  final String semanticsLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final segments = [
      for (final v in ChatVendor.values)
        if (bucket.knownUsdOf(v) > 0) (v, bucket.knownUsdOf(v)),
    ];
    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gaps = UsageCostChart._gap * math.max(segments.length - 1, 0);
            final room = math.max(constraints.maxHeight - gaps, 0.0);
            final heights = [
              for (final (_, usd) in segments)
                max <= 0
                    ? 0.0
                    : math.max(usd / max * room, UsageCostChart._minSegment),
            ];
            // 최소 높이로 넘친 만큼은 가장 큰 조각에서 뺀다.
            final excess = heights.fold(0.0, (a, b) => a + b) - room;
            if (excess > 0 && heights.isNotEmpty) {
              final big = heights.indexOf(heights.reduce(math.max));
              heights[big] = math.max(heights[big] - excess, 0);
            }
            // 위(마지막 벤더)부터 그려 맨 위 조각만 모서리를 둥글린다.
            final children = <Widget>[];
            for (var k = segments.length - 1; k >= 0; k--) {
              final top = k == segments.length - 1;
              if (!top) {
                children.add(const SizedBox(height: UsageCostChart._gap));
              }
              children.add(
                Container(
                  key: Key('usage-cost-segment-${segments[k].$1.name}'),
                  height: heights[k],
                  decoration: BoxDecoration(
                    color: colors.colorOf(segments[k].$1),
                    borderRadius: top
                        ? const BorderRadius.vertical(
                            top: UsageCostChart._barTop,
                          )
                        : null,
                  ),
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: UsageCostChart._gap / 2,
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: AppSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
