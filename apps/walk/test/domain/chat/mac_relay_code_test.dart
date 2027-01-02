import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/api_key_mask.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/mac_relay_code.dart';

void main() {
  final fingerprint = 'ab' * 32;
  String code(Object? json) =>
      'lifelog-mac.${base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '')}';
  Map<String, Object?> valid() => {
    'v': 1,
    'h': ['192.168.0.5', '100.64.0.1'],
    'p': 8787,
    't': 'secret',
    'c': fingerprint,
  };

  test('맥북이 만든 연결 코드를 읽는다', () {
    final parsed = MacRelayCode.tryParse(code(valid()))!;

    expect(parsed.hosts, ['192.168.0.5', '100.64.0.1']);
    expect(parsed.port, 8787);
    expect(parsed.token, 'secret');
    expect(parsed.fingerprint, fingerprint);
  });

  test('모양이 어긋난 코드는 읽지 않는다', () {
    for (final bad in [
      'sk-ant-api03-abcd',
      'lifelog-mac.%%%',
      code('글'),
      code(valid()..['v'] = 2),
      code(valid()..['h'] = <String>[]),
      code(valid()..['p'] = 'x'),
      code(valid()..['t'] = ''),
      code(valid()..['c'] = 'short'),
    ]) {
      expect(MacRelayCode.tryParse(bad), isNull, reason: bad);
    }
  });

  test('toString 에 토큰이 없다', () {
    expect(
      '${MacRelayCode.tryParse(code(valid()))}',
      isNot(contains('secret')),
    );
  });

  test('연결 코드는 Claude 연결로 보고 가려서 보인다', () {
    final text = code(valid());

    expect(vendorOfKey(text), ChatVendor.anthropic);
    expect(maskApiKey(ChatVendor.anthropic, text), startsWith('lifelog-mac.'));
    expect(maskApiKey(ChatVendor.anthropic, text), endsWith('••••'));
    expect(maskApiKey(ChatVendor.anthropic, text).length, lessThan(22));
  });
}
