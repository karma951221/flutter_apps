import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:walk/data/chat/anthropic_chat_model.dart';
import 'package:walk/data/chat/mac_relay_client.dart';
import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/chat_trace.dart';

/// 진짜 TLS 서버에 붙는다 — 인증서 고정은 가짜로는 확인되지 않는다.
void main() {
  late Directory dir;
  late HttpServer server;
  late String fingerprint;
  final seen = <(String path, String? key)>[];

  String code({List<String> hosts = const ['127.0.0.1'], String? pin}) {
    final json = jsonEncode({
      'v': 1,
      'h': hosts,
      'p': server.port,
      't': 'secret',
      'c': pin ?? fingerprint,
    });
    return 'lifelog-mac.${base64Url.encode(utf8.encode(json)).replaceAll('=', '')}';
  }

  final inner = MockClient((request) async {
    return http.Response('{"data":[]}', 200, headers: {'x-from': 'direct'});
  });

  setUpAll(() async {
    dir = Directory.systemTemp.createTempSync('relay');
    final made = Process.runSync('openssl', [
      'req', '-x509', '-newkey', 'rsa:2048', '-nodes', '-days', '1',
      '-subj',
      '/CN=test',
      '-keyout',
      '${dir.path}/k.pem',
      '-out',
      '${dir.path}/c.pem', //
    ]);
    expect(made.exitCode, 0, reason: '${made.stderr}');
    final pem = File('${dir.path}/c.pem').readAsLinesSync();
    fingerprint = sha256
        .convert(base64Decode(pem.where((l) => !l.startsWith('-')).join()))
        .toString();
    server = await HttpServer.bindSecure(
      '127.0.0.1',
      0,
      SecurityContext()
        ..useCertificateChain('${dir.path}/c.pem')
        ..usePrivateKey('${dir.path}/k.pem'),
    );
    server.listen((request) async {
      seen.add((request.uri.path, request.headers.value('x-api-key')));
      await request.drain<void>();
      request.response.write(
        '{"data":[{"id":"claude-sonnet-5-6","display_name":"Claude Sonnet 5.6"}]}',
      );
      await request.response.close();
    });
  });
  setUp(seen.clear);
  tearDownAll(() async {
    await server.close(force: true);
    dir.deleteSync(recursive: true);
  });

  AnthropicChatModel model() =>
      AnthropicChatModel(inner, const NoopChatTrace());

  test('연결 코드면 맥북에 토큰만 보내 모델을 받는다', () async {
    final result = await model().listModels(code());

    expect((result as ModelListOk).models.single.id, 'claude-sonnet-5-6');
    expect(seen, [('/v1/models', 'secret')]);
  });

  test('인증서가 다르면 아무것도 보내지 않는다', () async {
    final result = await model().listModels(code(pin: '00' * 32));

    expect(result, const ModelListResult.unreachable());
    expect(seen, isEmpty);
  });

  test('첫 주소에 닿지 않으면 다음 주소로 간다', () async {
    // 127.0.0.2 는 아무도 듣지 않는다.
    final result = await model().listModels(
      code(hosts: ['127.0.0.2', '127.0.0.1']),
    );

    expect(result, isA<ModelListOk>());
  });

  test('깨진 연결 코드는 밖으로 보내지 않고 잘못된 키로 본다', () async {
    var direct = 0;
    final client = MacRelayClient(
      MockClient((_) async {
        direct++;
        return http.Response('', 200);
      }),
    );

    final response = await client.get(
      Uri.parse('https://api.anthropic.com/v1/models'),
      headers: {'x-api-key': 'lifelog-mac.broken'},
    );

    expect(response.statusCode, 401);
    expect(direct, 0);
  });

  test('API 키는 지금처럼 Claude API 로 바로 간다', () async {
    final result = await model().listModels('sk-ant-api03-abcdefgh');

    expect(result, const ModelListResult.ok([]));
    expect(seen, isEmpty);
  });
}
