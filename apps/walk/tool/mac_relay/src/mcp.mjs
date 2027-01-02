// Claude Code 가 폰의 도구를 부르는 창구(이 맥북 안에서만 열린다). 실행은 폰이 한다.

const toMcpContent = (content) =>
  (typeof content === 'string' ? [{ type: 'text', text: content }] : content ?? []).map((part) => {
    if (part.type === 'text') return { type: 'text', text: part.text };
    const { media_type: mimeType, data } = part.source;
    if (part.type === 'image') return { type: 'image', data, mimeType };
    return { type: 'resource', resource: { uri: 'phone://document', mimeType, blob: data } };
  });

export async function handleMcp(session, message, res) {
  const { id, method, params } = message;
  if (id === undefined) return void res.writeHead(202).end();
  const reply = (body) => JSON.stringify({ jsonrpc: '2.0', id, ...body });
  const json = (body) => res.writeHead(200, { 'content-type': 'application/json' }).end(reply(body));
  switch (method) {
    case 'initialize':
      return json({ result: { protocolVersion: params.protocolVersion, capabilities: { tools: {} }, serverInfo: { name: 'phone', version: '1' } } });
    case 'ping':
      return json({ result: {} });
    case 'tools/list':
      return json({ result: { tools: session.tools.map((t) => ({ name: t.name, description: t.description, inputSchema: t.input_schema })) } });
    case 'tools/call': {
      // 폰에서 사람이 확인하는 동안 오래 걸릴 수 있다 — 연결이 살아 있음을 알린다.
      res.writeHead(200, { 'content-type': 'text/event-stream' });
      res.write(': wait\n\n');
      const alive = setInterval(() => res.write(': wait\n\n'), 15000);
      const result = await session.waitForResult(params._meta?.['claudecode/toolUseId']);
      clearInterval(alive);
      const body = result
        ? { result: { content: toMcpContent(result.content), isError: result.is_error === true } }
        : { error: { code: -32000, message: 'closed' } };
      return void res.end(`event: message\ndata: ${reply(body)}\n\n`);
    }
    default:
      return json({ error: { code: -32601, message: 'method not found' } });
  }
}
