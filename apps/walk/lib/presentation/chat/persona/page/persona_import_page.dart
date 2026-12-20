import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/chat/persona/import/persona_importer.dart';
import '../../../../domain/chat/persona/import/persona_source.dart';
import '../../../../domain/chat/persona/persona_settings.dart';
import '../../../../domain/chat/persona/persona_trait.dart';
import '../cubit/persona_import_cubit.dart';
import '../cubit/persona_import_state.dart';
import 'persona_page.dart';

/// 글에서 가져오기(설계 2026-12-19 import §3). 잠금 아래 화면이다(`pushDiaryRoute` 로 연다).
class PersonaImportPage extends StatelessWidget {
  const PersonaImportPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => PersonaImportCubit(
      getIt<PersonaSourceFetcher>(),
      getIt<PersonaImporter>(),
      getIt<PersonaSettings>(),
    )..load(),
    child: const _ImportView(),
  );
}

/// 오류 문구.
String personaImportErrorText(AppLocalizations l10n, PersonaImportError e) =>
    switch (e) {
      PersonaImportError.invalidUrl => l10n.walkPersonaImportErrorInvalidUrl,
      PersonaImportError.unreachable => l10n.walkPersonaImportErrorUnreachable,
      PersonaImportError.notFound => l10n.walkPersonaImportErrorNotFound,
      PersonaImportError.unsupported => l10n.walkPersonaImportErrorUnsupported,
      PersonaImportError.empty => l10n.walkPersonaImportErrorEmpty,
      PersonaImportError.notReady => l10n.walkPersonaImportNotReady,
      PersonaImportError.invalidKey => l10n.walkPersonaImportErrorInvalidKey,
      PersonaImportError.aiFailed => l10n.walkPersonaImportErrorAi,
      PersonaImportError.saveFailed => l10n.walkPersonaImportErrorSave,
    };

class _ImportView extends StatefulWidget {
  const _ImportView();

  @override
  State<_ImportView> createState() => _ImportViewState();
}

class _ImportViewState extends State<_ImportView> {
  final _link = TextEditingController();
  final _text = TextEditingController();

  @override
  void dispose() {
    _link.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final cubit = context.read<PersonaImportCubit>();
    final l10n = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    if (cubit.needsConsent) {
      final ok = await AppConfirmDialog.show(
        context,
        title: l10n.walkPersonaImportConsentTitle,
        content: l10n.walkPersonaImportConsentBody,
        confirmLabel: l10n.walkPersonaImportStart,
        isDestructive: false,
      );
      if (!ok || cubit.isClosed) return;
      try {
        await cubit.consent();
      } on Object {
        return;
      }
    }
    final input = cubit.state.mode == PersonaImportMode.link
        ? _link.text
        : _text.text;
    await cubit.start(input);
  }

