// Messages API 의 messages → Claude Code 에 넣을 사용자 메시지 하나의 content 블록.
//
// Claude Code 는 지난 assistant 턴을 그대로 받지 않는다. 지난 대화는 글로 풀어 앞에 붙이고,
// 사진 · PDF 블록은 제자리에 그대로 둔다.

const blocksOf = (content) =>
  typeof content === 'string' ? [{ type: 'text', text: content }] : Array.isArray(content) ? content : [];

const isMedia = (block) => block?.type === 'image' || block?.type === 'document';

/** 마지막 메시지에 담긴 도구 결과. 없으면 빈 배열. */
export function toolResultsOf(messages) {
  const last = messages.at(-1);
  if (last?.role !== 'user') return [];
  return blocksOf(last.content).filter((b) => b?.type === 'tool_result');
}

function transcriptOf(message) {
  const who = message.role === 'assistant' ? '도우미' : '사용자';
  const out = [];
  for (const block of blocksOf(message.content)) {
    if (block.type === 'text') out.push({ type: 'text', text: `[${who}] ${block.text}` });
    else if (isMedia(block)) out.push(block);
    else if (block.type === 'tool_use') {
      out.push({ type: 'text', text: `[도구 호출] ${block.name} ${JSON.stringify(block.input ?? {})}` });
    } else if (block.type === 'tool_result') {
      for (const part of blocksOf(block.content)) {
        if (part.type === 'text') out.push({ type: 'text', text: `[도구 결과${block.is_error ? ' · 실패' : ''}] ${part.text}` });
        else if (isMedia(part)) out.push(part);
      }
    }
  }
  return out;
}

export function toClaudeInput(messages) {
  const last = messages.at(-1);
  const resumed = toolResultsOf(messages).length > 0;
  if (messages.length === 1 && !resumed) return blocksOf(last.content);
  if (resumed) {
    return [
      { type: 'text', text: '아래는 지금까지의 대화와 도구 결과다.' },
      ...messages.flatMap(transcriptOf),
      { type: 'text', text: '위 도구 결과를 써서 사용자의 마지막 질문에 이어서 답하라.' },
    ];
  }
  return [
    { type: 'text', text: '아래는 지금까지의 대화다.' },
    ...messages.slice(0, -1).flatMap(transcriptOf),
    { type: 'text', text: '대화는 여기까지다. 이제 사용자의 다음 말에 답하라.' },
    ...blocksOf(last.content),
  ];
}
