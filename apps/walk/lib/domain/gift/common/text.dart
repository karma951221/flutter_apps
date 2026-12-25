import 'package:characters/characters.dart';

/// 앞뒤 공백을 빼고, 비면 null.
String? blankToNull(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// 사람이 세는 글자 수(이모지 하나는 한 글자).
int textLength(String value) => value.characters.length;

String truncateText(String value, int max) =>
    value.characters.take(max).toString();
