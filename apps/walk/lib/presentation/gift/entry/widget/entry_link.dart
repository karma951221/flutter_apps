import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/ledger/entity/gift_entry.dart';
import '../../common/format.dart';
import '../page/entry_edit_page.dart';

/// 한 건의 물건과 금액. 누르면 고치기.
///
/// 긴 물건 이름은 줄이지만 금액은 자르거나 두 줄로 가르지 않는다.
class EntryLink extends StatelessWidget {
  const EntryLink({required this.entry, this.alignEnd = false, super.key});

  final GiftEntry entry;

  /// 오른쪽에 붙이고 내용만큼만 차지한다. 아니면 칸을 채운다.
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return InkWell(
      borderRadius: AppRadius.smAll,
      onTap: () => unawaited(EntryEditPage.open(context, entryId: entry.id)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
        child: Align(
          alignment: alignEnd
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          widthFactor: alignEnd ? 1 : null,
          // 최소 높이는 Align 이 채우고, 목록 안에서는 내용만큼 커진다.
          heightFactor: 1,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: alignEnd
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              if (entry.item case final item?)
                Text(item, maxLines: 2, overflow: TextOverflow.ellipsis),
              if (entry.amount case final amount?)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(formatWon(l10n, amount)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
