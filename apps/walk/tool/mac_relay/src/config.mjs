// 중계 서버 설정. 토큰이 들어 있어 본인만 읽는 파일(0600)로 둔다.
import { randomBytes } from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { accountMessages, accountProblem } from './account.mjs';

const fileOf = (dir) => path.join(dir, 'config.json');

export function loadConfig(dir) {
  return fs.existsSync(fileOf(dir)) ? JSON.parse(fs.readFileSync(fileOf(dir), 'utf8')) : null;
}

/** 지금 로그인한 [account] 를 고정한다. 개인 구독이 아니면 던진다. 토큰은 처음 한 번만 만든다. */
export function setup({ dir, account, claudePath, configDir }) {
  const problem = accountProblem(account, account?.storedLoginOrganizationUuid);
  if (problem) throw new Error(accountMessages[problem]);
  fs.mkdirSync(dir, { recursive: true, mode: 0o700 });
  const config = {
    port: 8787,
    token: randomBytes(32).toString('base64url'),
    ...loadConfig(dir),
    pinnedOrg: account.storedLoginOrganizationUuid,
    claudePath,
    configDir,
  };
  fs.writeFileSync(fileOf(dir), JSON.stringify(config, null, 2) + '\n', { mode: 0o600 });
  return config;
}
