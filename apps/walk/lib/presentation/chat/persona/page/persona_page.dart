import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/chat/persona/persona_learner.dart';
import '../../../../domain/chat/persona/persona_repository.dart';
import '../../../../domain/chat/persona/persona_settings.dart';
import '../../../../domain/chat/persona/persona_trait.dart';
import '../cubit/persona_cubit.dart';
import '../cubit/persona_state.dart';
import '../../../diary/page/diary_route.dart';
import 'persona_import_page.dart';

/// 분류 이름.
String personaCategoryLabel(AppLocalizations l10n, PersonaCategory c) =>
    switch (c) {
      PersonaCategory.style => l10n.walkPersonaCategoryStyle,
      PersonaCategory.taste => l10n.walkPersonaCategoryTaste,
      PersonaCategory.decision => l10n.walkPersonaCategoryDecision,
      PersonaCategory.avoid => l10n.walkPersonaCategoryAvoid,
    };

/// "AI가 아는 나"(설계 2026-12-19 §3.3). 잠금 아래 화면이다(`pushDiaryRoute` 로 연다).
class PersonaPage extends StatelessWidget {
  const PersonaPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => PersonaCubit(
      getIt<PersonaRepository>(),
      getIt<PersonaSettings>(),
      getIt<PersonaLearner>(),
      getIt<Clock>(),
    )..load(),
    child: const _PersonaView(),
  );
}

class _PersonaView extends StatelessWidget {
  const _PersonaView();

  Future<void> _setLearn(BuildContext context, bool value) async {
    final l10n = AppLocalizations.of(context);
    try {
      await context.read<PersonaCubit>().setLearn(value);
    } on Object {
      if (!context.mounted) return;
      AppSnackBar.error(context, message: l10n.walkPersonaSaveFailed);
    }
  }

  Future<void> _delete(BuildContext context, PersonaTrait trait) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PersonaCubit>();
    try {
      await cubit.delete(trait);
    } on Object {
      if (!context.mounted) return;
      AppSnackBar.error(context, message: l10n.walkPersonaSaveFailed);
      return;
    }
    if (!context.mounted) return;
    AppSnackBar.info(
      context,
      message: l10n.walkPersonaDeleted,
      actionLabel: l10n.walkPersonaUndo,
      onAction: () => unawaited(cubit.undoDelete(trait).catchError((_) {})),
    );
  }

  Future<void> _deleteAll(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PersonaCubit>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.walkPersonaDeleteAllTitle,
      content: l10n.walkPersonaDeleteAllBody,
      confirmLabel: l10n.commonDelete,
    );
    if (!confirmed || cubit.isClosed) return;
    try {
      await cubit.deleteAll();
    } on Object {
      if (!context.mounted) return;
      AppSnackBar.error(context, message: l10n.walkPersonaSaveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final day = DateFormat.MMMd(locale);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.walkPersonaTitle)),
      body: BlocBuilder<PersonaCubit, PersonaState>(
        builder: (context, state) {
          final groups = {
            for (final c in PersonaCategory.values)
              c: [
                for (final t in state.traits)
                  if (t.category == c) t,
              ],
          };
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSwitchTile(
                key: const Key('persona-learn'),
                leading: const Icon(Icons.auto_awesome_outlined),
                title: Text(l10n.walkPersonaLearn),
                value: state.learn,
                onChanged: (v) => _setLearn(context, v),
              ),
              AppFootnote(l10n.walkPersonaLearnNote),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: AppButton.secondary(
                  key: const Key('persona-import-open'),
                  label: l10n.walkPersonaImportOpen,
                  onPressed: () => pushDiaryRoute<void>(
                    context,
                    page: (_) => const PersonaImportPage(),
                  ),
                ),
              ),
              Expanded(
                child: state.loading
                    ? const AppLoading(delayed: true)
                    : state.traits.isEmpty
                    ? AppPlaceholder(
                        icon: Icons.face_outlined,
                        message: l10n.walkPersonaEmpty,
                      )
                    : ListView(
                        children: [
                          for (final MapEntry(key: category, value: traits)
                              in groups.entries)
                            if (traits.isNotEmpty) ...[
                              AppSectionHeader(
                                personaCategoryLabel(l10n, category),
                              ),
                              for (final t in traits)
                                _TraitTile(
                                  trait: t,
                                  now: state.now,
                                  day: day,
                                  onDelete: () => _delete(context, t),
                                ),
                            ],
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: AppButton.text(
                              key: const Key('persona-delete-all'),
                              label: l10n.walkPersonaDeleteAll,
                              onPressed: () => _deleteAll(context),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TraitTile extends StatelessWidget {
  const _TraitTile({
    required this.trait,
    required this.now,
    required this.day,
    required this.onDelete,
  });

  final PersonaTrait trait;
  final DateTime now;
  final DateFormat day;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final confirmed = trait.effectiveStrength(now) >= personaPromptThreshold;
    final line = l10n.walkPersonaTraitLine(
      trait.evidenceCount,
      day.format(trait.lastSeenAt),
    );
    return AppListTile(
      key: Key('persona-trait-${trait.id}'),
      title: Text(trait.text),
      subtitle: Text(confirmed ? line : '${l10n.walkPersonaPending} · $line'),
      trailing: IconButton(
        key: Key('persona-delete-${trait.id}'),
        tooltip: l10n.commonDelete,
        icon: const Icon(Icons.close),
        onPressed: onDelete,
      ),
    );
  }
}
