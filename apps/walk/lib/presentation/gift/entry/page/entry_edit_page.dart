import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/ledger/entity/event_type.dart';
import '../../../../domain/gift/ledger/entity/gift_entry.dart';
import '../../../../domain/gift/ledger/policy/ledger_validator.dart';
import '../../../../domain/gift/record/entity/direction.dart';
import '../../common/event_label.dart';
import '../../common/format.dart';
import '../../common/loadable.dart';
import '../../common/widget/form_scaffold.dart';
import '../../common/widget/gift_choice_chips.dart';
import '../../common/widget/gift_text_field.dart';
import '../../common/widget/loadable_view.dart';
import '../../person/widget/person_ref_picker.dart';
import '../cubit/entry_edit_cubit.dart';
import '../widget/counterpart_banner.dart';
import '../widget/event_choice_sheet.dart';
import '../widget/event_type_sheet.dart';

/// 기록 적기([entryId] 가 null) · 고치기.
class EntryEditPage extends StatelessWidget {
  const EntryEditPage({this.entryId, this.personId, this.eventId, super.key});

  static Future<void> open(
    BuildContext context, {
    String? entryId,
    String? personId,
    String? eventId,
  }) => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) =>
          EntryEditPage(entryId: entryId, personId: personId, eventId: eventId),
    ),
  );

  final String? entryId;

  /// 미리 고른 사람.
  final String? personId;

  /// 행사 상세의 [사람 추가]. 유형과 행사를 바꾸지 않고, 이어서 적을 수 있다.
  final String? eventId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => EntryEditCubit(
      getIt(),
      getIt(),
      getIt(),
      entryId: entryId,
      personId: personId,
      eventId: eventId,
    ),
    child: Builder(
      builder: (context) {
        final ledger = context.select((EntryEditCubit c) => c.state.ledger);
        return switch (ledger) {
          Loaded() => const _EntryForm(),
          // 폼은 제 Scaffold 를 갖는다. 그 전에도 뒤로 갈 수 있어야 한다.
          _ => Scaffold(
            appBar: AppBar(),
            body: LoadableView(
              value: ledger,
              onRetry: context.read<EntryEditCubit>().load,
              builder: (_, _) => const SizedBox.shrink(),
            ),
          ),
        };
      },
    ),
  );
}

class _EntryForm extends StatefulWidget {
  const _EntryForm();

  @override
  State<_EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<_EntryForm> {
  static const _quickAmounts = [50000, 100000, 200000, 300000];

  late final GiftEntry? _original = _cubit.state.original;
  late final _amount = TextEditingController(
    text: AmountInputFormatter.format(_original?.amount),
  );
  late final _item = TextEditingController(text: _original?.item);
  late final _memo = TextEditingController(text: _original?.memo);
  late final _texts = Listenable.merge([_amount, _item, _memo]);

  EntryEditCubit get _cubit => context.read<EntryEditCubit>();

  bool get _hasChanges =>
      _cubit.hasChanges ||
      AmountInputFormatter.parse(_amount.text) != _original?.amount ||
      _item.text != (_original?.item ?? '') ||
      _memo.text != (_original?.memo ?? '');

  @override
  void dispose() {
    _amount.dispose();
    _item.dispose();
    _memo.dispose();
    super.dispose();
  }

  Future<void> _pickPerson({String? notice}) async {
    final person = await showPersonRefPicker(context, notice: notice);
    if (person != null && mounted) _cubit.selectPerson(person);
  }

  Future<void> _pickEvent(EventType type) async {
    final choice = await showEventChoiceSheet(
      context,
      state: _cubit.state,
      type: type,
    );
    if (choice != null && mounted) _cubit.selectEvent(choice);
  }

  Future<void> _save({bool keepAdding = false}) async {
    final name = _cubit.state.personName;
    final result = await _cubit.save(
      amount: AmountInputFormatter.parse(_amount.text),
      item: _item.text,
      memo: _memo.text,
      keepAdding: keepAdding,
    );
    if (!mounted || result == null) return;
    if (result case Err(:final failure)) {
      AppSnackBar.error(context, message: failure.localizedMessage(context));
      return;
    }
    if (!keepAdding) return Navigator.of(context).pop();
    _amount.clear();
    _item.clear();
    _memo.clear();
    await _pickPerson(
      notice: AppLocalizations.of(
        context,
      ).walkGiveSavedNotice(name!, _cubit.state.savedPersonIds.length),
    );
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.walkGiftRecordDeleteTitle,
      content: l10n.walkGiftIrreversible,
      confirmLabel: l10n.walkGiftDelete,
    );
    if (!confirmed || !mounted) return;
    final result = await _cubit.delete();
    if (!mounted) return;
    switch (result) {
      case Ok():
        Navigator.of(context).pop();
      case Err(:final failure):
        AppSnackBar.error(context, message: failure.localizedMessage(context));
    }
  }

