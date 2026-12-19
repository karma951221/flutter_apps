import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/chat/chat_vendor.dart';
import '../../../domain/chat/entity/chat_usage_summary.dart';
import '../../../domain/chat/repository/chat_usage_repository.dart';
import '../../../domain/chat/usage_cost/chat_cost_dashboard.dart';
import '../../../domain/chat/usage_cost/chat_usage_feature.dart';
import '../../../domain/chat/usage_cost/chat_usage_period.dart';
import '../../chat/widget/chat_vendor_icon.dart';
import '../../theme/chat_vendor_colors.dart';
import '../cubit/chat_usage_cubit.dart';
import '../cubit/chat_usage_state.dart';
import '../format/usage_cost_format.dart';
import '../widget/usage_cost_chart.dart';

enum _PageAction { clear }

/// 물어보기 · 일기 자동 생성 등 AI 기능의 추정 비용 — 일 · 주 · 월 막대(벤더별로 쌓음)와
/// 고른 기간의 벤더별 · 기능별 · 모델별 줄. 금액은 단가표로 낸 추정치다.
/// 물어보기 설정의 사용량 행이 `pushDiaryRoute` 로 연다(잠금 아래).
class ChatUsagePage extends StatelessWidget {
  const ChatUsagePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        ChatUsageCubit(getIt<ChatUsageRepository>(), getIt<Clock>())..load(),
    child: const _ChatUsageView(),
  );
}

class _ChatUsageView extends StatelessWidget {
  const _ChatUsageView();

