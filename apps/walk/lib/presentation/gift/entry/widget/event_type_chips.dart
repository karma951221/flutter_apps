import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/ledger/entity/event_type.dart';
import '../../common/event_label.dart';
import '../../common/widget/gift_choice_chips.dart';
import 'event_type_sheet.dart';

/// 유형을 하나 고르는 칩. 끝의 [새 유형]으로 그 자리에서 만들 수 있다.
class EventTypeChips extends StatelessWidget {
  const EventTypeChips({
    required this.types,
    required this.selected,
    required this.onSelected,
    required this.onAdd,
    super.key,
  });

  final List<EventType> types;
  final String selected;
  final ValueChanged<String> onSelected;

  /// 새 유형을 만들어 고른다. `shownNames` 는 기본 유형의 지금 언어 이름.
  final Future<Result<EventType>> Function(
    String name, {
    required List<String> shownNames,
  })
  onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GiftChoiceChips<String>(
      options: [for (final t in types) (value: t.id, label: t.label(l10n))],
      selected: selected,
      onSelected: onSelected,
      trailing: ActionChip(
        avatar: const Icon(Icons.add),
        label: Text(l10n.walkGiftNewType),
        onPressed: () => showEventTypeSheet(
          context,
          onSubmit: (name) =>
              onAdd(name, shownNames: shownBuiltinTypeNames(l10n)),
        ),
      ),
    );
  }
}
