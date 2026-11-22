import 'package:flutter/material.dart';

/// "만 14세 이상이에요" 확인 줄(auth 결정 4). 가입 · 시작하기가 함께 쓴다.
///
/// 동의 체크는 스위치(`AppSwitchTile`)와 뜻이 달라 `CheckboxListTile` 을 감싼다.
/// 줄 전체를 눌러 바꾼다.
class AgeConfirmTile extends StatelessWidget {
  const AgeConfirmTile({
    required this.value,
    required this.onChanged,
    super.key,
  });

  static const label = '만 14세 이상이에요';

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return CheckboxListTile(
      key: const Key('age-confirm'),
      value: value,
      onChanged: onChanged == null ? null : (v) => onChanged(v ?? false),
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      title: const Text(label),
    );
  }
}
