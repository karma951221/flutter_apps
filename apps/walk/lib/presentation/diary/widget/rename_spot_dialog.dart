import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

/// 장소 묶음 이름 바꾸기 — [current] 를 채운 입력 다이얼로그. 저장이면 trim 한 글, 취소 · 빈 글이면 null.
///
/// 대화 이름 바꾸기(`showRenameConversationDialog`)와 같은 모양이다. 입력 다이얼로그가 세 곳째가 되면
/// `design_system` 으로 승격한다.
Future<String?> showRenameSpotDialog(
  BuildContext context, {
  required String current,
}) async {
  final name = await showDialog<String>(
    context: context,
    builder: (_) => _RenameSpotDialog(current: current),
  );
  final trimmed = name?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}

class _RenameSpotDialog extends StatefulWidget {
  const _RenameSpotDialog({required this.current});

  final String current;

  @override
  State<_RenameSpotDialog> createState() => _RenameSpotDialogState();
}

class _RenameSpotDialogState extends State<_RenameSpotDialog> {
  late final _controller = TextEditingController(text: widget.current);

  /// 장소 이름 칸의 최대 글자 수.
  static const _maxLength = 40;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_controller.text);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.walkDiarySpotRename),
      content: TextField(
        key: const Key('spot-rename-field'),
        controller: _controller,
        autofocus: true,
        maxLength: _maxLength,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(hintText: l10n.walkDiarySpotRenameHint),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        AppButton.text(
          label: l10n.commonCancel,
          compact: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton.primary(
          key: const Key('spot-rename-save'),
          label: l10n.commonSave,
          compact: true,
          onPressed: _save,
        ),
      ],
    );
  }
}
