import test, { before, after, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import https from 'node:https';
import { createRelay } from '../src/server.mjs';
import { createCertificate } from '../src/certificate.mjs';

const home = fs.mkdtempSync(path.join(os.tmpdir(), 'relay-test-'));
const pro = { loggedIn: true, authMethod: 'claude.ai', subscriptionType: 'pro', storedLoginOrganizationUuid: 'org-me' };
const setAccount = (a) => fs.writeFileSync(path.join(home, 'account.json'), JSON.stringify(a));
const runs = () => fs.existsSync(home + '/fake.log')
  ? fs.readFileSync(home + '/fake.log', 'utf8').trim().split('\n').filter(Boolean).map((l) => JSON.parse(l)) : [];
let relay, port, tls;
const logs = [];

const options = (over = {}) => ({
  tls, token: 'secret-token', pinnedOrg: 'org-me', configDir: home, workDir: home + '/work',
  claudePath: path.resolve(import.meta.dirname, 'fake_claude.mjs'), home, accountTtlMs: 0,
  toolWaitMs: 60000, maxRunning: 2, log: (l) => logs.push(l), ...over,
});
const call = (method, url, body, { token = 'secret-token', onRes, at = port } = {}) => new Promise((resolve, reject) => {
  const req = https.request({ host: '127.0.0.1', port: at, method, path: url, rejectUnauthorized: false,
    headers: { 'x-api-key': token, 'content-type': 'application/json' } }, (res) => {
    onRes?.(req, res);
    let text = '';
    res.on('data', (d) => (text += d));
    res.on('end', () => resolve({ status: res.statusCode, text,
      events: text.split('\n').filter((l) => l.startsWith('data: ')).map((l) => JSON.parse(l.slice(6))) }));
    res.on('error', reject);
  });
  req.on('error', reject);
  req.end(body && JSON.stringify(body));
});
const ask = (messages, over = {}, opt) => call('POST', '/v1/messages', { model: 'claude-sonnet-5-6', stream: true, system: '시스템 글',
  messages: typeof messages === 'string' ? [{ role: 'user', content: messages }] : messages, ...over }, opt);
const textOf = (r) => r.events.filter((e) => e.delta?.type === 'text_delta').map((e) => e.delta.text).join('');
const errorOf = (r) => JSON.parse(r.text).error;
const alive = (pid) => { try { process.kill(pid, 0); return true; } catch { return false; } };
const until = async (f) => { for (let i = 0; i < 100 && !f(); i++) await new Promise((r) => setTimeout(r, 50)); return f(); };
const tools = [{ name: 'wake_records', description: '기상', input_schema: { type: 'object', properties: {} } }];

before(async () => { tls = await createCertificate(home); relay = createRelay(options()); port = await relay.listen(0, '127.0.0.1'); });
after(async () => { await relay.close(); fs.rmSync(home, { recursive: true, force: true }); });
beforeEach(() => { setAccount(pro); fs.rmSync(home + '/fake.log', { force: true }); logs.length = 0; });

test('토큰이 틀리면 Claude 를 켜지 않고 거절한다', async () => {
  const r = await ask('안녕', {}, { token: 'nope' });
  assert.equal(r.status, 401);
  assert.equal(errorOf(r).type, 'authentication_error');
  assert.equal(runs().length, 0);
});
test('모델 목록으로 연결을 확인한다', async () => {
  const r = await call('GET', '/v1/models?limit=1000');
  assert.equal(r.status, 200);
  assert.ok(JSON.parse(r.text).data.some((m) => m.id === 'claude-sonnet-5-6'));
  assert.equal((await call('GET', '/v1/models', null, { token: 'nope' })).status, 401);
});
test('답을 Messages API 모양으로 흘린다', async () => {
  const r = await ask('안녕');
  assert.equal(r.status, 200);
  assert.equal(textOf(r), '받음: 안녕');
  assert.equal(r.events.at(-1).type, 'message_stop');
  assert.match(r.text, /^event: message_start\ndata: /);
});
test('목록에 없는 모델은 기본 모델로 답한다', async () => {
  const r = await ask('안녕', { model: 'claude-haiku-5-5' });
  assert.equal(r.events[0].message.model, 'claude-sonnet-5-6');
});
test('일기 글은 명령줄 · 로그 · 디스크에 남지 않는다', async () => {
  await ask('비밀일기', { system: '비밀시스템' });
  const [run] = runs();
  assert.equal(run.system, '비밀시스템');
  assert.ok(!JSON.stringify(run.args).includes('비밀'));
  assert.ok(!logs.join('\n').includes('비밀'));
  await until(() => fs.readdirSync(home + '/work').length === 0);
  assert.deepEqual(fs.readdirSync(home + '/work'), []);
});
test('맥북 환경의 API 키는 넘기지 않고 파일 · 명령 도구는 끈다', async () => {
  process.env.ANTHROPIC_API_KEY = 'sk-ant-should-not-leak';
  try { await ask('안녕'); } finally { delete process.env.ANTHROPIC_API_KEY; }
  const [run] = runs();
  assert.ok(!run.env.includes('ANTHROPIC_API_KEY'));
  assert.equal(run.args[run.args.indexOf('--tools') + 1], '');
});
test('웹 검색은 요청했을 때만 켠다', async () => {
  await ask('안녕', { tools: [{ type: 'web_search_20260209', name: 'web_search' }] });
  const [run] = runs();
  assert.equal(run.args[run.args.indexOf('--tools') + 1], 'WebSearch');
});
test('Team 계정이면 답하지 않는다', async () => {
  setAccount({ ...pro, subscriptionType: 'team' });
  const r = await ask('안녕');
  assert.equal(r.status, 503);
  assert.match(errorOf(r).message, /개인 구독/);
  assert.equal(runs().length, 0);
});
test('폰 도구를 부르고 결과를 받으면 같은 Claude 가 이어 답한다', async () => {
  const first = await ask('기상 시각', { tools });
  assert.equal(first.events.at(-2).delta.stop_reason, 'tool_use');
  assert.equal(first.events[1].content_block.name, 'wake_records');
  const second = await ask([{ role: 'user', content: '기상 시각' },
    { role: 'assistant', content: [{ type: 'tool_use', id: 't1', name: 'wake_records', input: {} }] },
    { role: 'user', content: [{ type: 'tool_result', tool_use_id: 't1', is_error: true, content: [{ type: 'text', text: '07:12' }] }] }], { tools });
  assert.equal(textOf(second), '도구가 준 값: 07:12 (실패)');
  assert.equal(runs().length, 1);
});
test('이어 줄 Claude 가 없으면 지난 대화로 새로 답한다', async () => {
  const r = await ask([{ role: 'user', content: '질문' },
    { role: 'assistant', content: [{ type: 'tool_use', id: 'gone', name: 'wake_records', input: {} }] },
    { role: 'user', content: [{ type: 'tool_result', tool_use_id: 'gone', content: [{ type: 'text', text: '{}' }] }] }], { tools });
  assert.equal(textOf(r), '이어받음');
});
test('구독 한도는 429 로 알린다', async () => {
  const r = await ask('한도');
  assert.equal(r.status, 429);
  assert.equal(errorOf(r).type, 'rate_limit_error');
});
test('맥북 로그인 문제를 폰의 연결 코드 문제로 알리지 않는다', async () => {
  const r = await ask('로그인');
  assert.equal(r.status, 503);
  assert.match(errorOf(r).message, /맥북/);
});
test('Claude 가 그냥 죽어도 오류로 끝난다', async () => assert.equal((await ask('죽어')).status, 502));
test('폰이 끊으면 Claude 를 끈다', async () => {
  await ask('멈춰', {}, { onRes: (req) => setTimeout(() => req.destroy(), 50) }).catch(() => {});
  const [run] = runs();
  assert.ok(await until(() => !alive(run.pid)));
});
test('결과가 오지 않는 도구 호출은 시간이 지나면 정리한다', async () => {
  const other = createRelay(options({ toolWaitMs: 100 }));
  const at = await other.listen(0, '127.0.0.1');
  await ask('기상', { tools }, { at });
  const [run] = runs();
  assert.ok(await until(() => !alive(run.pid)));
  await other.close();
});
test('동시에 너무 많으면 바쁘다고 답한다', async () => {
  const reqs = [];
  const hold = () => ask('멈춰', {}, { onRes: (req) => reqs.push(req) }).catch(() => {});
  hold(); hold();
  await until(() => reqs.length === 2);
  assert.equal((await ask('안녕')).status, 529);
  reqs.forEach((r) => r.destroy());
});
test('모양이 틀린 요청은 400', async () => {
  assert.equal((await call('POST', '/v1/messages', { messages: [] })).status, 400);
  assert.equal((await call('GET', '/etc/passwd')).status, 404);
});
