import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/location/entity/record_interval.dart';
import 'record_interval_sheet.dart';

/// 기록 주기 직접 정하기 — 초를 적는 입력 다이얼로그. 저장이면 초
/// ([RecordInterval.minSeconds]~[RecordInterval.maxSeconds]), 취소면 null.
///
/// [initialSeconds] 가 있으면(지금 고정 주기) 채워 둔다. 범위 밖이면 칸 바로 아래에 오류를 띄우고
/// 저장을 막는다. 맞는 값이면 같은 자리에 읽기 좋은 이름("2분 30초마다")을 미리 보인다.
Future<int?> showRecordIntervalCustomDialog(
  BuildContext context, {
  int? initialSeconds,
}) => showDialog<int>(
  context: context,
  builder: (_) => _RecordIntervalCustomDialog(initialSeconds: initialSeconds),
);

class _RecordIntervalCustomDialog extends StatefulWidget {
  const _RecordIntervalCustomDialog({required this.initialSeconds});

  final int? initialSeconds;

  @override
  State<_RecordIntervalCustomDialog> createState() =>
      _RecordIntervalCustomDialogState();
}

class _RecordIntervalCustomDialogState
    extends State<_RecordIntervalCustomDialog> {
  late final _controller = TextEditingController(
    text: widget.initialSeconds?.toString() ?? '',
  );

  /// 사용자가 한 번이라도 고쳤는지 — 처음 빈 칸에 바로 오류를 띄우지 않는다.
  bool _edited = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int? get _valid {
    final seconds = int.tryParse(_controller.text);
    return seconds != null && RecordInterval.isValidSeconds(seconds)
        ? seconds
        : null;
  }

  void _save() {
    final seconds = _valid;
    if (seconds == null) {
      setState(() => _edited = true);
      return;
    }
    Navigator.of(context).pop(seconds);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final seconds = _valid;
    final showError =
        seconds == null && (_edited || _controller.text.isNotEmpty);
    return AlertDialog(
      title: Text(l10n.walkRecordIntervalCustom),
      content: TextField(
        key: const Key('record-interval-custom-field'),
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(3),
        ],
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: l10n.walkRecordIntervalCustomField,
          suffixText: l10n.walkRecordIntervalCustomUnit,
          helperText: seconds == null
              ? l10n.walkRecordIntervalCustomDetail
              : recordSecondsLabel(l10n, seconds),
          errorText: showError
              ? l10n.walkRecordIntervalCustomRange(
                  RecordInterval.minSeconds,
                  RecordInterval.maxSeconds,
                )
              : null,
        ),
        onChanged: (_) => setState(() => _edited = true),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        AppButton.text(
          label: l10n.commonCancel,
          compact: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton.primary(
          label: l10n.commonSave,
          compact: true,
          onPressed: _save,
        ),
      ],
    );
  }
}
