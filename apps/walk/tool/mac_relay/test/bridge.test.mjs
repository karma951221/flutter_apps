import test from 'node:test';
import assert from 'node:assert/strict';
import { StreamBridge } from '../src/bridge.mjs';

const start = { type: 'message_start', message: { model: 'claude-sonnet-5-6', usage: { input_tokens: 2, output_tokens: 1 } } };
const open = (index, content_block) => ({ type: 'content_block_start', index, content_block });
const delta = (index, d) => ({ type: 'content_block_delta', index, delta: d });
const close = (index) => ({ type: 'content_block_stop', index });
const end = (stop_reason, output_tokens) => [
  { type: 'message_delta', delta: { stop_reason }, usage: { output_tokens } },
  { type: 'message_stop' },
];
const run = (bridge, events) => events.flatMap((e) => bridge.push(e));

test('답 글은 그대로 흘리고 끝을 알린다', () => {
  const b = new StreamBridge();
  const events = [start, open(0, { type: 'text', text: '' }), delta(0, { type: 'text_delta', text: '안녕' }), close(0), ...end('end_turn', 5)];
  assert.deepEqual(run(b, events), events);
  assert.equal(b.ended, 'end_turn');
});

test('폰 도구는 원래 이름으로 돌려주고 그 응답을 끝낸다', () => {
  const b = new StreamBridge();
  const out = run(b, [start, open(0, { type: 'tool_use', id: 't1', name: 'mcp__phone__wake_records', input: {} }),
    delta(0, { type: 'input_json_delta', partial_json: '{}' }), close(0), ...end('tool_use', 9)]);
  assert.equal(out[1].content_block.name, 'wake_records');
  assert.equal(b.ended, 'tool_use');
  assert.deepEqual(b.toolIds, ['t1']);
});

test('웹 검색은 벤더 검색 모양으로 보이고 답까지 한 응답으로 잇는다', () => {
  const b = new StreamBridge();
  const first = run(b, [start, open(0, { type: 'tool_use', id: 'w1', name: 'WebSearch', input: {} }),
    delta(0, { type: 'input_json_delta', partial_json: '{"query":"a"}' }), close(0), ...end('tool_use', 10)]);
  assert.equal(b.ended, null);
  assert.ok(!first.some((e) => e.type === 'message_stop' || e.type === 'message_delta'));
  assert.deepEqual([first[1].content_block.type, first[1].content_block.name], ['server_tool_use', 'web_search']);
  const second = run(b, [start, open(0, { type: 'text', text: '' }), delta(0, { type: 'text_delta', text: '답' }), close(0), ...end('end_turn', 7)]);
  assert.ok(!second.some((e) => e.type === 'message_start'));
  assert.deepEqual(second.slice(0, 3).map((e) => e.index), [1, 1, 1]);
  assert.equal(second.find((e) => e.type === 'message_delta').usage.output_tokens, 17);
  assert.equal(b.ended, 'end_turn');
});

test('폰이 모르는 내부 도구는 숨긴다', () => {
  const b = new StreamBridge();
  const out = run(b, [start, open(0, { type: 'tool_use', id: 'x', name: 'ToolSearch', input: {} }),
    delta(0, { type: 'input_json_delta', partial_json: '{}' }), close(0), ...end('tool_use', 1)]);
  assert.deepEqual(out.map((e) => e.type), ['message_start']);
  assert.equal(b.ended, null);
});
