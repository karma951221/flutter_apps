// Claude Code 의 원본 스트림 이벤트 → 폰이 읽는 Messages API 이벤트(응답 하나).
//
// Claude Code 는 웹 검색을 스스로 돌려 여러 라운드를 거친다. 폰에는 한 응답으로 이어 보이고,
// 폰이 실행할 도구(mcp__phone__*)를 부른 라운드에서만 응답을 끝낸다.

export const PHONE_PREFIX = 'mcp__phone__';

export class StreamBridge {
  /** 응답이 끝난 이유(stop_reason). 아직이면 null. */
  ended = null;
  /** 이 응답에서 폰이 실행할 도구 호출 id. */
  toolIds = [];
  #started = false;
  #next = 0;
  #output = 0;
  #index = new Map();

  push(event) {
    if (this.ended) return [];
    switch (event.type) {
      case 'message_start':
        this.#index.clear();
        if (this.#started) return [];
        this.#started = true;
        return [event];
      case 'content_block_start': {
        const block = this.#blockOf(event.content_block);
        if (!block) return [];
        const index = this.#next++;
        this.#index.set(event.index, index);
        return [{ ...event, index, content_block: block }];
      }
      case 'content_block_delta':
      case 'content_block_stop': {
        const index = this.#index.get(event.index);
        return index === undefined ? [] : [{ ...event, index }];
      }
      case 'message_delta': {
        this.#output += event.usage?.output_tokens ?? 0;
        const reason = event.delta?.stop_reason;
        if (reason === 'tool_use' && this.toolIds.length === 0) return [];
        this.pendingStop = reason ?? 'end_turn';
        return [{ ...event, usage: { ...event.usage, output_tokens: this.#output } }];
      }
      case 'message_stop':
        if (!this.pendingStop) return [];
        this.ended = this.pendingStop;
        return [event];
      default:
        return [];
    }
  }

  #blockOf(block) {
    if (block.type !== 'tool_use') return block;
    if (block.name.startsWith(PHONE_PREFIX)) {
      this.toolIds.push(block.id);
      return { type: 'tool_use', id: block.id, name: block.name.slice(PHONE_PREFIX.length), input: {} };
    }
    if (block.name === 'WebSearch') return { type: 'server_tool_use', id: block.id, name: 'web_search', input: {} };
    return null;
  }
}
