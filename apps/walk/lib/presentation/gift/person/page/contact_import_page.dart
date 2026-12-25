import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';
import 'package:permission/permission.dart';

import '../../../../domain/gift/person/contacts_permission.dart';
import '../../../../domain/gift/person/entity/contact_candidate.dart';
import '../../../../domain/gift/person/entity/import_result.dart';
import '../../../../domain/gift/person/policy/phone_number.dart';
import '../../common/widget/gift_text_field.dart';
import '../../common/widget/loadable_view.dart';
import '../cubit/contact_import_cubit.dart';
import 'person_edit_page.dart';

/// 전화번호부에서 여러 명을 골라 등록한다.
class ContactImportPage extends StatelessWidget {
  const ContactImportPage({super.key});

  /// 가져온 사람들을 돌려준다. 그냥 닫으면 null.
  static Future<ImportResult?> open(BuildContext context) =>
      Navigator.of(context).push<ImportResult>(
        MaterialPageRoute(builder: (_) => const ContactImportPage()),
      );

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ContactImportCubit(
      getIt(),
      getIt<PermissionRequester>(instanceName: contactsPermission),
    )..start(),
    child: const _ContactImportView(),
  );
}

class _ContactImportView extends StatefulWidget {
  const _ContactImportView();

  @override
  State<_ContactImportView> createState() => _ContactImportViewState();
}

class _ContactImportViewState extends State<_ContactImportView> {
  final _query = TextEditingController();
  late final _lifecycle = AppLifecycleListener(
    onResume: () => context.read<ContactImportCubit>().recheck(),
  );

  @override
  void initState() {
    super.initState();
    // late 필드라 한 번 읽어야 듣기 시작한다.
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _query.dispose();
    super.dispose();
  }

  Future<void> _import() async {
    final result = await context.read<ContactImportCubit>().import();
    if (!mounted || result == null) return;
    switch (result) {
      case Err(:final failure):
        AppSnackBar.error(context, message: failure.localizedMessage(context));
      case Ok(:final value):
        final ImportResult(:people, :skipped) = value;
        final l10n = AppLocalizations.of(context);
        if (skipped == 0) {
          AppSnackBar.success(
            context,
            message: l10n.walkGiftImported(people.length),
          );
        } else {
          AppSnackBar.warning(
            context,
            message: l10n.walkGiftImportedSkipped(people.length, skipped),
          );
        }
        Navigator.of(context).pop(value);
    }
  }

  /// 권한을 거부했거나 연락처가 없을 때의 길. 부른 쪽은 가져온 한 사람처럼 이어 쓴다.
  Future<void> _create() async {
    final person = await PersonEditPage.open(context);
    if (person == null || !mounted) return;
    Navigator.of(context).pop(ImportResult(people: [person], skipped: 0));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ContactImportCubit>().state;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).walkGiftImportContacts),
      ),
      body: SafeArea(child: _body(context, state)),
    );
  }

  Widget _body(BuildContext context, ContactImportState state) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ContactImportCubit>();
    return switch (state.permission) {
      null => const AppLoading(delayed: true),
      PermissionStatus.granted => LoadableView(
        value: state.contacts,
        onRetry: cubit.load,
        builder: (context, all) => all.isEmpty
            ? Center(
                child: AppPlaceholder(
                  icon: Icons.contacts_outlined,
                  message: l10n.walkGiftContactsEmpty,
                  actionLabel: l10n.walkGiftCreatePerson,
                  onAction: _create,
                ),
              )
            : _list(context, state, state.visibleOf(all)),
      ),
      final status => Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppPlaceholder(
                icon: Icons.contacts_outlined,
                message: l10n.walkGiftContactsDenied,
                description: l10n.walkGiftContactsDeniedHint,
                actionLabel: status == PermissionStatus.permanentlyDenied
                    ? l10n.walkGiftAllowInSettings
                    : l10n.walkGiftAllowAgain,
                onAction: status == PermissionStatus.permanentlyDenied
                    ? cubit.openSettings
                    : cubit.start,
              ),
              AppButton.text(
                label: l10n.walkGiftCreatePerson,
                compact: true,
                onPressed: _create,
              ),
            ],
          ),
        ),
      ),
    };
  }

  Widget _list(
    BuildContext context,
    ContactImportState state,
    List<ContactCandidate> visible,
  ) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ContactImportCubit>();
    final count = state.selected.length;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: GiftTextField(
            controller: _query,
            label: l10n.walkGiftSearchPeople,
            prefixIcon: Icons.search,
            textInputAction: TextInputAction.search,
            onChanged: cubit.search,
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? Center(
                  child: AppPlaceholder(
                    icon: Icons.search_off,
                    message: l10n.walkGiftContactsNoMatch,
                  ),
                )
              : ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final contact = visible[index];
                    return _ContactTile(
                      contact: contact,
                      selected: state.selected.contains(contact),
                      onTap: () => cubit.toggle(contact),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: AppButton.primary(
            label: count == 0
                ? l10n.walkGiftImportPick
                : l10n.walkGiftImportCount(count),
            isLoading: state.isSaving,
            onPressed: count == 0 ? null : _import,
          ),
        ),
      ],
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.contact,
    required this.selected,
    required this.onTap,
  });

  final ContactCandidate contact;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phone = contact.phone;
    return MergeSemantics(
      child: AppListTile(
        enabled: !contact.isRegistered,
        leading: ExcludeFocus(
          child: Checkbox(
            value: selected,
            onChanged: contact.isRegistered ? null : (_) => onTap(),
          ),
        ),
        title: Text(contact.name),
        subtitle: Text(
          phone == null ? l10n.walkGiftNoPhone : formatPhone(phone),
        ),
        trailing: contact.isRegistered ? Text(l10n.walkGiftRegistered) : null,
        onTap: onTap,
      ),
    );
  }
}
