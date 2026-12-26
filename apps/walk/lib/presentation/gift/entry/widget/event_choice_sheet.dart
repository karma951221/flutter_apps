import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/common/calendar_date.dart';
import '../../../../domain/gift/ledger/entity/event_choice.dart';
import '../../../../domain/gift/ledger/entity/event_type.dart';
import '../../../../domain/gift/ledger/entity/gift_event.dart';
import '../../../../domain/gift/ledger/policy/ledger_validator.dart';
import '../../common/event_label.dart';
import '../../common/format.dart';
import '../../common/pick_date.dart';
import '../../common/widget/gift_text_field.dart';
import '../cubit/entry_edit_cubit.dart';

/// 기준 날짜를 바꾸거나, 같은 유형의 행사를 고르거나, 새 행사로 정한다. 그냥 닫으면 null.
///
/// 있는 행사의 이름 · 날짜는 여기서 고치지 않는다 — 다른 기록까지 함께 바뀐다.
Future<EventChoice?> showEventChoiceSheet(
  BuildContext context, {
  required EntryEditState state,
  required EventType type,
}) => showAppSheet<EventChoice>(
  context: context,
  useRootNavigator: true,
  builder: (_) => _EventChoiceSheet(state: state, type: type),
);

class _EventChoiceSheet extends StatelessWidget {
  const _EventChoiceSheet({required this.state, required this.type});

  final EntryEditState state;
  final EventType type;

  String _label(AppLocalizations l10n, GiftEvent event) =>
      eventLabel(l10n, event, type, state.ownerNameOf(event));

  Future<void> _changeDate(BuildContext context) async {
    final date = await pickCalendarDate(context, state.baseDate);
    if (date != null && context.mounted) {
      Navigator.of(context).pop(EventChoice.auto(date));
    }
  }

  Future<void> _makeNew(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final choice = await showAppSheet<EventChoice>(
      context: context,
      useRootNavigator: true,
      builder: (_) => _NewEventSheet(
        date: state.baseDate,
        title: switch (state.event) {
          NewEvent(:final title) => title,
          _ => null,
        },
        defaultTitle: (date) => _label(l10n, state.previewEvent(date)),
      ),
    );
    if (choice != null && context.mounted) Navigator.of(context).pop(choice);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selectedId = state.savedEvent?.id;
    final events = [
      for (final e in state.ledger.valueOrNull?.events ?? const <GiftEvent>[])
        if (e.typeId == type.id) e,
    ];
    return AppSheetScaffold.draggable(
      title: l10n.walkGiveEventSheetTitle,
      children: [
        AppListTile(
          leading: const Icon(Icons.event_outlined),
          title: Text(l10n.walkGiveBaseDate(formatDate(l10n, state.baseDate))),
          subtitle: Text(l10n.walkGiveBaseDateHint),
          onTap: () => _changeDate(context),
        ),
        AppListTile(
          leading: const Icon(Icons.add),
          title: Text(l10n.walkGiveNewEvent),
          subtitle: Text(l10n.walkGiveNewEventHint),
          onTap: () => _makeNew(context),
        ),
        if (events.isNotEmpty)
          AppSectionHeader(l10n.walkGiveTypeEvents(type.label(l10n))),
        for (final event in events)
          AppSelectTile(
            title: Text(_label(l10n, event)),
            subtitle: Text(formatDate(l10n, event.occurredOn)),
            selected: event.id == selectedId,
            onTap: () =>
                Navigator.of(context).pop(EventChoice.existing(event.id)),
          ),
      ],
    );
  }
}

/// 새 행사의 이름과 날짜. 저장은 기록과 함께 한다.
class _NewEventSheet extends StatefulWidget {
  const _NewEventSheet({
    required this.date,
    required this.title,
    required this.defaultTitle,
  });

  final CalendarDate date;

  /// 이미 적어 둔 이름.
  final String? title;
  final String Function(CalendarDate date) defaultTitle;

  @override
  State<_NewEventSheet> createState() => _NewEventSheetState();
}

class _NewEventSheetState extends State<_NewEventSheet> {
  late CalendarDate _date = widget.date;
  late final _title = TextEditingController(
    text: widget.title ?? widget.defaultTitle(_date),
  );
  Failure? _failure;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await pickCalendarDate(context, _date);
    if (date == null || !mounted) return;
    // 명절 이름에는 달이 들어 있다. 손대지 않은 이름만 새 날짜로 다시 만든다.
    if (_title.text == widget.defaultTitle(_date)) {
      _title.text = widget.defaultTitle(date);
    }
    setState(() => _date = date);
  }

  void _submit() {
    final title = _title.text.trim();
    if (validateEventTitle(title) case final failure?) {
      return setState(() => _failure = failure);
    }
    Navigator.of(context).pop(EventChoice.create(date: _date, title: title));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSheetScaffold(
      title: l10n.walkGiveNewEvent,
      primaryAction: AppButton.primary(
        label: l10n.walkGiftCreate,
        onPressed: _submit,
      ),
      children: [
        Padding(
          // 위 여백이 없으면 테두리에 걸친 라벨이 스크롤 영역에 잘린다.
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: GiftTextField(
            controller: _title,
            label: l10n.walkGiveEventTitle,
            maxLength: EntryLimits.eventTitle,
            textInputAction: TextInputAction.done,
            errorText: _failure?.localizedMessage(context),
            onChanged: (_) {
              if (_failure != null) setState(() => _failure = null);
            },
          ),
        ),
        AppListTile(
          leading: const Icon(Icons.event_outlined),
          title: Text(formatDate(l10n, _date)),
          trailing: const Icon(Icons.chevron_right),
          onTap: _pickDate,
        ),
      ],
    );
  }
}
