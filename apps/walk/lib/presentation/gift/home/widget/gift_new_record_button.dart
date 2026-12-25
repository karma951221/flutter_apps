import 'dart:async';

import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../record/page/record_edit_page.dart';

/// 새 기록 ＋. 다른 탭의 ＋ 처럼 셸 `Scaffold` 에 둔다 — 스낵바가 뜨면 위로 비킨다.
class GiftNewRecordButton extends StatelessWidget {
  const GiftNewRecordButton({super.key});

  @override
  Widget build(BuildContext context) => FloatingActionButton(
    // 셸의 ＋ 는 탭마다 바뀐다 — 기본 Hero 태그가 겹치지 않게 끈다.
    heroTag: null,
    tooltip: AppLocalizations.of(context).walkGiftNewRecord,
    onPressed: () => unawaited(RecordEditPage.open(context)),
    child: const Icon(Icons.add),
  );
}