  Future<void> _save() async {
    final cubit = context.read<PersonaImportCubit>();
    final l10n = AppLocalizations.of(context);
    final saved = await cubit.save();
    if (saved == null || !mounted) return;
    final count = saved.added + saved.refreshed;
    AppSnackBar.show(
      context,
      type: AppSnackBarType.success,
      message: l10n.walkPersonaImportSaved(count),
      detail: saved.skipped > 0
          ? l10n.walkPersonaImportSkipped(saved.skipped)
          : null,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<PersonaImportCubit, PersonaImportState>(
      builder: (context, state) => PopScope(
        canPop: state.phase != PersonaImportPhase.review,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) context.read<PersonaImportCubit>().back();
        },
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.walkPersonaImportTitle)),
          body: switch (state.phase) {
            PersonaImportPhase.input => _input(context, state),
            PersonaImportPhase.fetching ||
            PersonaImportPhase.analyzing => _progress(context, state),
            PersonaImportPhase.review ||
            PersonaImportPhase.saving => _review(context, state),
          },
        ),
      ),
    );
  }

  Widget _input(BuildContext context, PersonaImportState state) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PersonaImportCubit>();
    final link = state.mode == PersonaImportMode.link;
    final controller = link ? _link : _text;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      children: [
        if (!state.ready)
          AppBanner(
            tone: AppBannerTone.warning,
            message: l10n.walkPersonaImportNotReady,
          ),
        if (!state.learn) AppBanner(message: l10n.walkPersonaImportLearnOff),
        if (state.error case final error?
            when error != PersonaImportError.notReady)
          AppBanner(
            key: const Key('persona-import-error'),
            tone: AppBannerTone.error,
            message: personaImportErrorText(l10n, error),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: SegmentedButton<PersonaImportMode>(
            key: const Key('persona-import-mode'),
            segments: [
              ButtonSegment(
                value: PersonaImportMode.link,
                icon: const Icon(Icons.link),
                label: Text(l10n.walkPersonaImportModeLink),
              ),
              ButtonSegment(
                value: PersonaImportMode.text,
                icon: const Icon(Icons.notes),
                label: Text(l10n.walkPersonaImportModeText),
              ),
            ],
            selected: {state.mode},
            onSelectionChanged: (s) => cubit.setMode(s.first),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            0,
          ),
          child: link
              ? TextField(
                  key: const Key('persona-import-link'),
                  controller: _link,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  textInputAction: TextInputAction.go,
                  onSubmitted: (_) => state.ready ? _start() : null,
                  decoration: InputDecoration(
                    hintText: l10n.walkPersonaImportLinkHint,
                    prefixIcon: const Icon(Icons.link),
                  ),
                )
              : TextField(
                  key: const Key('persona-import-text'),
                  controller: _text,
                  minLines: 6,
                  maxLines: 12,
                  maxLength: maxSourceTotalChars,
                  decoration: InputDecoration(
                    hintText: l10n.walkPersonaImportTextHint,
                  ),
                ),
        ),
        if (link) AppFootnote(l10n.walkPersonaImportLinkNote),
        AppFootnote(l10n.walkPersonaImportSendNote),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) => AppButton.primary(
              key: const Key('persona-import-start'),
              label: l10n.walkPersonaImportStart,
              onPressed: state.ready && controller.text.trim().isNotEmpty
                  ? _start
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _progress(BuildContext context, PersonaImportState state) {
    final l10n = AppLocalizations.of(context);
    final label = state.phase == PersonaImportPhase.fetching
        ? l10n.walkPersonaImportFetching
        : l10n.walkPersonaImportAnalyzing(state.docCount);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppLoading(),
          const SizedBox(height: AppSpacing.md),
          Text(
            label,
            key: const Key('persona-import-progress'),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton.text(
            key: const Key('persona-import-cancel'),
            label: l10n.commonCancel,
            onPressed: context.read<PersonaImportCubit>().cancel,
          ),
        ],
      ),
    );
  }

  Widget _review(BuildContext context, PersonaImportState state) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PersonaImportCubit>();
    if (state.candidates.isEmpty) {
      return AppPlaceholder(
        icon: Icons.search_off,
        message: l10n.walkPersonaImportNone,
        actionLabel: l10n.walkPersonaImportRetry,
        actionKey: const Key('persona-import-retry'),
        onAction: cubit.back,
      );
    }
    final saving = state.phase == PersonaImportPhase.saving;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              AppFootnote(l10n.walkPersonaImportFound(state.docCount)),
              for (final category in PersonaCategory.values)
                if (state.candidates.any((c) => c.category == category)) ...[
                  AppSectionHeader(personaCategoryLabel(l10n, category)),
                  for (var i = 0; i < state.candidates.length; i++)
                    if (state.candidates[i].category == category)
                      _CandidateTile(
                        index: i,
                        state: state,
                        onTap: saving ? null : () => cubit.toggle(i),
                      ),
                ],
            ],
          ),
        ),
        if (state.error case final error?)
          AppBanner(
            tone: AppBannerTone.error,
            message: personaImportErrorText(l10n, error),
          ),
        if (state.overflow > 0)
          AppFootnote(
            l10n.walkPersonaImportNoRoom(state.overflow),
            key: const Key('persona-import-no-room'),
          ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: AppButton.primary(
            key: const Key('persona-import-save'),
            label: l10n.walkPersonaImportSave(state.selected.length),
            isLoading: saving,
            onPressed: state.selected.isEmpty || saving ? null : _save,
          ),
        ),
      ],
    );
  }
}

class _CandidateTile extends StatelessWidget {
  const _CandidateTile({
    required this.index,
    required this.state,
    required this.onTap,
  });

  final int index;
  final PersonaImportState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = state.candidates[index];
    final checked = state.selected.contains(index);
    final sub = [
      if (c.existingId != null) l10n.walkPersonaImportExisting,
      if (c.evidence.isNotEmpty) c.evidence,
    ].join(' · ');
    return AppListTile(
      key: Key('persona-import-candidate-$index'),
      leading: Checkbox(
        value: checked,
        onChanged: onTap == null ? null : (_) => onTap!(),
      ),
      title: Text(c.text),
      subtitle: sub.isEmpty ? null : Text(sub),
      onTap: onTap,
    );
  }
}
