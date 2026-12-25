import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';
import 'package:permission/permission.dart';

import '../../../core/di/register_module.dart';
import '../../../domain/person/entity/contact_candidate.dart';
import '../../../domain/person/entity/import_result.dart';
import '../../../domain/person/policy/phone_number.dart';
import '../../common/widget/gift_text_field.dart';
import '../../common/widget/loadable_view.dart';
import '../cubit/contact_import_cubit.dart';

/// 전화번호부에서 여러 명을 골라 등록한다.
class ContactImportPage extends StatelessWidget {
  const ContactImportPage({
    required this.onImported,
    required this.onCreate,
    super.key,
  });

  final ValueChanged<ImportResult> onImported;

  /// 권한을 거부했거나 연락처가 없을 때의 길.
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ContactImportCubit(
      getIt(),
      getIt<PermissionRequester>(instanceName: contactsPermission),
    )..start(),
    child: _ContactImportView(onImported: onImported, onCreate: onCreate),
  );
}

class _ContactImportView extends StatefulWidget {
  const _ContactImportView({required this.onImported, required this.onCreate});

  final ValueChanged<ImportResult> onImported;
  final VoidCallback onCreate;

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
        final added = '${people.length}명을 가져왔어요';
        if (skipped == 0) {
          AppSnackBar.success(context, message: added);
        } else {
          AppSnackBar.warning(
            context,
            message: '$added. $skipped명은 이미 있거나 번호가 겹쳐 건너뛰었어요',
          );
        }
        widget.onImported(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ContactImportCubit>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('전화번호부에서 가져오기')),
      body: SafeArea(child: _body(context, state)),
    );
  }

  Widget _body(BuildContext context, ContactImportState state) {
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
                  message: '전화번호부가 비어 있어요',
                  actionLabel: '직접 등록하기',
                  onAction: widget.onCreate,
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
                message: '연락처를 볼 수 없어요',
                description: '고른 사람의 이름과 번호만 이 폰에 저장해요.',
                actionLabel: status == PermissionStatus.permanentlyDenied
                    ? '설정에서 허용하기'
                    : '다시 허용하기',
                onAction: status == PermissionStatus.permanentlyDenied
                    ? cubit.openSettings
                    : cubit.start,
              ),
              AppButton.text(
                label: '직접 등록하기',
                compact: true,
                onPressed: widget.onCreate,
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
    final cubit = context.read<ContactImportCubit>();
    final count = state.selected.length;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: GiftTextField(
            controller: _query,
            label: '이름 · 번호로 찾기',
            prefixIcon: Icons.search,
            textInputAction: TextInputAction.search,
            onChanged: cubit.search,
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? const Center(
                  child: AppPlaceholder(
                    icon: Icons.search_off,
                    message: '맞는 연락처가 없어요',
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
            label: count == 0 ? '가져올 사람을 골라 주세요' : '$count명 가져오기',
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
        subtitle: Text(phone == null ? '번호 없음' : formatPhone(phone)),
        trailing: contact.isRegistered ? const Text('등록됨') : null,
        onTap: onTap,
      ),
    );
  }
}
