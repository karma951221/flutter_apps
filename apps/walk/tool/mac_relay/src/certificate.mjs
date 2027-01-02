// 맥북이 스스로 만든 인증서. 폰은 연결 코드에 든 지문과 같은 인증서만 믿는다.
import { execFile } from 'node:child_process';
import { X509Certificate } from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { promisify } from 'node:util';

const run = promisify(execFile);

/** [dir] 의 인증서를 읽고, 없으면 만든다. fingerprint 는 DER 의 SHA-256(소문자 16진수). */
export async function createCertificate(dir) {
  const keyFile = path.join(dir, 'key.pem');
  const certFile = path.join(dir, 'cert.pem');
  if (!fs.existsSync(keyFile) || !fs.existsSync(certFile)) {
    await run('/usr/bin/openssl', ['req', '-x509', '-newkey', 'rsa:2048', '-nodes', '-sha256', '-days', '3650',
      '-subj', '/CN=lifelog-mac-relay', '-keyout', keyFile, '-out', certFile]);
    fs.chmodSync(keyFile, 0o600);
  }
  const cert = fs.readFileSync(certFile);
  return {
    key: fs.readFileSync(keyFile),
    cert,
    fingerprint: new X509Certificate(cert).fingerprint256.replaceAll(':', '').toLowerCase(),
  };
}
