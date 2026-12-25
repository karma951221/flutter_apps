import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/person/entity/person.dart';
import '../../../../domain/gift/person/entity/relation.dart';
import '../../../../domain/gift/person/policy/person_validator.dart';
import '../../../../domain/gift/person/policy/phone_number.dart';
import '../../common/format.dart';
import '../../common/loadable.dart';
import '../../common/widget/form_scaffold.dart';
import '../../common/widget/gift_choice_chips.dart';
import '../../common/widget/gift_text_field.dart';
import '../../common/widget/loadable_view.dart';
import '../cubit/person_edit_cubit.dart';
import 'person_detail_page.dart';

/// 사람 등록([personId] 가 null) · 고치기.
class PersonEditPage extends StatelessWidget {
  const PersonEditPage({this.personId, super.key});

  /// 저장한 사람을 돌려준다. 그냥 닫으면 null.
  static Future<Person?> open(BuildContext context, {String? personId}) =>
      Navigator.of(context).push<Person>(
        MaterialPageRoute(builder: (_) => PersonEditPage(personId: personId)),
      );

  final String? personId;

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

  final Person? initial;

  @override
  State<_PersonForm> createState() => _PersonFormState();
}

class _PersonFormState extends State<_PersonForm> {
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _phone = TextEditingController(
    text: switch (widget.initial?.phone) {
      final phone? => formatPhone(phone),
      null => '',
    },
  );
  late final _memo = TextEditingController(text: widget.initial?.memo);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _memo.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final result = await context.read<PersonEditCubit>().save(
      name: _name.text,
      phone: _phone.text,
      memo: _memo.text,
    );
    if (!mounted || result == null) return;
    switch (result) {
      case Ok(:final value):
        Navigator.of(context).pop(value);
      case Err(:final failure):
        AppSnackBar.error(context, message: failure.localizedMessage(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PersonEditCubit>();
    final state = context.watch<PersonEditCubit>().state;
    return FormScaffold(
      title: widget.initial == null
          ? l10n.walkGiftPersonNew
          : l10n.walkGiftPersonEdit,
      onSave: _save,
      isSaving: state.isSaving,
      children: [
        GiftTextField(
          controller: _name,
          label: l10n.walkGiftName,
          autofocus: widget.initial == null,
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
            onAction: () => unawaited(PersonDetailPage.open(context, owner.id)),
          ),
        Text(
          l10n.walkGiftRelation,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        GiftChoiceChips<Relation>(
          options: [
            for (final r in Relation.values) (value: r, label: r.label(l10n)),
          ],
          selected: state.relation,
          onSelected: cubit.selectRelation,
        ),
        GiftTextField(
          controller: _memo,
          label: l10n.walkGiftMemo,
          maxLines: 5,
          maxLength: PersonLimits.memo,
        ),
      ],
    );
  }
}
