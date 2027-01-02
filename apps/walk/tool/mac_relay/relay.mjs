#!/usr/bin/env node
// walk 맥북 중계 서버 명령. 사용법은 README.md.
import { execFileSync, spawnSync } from 'node:child_process';
import fs from 'node:fs';
import https from 'node:https';
import os from 'node:os';
import path from 'node:path';
import { accountMessages, accountProblem, readAccount } from './src/account.mjs';
import { createCertificate } from './src/certificate.mjs';
import { claudeEnv } from './src/claude_session.mjs';
import { loadConfig, setup } from './src/config.mjs';
import { LABEL, launchAgentPlist } from './src/launch_agent.mjs';
import { lanAddresses, pairingCode } from './src/pairing.mjs';
import { createRelay } from './src/server.mjs';

const home = os.homedir();
const dir = path.join(home, 'Library/Application Support/lifelog-relay');
const logFile = path.join(dir, 'relay.log');
const plistFile = path.join(home, 'Library/LaunchAgents', `${LABEL}.plist`);
const domain = `gui/${process.getuid()}`;
const defaultConfigDir = path.join(dir, 'claude');
const claudeFromPath = () => execFileSync('/usr/bin/which', ['claude'], { encoding: 'utf8' }).trim();
const optionOf = (name) => (process.argv.includes(name) ? process.argv[process.argv.indexOf(name) + 1] : undefined);
const launchctl = (...args) => spawnSync('launchctl', args, { encoding: 'utf8' });
const need = () => loadConfig(dir) ?? fail('아직 설정하지 않았어요. 먼저 `node relay.mjs install` 을 실행하세요.');

function fail(message) {
  console.error(message);
  process.exit(1);
}

