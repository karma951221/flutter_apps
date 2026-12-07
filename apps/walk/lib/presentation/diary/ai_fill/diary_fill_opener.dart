import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/diary/ai_fill/diary_form_tools.dart';
import '../../ai_fill/ai_fill_opener.dart';
import '../page/entry_editor_page.dart';

/// 일기의 "AI로 채우기" opener — 칩 "일기 쓰기 열기 — 첫 줄", 누르면 새 기록 작성 화면.
/// 일기 잠금이 걸려 있으면 잠금 화면이 먼저다(`pushDiaryRoute`). 올린 안내(스낵바)는 작성 화면이 띄운다.
class DiaryFillOpener extends AiFillOpener<DiaryFillDraft> {
  const DiaryFillOpener();

  /// 칩에 보이는 첫 줄 길이(자).
  static const previewMax = 20;

  @override
  String get formName => DiaryFormTools.toolName;

  @override
  IconData get icon => Icons.edit_note_outlined;

  @override
  IconData get idleIcon => Icons.book_outlined;

  @override
  IconData get savedIcon => Icons.bookmark_added_outlined;

  @override
  String chipLabel(
    BuildContext context,
    DiaryFillDraft draft,
    DateTime now, {
    required bool saved,
  }) {
    final l10n = AppLocalizations.of(context);
    final first = preview(draft.body);
    return saved
        ? l10n.walkChatDiaryFormSaved(first)
        : l10n.walkChatDiaryFormOpen(first);
  }

  /// 글의 첫 줄, [previewMax] 자를 넘으면 자르고 '…'.
  static String preview(String body) {
    final line = body.trim().split('\n').first.trim().characters;
    return line.length > previewMax
        ? '${line.take(previewMax).string}…'
        : line.string;
  }

  @override
  Future<bool> open(BuildContext context, DiaryFillDraft draft) =>
      openEntryEditor(context, fill: draft);
}
