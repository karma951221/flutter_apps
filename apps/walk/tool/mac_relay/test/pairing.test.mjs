import test from 'node:test';
import assert from 'node:assert/strict';
import { pairingCode, lanAddresses } from '../src/pairing.mjs';

test('연결 코드는 앱이 읽는 모양이다', () => {
  const code = pairingCode({ hosts: ['192.168.0.5'], port: 8787, token: 'tok', fingerprint: 'ab12' });
  assert.ok(code.startsWith('lifelog-mac.'));
  assert.deepEqual(JSON.parse(Buffer.from(code.slice('lifelog-mac.'.length), 'base64url').toString()),
    { v: 1, h: ['192.168.0.5'], p: 8787, t: 'tok', c: 'ab12' });
});

test('폰이 닿을 수 있는 IPv4 만 고른다', () => {
  assert.deepEqual(lanAddresses({
    lo0: [{ family: 'IPv4', address: '127.0.0.1', internal: true }],
    en0: [{ family: 'IPv6', address: 'fe80::1', internal: false }, { family: 'IPv4', address: '192.168.0.5', internal: false }],
    bridge100: [{ family: 'IPv4', address: '192.168.64.1', internal: false }],
    en5: [{ family: 'IPv4', address: '169.254.1.2', internal: false }],
  }), ['192.168.0.5']);
});
