import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/note/entity/note.dart';
import '../../../../domain/gift/note/entity/note_kind.dart';
import '../../../../domain/gift/person/entity/person.dart';
import '../../../../domain/gift/person/policy/phone_number.dart';
import '../../common/format.dart';
import '../../common/loadable.dart';
import '../../common/widget/list_loading.dart';
import '../../common/widget/loadable_view.dart';
import '../../record/page/record_edit_page.dart';
import '../../record/widget/record_tile.dart';
import '../cubit/person_detail_cubit.dart';
import '../widget/note_sheet.dart';
import 'person_edit_page.dart';

enum _Menu { edit, delete }

class PersonDetailPage extends StatelessWidget {
  const PersonDetailPage({required this.personId, super.key});

  static Future<void> open(BuildContext context, String personId) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => PersonDetailPage(personId: personId)),
      );

  final String personId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => PersonDetailCubit(getIt(), getIt(), getIt(), personId),
    child: Builder(
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        final cubit = context.read<PersonDetailCubit>();
        final state = context.watch<PersonDetailCubit>().state;
        final person = state.person.valueOrNull;
        return Scaffold(
          appBar: AppBar(
            actions: [
              if (person != null)
                AppOverflowMenu<_Menu>(
                  items: [
                    AppOverflowMenuItem(
                      value: _Menu.edit,
                      label: l10n.walkGiftEdit,
                    ),
                    AppOverflowMenuItem(
                      value: _Menu.delete,
                      label: l10n.walkGiftDelete,
                      isDestructive: true,
                    ),
                  ],
                  onSelected: (menu) => switch (menu) {
                    _Menu.edit => unawaited(
                      PersonEditPage.open(context, personId: personId),
                    ),
                    _Menu.delete => unawaited(_delete(context, person)),
                  },
                ),
            ],
          ),
          floatingActionButton: person == null
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => unawaited(
                    RecordEditPage.open(context, personId: personId),
                  ),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.walkGiftNewRecord),
                ),
          body: LoadableView(
            value: state.person,
            onRetry: cubit.retry,
            builder: (context, person) => person == null
                ? Center(
                    child: AppPlaceholder(
                      icon: Icons.person_off_outlined,
                      message: l10n.walkGiftPersonGone,
                    ),
                  )
                : _Detail(person: person, state: state),
          ),
        );
      },
    ),
  );

  Future<void> _delete(BuildContext context, Person person) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PersonDetailCubit>();
    final counted = await cubit.recordCount();
    if (!context.mounted) return;
    if (counted case Err(:final failure)) {
      AppSnackBar.error(context, message: failure.localizedMessage(context));
      return;
    }
    final count = (counted as Ok<int>).value;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.walkGiftPersonDeleteTitle(person.name),
      content: count == 0
          ? l10n.walkGiftIrreversible
          : l10n.walkGiftPersonDeleteBody(count),
      confirmLabel: l10n.walkGiftDelete,
    );
    if (!confirmed) return;
    final result = await cubit.delete();
    if (!context.mounted) return;
    switch (result) {
      case Ok():
        Navigator.of(context).pop();
      case Err(:final failure):
        AppSnackBar.error(context, message: failure.localizedMessage(context));
    }
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.person, required this.state});

  final Person person;
  final PersonDetailState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      // 마지막 줄이 떠 있는 버튼에 가리지 않게.
      padding: const EdgeInsets.only(bottom: AppSpacing.xl * 3),
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              AppAvatar(nickname: person.name),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(person.name, style: theme.textTheme.headlineSmall),
                    Text(
                      [
                        person.relation.label(l10n),
                        if (person.phone case final phone?) formatPhone(phone),
                      ].join(' · '),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (person.memo case final memo?) AppFootnote(memo),
        AppSectionHeader(
          l10n.walkGiftIdeas,
          trailing: _AddButton(
            tooltip: l10n.walkGiftIdeaAdd,
            onPressed: () => _openNote(context, NoteKind.idea),
          ),
        ),
        ..._section(
          context,
          state.notes,
          select: PersonDetailState.ideasOf,
          empty: l10n.walkGiftIdeasEmpty,
          row: (note) => AppListTile(
            title: Text(note.body),
            trailing: AppButton.text(
              label: l10n.walkGiftIdeaGave,
              compact: true,
              onPressed: () =>
                  unawaited(RecordEditPage.open(context, ideaId: note.id)),
            ),
            onTap: () => _openNote(context, note.kind, note),
          ),
        ),
        AppSectionHeader(
          l10n.walkGiftTastes,
          trailing: _AddButton(
            tooltip: l10n.walkGiftTasteAdd,
            onPressed: () => _openNote(context, NoteKind.like),
          ),
        ),
        ..._section(
          context,
          state.notes,
          select: PersonDetailState.tastesOf,
          empty: l10n.walkGiftTastesEmpty,
          row: (note) => AppListTile(
            title: Text(note.body),
            subtitle: Text(note.kind.label(l10n)),
            onTap: () => _openNote(context, note.kind, note),
          ),
        ),
        AppSectionHeader(l10n.walkGiftPersonRecords),
        ..._section(
          context,
          state.records,
          select: (entries) => entries,
          empty: l10n.walkGiftPersonRecordsEmpty,
          row: (entry) => RecordTile(
            entry: entry,
            showPerson: false,
            onTap: () => unawaited(
              RecordEditPage.open(context, recordId: entry.record.id),
            ),
          ),
        ),
      ],
    );
  }

  void _openNote(BuildContext context, NoteKind kind, [Note? note]) =>
      unawaited(
        showNoteSheet(
          context,
          cubit: context.read<PersonDetailCubit>(),
          kind: kind,
          note: note,
        ),
      );

  /// 묶음 하나의 행들. 읽는 중 · 실패 · 비었음은 한 줄로 알린다.
  List<Widget> _section<T>(
    BuildContext context,
    Loadable<List<T>> value, {
    required List<T> Function(List<T> all) select,
    required String empty,
    required Widget Function(T item) row,
  }) {
    switch (value) {
      case Loading():
        return const [ListLoading()];
      case LoadFailed(:final failure):
        return [AppFootnote(failure.localizedMessage(context))];
      case Loaded(value: final all):
        final items = select(all);
        return items.isEmpty
            ? [AppFootnote(empty)]
            : [for (final item in items) row(item)];
    }
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: const Icon(Icons.add),
  );
}
