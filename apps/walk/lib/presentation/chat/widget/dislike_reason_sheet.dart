import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/chat/persona/answer_feedback.dart';

/// 싫어요 이유 시트의 결과.
typedef DislikeReasons = ({List<AnswerDislikeReason> reasons, String? note});

/// 싫어요를 누른 뒤 이유를 고르는 시트(설계 §3.2). [보내기]로 닫으면 결과, 그냥 닫으면 null
/// (싫어요는 이미 저장됐다).
Future<DislikeReasons?> showDislikeReasonSheet(
  BuildContext context, {
  List<AnswerDislikeReason> initial = const [],
  String? initialNote,
}) => showAppSheet<DislikeReasons>(
  context: context,
  builder: (_) =>
      _DislikeReasonSheet(initial: initial, initialNote: initialNote),
);

/// 이유 칩 글.
String dislikeReasonLabel(AppLocalizations l10n, AnswerDislikeReason r) =>
    switch (r) {
      AnswerDislikeReason.tooLong => l10n.walkChatDislikeTooLong,
      AnswerDislikeReason.tooShort => l10n.walkChatDislikeTooShort,
      AnswerDislikeReason.wrong => l10n.walkChatDislikeWrong,
      AnswerDislikeReason.notMyTaste => l10n.walkChatDislikeNotMyTaste,
      AnswerDislikeReason.generic => l10n.walkChatDislikeGeneric,
      AnswerDislikeReason.tone => l10n.walkChatDislikeTone,
      AnswerDislikeReason.misreadRecords => l10n.walkChatDislikeMisread,
    };

class _DislikeReasonSheet extends StatefulWidget {
  const _DislikeReasonSheet({required this.initial, this.initialNote});

  final List<AnswerDislikeReason> initial;
  final String? initialNote;

  @override
  State<_DislikeReasonSheet> createState() => _DislikeReasonSheetState();
}

class _DislikeReasonSheetState extends State<_DislikeReasonSheet> {
  late final _picked = {...widget.initial};
  late final _note = TextEditingController(text: widget.initialNote ?? '');

  bool get _canSend =>
      _picked.isNotEmpty || normalizeFeedbackNote(_note.text) != null;

  @override
  void initState() {
    super.initState();
    _note.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSheetScaffold(
      title: l10n.walkChatDislikeTitle,
      bodyPadding: AppSheetScaffold.contentPadding,
      primaryAction: AppButton.primary(
        key: const Key('chat-dislike-send'),
        label: l10n.walkChatDislikeSend,
        onPressed: _canSend
            ? () => Navigator.of(context).pop<DislikeReasons>((
                reasons: [
                  for (final r in AnswerDislikeReason.values)
                    if (_picked.contains(r)) r,
                ],
                note: normalizeFeedbackNote(_note.text),
              ))
            : null,
      ),
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final r in AnswerDislikeReason.values)
              FilterChip(
                key: Key('chat-dislike-${r.name}'),
                label: Text(dislikeReasonLabel(l10n, r)),
                selected: _picked.contains(r),
                onSelected: (on) =>
                    setState(() => on ? _picked.add(r) : _picked.remove(r)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          key: const Key('chat-dislike-note'),
          controller: _note,
          maxLines: 1,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            LengthLimitingTextInputFormatter(maxFeedbackNoteChars),
          ],
          decoration: InputDecoration(hintText: l10n.walkChatDislikeNoteHint),
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }
}
