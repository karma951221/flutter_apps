#!/usr/bin/env node
// 시험용 Claude Code. 실제 2.1.358 이 내는 이벤트 모양을 흉내 낸다. 질문 글로 시나리오를 고른다.
import fs from 'node:fs';

const args = process.argv.slice(2);
const arg = (name) => args[args.indexOf(name) + 1];
const put = (o) => process.stdout.write(JSON.stringify(o) + '\n');
const se = (event) => put({ type: 'stream_event', event, parent_tool_use_id: null });
const log = process.env.HOME + '/fake.log';

if (args[0] === 'auth') {
  process.stdout.write(fs.readFileSync(process.env.HOME + '/account.json', 'utf8'));
  process.exit(0);
}
fs.appendFileSync(log, JSON.stringify({ pid: process.pid, args, env: Object.keys(process.env),
  system: fs.readFileSync(arg('--system-prompt-file'), 'utf8') }) + '\n');

const say = (text) => {
  se({ type: 'message_start', message: { model: arg('--model'), usage: { input_tokens: 2, output_tokens: 1 } } });
  se({ type: 'content_block_start', index: 0, content_block: { type: 'text', text: '' } });
  se({ type: 'content_block_delta', index: 0, delta: { type: 'text_delta', text } });
  se({ type: 'content_block_stop', index: 0 });
  se({ type: 'message_delta', delta: { stop_reason: 'end_turn' }, usage: { output_tokens: 3 } });
  se({ type: 'message_stop' });
  put({ type: 'result', subtype: 'success', is_error: false, result: text });
};
const fail = (error, text) => {
  put({ type: 'assistant', error, message: { content: [{ type: 'text', text }] } });
  put({ type: 'result', subtype: 'success', is_error: true, result: text });
};

let line = '';
process.stdin.on('end', () => process.exit(0));
process.stdin.on('data', async (d) => {
  line += d;
  if (!line.endsWith('\n')) return;
  const content = JSON.parse(line).message.content;
  line = '';
  const text = content.filter((b) => b.type === 'text').map((b) => b.text).join('\n');
  if (text.includes('도구 결과]')) return say('이어받음');
  if (text.includes('한도')) return fail('rate_limit', "You've hit your session limit");
  if (text.includes('로그인')) return fail('authentication_failed', 'Please run /login');
  if (text.includes('죽어')) process.exit(3);
  if (text.includes('멈춰')) {
    se({ type: 'message_start', message: { model: arg('--model'), usage: { input_tokens: 2, output_tokens: 1 } } });
    return;
  }
  if (text.includes('기상')) {
    const { url } = JSON.parse(fs.readFileSync(arg('--mcp-config'), 'utf8')).mcpServers.phone;
    const rpc = async (method, params) => {
      const r = await fetch(url, { method: 'POST', headers: { 'content-type': 'application/json', accept: 'application/json, text/event-stream' },
        body: JSON.stringify({ jsonrpc: '2.0', id: 1, method, params }) });
      const body = await r.text();
      const data = body.split('\n').find((l) => l.startsWith('data:'));
      return JSON.parse(data ? data.slice(5) : body).result;
    };
    const { tools } = await rpc('tools/list', {});
    se({ type: 'message_start', message: { model: arg('--model'), usage: { input_tokens: 2, output_tokens: 1 } } });
    se({ type: 'content_block_start', index: 0, content_block: { type: 'tool_use', id: 't1', name: `mcp__phone__${tools[0].name}`, input: {} } });
    se({ type: 'content_block_delta', index: 0, delta: { type: 'input_json_delta', partial_json: '{}' } });
    const pending = rpc('tools/call', { name: tools[0].name, arguments: {}, _meta: { 'claudecode/toolUseId': 't1' } });
    se({ type: 'content_block_stop', index: 0 });
    se({ type: 'message_delta', delta: { stop_reason: 'tool_use' }, usage: { output_tokens: 5 } });
    se({ type: 'message_stop' });
    const result = await pending;
    return say(`도구가 준 값: ${result.content[0].text}${result.isError ? ' (실패)' : ''}`);
  }
  say(`받음: ${text}`);
});
