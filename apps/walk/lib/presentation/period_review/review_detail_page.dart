import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../domain/diary/ai_fill/diary_form_tools.dart';
import '../../domain/diary/entity/diary_entry.dart';
import '../../domain/life_review/life_ai.dart';
import '../../domain/period_review/period_review.dart';
import '../../domain/period_review/review_period.dart';
import '../../domain/period_review/review_writer.dart';
import '../../domain/walk/entity/activity_period.dart';
import '../../domain/walk/entity/period_kind.dart';
import '../diary/page/diary_route.dart';
import '../diary/page/entry_editor_page.dart';
import '../diary/viewer/story_viewer_page.dart';
import '../life_review/life_ai_banner.dart';
import '../settings/open_settings.dart';
import '../walk/widget/activity_bar_chart.dart';
import 'review_detail_cubit.dart';
import 'review_detail_state.dart';
import 'review_format.dart';

/// 돌아보기 한 편을 일기 잠금 아래에 띄운다.
Future<void> openReviewDetail(BuildContext context, ReviewPeriod period) {
  final chatSettings = settingsOpener(
    context,
    SettingsTarget.chat,
    highlight: true,
  );
  final locale = Localizations.localeOf(context).toLanguageTag();
  return pushDiaryRoute<void>(
    context,
    scope: (context, gated) => BlocProvider(
      create: (_) =>
          ReviewDetailCubit(getIt<ReviewWriter>(), period, locale: locale)
            ..start(),
      child: gated,
    ),
    page: (_) => ReviewDetailPage(onOpenChatSettings: chatSettings),
  );
}

/// 돌아보기 한 편(후보 문서 §10): 걸음 막대 · 기상 · 자주 간 곳(앱이 센 숫자) → 글 · 근거 일기 칩.
class ReviewDetailPage extends StatelessWidget {
  const ReviewDetailPage({this.onOpenChatSettings, super.key});

  final VoidCallback? onOpenChatSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ReviewDetailCubit, ReviewDetailState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: Text(reviewPeriodLabel(l10n, state.period))),
        body: state.loading
            ? const AppLoading(delayed: true)
            : ListView(
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                children: [
                  ..._numbers(context, state),
                  AppSectionHeader(l10n.walkReviewTextHeader),
                  _Text(state: state, onOpenSettings: onOpenChatSettings),
                ],
              ),
      ),
    );
  }

  List<Widget> _numbers(BuildContext context, ReviewDetailState state) {
    final l10n = AppLocalizations.of(context);
    final data = state.data;
    if (data == null) return const [];
    final stats = data.stats;
    final prev = data.previous;
    final count = NumberFormat.decimalPattern(l10n.localeName);
    final unitPrev = state.period.kind == ReviewKind.week
        ? l10n.walkReviewVsLastWeek
        : l10n.walkReviewVsLastMonth;
    final diff = stats.averageSteps - prev.averageSteps;
    return [
      AppSectionHeader(l10n.walkReviewStepsHeader),
      if (stats.hasSteps) ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: ActivityBarChart(
            period: ActivityPeriod(
              kind: state.period.kind == ReviewKind.week
                  ? PeriodKind.week
                  : PeriodKind.month,
              start: state.period.start,
              end: state.period.end,
              today: state.period.end,
              days: stats.days,
            ),
            goal: stats.stepGoal,
          ),
        ),
        AppListTile(
          leading: const Icon(Icons.directions_walk_outlined),
          title: Text(
            l10n.walkReviewAverageSteps(count.format(stats.averageSteps)),
          ),
          subtitle: Text(
            [
              if (stats.stepGoal > 0)
                l10n.walkReviewGoalDays(stats.goalDays, state.period.days),
              if (prev.hasSteps && diff != 0)
                '$unitPrev ${diff > 0 ? '+' : '−'}${count.format(diff.abs())}',
            ].join(' · '),
          ),
        ),
      ] else
        AppFootnote(l10n.walkReviewNoSteps),
      if (stats.averageWakeMinutes != null) ...[
        AppSectionHeader(l10n.walkReviewWakeHeader),
        AppListTile(
          leading: const Icon(Icons.alarm_outlined),
          title: Text(
            l10n.walkReviewAverageWake(
              DateFormat.Hm(l10n.localeName).format(
                DateTime(
                  2000,
                  1,
                  1,
                  stats.averageWakeMinutes! ~/ 60,
                  stats.averageWakeMinutes! % 60,
                ),
              ),
            ),
          ),
          subtitle: Text(
            l10n.walkReviewWakeDays(stats.wakes.length, stats.snoozes),
          ),
        ),
      ],
      AppSectionHeader(l10n.walkReviewPlacesHeader),
      if (stats.places.isEmpty)
        AppFootnote(
          stats.locationOn ? l10n.walkReviewNoPlaces : l10n.walkRecapNoLocation,
        )
      else
        for (final p in stats.places)
          AppListTile(
            leading: const Icon(Icons.place_outlined),
            title: Text(p.name),
            trailing: Text(l10n.walkReviewPlaceDays(p.days)),
          ),
      AppListTile(
        leading: const Icon(Icons.menu_book_outlined),
        title: Text(l10n.walkReviewEntries(stats.entryCount)),
        subtitle: prev.entryCount == stats.entryCount
            ? null
            : Text('$unitPrev ${l10n.walkReviewEntries(prev.entryCount)}'),
      ),
    ];
  }
}

