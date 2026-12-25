import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/common/calendar_date.dart';
import '../../../../domain/gift/record/entity/direction.dart';
import '../../../../domain/gift/record/entity/gift_record.dart';
import '../../../../domain/gift/record/policy/record_validator.dart';
import '../../common/format.dart';
import '../../common/loadable.dart';
import '../../common/widget/form_scaffold.dart';
import '../../common/widget/gift_choice_chips.dart';
import '../../common/widget/gift_text_field.dart';
import '../../common/widget/loadable_view.dart';
import '../../person/page/contact_import_page.dart';
import '../../person/page/person_edit_page.dart';
import '../cubit/record_edit_cubit.dart';
import '../widget/person_picker_sheet.dart';
import '../widget/record_type_sheet.dart';

/// 기록 적기([recordId] 가 null) · 고치기.
class RecordEditPage extends StatelessWidget {
  const RecordEditPage({this.recordId, this.personId, this.ideaId, super.key});

  static Future<void> open(
    BuildContext context, {
    String? recordId,
    String? personId,
    String? ideaId,
  }) => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => RecordEditPage(
        recordId: recordId,
        personId: personId,
        ideaId: ideaId,
      ),
    ),
  );

  final String? recordId;
  final String? personId;

  /// "선물했어요" — 저장하면 이 아이디어가 기록이 된다.
  final String? ideaId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => RecordEditCubit(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      recordId: recordId,
      personId: personId,
      ideaId: ideaId,
    ),
    child: Builder(
      builder: (context) {
        final initial = context.select((RecordEditCubit c) => c.state.initial);
        return switch (initial) {
          Loaded(:final value) => _RecordForm(initial: value),
          // 폼은 제 Scaffold 를 갖는다. 그 전에도 뒤로 갈 수 있어야 한다.
          _ => Scaffold(
            appBar: AppBar(),
            body: LoadableView(
              value: initial,
              onRetry: context.read<RecordEditCubit>().load,
              builder: (_, _) => const SizedBox.shrink(),
            ),
          ),
        };
      },
    ),
  );
}

class _RecordForm extends StatefulWidget {
  const _RecordForm({required this.initial});

  final GiftRecord? initial;

  @override
  State<_RecordForm> createState() => _RecordFormState();
}

class _RecordFormState extends State<_RecordForm> {
  static const _quickAmounts = [50000, 100000, 200000, 300000];

  late final _title = TextEditingController(
    text: widget.initial?.title ?? _cubit.state.idea?.body,
  );
  late final _amount = TextEditingController(
    text: AmountInputFormatter.format(widget.initial?.amount),
  );
  late final _reason = TextEditingController(text: widget.initial?.reason);
  late final _memo = TextEditingController(text: widget.initial?.memo);

