import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/record/entity/record_type.dart';
import '../../../domain/record/policy/record_validator.dart';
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
  Widget build(BuildContext context) => AppSheetScaffold(
    title: '새 유형',
    description: '물건인지 돈인지는 만든 뒤 바꿀 수 없어요.',
    primaryAction: AppButton.primary(
      label: '만들기',
      isLoading: _isSaving,
      onPressed: _save,
    ),
    children: [
      Padding(
        padding: AppSheetScaffold.contentPadding,
        child: GiftTextField(
          controller: _name,
          label: '유형 이름',
          hint: '예: 돌반지, 병문안',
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
        title: const Text('물건'),
        subtitle: const Text('이름을 꼭 적고 금액은 선택이에요'),
        selected: !_isCash,
        onTap: () => setState(() => _isCash = false),
      ),
      AppSelectTile(
        title: const Text('돈'),
        subtitle: const Text('금액을 꼭 적고 이름은 선택이에요'),
        selected: _isCash,
        onTap: () => setState(() => _isCash = true),
      ),
    ],
  );
}
