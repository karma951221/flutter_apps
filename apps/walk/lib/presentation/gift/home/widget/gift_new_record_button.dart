import 'dart:async';

import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../ai_mode/ai_first.dart';
import '../../../ai_mode/cubit/ai_mode_state.dart';
import '../../entry/page/entry_edit_page.dart';

/// 새 기록 ＋ — 키가 있으면 AI 모드를 먼저 열고([openAiFirst]), [직접 쓰기] · 키 없음이면 기록 적기를 연다.
/// 다른 탭의 ＋ 처럼 셸 `Scaffold` 에 둔다 — 스낵바가 뜨면 위로 비킨다.
class GiftNewRecordButton extends StatelessWidget {
  const GiftNewRecordButton({super.key});

  @override
  Widget build(BuildContext context) => FloatingActionButton(
    // 셸의 ＋ 는 탭마다 바뀐다 — 기본 Hero 태그가 겹치지 않게 끈다.
    heroTag: null,
    tooltip: AppLocalizations.of(context).walkGiftNewRecord,
    onPressed: () => unawaited(
      openAiFirst(
        context,
        AiModeEntry.gift,
        () => EntryEditPage.open(context),
      ),
    ),
    child: const Icon(Icons.add),
  );
}