  RecordEditCubit get _cubit => context.read<RecordEditCubit>();

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _reason.dispose();
    _memo.dispose();
    super.dispose();
  }

  Future<void> _pickPerson({String? notice}) async {
    while (mounted) {
      final pick = await showPersonPicker(context, notice: notice);
      if (!mounted) return;
      switch (pick) {
        case null:
          return;
        case PickedPerson(:final person):
          return _cubit.selectPerson(person);
        case PickNewPerson():
          final person = await PersonEditPage.open(context);
          if (!mounted || person == null) return;
          return _cubit.selectPerson(person);
        case PickFromContacts():
          final result = await ContactImportPage.open(context);
          if (!mounted || result == null) return;
          if (result.people case [final person]) {
            return _cubit.selectPerson(person);
          }
        // 여럿을 가져왔으면 그중에서 고르도록 목록을 다시 연다.
      }
    }
  }

  Future<void> _pickDate(CalendarDate current) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current.toLocalDateTime(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
      // 테마의 TextButton 은 폭을 꽉 채워 취소 · 확인이 세로로 쌓인다.
      builder: (context, child) =>
          TextButtonTheme(data: const TextButtonThemeData(), child: child!),
    );
    if (picked != null && mounted) {
      _cubit.selectDate(CalendarDate.fromDateTime(picked));
    }
  }

  Future<void> _save({bool keepAdding = false}) async {
    final name = _cubit.state.person?.name;
    final result = await _cubit.save(
      title: _title.text,
      amount: AmountInputFormatter.parse(_amount.text),
      reason: _reason.text,
      memo: _memo.text,
      keepAdding: keepAdding,
    );
    if (!mounted || result == null) return;
    if (result case Err(:final failure)) {
      AppSnackBar.error(context, message: failure.localizedMessage(context));
      return;
    }
    if (!keepAdding) return Navigator.of(context).pop();
    // 방향 · 유형 · 계기 · 날짜는 다음 사람에게 이어 쓴다.
    _title.clear();
    _amount.clear();
    _memo.clear();
    await _pickPerson(
      notice: AppLocalizations.of(
        context,
      ).walkGiftSavedNotice(name!, _cubit.state.savedCount),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<RecordEditCubit>().state;
    final isNew = widget.initial == null;
    final canPickPerson = isNew && state.idea == null;
    final isCash = state.type?.isCash ?? false;
    final labelStyle = Theme.of(context).textTheme.labelLarge;
    final title = GiftTextField(
      controller: _title,
      label: isCash ? l10n.walkGiftNameOptional : l10n.walkGiftName,
      hint: isCash ? null : l10n.walkGiftTitleHint,
      maxLength: RecordLimits.title,
    );
    final amount = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        GiftTextField(
          controller: _amount,
          label: isCash ? l10n.walkGiftAmount : l10n.walkGiftAmountOptional,
          suffixText: l10n.walkGiftWonUnit,
          keyboardType: TextInputType.number,
          inputFormatters: const [
            AmountInputFormatter(maxDigits: RecordLimits.amountDigits),
          ],
        ),
        if (isCash)
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final value in _quickAmounts)
                ActionChip(
                  label: Text(
                    l10n.walkGiftQuickAmount(
                      value ~/ 10000,
                      formatNumber(value),
                    ),
                  ),
                  onPressed: () =>
                      _amount.text = AmountInputFormatter.format(value),
                ),
            ],
          ),
      ],
    );

    return FormScaffold(
      title: isNew ? l10n.walkGiftNewRecord : l10n.walkGiftEditRecord,
      onSave: _save,
      isSaving: state.isSaving,
      menu: isNew
          ? null
          : AppOverflowMenu<VoidCallback>(
              items: [
                AppOverflowMenuItem(
                  value: _delete,
                  label: l10n.walkGiftDelete,
                  isDestructive: true,
                ),
              ],
              onSelected: (action) => action(),
            ),
      footer: canPickPerson
          ? AppButton.secondary(
              label: l10n.walkGiftSaveAndAdd,
              onPressed: state.isSaving ? null : () => _save(keepAdding: true),
            )
          : null,
      children: [
        GiftChoiceChips<Direction>(
          options: [
            for (final d in Direction.values) (value: d, label: d.label(l10n)),
          ],
          selected: state.direction,
          onSelected: _cubit.selectDirection,
        ),
        AppListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(state.person?.name ?? l10n.walkGiftPickPerson),
          subtitle: canPickPerson ? null : Text(l10n.walkGiftPersonFixed),
          trailing: canPickPerson ? const Icon(Icons.chevron_right) : null,
          onTap: canPickPerson ? _pickPerson : null,
        ),
        Text(l10n.walkGiftType, style: labelStyle),
        GiftChoiceChips<String>(
          options: [
            for (final t in state.selectableTypes)
              (value: t.id, label: t.label(l10n)),
          ],
          selected: state.typeId,
          onSelected: _cubit.selectType,
          trailing: ActionChip(
            avatar: const Icon(Icons.add),
            label: Text(l10n.walkGiftNewType),
            onPressed: () =>
                showRecordTypeSheet(context, onAdd: _cubit.addType),
          ),
        ),
        // 꼭 적을 칸이 먼저 온다. 유형을 바꿔도 적은 값은 남는다.
        if (isCash) ...[amount, title] else ...[title, amount],
        AppListTile(
          leading: const Icon(Icons.event_outlined),
          title: Text(formatDate(l10n, state.occurredOn)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _pickDate(state.occurredOn),
        ),
        GiftTextField(
          controller: _reason,
          label: l10n.walkGiftReason,
          hint: l10n.walkGiftReasonHint,
          maxLength: RecordLimits.reason,
        ),
        GiftTextField(
          controller: _memo,
          label: l10n.walkGiftMemo,
          maxLines: 5,
          maxLength: RecordLimits.memo,
        ),
      ],
    );
  }
}
