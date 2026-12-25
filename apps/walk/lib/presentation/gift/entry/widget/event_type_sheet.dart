import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/ledger/policy/ledger_validator.dart';
import '../../common/widget/gift_text_field.dart';

/// 새 행사 유형의 이름을 받는다. 실패하면 닫지 않고 까닭을 보인다.
Future<void> showEventTypeSheet(
  BuildContext context, {
  required Future<Result<Object?>> Function(String name) onAdd,
}) => showAppSheet<void>(
  context: context,
  useRootNavigator: true,
  builder: (_) => _EventTypeSheet(onAdd: onAdd),
);

class _EventTypeSheet extends StatefulWidget {
  const _EventTypeSheet({required this.onAdd});

  final Future<Result<Object?>> Function(String name) onAdd;

  @override
  State<_EventTypeSheet> createState() => _EventTypeSheetState();
}

class _EventTypeSheetState extends State<_EventTypeSheet> {
  final _name = TextEditingController();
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
    final result = await widget.onAdd(_name.text);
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
      bodyPadding: AppSheetScaffold.contentPadding,
      primaryAction: AppButton.primary(
        label: l10n.walkGiftCreate,
        isLoading: _isSaving,
        onPressed: _save,
      ),
      children: [
        // 테두리에 걸친 라벨이 스크롤 영역에 잘리지 않게 한다.
        const SizedBox(height: AppSpacing.sm),
        GiftTextField(
          controller: _name,
          label: l10n.walkGiftTypeName,
          hint: l10n.walkGiveTypeNameHint,
          autofocus: true,
          maxLength: EntryLimits.typeName,
          textInputAction: TextInputAction.done,
          errorText: _failure?.localizedMessage(context),
          onChanged: (_) {
            if (_failure != null) setState(() => _failure = null);
          },
        ),
      ],
    );
  }
}
