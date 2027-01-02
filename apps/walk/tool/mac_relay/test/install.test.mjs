import test from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { loadConfig, setup } from '../src/config.mjs';
import { launchAgentPlist } from '../src/launch_agent.mjs';

const temp = () => fs.mkdtempSync(path.join(os.tmpdir(), 'relay install '));
const pro = { loggedIn: true, authMethod: 'claude.ai', subscriptionType: 'pro', storedLoginOrganizationUuid: 'org-me' };

test('처음 설정하면 그 계정을 고정하고 본인만 읽는 파일에 둔다', () => {
  const dir = temp();
  setup({ dir, account: pro, claudePath: '/c', configDir: '/cfg' });
  assert.equal(loadConfig(dir).pinnedOrg, 'org-me');
  assert.ok(loadConfig(dir).token.length >= 32);
  assert.equal(fs.statSync(path.join(dir, 'config.json')).mode & 0o777, 0o600);
});
test('다시 설정해도 폰에 넣은 연결 코드는 그대로다', () => {
  const dir = temp();
  setup({ dir, account: pro, claudePath: '/c', configDir: '/cfg' });
  const { token } = loadConfig(dir);
  setup({ dir, account: pro, claudePath: '/c2', configDir: '/cfg' });
  assert.equal(loadConfig(dir).token, token);
  assert.equal(loadConfig(dir).claudePath, '/c2');
});
test('Team 계정으로는 설정하지 않는다', () => {
  const dir = temp();
  assert.throws(() => setup({ dir, account: { ...pro, subscriptionType: 'team' }, claudePath: '/c', configDir: '/cfg' }), /개인 구독/);
  assert.equal(loadConfig(dir), null);
});
test('launchd 설정은 빈칸 · 특수문자가 든 경로도 그대로 읽힌다', () => {
  const file = path.join(temp(), 'a.plist');
  fs.writeFileSync(file, launchAgentPlist({ nodePath: '/n & n/node', script: '/A B/relay.mjs', logFile: '/A B/x.log', path: '/bin' }));
  const read = JSON.parse(execFileSync('plutil', ['-convert', 'json', '-o', '-', file]));
  assert.deepEqual(read.ProgramArguments, ['/usr/bin/caffeinate', '-s', '/n & n/node', '/A B/relay.mjs', 'run']);
  assert.deepEqual([read.RunAtLoad, read.KeepAlive], [true, true]);
});
