import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';
import 'package:permission/permission.dart';

import '../../../../domain/gift/common/text.dart';
import '../../../../domain/gift/ledger/entity/person_ref.dart';
import '../../../../domain/gift/person/contacts_permission.dart';
import '../../../../domain/gift/person/entity/contact_candidate.dart';
import '../../../../domain/gift/person/policy/person_validator.dart';
import '../../../../domain/gift/person/policy/phone_number.dart';
import '../../common/loadable.dart';
import '../../common/widget/gift_text_field.dart';
import '../../common/widget/list_loading.dart';
import '../cubit/person_ref_picker_cubit.dart';

/// 주고받은 사람과 전화번호부를 한 칸으로 찾아 고른다. 그냥 닫으면 null.
///
/// 여기서는 아무것도 저장하지 않는다 — 새 사람은 기록과 함께 저장한다.
/// [title] 이 없으면 누구와 주고받았는지 묻는다.
/// [notice] 는 제목 밑 한 줄. 스낵바는 시트에 가려지므로 여기서 알린다.
Future<PersonRef?> showPersonRefPicker(
  BuildContext context, {
  String? title,
  String? notice,
}) => showAppSheet<PersonRef>(
  context: context,
  useRootNavigator: true,
  builder: (_) => BlocProvider(
    create: (_) => PersonRefPickerCubit(
      getIt(),
      getIt<PermissionRequester>(instanceName: contactsPermission),
    ),
    child: _PersonRefPickerSheet(title: title, notice: notice),
  ),
);

class _PersonRefPickerSheet extends StatefulWidget {
  const _PersonRefPickerSheet({this.title, this.notice});

  final String? title;
  final String? notice;

  @override
  State<_PersonRefPickerSheet> createState() => _PersonRefPickerSheetState();
}

class _PersonRefPickerSheetState extends State<_PersonRefPickerSheet> {
  final _query = TextEditingController();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<PersonRefPickerCubit>().recheck(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _query.dispose();
    super.dispose();
  }

  void _pick(PersonRef ref) => Navigator.of(context).pop(ref);

  Future<void> _pickContact(ContactCandidate contact) async {
    String? fillPersonId;
    if (contact.sameNamePersonId case final id?) {
      final same = await _askSamePerson(contact.name);
      // 답하지 않고 닫았으면 고르지 않은 것이다.
      if (same == null || !mounted) return;
      if (same) fillPersonId = id;
    }
    _pick(
      PersonRef.contact(
        name: contact.name,
        phone: contact.phone,
        fillPersonId: fillPersonId,
      ),
    );
  }

