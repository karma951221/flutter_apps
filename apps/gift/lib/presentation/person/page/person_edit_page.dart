import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/person/entity/person.dart';
import '../../../domain/person/entity/relation.dart';
import '../../../domain/person/policy/person_validator.dart';
import '../../../domain/person/policy/phone_number.dart';
import '../../common/format.dart';
import '../../common/loadable.dart';
import '../../common/widget/form_scaffold.dart';
import '../../common/widget/gift_choice_chips.dart';
import '../../common/widget/gift_text_field.dart';
import '../../common/widget/loadable_view.dart';
import '../cubit/person_edit_cubit.dart';

/// 사람 등록([personId] 가 null) · 고치기.
class PersonEditPage extends StatelessWidget {
  const PersonEditPage({
    required this.onSaved,
    required this.onOpenPerson,
    this.personId,
    super.key,
  });

  final String? personId;
  final ValueChanged<Person> onSaved;

  /// 번호가 겹친 사람에게 간다.
  final ValueChanged<String> onOpenPerson;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => PersonEditCubit(getIt(), personId: personId),
    child: Builder(
      builder: (context) {
        final initial = context.select((PersonEditCubit c) => c.state.initial);
        return switch (initial) {
          Loaded(:final value) => _PersonForm(
            initial: value,
            onSaved: onSaved,
            onOpenPerson: onOpenPerson,
          ),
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
  const _PersonForm({
    required this.initial,
    required this.onSaved,
    required this.onOpenPerson,
  });

  final Person? initial;
  final ValueChanged<Person> onSaved;
  final ValueChanged<String> onOpenPerson;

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
        widget.onSaved(value);
      case Err(:final failure):
        AppSnackBar.error(context, message: failure.localizedMessage(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PersonEditCubit>();
    final state = context.watch<PersonEditCubit>().state;
    return FormScaffold(
      title: widget.initial == null ? '사람 등록' : '사람 고치기',
      actions: [
        AppButton.primary(
          label: '저장',
          isLoading: state.isSaving,
          onPressed: _save,
        ),
      ],
      children: [
        GiftTextField(
          controller: _name,
          label: '이름',
          autofocus: widget.initial == null,
          maxLength: PersonLimits.name,
        ),
        GiftTextField(
          controller: _phone,
          label: '전화번호 (선택)',
          keyboardType: TextInputType.phone,
          onChanged: (_) => cubit.phoneChanged(),
        ),
        if (state.phoneOwner case final owner?)
          AppBanner(
            tone: AppBannerTone.warning,
            margin: EdgeInsets.zero,
            message: '이미 등록된 번호예요 · ${owner.name}',
            actionLabel: '${owner.name} 보기',
            onAction: () => widget.onOpenPerson(owner.id),
          ),
        Text('관계', style: Theme.of(context).textTheme.labelLarge),
        GiftChoiceChips<Relation>(
          options: [
            for (final r in Relation.values) (value: r, label: r.label),
          ],
          selected: state.relation,
          onSelected: cubit.selectRelation,
        ),
        GiftTextField(
          controller: _memo,
          label: '메모 (선택)',
          maxLines: 5,
          maxLength: PersonLimits.memo,
        ),
      ],
    );
  }
}