class _Text extends StatelessWidget {
  const _Text({required this.state, this.onOpenSettings});

  final ReviewDetailState state;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ReviewDetailCubit>();
    final review = state.review;
    final error = state.error;
    final entries = {
      for (final e in state.data?.facts.entries ?? <DiaryEntry>[]) e.id: e,
    };
    final ready = state.ai is LifeAiReady;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LifeAiBanner(
          ai: state.ai,
          consentText: l10n.walkReviewConsent,
          onConsent: () => unawaited(cubit.consent()),
          onOpenSettings: onOpenSettings,
        ),
        if (error != null)
          AppBanner(
            key: const Key('review-failed'),
            tone: AppBannerTone.warning,
            message: lifeAiErrorText(l10n, error),
            actionLabel: lifeAiNeedsSettings(error)
                ? (onOpenSettings == null ? null : l10n.walkLifeAiOpenSettings)
                : l10n.walkLifeAiRetry,
            onAction: lifeAiNeedsSettings(error)
                ? onOpenSettings
                : () => unawaited(cubit.write()),
          ),
        if (review != null)
          _ReviewBody(review: review, entries: entries)
        else if (state.tooLittle)
          AppFootnote(l10n.walkReviewTooLittle)
        else if (state.writing)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: AppLoading(),
          ),
        if (review != null &&
            review.entryIds.any((id) => !entries.containsKey(id)))
          AppFootnote(l10n.walkReviewEntryGone),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (!state.tooLittle || review != null)
                AppButton.secondary(
                  key: const Key('review-write'),
                  label: review == null
                      ? l10n.walkReviewWrite
                      : l10n.walkReviewRewrite,
                  isLoading: state.writing,
                  onPressed: ready && !state.tooLittle
                      ? () => unawaited(cubit.write())
                      : null,
                ),
              if (review != null)
                AppButton.text(
                  key: const Key('review-save-diary'),
                  label: l10n.walkReviewSaveAsDiary,
                  onPressed: () => unawaited(
                    openEntryEditor(
                      context,
                      onOpenChatSettings: onOpenSettings,
                      fill: DiaryFillDraft(
                        body: review.plainText,
                        tags: const [],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (review != null)
          AppFootnote(
            l10n.walkReviewMadeWith(
              review.model,
              DateFormat.yMd(l10n.localeName).format(review.createdAt),
            ),
          ),
      ],
    );
  }
}

class _ReviewBody extends StatelessWidget {
  const _ReviewBody({required this.review, required this.entries});

  final PeriodReview review;
  final Map<String, DiaryEntry> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final day = DateFormat.MMMd(l10n.localeName);
    return Padding(
      key: const Key('review-body'),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(review.headline, style: theme.textTheme.titleMedium),
          for (final p in review.paragraphs) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(p.text, style: theme.textTheme.bodyLarge),
            if (p.entryIds.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final id in p.entryIds)
                    ActionChip(
                      key: Key('review-chip-$id'),
                      avatar: const Icon(Icons.edit_note_outlined),
                      label: Text(
                        entries[id] == null
                            ? l10n.walkReviewEntryChipGone
                            : l10n.walkReviewEntryChip(
                                day.format(entries[id]!.occurredAt),
                              ),
                      ),
                      onPressed: entries[id] == null
                          ? null
                          : () => unawaited(
                              openStoryViewer(
                                context,
                                ViewerSource.entries([id], ''),
                                entryId: id,
                                autoAdvance: false,
                              ),
                            ),
                    ),
                ],
              ),
            ],
          ],
          if (review.question != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              review.question!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}
