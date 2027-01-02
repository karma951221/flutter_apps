// 폰에 옮겨 넣는 연결 코드. 앱의 lib/domain/chat/mac_relay_code.dart 와 같은 모양이어야 한다.

export const CODE_PREFIX = 'lifelog-mac.';

export const pairingCode = ({ hosts, port, token, fingerprint }) =>
  CODE_PREFIX + Buffer.from(JSON.stringify({ v: 1, h: hosts, p: port, t: token, c: fingerprint })).toString('base64url');

/** 폰이 닿을 수 있는 IPv4. 가상 머신용 다리 · 자동 할당(169.254) 주소는 뺀다. */
export const lanAddresses = (interfaces) =>
  Object.entries(interfaces)
    .filter(([name]) => !/^(bridge|vmnet|awdl|llw)/.test(name))
    .flatMap(([, list]) => list)
    .filter((a) => a.family === 'IPv4' && !a.internal && !a.address.startsWith('169.254.'))
    .map((a) => a.address);