  Future<void> _confirmDiscard() async {
    // 저장이 끝나면 스스로 닫힌다.
    if (_cubit.state.isSaving) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.walkGiveDiscardTitle,
      content: l10n.walkGiveDiscardBody,
      confirmLabel: l10n.walkGiveDiscard,
    );
    if (confirmed && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<EntryEditCubit>().state;
    return ListenableBuilder(
      listenable: _texts,
      builder: (context, child) => PopScope(
        canPop: !state.isSaving && !_hasChanges,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _confirmDiscard();
        },
        child: child!,
      ),
      child: FormScaffold(
        title: _original == null
            ? l10n.walkGiftNewRecord
            : l10n.walkGiftEditRecord,
        onSave: _save,
        isSaving: state.isSaving,
        menu: _original == null
            ? null
            : AppOverflowMenu<VoidCallback>(
                enabled: !state.isSaving,
                items: [
                  AppOverflowMenuItem(
                    value: _delete,
                    label: l10n.walkGiftDelete,
                    isDestructive: true,
                  ),
                ],
                onSelected: (action) => action(),
              ),
        footer: state.isEventFixed
            ? AppButton.secondary(
                label: l10n.walkGiftSaveAndAdd,
                onPressed: state.isSaving
                    ? null
                    : () => _save(keepAdding: true),
              )
            : null,
        children: _fields(l10n, state),
      ),
    );
  }

  List<Widget> _fields(AppLocalizations l10n, EntryEditState state) => [
    GiftChoiceChips<Direction>(
      options: [
        for (final d in Direction.values) (value: d, label: d.label(l10n)),
      ],
      selected: state.direction,
      onSelected: _cubit.selectDirection,
    ),
    AppListTile(
      leading: const Icon(Icons.person_outline),
      title: Text(state.personName ?? l10n.walkGiftPickPerson),
      trailing: const Icon(Icons.chevron_right),
      onTap: _pickPerson,
    ),
    if (!state.isEventFixed) ...[
      Text(l10n.walkGiftType, style: Theme.of(context).textTheme.labelLarge),
      GiftChoiceChips<String>(
        options: [
          for (final t in state.types) (value: t.id, label: t.label(l10n)),
        ],
        selected: state.typeId,
        onSelected: _cubit.selectType,
        trailing: ActionChip(
          avatar: const Icon(Icons.add),
          label: Text(l10n.walkGiftNewType),
          onPressed: () => showEventTypeSheet(
            context,
            onSubmit: (name) =>
                _cubit.addType(name, shownNames: shownBuiltinTypeNames(l10n)),
          ),
        ),
      ),
    ],
    GiftTextField(
      controller: _amount,
      label: l10n.walkGiftAmount,
      suffixText: l10n.walkGiftWonUnit,
      keyboardType: TextInputType.number,
      inputFormatters: const [
        AmountInputFormatter(maxDigits: EntryLimits.amountDigits),
      ],
    ),
    Wrap(
      spacing: AppSpacing.sm,
      children: [
        for (final value in _quickAmounts)
          ActionChip(
            label: Text(
              l10n.walkGiftQuickAmount(value ~/ 10000, formatNumber(value)),
            ),
            onPressed: () => _amount.text = AmountInputFormatter.format(value),
          ),
      ],
    ),
    GiftTextField(
      controller: _item,
      label: l10n.walkGiveItem,
      hint: l10n.walkGiftTitleHint,
      maxLength: EntryLimits.item,
    ),
    // 유형이 지워졌으면 행사도 정할 수 없다. 칩에서 유형부터 다시 고른다.
    if (state.type case final type?) _eventRow(l10n, state, type),
    GiftTextField(
      controller: _memo,
      label: l10n.walkGiftMemo,
      maxLines: 5,
      maxLength: EntryLimits.memo,
    ),
    if ((state.ledger, state.counterpart, state.type) case (
      Loaded(value: final ledger),
      final counterpart?,
      final type?,
    ) when counterpart.recent.isNotEmpty)
      CounterpartBanner(
        ledger: ledger,
        counterpart: counterpart,
        type: type,
        direction: state.direction,
        personName: state.personName!,
      ),
  ];

  Widget _eventRow(
    AppLocalizations l10n,
    EntryEditState state,
    EventType type,
  ) {
    final event = state.shownEvent;
    final canChange = !state.isEventFixed;
    final onTap = canChange ? () => _pickEvent(type) : null;
    if (event == null) {
      return AppListTile(
        leading: const Icon(Icons.event_outlined),
        title: Text(l10n.walkGiveEventGone),
        trailing: canChange ? const Icon(Icons.chevron_right) : null,
        onTap: onTap,
      );
    }
    final date = formatDate(l10n, event.occurredOn);
    return AppListTile(
      leading: const Icon(Icons.event_outlined),
      title: Text(eventLabel(l10n, event, type, state.ownerNameOf(event))),
      subtitle: Text(
        // 유형 칩이 없으니 여기서 유형을 알린다.
        state.isEventFixed
            ? '${type.label(l10n)} · $date'
            : state.savedEvent != null
            ? date
            : l10n.walkGiveNewEventOn(
                event.occurredOn == state.today ? l10n.walkGiveToday : date,
              ),
      ),
      trailing: canChange ? const Icon(Icons.chevron_right) : null,
      onTap: onTap,
    );
  }
}
