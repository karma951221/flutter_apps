import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/note/entity/note.dart';
import '../../../../domain/gift/note/entity/note_draft.dart';
import '../../../../domain/gift/note/entity/note_kind.dart';
import '../../common/format.dart';
import '../../common/widget/gift_choice_chips.dart';
import '../../common/widget/gift_text_field.dart';
import '../cubit/person_detail_cubit.dart';

/// 아이디어 · 취향 한 줄을 적거나([note] 가 null) 고친다. 실패하면 닫지 않고 까닭을 보인다.
/// [kind] 가 취향이면 종류를 고를 수 있다.
Future<void> showNoteSheet(
  BuildContext context, {
  required PersonDetailCubit cubit,
  required NoteKind kind,
  Note? note,
}) => showAppSheet<void>(
  context: context,
  useRootNavigator: true,
  builder: (_) => _NoteSheet(cubit: cubit, kind: kind, note: note),
);

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({required this.cubit, required this.kind, this.note});

  final PersonDetailCubit cubit;
  final NoteKind kind;
  final Note? note;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final _body = TextEditingController(text: widget.note?.body);
  late NoteKind _kind = widget.kind;
  bool _isBusy = false;
  Failure? _failure;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  /// 끝나면 시트를 닫는다.
  Future<void> _run(Future<Result<Object?>> Function() action) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    final result = await action();
    if (!mounted) return;
    switch (result) {
      case Ok():
        Navigator.of(context).pop();
      case Err(:final failure):
        setState(() {
          _isBusy = false;
          _failure = failure;
        });
    }
  }

  Future<void> _save() => _run(
    () => widget.cubit.saveNote(
      id: widget.note?.id,
      kind: _kind,
      body: _body.text,
    ),
  );

  Future<void> _delete(Note note) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.walkGiftNoteDeleteTitle,
      content: l10n.walkGiftIrreversible,
      confirmLabel: l10n.walkGiftDelete,
    );
    if (!confirmed || !mounted) return;
    await _run(() => widget.cubit.deleteNote(note.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final note = widget.note;
    final isIdea = widget.kind == NoteKind.idea;
    return AppSheetScaffold(
      title: switch ((isIdea, note)) {
        (true, null) => l10n.walkGiftIdeaAdd,
        (true, _) => l10n.walkGiftIdeaEdit,
        (false, null) => l10n.walkGiftTasteAdd,
        (false, _) => l10n.walkGiftTasteEdit,
      },
      titleTrailing: note == null
          ? null
          : IconButton(
              tooltip: l10n.walkGiftDelete,
              onPressed: _isBusy ? null : () => _delete(note),
              icon: const Icon(Icons.delete_outline),
            ),
      bodyPadding: AppSheetScaffold.contentPadding,
      primaryAction: AppButton.primary(
        label: l10n.commonSave,
        isLoading: _isBusy,
        onPressed: _save,
      ),
      children: [
        if (!isIdea) ...[
          GiftChoiceChips<NoteKind>(
            options: [
              for (final kind in PersonDetailState.tasteKinds)
                (value: kind, label: kind.label(l10n)),
            ],
            selected: _kind,
            onSelected: (kind) => setState(() => _kind = kind),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        // 떠 있는 라벨이 위에서 잘리지 않게.
        const SizedBox(height: AppSpacing.xs),
        GiftTextField(
          controller: _body,
          label: l10n.walkGiftNoteBody,
          hint: _kind.hint(l10n),
          autofocus: note == null,
          maxLength: NoteDraft.maxBody,
          textInputAction: TextInputAction.done,
          errorText: _failure?.localizedMessage(context),
          onChanged: (_) {
            if (_failure != null) setState(() => _failure = null);
          },
        ),
      ],
    );
  }
}
