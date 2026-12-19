import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../domain/day_recap/day_recap_rule.dart';
import '../../domain/day_recap/day_recapper.dart';
import '../../domain/diary/ai_fill/diary_form_tools.dart';
import '../../domain/life_review/life_facts.dart';
import '../diary/page/diary_route.dart';
import '../diary/page/entry_editor_page.dart';
import '../life_review/life_ai_banner.dart';
import '../settings/open_settings.dart';
import 'day_recap_cubit.dart';
import 'day_recap_state.dart';

/// 하루 되짚기 화면을 일기 잠금 아래에 띄운다. [context] 위에 셸의 cubit 들이 있어야 설정 열기가 된다.
Future<void> openDayRecap(BuildContext context) {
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
          DayRecapCubit(getIt<DayRecapper>(), getIt<Clock>(), locale: locale)
            ..start(),
      child: gated,
    ),
    page: (_) => DayRecapPage(onOpenChatSettings: chatSettings),
  );
}

/// 하루 되짚기(스펙 2026-11-24 §9): 앱이 그린 하루 타임라인 → 빈 곳 질문 두세 개 → 초안 → 작성 화면.
class DayRecapPage extends StatelessWidget {
  const DayRecapPage({this.onOpenChatSettings, super.key});

  final VoidCallback? onOpenChatSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final yesterday = DayRecapRule.isYesterday(getIt<Clock>().now());
    return Scaffold(
      appBar: AppBar(
        title: Text(
          yesterday ? l10n.walkRecapTitleYesterday : l10n.walkRecapTitleToday,
        ),
      ),
      body: BlocBuilder<DayRecapCubit, DayRecapState>(
        builder: (context, state) {
          if (state.loading) return const AppLoading(delayed: true);
          final cubit = context.read<DayRecapCubit>();
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  children: [
                    LifeAiBanner(
                      ai: state.ai,
                      consentText: l10n.walkRecapConsent,
                      onConsent: () => unawaited(cubit.consent()),
                      onOpenSettings: onOpenChatSettings,
                    ),
                    AppSectionHeader(
                      DateFormat.MMMEd(l10n.localeName).format(state.day),
                    ),
                    _Timeline(facts: state.facts),
                    if (state.aiReady) ...[
                      AppSectionHeader(l10n.walkRecapQuestionsHeader),
                      _Questions(
                        state: state,
                        onOpenSettings: onOpenChatSettings,
                      ),
                    ],
                    AppSectionHeader(l10n.walkRecapExtraLabel),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: TextField(
                        key: const Key('recap-extra'),
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.newline,
                        decoration: InputDecoration(
                          hintText: l10n.walkRecapExtraHint,
                        ),
                        onChanged: cubit.setExtra,
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: SizedBox(
                    width: double.infinity,
                    child: AppButton.primary(
                      key: const Key('recap-make-draft'),
                      label: state.aiReady
                          ? l10n.walkRecapMakeDraft
                          : l10n.walkRecapJustWrite,
                      isLoading: state.drafting,
                      onPressed: state.asking
                          ? null
                          : () => unawaited(_draft(context, state)),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _draft(BuildContext context, DayRecapState state) async {
    final l10n = AppLocalizations.of(context);
    final outcome = await context.read<DayRecapCubit>().makeDraft();
    if (!context.mounted) return;
    final error = outcome.error;
    if (error != null) {
      AppSnackBar.warning(context, message: l10n.walkRecapDraftFailed);
    }
    // 어제를 되짚으면 그날 밤으로 둔다 — 새벽에 써도 그날 일기다.
    final at = DayRecapRule.isYesterday(getIt<Clock>().now())
        ? DateTime(state.day.year, state.day.month, state.day.day, 23, 59)
        : null;
    final saved = await openEntryEditor(
      context,
      onOpenChatSettings: onOpenChatSettings,
      fill: DiaryFillDraft(body: outcome.body, occurredAt: at),
    );
    if (saved && context.mounted) Navigator.of(context).pop();
  }
}

/// 앱이 그린 하루 — 기상 · 머문 곳 · 이미 쓴 일기(시간순) · 걸음.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.facts});

  final LifeFacts? facts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = facts;
    if (f == null || !f.hasAny) {
      return AppFootnote(l10n.walkRecapEmptyFacts);
    }
    final time = DateFormat.Hm(l10n.localeName);
    final count = NumberFormat.decimalPattern(l10n.localeName);
    final rows = <(DateTime, Widget)>[
      for (final w in f.wakes)
        if (!w.skipped && w.rangAt != null)
          (
            w.rangAt!,
            AppListTile(
              leading: const Icon(Icons.alarm_outlined),
              title: Text(l10n.walkRecapWake(time.format(w.rangAt!))),
              subtitle: w.snoozes > 0
                  ? Text(l10n.walkRecapSnoozes(w.snoozes))
                  : null,
            ),
          ),
      for (final s in f.stays)
        (
          s.start,
          AppListTile(
            leading: const Icon(Icons.place_outlined),
            title: Text(s.place ?? l10n.walkRecapStayUnnamed),
            subtitle: Text(
              l10n.walkRecapStaySpan(
                time.format(s.start),
                time.format(s.end),
                s.duration.inMinutes,
              ),
            ),
          ),
        ),
      for (final e in f.entries)
        (
          e.occurredAt,
          AppListTile(
            leading: const Icon(Icons.edit_note_outlined),
            title: Text(
              e.body.trim().isEmpty ? l10n.walkRecapEntry : e.body.trim(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              '${time.format(e.occurredAt)} · ${l10n.walkRecapEntry}',
            ),
          ),
        ),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    final steps = f.totalSteps;
    return Column(
      children: [
        for (final r in rows) r.$2,
        if (steps > 0)
          AppListTile(
            leading: const Icon(Icons.directions_walk_outlined),
            title: Text(l10n.walkRecapSteps(count.format(steps))),
            subtitle: f.stepGoal > 0
                ? Text(l10n.walkRecapStepGoal(count.format(f.stepGoal)))
                : null,
          ),
        if (!f.locationOn) AppFootnote(l10n.walkRecapNoLocation),
      ],
    );
  }
}

class _Questions extends StatelessWidget {
  const _Questions({required this.state, this.onOpenSettings});

  final DayRecapState state;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<DayRecapCubit>();
    if (state.asking) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            const SizedBox.square(
              dimension: AppSpacing.lg,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Text(l10n.walkRecapAsking)),
          ],
        ),
      );
    }
    final error = state.questionsError;
    if (error != null) {
      final settings = lifeAiNeedsSettings(error);
      return AppBanner(
        key: const Key('recap-questions-failed'),
        tone: AppBannerTone.warning,
        message: lifeAiErrorText(l10n, error),
        actionLabel: settings
            ? (onOpenSettings == null ? null : l10n.walkLifeAiOpenSettings)
            : l10n.walkLifeAiRetry,
        onAction: settings
            ? onOpenSettings
            : () => unawaited(cubit.retryQuestions()),
      );
    }
    if (state.questions.isEmpty) {
      return AppFootnote(l10n.walkRecapNoQuestions);
    }
    return Column(
      children: [
        for (var i = 0; i < state.questions.length; i++)
          _QuestionTile(
            key: Key('recap-question-$i'),
            index: i,
            text: state.questions[i].text,
            skipped: state.skipped.contains(i),
            initial: state.answers[i] ?? '',
          ),
      ],
    );
  }
}

class _QuestionTile extends StatelessWidget {
  const _QuestionTile({
    required this.index,
    required this.text,
    required this.skipped,
    required this.initial,
    super.key,
  });

  final int index;
  final String text;
  final bool skipped;
  final String initial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cubit = context.read<DayRecapCubit>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: skipped ? theme.colorScheme.onSurfaceVariant : null,
                  ),
                ),
              ),
              AppButton.text(
                key: Key('recap-skip-$index'),
                compact: true,
                label: skipped ? l10n.walkRecapUnskip : l10n.walkRecapSkip,
                onPressed: () =>
                    skipped ? cubit.answer(index, '') : cubit.skip(index),
              ),
            ],
          ),
          if (!skipped)
            TextFormField(
              key: Key('recap-answer-$index'),
              initialValue: initial,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(hintText: l10n.walkRecapAnswerHint),
              onChanged: (v) => cubit.answer(index, v),
            ),
        ],
      ),
    );
  }
}
