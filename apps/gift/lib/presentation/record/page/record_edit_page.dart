import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/common/calendar_date.dart';
import '../../../domain/person/entity/import_result.dart';
import '../../../domain/person/entity/person.dart';
import '../../../domain/record/entity/direction.dart';
import '../../../domain/record/entity/gift_record.dart';
import '../../../domain/record/policy/record_validator.dart';
import '../../common/format.dart';
import '../../common/loadable.dart';
import '../../common/widget/form_scaffold.dart';
import '../../common/widget/gift_choice_chips.dart';
import '../../common/widget/gift_text_field.dart';
import '../../common/widget/loadable_view.dart';
import '../cubit/record_edit_cubit.dart';
import '../widget/person_picker_sheet.dart';
import '../widget/record_type_sheet.dart';

/// 기록 적기([recordId] 가 null) · 고치기.
class RecordEditPage extends StatelessWidget {
  const RecordEditPage({
    required this.onDone,
    required this.onImportContacts,
    required this.onCreatePerson,
    this.recordId,
    this.personId,
    super.key,
  });

  final String? recordId;
  final String? personId;

  /// 저장했거나 지웠다.
  final VoidCallback onDone;
  final Future<ImportResult?> Function() onImportContacts;
  final Future<Person?> Function() onCreatePerson;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => RecordEditCubit(
      getIt(),
      getIt(),
      getIt(),
      recordId: recordId,
      personId: personId,
    ),
    child: Builder(
      builder: (context) {
        final initial = context.select((RecordEditCubit c) => c.state.initial);
        return switch (initial) {
          Loaded(:final value) => _RecordForm(
            initial: value,
            onDone: onDone,
            onImportContacts: onImportContacts,
            onCreatePerson: onCreatePerson,
          ),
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
  const _RecordForm({
    required this.initial,
    required this.onDone,
    required this.onImportContacts,
    required this.onCreatePerson,
  });

  final GiftRecord? initial;
  final VoidCallback onDone;
  final Future<ImportResult?> Function() onImportContacts;
  final Future<Person?> Function() onCreatePerson;

  @override
  State<_RecordForm> createState() => _RecordFormState();
}

class _RecordFormState extends State<_RecordForm> {
  static const _quickAmounts = [50000, 100000, 200000, 300000];

  late final _title = TextEditingController(text: widget.initial?.title);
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

  Future<void> _pickPerson() async {
    while (mounted) {
      final pick = await showPersonPicker(context);
      if (!mounted) return;
      switch (pick) {
        case null:
          return;
        case PickedPerson(:final person):
          return _cubit.selectPerson(person);
        case PickNewPerson():
          final person = await widget.onCreatePerson();
          if (!mounted || person == null) return;
          return _cubit.selectPerson(person);
        case PickFromContacts():
          final result = await widget.onImportContacts();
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
    if (!keepAdding) return widget.onDone();
    // 방향 · 유형 · 계기 · 날짜는 다음 사람에게 이어 쓴다.
    _title.clear();
    _amount.clear();
    _memo.clear();
    AppSnackBar.success(
      context,
      message: '$name 님을 적었어요 · 이번에 ${_cubit.state.savedCount}건',
    );
    await _pickPerson();
  }

  Future<void> _delete() async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: '기록을 지울까요?',
      content: '되돌릴 수 없어요.',
      confirmLabel: '지우기',
    );
    if (!confirmed || !mounted) return;
    final result = await _cubit.delete();
    if (!mounted) return;
    switch (result) {
      case Ok():
        widget.onDone();
      case Err(:final failure):
        AppSnackBar.error(context, message: failure.localizedMessage(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RecordEditCubit>().state;
    final isNew = widget.initial == null;
    final isCash = state.type?.isCash ?? false;
    final labelStyle = Theme.of(context).textTheme.labelLarge;
    final title = GiftTextField(
      controller: _title,
      label: isCash ? '이름 (선택)' : '이름',
      hint: isCash ? null : '예: 핸드드립 세트',
      maxLength: RecordLimits.title,
    );
    final amount = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        GiftTextField(
          controller: _amount,
          label: isCash ? '금액' : '금액 (선택)',
          suffixText: '원',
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
                  label: Text('${value ~/ 10000}만'),
                  onPressed: () =>
                      _amount.text = AmountInputFormatter.format(value),
                ),
            ],
          ),
      ],
    );

    return FormScaffold(
      title: isNew ? '기록 적기' : '기록 고치기',
      appBarActions: [
        if (!isNew)
          IconButton(
            tooltip: '지우기',
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline),
          ),
      ],
      actions: [
        AppButton.primary(
          label: '저장',
          isLoading: state.isSaving,
          onPressed: _save,
        ),
        if (isNew)
          AppButton.text(
            label: '저장하고 계속 추가',
            onPressed: state.isSaving ? null : () => _save(keepAdding: true),
          ),
      ],
      children: [
        GiftChoiceChips<Direction>(
          options: [
            for (final d in Direction.values) (value: d, label: d.label),
          ],
          selected: state.direction,
          onSelected: _cubit.selectDirection,
        ),
        AppListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(state.person?.name ?? '사람 고르기'),
          subtitle: isNew ? null : const Text('사람은 바꿀 수 없어요'),
          trailing: isNew ? const Icon(Icons.chevron_right) : null,
          onTap: isNew ? _pickPerson : null,
        ),
        Text('유형', style: labelStyle),
        GiftChoiceChips<String>(
          options: [
            for (final t in state.selectableTypes) (value: t.id, label: t.name),
          ],
          selected: state.typeId,
          onSelected: _cubit.selectType,
          trailing: ActionChip(
            avatar: const Icon(Icons.add),
            label: const Text('새 유형'),
            onPressed: () =>
                showRecordTypeSheet(context, onAdd: _cubit.addType),
          ),
        ),
        // 꼭 적을 칸이 먼저 온다. 유형을 바꿔도 적은 값은 남는다.
        if (isCash) ...[amount, title] else ...[title, amount],
        AppListTile(
          leading: const Icon(Icons.event_outlined),
          title: Text(formatDate(state.occurredOn)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _pickDate(state.occurredOn),
        ),
        GiftTextField(
          controller: _reason,
          label: '계기 (선택)',
          hint: '예: 결혼식, 생일, 집들이',
          maxLength: RecordLimits.reason,
        ),
        GiftTextField(
          controller: _memo,
          label: '메모 (선택)',
          maxLines: 5,
          maxLength: RecordLimits.memo,
        ),
      ],
    );
  }
}
