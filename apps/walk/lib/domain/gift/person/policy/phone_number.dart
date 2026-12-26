/// 번호를 한 모양으로 맞춘다. 맞추지 않으면 `010-1234-5678` 과 `+82 10-1234-5678` 이 다른 사람이 된다.
///
/// 국내 번호는 숫자만(`01012345678`), 해외 번호는 `+` 와 국가 번호를 남긴다.
/// 번호로 볼 수 없으면 null.
String? normalizePhone(String raw) {
  // 내선 · 자동 응답 번호는 버린다.
  final main = raw.split(RegExp('[,;#]')).first.trim();
  var digits = main.replaceAll(RegExp(r'\D'), '');
  var international = main.startsWith('+');
  if (!international && digits.startsWith('00')) {
    international = true;
    digits = digits.substring(2);
  }
  // `+` 없이 저장된 국가 번호. 짧은 것은 82 로 시작하는 시내 번호일 수 있어 그대로 둔다.
  final koreanWithoutPlus =
      !international && digits.startsWith('82') && digits.length >= 10;
  if ((international && digits.startsWith('82')) || koreanWithoutPlus) {
    final rest = digits.substring(2).replaceFirst(RegExp('^0+'), '');
    if (rest.isEmpty) return null;
    digits = _isServiceNumber(rest) ? rest : '0$rest';
    international = false;
  }
  if (digits.length < 3) return null;
  return international ? '+$digits' : digits;
}

/// 저장된 번호를 읽기 좋게. 하이픈 자리를 모르면 그대로 둔다.
String formatPhone(String normalized) {
  final n = normalized.length;
  String split(int head) {
    final tail = n - 4;
    return '${normalized.substring(0, head)}-'
        '${normalized.substring(head, tail)}-'
        '${normalized.substring(tail)}';
  }

  if (_isServiceNumber(normalized)) {
    return '${normalized.substring(0, 4)}-${normalized.substring(4)}';
  }
  if (!RegExp(r'^0\d+$').hasMatch(normalized)) return normalized;
  if (normalized.startsWith('02')) {
    return n == 9 || n == 10 ? split(2) : normalized;
  }
  if (normalized.startsWith('050')) {
    return n == 11 || n == 12 ? split(4) : normalized;
  }
  return n == 10 || n == 11 ? split(3) : normalized;
}

bool isMobile(String normalized) =>
    RegExp(r'^01[016789]\d{7,8}$').hasMatch(normalized);

/// 1588 · 1600 같은 대표 번호.
bool _isServiceNumber(String digits) =>
    RegExp(r'^1[5-9]\d{6}$').hasMatch(digits);
