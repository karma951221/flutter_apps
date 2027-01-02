import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../../domain/chat/mac_relay_code.dart';

/// `x-api-key` 가 맥북 연결 코드면 요청을 그 맥북으로 돌리고, 아니면 [_direct] 로 그대로 보낸다.
///
/// 맥북은 Messages API 와 같은 모양으로 답하므로 어댑터는 차이를 모른다. 맥북에는 연결 코드에 든
/// 지문과 같은 인증서일 때만 보낸다 — 같은 와이파이의 다른 기기가 맥북인 척할 수 없다.
class MacRelayClient extends http.BaseClient {
  MacRelayClient(this._direct);

  final http.Client _direct;

  static const _keyHeader = 'x-api-key';
  static const _connectTimeout = Duration(seconds: 3);

  /// 마지막으로 쓴 코드의 클라이언트. 코드가 바뀌면 새로 만든다.
  (String, http.Client)? _relay;

  /// 마지막으로 닿은 주소 — 다음에는 여기부터.
  String? _lastHost;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final key = request.headers[_keyHeader] ?? '';
    if (!key.startsWith(MacRelayCode.prefix)) return _direct.send(request);
    final code = MacRelayCode.tryParse(key);
    if (code == null) {
      return http.StreamedResponse(const Stream.empty(), 401, request: request);
    }
    final client = _clientFor(key, code);
    final body = await request.finalize().toBytes();
    final hosts = [
      if (code.hosts.contains(_lastHost)) _lastHost!,
      ...code.hosts.where((h) => h != _lastHost),
    ];
    for (final (i, host) in hosts.indexed) {
      final copy =
          http.AbortableRequest(
              request.method,
              request.url.replace(host: host, port: code.port),
              abortTrigger: switch (request) {
                http.Abortable(:final abortTrigger) => abortTrigger,
                _ => null,
              },
            )
            ..headers.addAll(request.headers)
            ..headers[_keyHeader] = code.token
            ..bodyBytes = body;
      try {
        final response = await client.send(copy);
        _lastHost = host;
        return response;
      } on http.RequestAbortedException {
        rethrow;
      } on Exception {
        if (i == hosts.length - 1) rethrow;
      }
    }
    throw StateError('unreachable');
  }

  http.Client _clientFor(String key, MacRelayCode code) {
    if (_relay case (final old, final client)) {
      if (old == key) return client;
      client.close();
    }
    // 믿는 기관을 비워 모든 인증서가 아래 지문 비교를 거치게 한다.
    final io = HttpClient(context: SecurityContext(withTrustedRoots: false))
      ..connectionTimeout = _connectTimeout
      ..badCertificateCallback = (certificate, _, _) =>
          sha256.convert(certificate.der).toString() == code.fingerprint;
    final client = IOClient(io);
    _relay = (key, client);
    return client;
  }

  @override
  void close() {
    _relay?.$2.close();
    _direct.close();
  }
}
