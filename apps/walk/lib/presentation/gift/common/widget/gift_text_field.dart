import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 폼의 글 입력 칸. 모양은 테마의 `InputDecorationTheme` 을 따른다.
class GiftTextField extends StatelessWidget {
  const GiftTextField({
    required this.controller,
    required this.label,
    this.hint,
    this.suffixText,
    this.prefixIcon,
    this.errorText,
    this.maxLength,
    this.maxLines = 1,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction = TextInputAction.next,
    this.autofocus = false,
    this.enabled = true,
    this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? suffixText;
  final IconData? prefixIcon;
  final String? errorText;

  /// 넘치면 더 적히지 않는다. 글자 수는 보이지 않는다.
  final int? maxLength;
  final int maxLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction textInputAction;
  final bool autofocus;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    autofocus: autofocus,
    enabled: enabled,
    maxLength: maxLength,
    minLines: 1,
    maxLines: maxLines,
    keyboardType: keyboardType,
    inputFormatters: inputFormatters,
    textInputAction: maxLines > 1 ? TextInputAction.newline : textInputAction,
    onChanged: onChanged,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      suffixText: suffixText,
      errorText: errorText,
      prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
      counterText: '',
    ),
  );
}
