import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/record/entity/record_type.dart';
import '../../../../domain/gift/record/policy/record_validator.dart';
import '../../common/widget/gift_text_field.dart';

/// 새 유형 만들기. 실패하면 닫지 않고 까닭을 보인다.
Future<void> showRecordTypeSheet(
  BuildContext context, {
  required Future<Result<RecordType>> Function(
    String name, {
    required bool isCash,
  })
  onAdd,
}) => showAppSheet<void>(
  context: context,
  useRootNavigator: true,
  builder: (_) => _RecordTypeSheet(onAdd: onAdd),
);

class _RecordTypeSheet extends StatefulWidget {
  const _RecordTypeSheet({required this.onAdd});

  final Future<Result<RecordType>> Function(String name, {required bool isCash})
  onAdd;

  @override
  State<_RecordTypeSheet> createState() => _RecordTypeSheetState();
}

class _RecordTypeSheetState extends State<_RecordTypeSheet> {
  final _name = TextEditingController();
  bool _isCash = false;
  bool _isSaving = false;
  Failure? _failure;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final result = await widget.onAdd(_name.text, isCash: _isCash);
    if (!mounted) return;
    switch (result) {
      case Ok():
        Navigator.of(context).pop();
      case Err(:final failure):
        setState(() {
          _isSaving = false;
          _failure = failure;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSheetScaffold(
      title: l10n.walkGiftNewType,
      description: l10n.walkGiftTypeSheetHint,
      primaryAction: AppButton.primary(
        label: l10n.walkGiftCreate,
        isLoading: _isSaving,
        onPressed: _save,
      ),
      children: [
        Padding(
          padding: AppSheetScaffold.contentPadding,
          child: GiftTextField(
            controller: _name,
            label: l10n.walkGiftTypeName,
            hint: l10n.walkGiftTypeNameHint,
            autofocus: true,
            maxLength: RecordLimits.typeName,
            textInputAction: TextInputAction.done,
            errorText: _failure?.localizedMessage(context),
            onChanged: (_) {
              if (_failure != null) setState(() => _failure = null);
            },
          ),
        ),
        AppSelectTile(
          title: Text(l10n.walkGiftThing),
          subtitle: Text(l10n.walkGiftThingHint),
          selected: !_isCash,
          onTap: () => setState(() => _isCash = false),
        ),
        AppSelectTile(
          title: Text(l10n.walkGiftCash),
          subtitle: Text(l10n.walkGiftCashHint),
          selected: _isCash,
          onTap: () => setState(() => _isCash = true),
        ),
      ],
    );
  }
}
