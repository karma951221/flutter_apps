import test from 'node:test';
import assert from 'node:assert/strict';
import { toClaudeInput, toolResultsOf } from '../src/prompt.mjs';

const textOf = (blocks) => blocks.filter((b) => b.type === 'text').map((b) => b.text).join('\n');

test('질문 하나는 그대로 보낸다', () => {
  assert.deepEqual(toClaudeInput([{ role: 'user', content: '안녕' }]), [{ type: 'text', text: '안녕' }]);
});

test('사진 블록은 잃지 않는다', () => {
  const image = { type: 'image', source: { type: 'base64', media_type: 'image/jpeg', data: 'AA==' } };
  const blocks = toClaudeInput([{ role: 'user', content: [image, { type: 'text', text: '뭐라고 써 있어?' }] }]);
  assert.deepEqual(blocks, [image, { type: 'text', text: '뭐라고 써 있어?' }]);
});

test('지난 대화는 누가 한 말인지와 순서를 지켜 앞에 붙인다', () => {
  const text = textOf(toClaudeInput([
    { role: 'user', content: '내 이름은 콩이야' },
    { role: 'assistant', content: [{ type: 'thinking', thinking: '비밀', signature: 's' }, { type: 'text', text: '반가워요' }] },
    { role: 'user', content: '내 이름이 뭐야?' },
  ]));
  const order = ['내 이름은 콩이야', '반가워요', '내 이름이 뭐야?'].map((s) => text.indexOf(s));
  assert.ok(order.every((i) => i >= 0) && order[0] < order[1] && order[1] < order[2], text);
  assert.ok(!text.includes('비밀'));
});

test('이어 줄 세션이 없으면 도구 결과도 글과 사진으로 남긴다', () => {
  const image = { type: 'image', source: { type: 'base64', media_type: 'image/jpeg', data: 'AA==' } };
  const blocks = toClaudeInput([
    { role: 'user', content: '언제 일어났어?' },
    { role: 'assistant', content: [{ type: 'tool_use', id: 't1', name: 'wake_records', input: { from: '2026-12-29' } }] },
    { role: 'user', content: [{ type: 'tool_result', tool_use_id: 't1', is_error: false, content: [{ type: 'text', text: '{"at":"07:12"}' }, image] }] },
  ]);
  const text = textOf(blocks);
  assert.match(text, /wake_records/);
  assert.match(text, /07:12/);
  assert.ok(blocks.includes(image));
});

test('마지막 메시지의 도구 결과만 꺼낸다', () => {
  const result = { type: 'tool_result', tool_use_id: 't1', content: [{ type: 'text', text: '{}' }] };
  assert.deepEqual(toolResultsOf([{ role: 'user', content: [result] }]), [result]);
  assert.deepEqual(toolResultsOf([{ role: 'user', content: [result] }, { role: 'user', content: '다음 질문' }]), []);
});
