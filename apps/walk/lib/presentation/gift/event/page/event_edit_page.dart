import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/ledger/entity/event_type.dart';
import '../../../../domain/gift/ledger/entity/gift_event.dart';
import '../../../../domain/gift/ledger/policy/ledger_validator.dart';
import '../../common/event_label.dart';
import '../../common/format.dart';
import '../../common/loadable.dart';
import '../../common/pick_date.dart';
import '../../common/widget/discard_guard.dart';
import '../../common/widget/form_scaffold.dart';
import '../../common/widget/gift_choice_chips.dart';
import '../../common/widget/gift_text_field.dart';
import '../../common/widget/loadable_view.dart';
import '../../entry/widget/event_type_chips.dart';
import '../../person/widget/person_ref_picker.dart';
import '../cubit/event_edit_cubit.dart';

/// 행사 만들기([eventId] 가 null) · 고치기.
class EventEditPage extends StatelessWidget {
  const EventEditPage({this.eventId, super.key});

  static Future<void> open(BuildContext context, {String? eventId}) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => EventEditPage(eventId: eventId)),
      );

  final String? eventId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => EventEditCubit(getIt(), getIt(), eventId: eventId),
    child: Builder(
      builder: (context) {
        final ledger = context.select((EventEditCubit c) => c.state.ledger);
        return switch (ledger) {
          Loaded() => const _EventForm(),
          // 폼은 제 Scaffold 를 갖는다. 그 전에도 뒤로 갈 수 있어야 한다.
          _ => Scaffold(
            appBar: AppBar(),
            body: LoadableView(
              value: ledger,
              onRetry: context.read<EventEditCubit>().load,
              builder: (_, _) => const SizedBox.shrink(),
            ),
          ),
        };
      },
    ),
  );
}

class _EventForm extends StatefulWidget {
  const _EventForm();

  @override
  State<_EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<_EventForm> {
  /// 새 행사는 이름이 꼭 있어야 하므로 채워 두고, 고칠 때는 비운 이름을 빈칸으로 보인다.
  late final String _openedTitle = switch (_cubit.state.original) {
    null => _autoTitle(_cubit.state),
    final original => original.title ?? '',
  };
  late final _title = TextEditingController(text: _openedTitle);
  Failure? _titleFailure;

  EventEditCubit get _cubit => context.read<EventEditCubit>();

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  String _autoTitle(EventEditState state) {
    final type = state.type;
    return type == null
        ? ''
        : eventLabel(
            AppLocalizations.of(context),
            state.untitled,
            type,
            state.ownerName,
          );
  }

  /// 고른 것을 바꾼다. 손대지 않은 이름은 새 선택으로 다시 만든다.
  void _change(VoidCallback select) {
    final isAuto = _title.text == _autoTitle(_cubit.state);
    select();
    if (isAuto) _title.text = _autoTitle(_cubit.state);
  }

  Future<Result<EventType>> _addType(
    String name, {
    required List<String> shownNames,
  }) async {
    final isAuto = _title.text == _autoTitle(_cubit.state);
    final result = await _cubit.addType(name, shownNames: shownNames);
    if (mounted && isAuto) _title.text = _autoTitle(_cubit.state);
    return result;
  }

  Future<void> _pickDate() async {
    final date = await pickCalendarDate(context, _cubit.state.date);
    if (date != null && mounted) _change(() => _cubit.selectDate(date));
  }

  Future<void> _pickOwner() async {
    final person = await showPersonRefPicker(
      context,
      title: AppLocalizations.of(context).walkGiveOwnerPick,
    );
    if (person != null && mounted) {
      _change(() => _cubit.selectOwnerPerson(person));
    }
  }

  Future<void> _selectOwner(EventOwner owner) async {
    _change(() => _cubit.selectOwner(owner));
    if (owner == EventOwner.person && _cubit.state.ownerPerson == null) {
      await _pickOwner();
    }
  }

  Future<void> _save() async {
    final result = await _cubit.save(title: _title.text);
    if (!mounted || result == null) return;
    switch (result) {
      case Ok():
        Navigator.of(context).pop();
      case Err(:final failure)
          when failure.failureCode == FailureCode.giveEventTitleLength:
        setState(() => _titleFailure = failure);
      case Err(:final failure):
        AppSnackBar.error(
          context,
          // 이 실패의 문구는 기록 적기의 말("누구와 주고받았는지")이다.
          message: failure.failureCode == FailureCode.recordPersonRequired
              ? AppLocalizations.of(context).walkGiveOwnerRequired
              : failure.localizedMessage(context),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<EventEditCubit>().state;
    final labelStyle = Theme.of(context).textTheme.labelLarge;
    return DiscardGuard(
      texts: _title,
      hasChanges: () => _cubit.hasChanges || _title.text != _openedTitle,
      isSaving: state.isSaving,
      child: FormScaffold(
        title: state.original == null
            ? l10n.walkGiveEventNew
            : l10n.walkGiveEventEdit,
        onSave: _save,
        isSaving: state.isSaving,
        children: [
          GiftTextField(
            controller: _title,
            label: l10n.walkGiveEventTitle,
            maxLength: EntryLimits.eventTitle,
            textInputAction: TextInputAction.done,
            errorText: _titleFailure?.localizedMessage(context),
            onChanged: (_) {
              if (_titleFailure != null) setState(() => _titleFailure = null);
            },
          ),
          if (state.canBeUntitled)
            AppFootnote(
              l10n.walkGiveAutoTitleHint(_autoTitle(state)),
              padding: EdgeInsets.zero,
            ),
          Text(l10n.walkGiftType, style: labelStyle),
          EventTypeChips(
            types: state.types,
            selected: state.typeId,
            onSelected: (id) => _change(() => _cubit.selectType(id)),
            onAdd: _addType,
          ),
          if (state.needsOwner) ...[
            Text(l10n.walkGiveOwner, style: labelStyle),
            GiftChoiceChips<EventOwner>(
              options: [
                (value: EventOwner.me, label: l10n.walkGiveOwnerMe),
                (value: EventOwner.person, label: l10n.walkGiveOwnerPerson),
              ],
              selected: state.owner,
              onSelected: _selectOwner,
            ),
            if (state.owner == EventOwner.person)
              AppListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(state.ownerName ?? l10n.walkGiftPickPerson),
                trailing: const Icon(Icons.chevron_right),
                onTap: _pickOwner,
              ),
          ],
          AppListTile(
            leading: const Icon(Icons.event_outlined),
            title: Text(formatDate(l10n, state.date)),
            trailing: const Icon(Icons.chevron_right),
            onTap: _pickDate,
          ),
        ],
      ),
    );
  }
}
