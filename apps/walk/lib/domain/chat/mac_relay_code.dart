import 'dart:convert';

/// 맥북 중계 서버의 연결 코드. API 키 자리에 그대로 저장한다 — 이 코드가 있으면 Claude 요청이
/// 내 맥북으로 간다(`data/chat/mac_relay_client.dart`).
///
/// 모양은 `tool/mac_relay/src/pairing.mjs` 와 같아야 한다:
/// `lifelog-mac.` + base64url(JSON `{v, h: 주소들, p: 포트, t: 토큰, c: 인증서 SHA-256}`).
final class MacRelayCode {
  const MacRelayCode._({
    required this.hosts,
    required this.port,
    required this.token,
    required this.fingerprint,
  });

  static const prefix = 'lifelog-mac.';

  final List<String> hosts;
  final int port;
  final String token;

  /// 인증서 DER 의 SHA-256(소문자 16진수).
  final String fingerprint;

  static final _sha256 = RegExp(r'^[0-9a-f]{64}$');

  /// 모양이 어긋나면 null.
  static MacRelayCode? tryParse(String text) {
    if (!text.startsWith(prefix)) return null;
    final Object? json;
    try {
      json = jsonDecode(
        utf8.decode(
          base64Url.decode(base64Url.normalize(text.substring(prefix.length))),
        ),
      );
    } on FormatException {
      return null;
    }
    if (json case {
      'v': 1,
      'h': final List<Object?> hosts,
      'p': final int port,
      't': final String token,
      'c': final String fingerprint,
    } when token.isNotEmpty && _sha256.hasMatch(fingerprint)) {
      final names = hosts
          .whereType<String>()
          .where((h) => h.isNotEmpty)
          .toList();
      if (names.isEmpty) return null;
      return MacRelayCode._(
        hosts: names,
        port: port,
        token: token,
        fingerprint: fingerprint,
      );
    }
    return null;
  }

  @override
  String toString() => 'MacRelayCode(hosts: ${hosts.length}, port: $port)';
}