  Future<void> _clear(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ChatUsageCubit>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.walkChatUsageClearTitle,
      content: l10n.walkChatUsageClearBody,
      confirmLabel: l10n.commonDelete,
    );
    if (!confirmed || cubit.isClosed) return;
    try {
      await cubit.clear();
    } on Object {
      if (!context.mounted) return;
      AppSnackBar.show(
        context,
        message: l10n.walkChatUsageClearFailed,
        type: AppSnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ChatUsageCubit, ChatUsageState>(
      builder: (context, state) {
        final cubit = context.read<ChatUsageCubit>();
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.walkChatUsageTitle),
            actions: [
              AppOverflowMenu<_PageAction>(
                items: [
                  AppOverflowMenuItem(
                    value: _PageAction.clear,
                    label: l10n.walkChatUsageClear,
                    icon: Icons.delete_sweep_outlined,
                    isDestructive: true,
                  ),
                ],
                onSelected: (_) => _clear(context),
              ),
            ],
          ),
          body: ListView(
            children: [
              _PeriodSwitch(
                period: state.period,
                onChanged: state.loading ? null : cubit.setPeriod,
              ),
              ..._content(context, state, l10n),
              AppFootnote(
                l10n.walkChatCostEstimateNote(
                  DateFormat.yMMMd(
                    l10n.localeName,
                  ).format(cubit.prices.pricesAsOf),
                ),
                key: const Key('usage-cost-estimate-note'),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.lg,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _content(
    BuildContext context,
    ChatUsageState state,
    AppLocalizations l10n,
  ) {
    if (state.loading && state.buckets.isEmpty) {
      // 목록 안이라 높이를 정해 준다(AppLoading 은 남은 자리를 채운다).
      return const [
        SizedBox(
          height: UsageCostChart.chartHeight,
          child: AppLoading(delayed: true),
        ),
      ];
    }
    if (state.failed) {
      return [
        AppPlaceholder(
          icon: Icons.error_outline,
          message: l10n.walkChatUsageLoadFailed,
        ),
      ];
    }
    if (!state.hasUsage) {
      return [
        AppPlaceholder(
          icon: Icons.bar_chart_outlined,
          message: l10n.walkChatCostEmpty,
        ),
      ];
    }
    final cubit = context.read<ChatUsageCubit>();
    final labels = _Labels(l10n, state.period);
    final bucket = state.selectedBucket!;
    return [
      _Headline(state: state),
      const SizedBox(height: AppSpacing.md),
      UsageCostChart(
        buckets: state.buckets,
        selected: state.selected,
        onSelect: cubit.select,
        labelOf: labels.full,
        axisLabelOf: labels.axis,
      ),
      _Legend(buckets: state.buckets),
      _SelectedTitle(label: labels.full(bucket), cost: bucket.total),
      if (bucket.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            l10n.walkChatCostEmptyBucket,
            key: const Key('usage-cost-empty-bucket'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        )
      else ...[
        AppSectionHeader(l10n.walkChatCostByVendor),
        for (final line in bucket.vendors) _CostLineTile(line: line),
        AppSectionHeader(l10n.walkChatCostByFeature),
        for (final line in bucket.features) _CostLineTile(line: line),
        AppSectionHeader(l10n.walkChatUsageByModel),
        for (final line in bucket.models) _CostLineTile(line: line),
        if (bucket.total.unpricedRequests > 0)
          AppFootnote(
            l10n.walkChatCostUnpricedNote(
              NumberFormat.decimalPattern(
                l10n.localeName,
              ).format(bucket.total.unpricedRequests),
            ),
            key: const Key('usage-cost-unpriced-note'),
          ),
      ],
      ..._wiki(state.wiki, l10n),
    ];
  }

  /// 위키 절 — 고른 기간의 질문당 평균 색인, read_wiki 를 부른 질문 비율. 질문이 없으면 없다.
  List<Widget> _wiki(ChatUsageWikiStats wiki, AppLocalizations l10n) {
    if (wiki.questions == 0) return const [];
    final number = NumberFormat.decimalPattern(l10n.localeName);
    // 평균 메모 수는 소수 한 자리까지("23.5"), 정수면 소수점 없이.
    final notes = NumberFormat.decimalPattern(l10n.localeName)
      ..maximumFractionDigits = 1;
    return [
      AppSectionHeader(l10n.walkChatUsageWiki),
      AppListTile(
        key: const Key('chat-usage-wiki-index'),
        title: Text(l10n.walkChatUsageWikiIndexAvg),
        trailing: Text(
          l10n.walkChatUsageWikiIndexAvgValue(
            notes.format(wiki.avgIndexNotes),
            number.format(wiki.avgIndexChars.round()),
          ),
        ),
      ),
      AppListTile(
        key: const Key('chat-usage-wiki-read'),
        title: Text(l10n.walkChatUsageWikiReadRatio),
        trailing: Text(
          l10n.walkChatUsageWikiReadRatioValue(
            number.format(wiki.questionsWithReadWiki),
            number.format(wiki.questions),
          ),
        ),
      ),
    ];
  }
}

/// 기간 이름 — 상세 제목 · 스크린 리더용 [full] 과 가로축용 [axis].
final class _Labels {
  _Labels(this.l10n, this.period);

  final AppLocalizations l10n;
  final ChatUsagePeriod period;

  String get _locale => l10n.localeName;

  String full(ChatCostBucket b) => switch (period) {
    ChatUsagePeriod.day => DateFormat.MMMEd(_locale).format(b.start),
    ChatUsagePeriod.week => l10n.walkChatCostRange(
      DateFormat.MMMd(_locale).format(b.start),
      DateFormat.MMMd(
        _locale,
      ).format(DateTime(b.end.year, b.end.month, b.end.day - 1)),
    ),
    ChatUsagePeriod.month => DateFormat.yMMMM(_locale).format(b.start),
  };

  String axis(ChatCostBucket b) => switch (period) {
    ChatUsagePeriod.day ||
    ChatUsagePeriod.week => DateFormat.Md(_locale).format(b.start),
    ChatUsagePeriod.month => DateFormat.yMMM(_locale).format(b.start),
  };
}

/// 일 · 주 · 월.
class _PeriodSwitch extends StatelessWidget {
  const _PeriodSwitch({required this.period, required this.onChanged});

  final ChatUsagePeriod period;
  final ValueChanged<ChatUsagePeriod>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: SegmentedButton<ChatUsagePeriod>(
        key: const Key('usage-cost-period'),
        segments: [
          ButtonSegment(
            value: ChatUsagePeriod.day,
            label: Text(l10n.walkChatCostPeriodDay),
          ),
          ButtonSegment(
            value: ChatUsagePeriod.week,
            label: Text(l10n.walkChatCostPeriodWeek),
          ),
          ButtonSegment(
            value: ChatUsagePeriod.month,
            label: Text(l10n.walkChatCostPeriodMonth),
          ),
        ],
        selected: {period},
        showSelectedIcon: false,
        onSelectionChanged: onChanged == null
            ? null
            : (selected) => onChanged!(selected.first),
      ),
    );
  }
}

/// 이번 기간 추정 비용(크게)과 지난 기간 금액 · 차이.
class _Headline extends StatelessWidget {
  const _Headline({required this.state});

  final ChatUsageState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final (current, previous) = switch (state.period) {
      ChatUsagePeriod.day => (
        l10n.walkChatCostCurrentDay,
        l10n.walkChatCostPreviousDay,
      ),
      ChatUsagePeriod.week => (
        l10n.walkChatCostCurrentWeek,
        l10n.walkChatCostPreviousWeek,
      ),
      ChatUsagePeriod.month => (
        l10n.walkChatCostCurrentMonth,
        l10n.walkChatCostPreviousMonth,
      ),
    };
    final now = state.current!.total;
    final before = state.previous?.total ?? UsageCost.zero;
    final diff = now.knownUsd - before.knownUsd;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.walkChatCostHeadline(current),
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
          Text(
            _amount(now, locale),
            key: const Key('usage-cost-headline'),
            style: theme.textTheme.headlineMedium,
          ),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              Text(
                l10n.walkChatCostPrevious(previous, _amount(before, locale)),
                key: const Key('usage-cost-previous'),
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              if (!now.isUnknown && !before.isUnknown)
                Text(
                  UsageCostFormat.signedUsd(diff, locale),
                  key: const Key('usage-cost-diff'),
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

String _amount(UsageCost cost, String locale) => cost.isUnknown
    ? UsageCostFormat.unknown
    : UsageCostFormat.usd(cost.knownUsd, locale);

/// 그래프 범례 — 그래프에 나온 벤더만, 색 네모 + 이름.
class _Legend extends StatelessWidget {
  const _Legend({required this.buckets});

  final List<ChatCostBucket> buckets;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = ChatVendorColors.of(context);
    final shown = {
      for (final b in buckets)
        for (final line in b.vendors)
          if (line.cost.knownUsd > 0) line.vendor!,
    };
    if (shown.isEmpty) return const SizedBox(height: AppSpacing.sm);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        0,
      ),
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.xs,
        children: [
          for (final vendor in ChatVendor.values)
            if (shown.contains(vendor))
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Swatch(color: colors.colorOf(vendor)),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    chatVendorName(l10n, vendor),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: AppSpacing.md - AppSpacing.xs,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.sm / 4)),
      ),
    ),
  );
}

/// 고른 기간 이름과 그 기간 합계.
class _SelectedTitle extends StatelessWidget {
  const _SelectedTitle({required this.label, required this.cost});

  final String label;
  final UsageCost cost;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = AppLocalizations.of(context).localeName;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        0,
      ),
      child: Wrap(
        spacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          Text(
            label,
            key: const Key('usage-cost-selected-label'),
            style: theme.textTheme.titleMedium,
          ),
          Text(
            _amount(cost, locale),
            key: const Key('usage-cost-selected-total'),
            style: theme.textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

/// 벤더 · 기능 · 모델 한 줄 — 이름 / 요청 · 입력 · 출력 / 금액(모르면 —).
class _CostLineTile extends StatelessWidget {
  const _CostLineTile({required this.line});

  final ChatCostLine line;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final number = NumberFormat.decimalPattern(locale);
    final vendor = line.vendor;
    final feature = line.feature;
    final model = line.model;
    final String title;
    final String key;
    Widget? leading;
    if (model != null) {
      title = model;
      key = 'usage-cost-model-$model';
    } else if (feature != null) {
      title = _featureName(l10n, feature);
      key = 'usage-cost-feature-${feature.name}';
    } else {
      title = chatVendorName(l10n, vendor!);
      key = 'usage-cost-vendor-${vendor.name}';
      leading = _Swatch(color: ChatVendorColors.of(context).colorOf(vendor));
    }
    return AppListTile(
      key: Key(key),
      leading: leading,
      title: Text(title),
      subtitle: Text(
        l10n.walkChatCostLine(
          number.format(line.requests),
          number.format(line.inputTokens),
          number.format(line.outputTokens),
        ),
      ),
      trailing: Text(
        _amount(line.cost, locale),
        style: Theme.of(context).textTheme.titleSmall,
      ),
    );
  }
}

String _featureName(AppLocalizations l10n, ChatUsageFeature feature) =>
    switch (feature) {
      ChatUsageFeature.chat => l10n.walkChatCostFeatureChat,
      ChatUsageFeature.diary => l10n.walkChatCostFeatureDiary,
      ChatUsageFeature.memory => l10n.walkChatCostFeatureMemory,
      ChatUsageFeature.image => l10n.walkChatCostFeatureImage,
      ChatUsageFeature.translate => l10n.walkChatCostFeatureTranslate,
      ChatUsageFeature.other => l10n.walkChatCostFeatureOther,
    };