const commands = {
  /** 중계 전용 폴더에 개인 계정으로 로그인한다(브라우저가 열린다). */
  login() {
    fs.mkdirSync(defaultConfigDir, { recursive: true, mode: 0o700 });
    process.exit(spawnSync(claudeFromPath(), ['auth', 'login'], { env: claudeEnv({ home, configDir: defaultConfigDir }), stdio: 'inherit' }).status ?? 1);
  },

  async install() {
    const configDir = path.resolve(optionOf('--config-dir') ?? loadConfig(dir)?.configDir ?? defaultConfigDir);
    const claudePath = claudeFromPath();
    const account = await readAccount(claudePath, claudeEnv({ home, configDir }));
    try {
      setup({ dir, account, claudePath, configDir });
    } catch (error) {
      fail(`${error.message}\n\`node relay.mjs login\` 으로 개인 계정에 로그인한 뒤 다시 실행하세요.`);
    }
    await createCertificate(dir);
    // 저장소 폴더가 사라지거나 바뀌어도 돌도록 복사본을 실행한다.
    const app = path.join(dir, 'app');
    fs.rmSync(app, { recursive: true, force: true });
    for (const name of ['relay.mjs', 'package.json', 'src']) {
      fs.cpSync(path.join(import.meta.dirname, name), path.join(app, name), { recursive: true });
    }
    fs.mkdirSync(path.dirname(plistFile), { recursive: true });
    fs.writeFileSync(plistFile, launchAgentPlist({
      nodePath: fs.realpathSync(process.execPath), script: path.join(app, 'relay.mjs'), logFile,
      path: '/usr/bin:/bin:/usr/sbin:/sbin',
    }));
    launchctl('bootout', `${domain}/${LABEL}`);
    let started;
    for (let i = 0; i < 10; i++) {
      started = launchctl('bootstrap', domain, plistFile);
      if (started.status === 0) break;
      await new Promise((r) => setTimeout(r, 500)); // 방금 내린 작업이 정리되기를 기다린다
    }
    if (started.status !== 0) fail(`백그라운드 등록 실패: ${started.stderr}`);
    await new Promise((r) => setTimeout(r, 2000));
    await commands.status();
  },

  uninstall() {
    launchctl('bootout', `${domain}/${LABEL}`);
    fs.rmSync(plistFile, { force: true });
    console.log(`백그라운드 실행을 껐어요. 설정은 남아 있어요: ${dir}`);
  },

  async status() {
    const config = need();
    const { fingerprint } = await createCertificate(dir);
    const up = await new Promise((resolve) => {
      const req = https.get({ host: '127.0.0.1', port: config.port, path: '/v1/models', rejectUnauthorized: false, timeout: 3000,
        headers: { 'x-api-key': config.token } }, (res) => {
        res.resume();
        resolve(res.statusCode === 200 &&
          res.socket.getPeerCertificate().fingerprint256.replaceAll(':', '').toLowerCase() === fingerprint);
      });
      req.on('error', () => resolve(false));
      req.on('timeout', () => req.destroy());
    });
    const account = await readAccount(config.claudePath, claudeEnv({ home, configDir: config.configDir }));
    const problem = accountProblem(account, config.pinnedOrg);
    console.log(`서버: ${up ? '켜짐' : '꺼짐'} (포트 ${config.port})`);
    console.log(`자동 실행: ${launchctl('print', `${domain}/${LABEL}`).status === 0 ? '등록됨' : '꺼짐'}`);
    console.log(`계정: ${problem ? accountMessages[problem] : `개인 ${account.subscriptionType} 구독`}`);
    if (account?.loginExpiresAt) console.log(`로그인 만료: ${account.loginExpiresAt.slice(0, 10)}`);
    console.log(`주소: ${lanAddresses(os.networkInterfaces()).join(', ') || '네트워크 없음'}`);
    if (!up || problem) process.exitCode = 1;
  },

  /** 폰에 넣을 연결 코드를 QR 그림으로 연다. 코드는 비밀번호와 같다. */
  async pair() {
    const config = need();
    const { fingerprint } = await createCertificate(dir);
    const extra = optionOf('--host');
    const hosts = [...lanAddresses(os.networkInterfaces()), ...(extra ? [extra] : [])];
    if (!hosts.length) fail('네트워크에 연결돼 있지 않아요.');
    const code = pairingCode({ hosts, port: config.port, token: config.token, fingerprint });
    if (process.argv.includes('--text')) return void console.log(code);
    const file = path.join(dir, 'pair.png');
    fs.writeFileSync(file, '', { mode: 0o600 });
    const made = spawnSync('osascript', ['-l', 'JavaScript', '-'], { encoding: 'utf8', input: `
      ObjC.import('AppKit'); ObjC.import('CoreImage');
      const f = $.CIFilter.filterWithName('CIQRCodeGenerator');
      f.setValueForKey($(${JSON.stringify(code)}).dataUsingEncoding(4), 'inputMessage');
      const big = f.outputImage.imageByApplyingTransform($.CGAffineTransformMakeScale(8, 8));
      const rep = $.NSBitmapImageRep.alloc.initWithCIImage(big);
      rep.representationUsingTypeProperties(4, $({})).writeToFileAtomically(${JSON.stringify(file)}, true);` });
    if (made.status !== 0) fail('QR 을 만들지 못했어요. `node relay.mjs pair --text` 로 글자를 보세요.');
    fs.chmodSync(file, 0o600);
    execFileSync('open', [file]);
    console.log('QR 을 열었어요. 폰 카메라로 읽어 복사한 뒤 앱의 키 입력칸에 붙여 넣으세요.');
  },

  async run() {
    const config = need();
    if (fs.existsSync(logFile) && fs.statSync(logFile).size > 1024 * 1024) fs.truncateSync(logFile);
    const log = (line) => console.log(`${new Date().toISOString()} ${line}`);
    const relay = createRelay({
      ...config, tls: await createCertificate(dir), home, workDir: path.join(dir, 'work'),
      accountTtlMs: 60000, toolWaitMs: 600000, maxRunning: 3, log,
    });
    await relay.listen(config.port, '0.0.0.0');
    log(`started ${(await relay.problemNow()) ?? 'ok'}`);
    for (const signal of ['SIGTERM', 'SIGINT']) process.on(signal, async () => {
      await relay.close();
      process.exit(0);
    });
  },
};

const command = commands[process.argv[2]];
if (!command) fail('사용법: node relay.mjs <login | install | status | pair | uninstall>');
await command();
