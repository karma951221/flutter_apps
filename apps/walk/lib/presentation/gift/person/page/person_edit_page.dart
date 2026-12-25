import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/person/entity/person.dart';
import '../../../../domain/gift/person/policy/person_validator.dart';
import '../../../../domain/gift/person/policy/phone_number.dart';
import '../../common/loadable.dart';
import '../../common/widget/discard_guard.dart';
import '../../common/widget/form_scaffold.dart';
import '../../common/widget/gift_text_field.dart';
import '../../common/widget/loadable_view.dart';
import '../cubit/person_edit_cubit.dart';
import 'person_compare_page.dart';

/// 사람의 이름 · 번호 고치기. 새 사람은 기록을 적으면서 함께 저장된다.
class PersonEditPage extends StatelessWidget {
  const PersonEditPage({required this.personId, super.key});

  static Future<void> open(BuildContext context, {required String personId}) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => PersonEditPage(personId: personId)),
      );

  final String personId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => PersonEditCubit(getIt(), personId: personId),
    child: Builder(
      builder: (context) {
        final initial = context.select((PersonEditCubit c) => c.state.initial);
        return switch (initial) {
          Loaded(:final value) => _PersonForm(initial: value),
          _ => Scaffold(
            appBar: AppBar(),
            body: LoadableView(
              value: initial,
              onRetry: context.read<PersonEditCubit>().load,
              builder: (_, _) => const SizedBox.shrink(),
            ),
          ),
        };
      },
    ),
  );
}

class _PersonForm extends StatefulWidget {
  const _PersonForm({required this.initial});

  final Person initial;

  @override
  State<_PersonForm> createState() => _PersonFormState();
}

class _PersonFormState extends State<_PersonForm> {
  late final _name = TextEditingController(text: widget.initial.name);
  late final _openedPhone = switch (widget.initial.phone) {
    final phone? => formatPhone(phone),
    null => '',
  };
  late final _phone = TextEditingController(text: _openedPhone);
  late final _texts = Listenable.merge([_name, _phone]);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final result = await context.read<PersonEditCubit>().save(
      name: _name.text,
      phone: _phone.text,
    );
    if (!mounted || result == null) return;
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
    final cubit = context.read<PersonEditCubit>();
    final state = context.watch<PersonEditCubit>().state;
    return DiscardGuard(
      texts: _texts,
      hasChanges: () =>
          _name.text != widget.initial.name || _phone.text != _openedPhone,
      isSaving: state.isSaving,
      child: FormScaffold(
        title: l10n.walkGiftPersonEdit,
        onSave: _save,
        isSaving: state.isSaving,
        children: [
          GiftTextField(
            controller: _name,
            label: l10n.walkGiftName,
            maxLength: PersonLimits.name,
          ),
          GiftTextField(
            controller: _phone,
            label: l10n.walkGiftPhone,
            keyboardType: TextInputType.phone,
            onChanged: (_) => cubit.phoneChanged(),
          ),
          if (state.phoneOwner case final owner?)
            AppBanner(
              tone: AppBannerTone.warning,
              margin: EdgeInsets.zero,
              message: l10n.walkGiftPhoneTaken(owner.name),
              actionLabel: l10n.walkGiftOpenPerson(owner.name),
              onAction: () =>
                  unawaited(PersonComparePage.open(context, owner.id)),
            ),
        ],
      ),
    );
  }
}