  /// [AppConfirmDialog] 는 '아니오'와 그냥 닫기를 가리지 못한다.
  Future<bool?> _askSamePerson(String name) => showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext);
      return AlertDialog(
        content: Text(l10n.walkGiveSamePersonAsk(name, _josa(name))),
        actions: [
          AppButton.text(
            label: l10n.walkGiveOtherPerson,
            compact: true,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButton.primary(
            label: l10n.walkGiveSamePerson,
            compact: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PersonRefPickerCubit>();
    final state = context.watch<PersonRefPickerCubit>().state;
    final contacts = _contacts(l10n, cubit, state);
    final newName = truncateText(state.query.trim(), PersonLimits.name).trim();
    // 행을 목록에 바로 넣어야 전화번호부가 길어도 보이는 것만 만든다.
    return AppSheetScaffold.draggable(
      title: widget.title ?? l10n.walkGiftPickerTitle,
      description: widget.notice,
      initialSize: 0.8,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: GiftTextField(
            controller: _query,
            label: l10n.walkGiftSearchPeople,
            prefixIcon: Icons.search,
            textInputAction: TextInputAction.search,
            onChanged: cubit.search,
          ),
        ),
        ..._people(l10n, state),
        if (contacts.isNotEmpty) ...[
          AppSectionHeader(l10n.walkGiveContactsSection),
          ...contacts,
        ],
        if (newName.isNotEmpty)
          AppListTile(
            leading: const Icon(Icons.person_add_alt),
            title: Text(l10n.walkGiveAddName(newName)),
            onTap: () => _pick(PersonRef.named(newName)),
          ),
      ],
    );
  }

  List<Widget> _people(AppLocalizations l10n, PersonRefPickerState state) {
    final header = AppSectionHeader(l10n.walkGivePeopleSection);
    switch (state.people) {
      case Loading():
        return const [ListLoading()];
      case LoadFailed(:final failure):
        return [header, AppFootnote(failure.localizedMessage(context))];
      case Loaded(:final value):
        final visible = state.visiblePeople(value);
        if (value.isEmpty) return const [];
        return [
          header,
          for (final person in visible)
            _PickTile(
              name: person.name,
              phone: person.phone,
              onTap: () => _pick(PersonRef.existing(person)),
            ),
          if (visible.isEmpty) AppFootnote(l10n.walkGiftPeopleNoMatch),
        ];
    }
  }

  List<Widget> _contacts(
    AppLocalizations l10n,
    PersonRefPickerCubit cubit,
    PersonRefPickerState state,
  ) {
    Widget action(String label, VoidCallback onPressed) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: AppButton.text(
          label: label,
          compact: true,
          onPressed: onPressed,
        ),
      ),
    );

    switch (state.permission) {
      case null:
        return const [ListLoading()];
      case PermissionStatus.denied:
        return [
          action(l10n.walkGiveFindInContacts, cubit.request),
          AppFootnote(l10n.walkGiftContactsDeniedHint),
          if (state.isRefused) AppFootnote(l10n.walkGiveContactsRefusedHint),
        ];
      case PermissionStatus.permanentlyDenied:
        return [
          action(l10n.walkGiftAllowInSettings, cubit.openSettings),
          AppFootnote(l10n.walkGiftContactsDeniedHint),
          if (state.isRefused) AppFootnote(l10n.walkGiveContactsRefusedHint),
        ];
      case PermissionStatus.granted:
        break;
    }
    switch (state.contacts) {
      case Loading():
        return const [ListLoading()];
      case LoadFailed(:final failure):
        return [
          AppFootnote(failure.localizedMessage(context)),
          action(l10n.commonRetry, cubit.loadContacts),
        ];
      case Loaded(:final value):
        if (value.isEmpty) return [AppFootnote(l10n.walkGiftContactsEmpty)];
        final visible = state.visibleContacts(value);
        if (visible.isEmpty) {
          // 찾은 연락처가 모두 위의 주고받은 사람이면 머리도 두지 않는다.
          return [
            if (!state.hasRegisteredMatch(value))
              AppFootnote(l10n.walkGiftContactsNoMatch),
          ];
        }
        return [
          for (final contact in visible)
            _PickTile(
              name: contact.name,
              phone: contact.phone,
              noPhoneLabel: l10n.walkGiftNoPhone,
              onTap: () => _pickContact(contact),
            ),
        ];
    }
  }
}

/// 받침이 있는 한글로 끝나면 '과'. 다른 언어의 문구는 이 값을 쓰지 않는다.
String _josa(String name) {
  final last = name.runes.last - 0xAC00;
  return last >= 0 && last <= 0xD7A3 - 0xAC00 && last % 28 != 0 ? 'gwa' : 'wa';
}

/// 고르기 목록의 한 줄. 같은 이름을 가릴 수 있게 번호를 함께 보인다.
class _PickTile extends StatelessWidget {
  const _PickTile({
    required this.name,
    required this.phone,
    required this.onTap,
    this.noPhoneLabel,
  });

  final String name;
  final String? phone;
  final String? noPhoneLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = switch (phone) {
      final phone? => formatPhone(phone),
      null => noPhoneLabel,
    };
    return AppListTile(
      leading: AppAvatar(nickname: name, radius: AppSpacing.lg - 4),
      title: Text(name),
      subtitle: subtitle == null ? null : Text(subtitle),
      onTap: onTap,
    );
  }
}
