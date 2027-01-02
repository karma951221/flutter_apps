// walk 앱의 Messages API 요청을 받아 이 맥북의 Claude Code(개인 구독 로그인)로 답한다.
import { createHash, timingSafeEqual } from 'node:crypto';
import fs from 'node:fs';
import http from 'node:http';
import https from 'node:https';
import { accountMessages, accountProblem, readAccount } from './account.mjs';
import { StreamBridge } from './bridge.mjs';
import { ClaudeSession, claudeEnv } from './claude_session.mjs';
import { handleMcp } from './mcp.mjs';
import { toClaudeInput, toolResultsOf } from './prompt.mjs';

/** 폰에 보이는 모델. 첫째가 기본 — 목록에 없는 모델(앱의 초안용 Haiku 등)도 이걸로 답한다. */
export const models = [
  { id: 'claude-sonnet-5-6', display_name: 'Claude Sonnet 5.6' },
  { id: 'claude-opus-5-6', display_name: 'Claude Opus 5.6' },
];
const efforts = new Set(['low', 'medium', 'high']);
const bodyLimit = 64 * 1024 * 1024;
const commitAfterMs = 10000;
const pingEveryMs = 15000;

/** Claude Code 의 오류 분류 → (상태, Messages API 오류 종류, 폰에 보일 글). */
const failures = {
  rate_limit: [429, 'rate_limit_error', 'Claude 구독 사용 한도에 닿았어요.'],
  billing_error: [402, 'billing_error', 'Claude 구독 결제를 확인해 주세요.'],
  authentication_failed: [503, 'api_error', accountMessages.signed_out],
  oauth_org_not_allowed: [503, 'api_error', accountMessages.signed_out],
  overloaded: [529, 'overloaded_error', 'Claude 가 바빠요.'],
  model_not_found: [404, 'not_found_error', '이 구독에서 쓸 수 없는 모델이에요.'],
  invalid_request: [400, 'invalid_request_error', 'Claude 가 요청을 받지 않았어요.'],
  exited: [502, 'api_error', '맥북의 Claude Code 가 답하지 못하고 끝났어요.'],
};
const failureOf = (code) => failures[code] ?? [502, 'api_error', '맥북의 Claude Code 에서 오류가 났어요.'];

const digest = (text) => createHash('sha256').update(text).digest();
const errorBody = (type, message) => JSON.stringify({ type: 'error', error: { type, message } });
const sendError = (res, status, type, message) =>
  res.writeHead(status, { 'content-type': 'application/json' }).end(errorBody(type, message));

function readBody(req, limit) {
  return new Promise((resolve, reject) => {
    const chunks = [];
    let size = 0;
    req.on('data', (chunk) => {
      size += chunk.length;
      if (size > limit) reject(new RangeError('too large'));
      else chunks.push(chunk);
    });
    req.on('end', () => resolve(Buffer.concat(chunks).toString('utf8')));
    req.on('error', reject);
  });
}

export function createRelay(options) {
  const { log } = options;
  const sessions = new Set();
  const expected = digest(options.token);
  let account = { at: -Infinity, problem: 'signed_out' };
  fs.rmSync(options.workDir, { recursive: true, force: true }); // 지난 실행이 남긴 임시 파일
  fs.mkdirSync(options.workDir, { recursive: true, mode: 0o700 });

  async function problemNow() {
    if (Date.now() - account.at < options.accountTtlMs) return account.problem;
    const status = await readAccount(options.claudePath, claudeEnv(options));
    account = { at: Date.now(), problem: accountProblem(status, options.pinnedOrg) };
    return account.problem;
  }

  const mcp = http.createServer(async (req, res) => {
    const session = [...sessions].find((s) => s.path === req.url);
    if (!session || req.method !== 'POST') return void res.writeHead(session ? 405 : 404).end();
    try {
      await handleMcp(session, JSON.parse(await readBody(req, bodyLimit)), res);
    } catch {
      if (!res.headersSent) res.writeHead(400);
      res.end();
    }
  });

  function open(body) {
    const tools = (body.tools ?? []).filter((t) => t.input_schema);
    const model = models.some((m) => m.id === body.model) ? body.model : models[0].id;
    const effort = efforts.has(body.output_config?.effort) ? body.output_config.effort : 'low';
    const session = new ClaudeSession({
      options, mcpPort: mcp.address().port, model, effort, tools,
      system: typeof body.system === 'string' ? body.system : (body.system ?? []).map((b) => b.text).join('\n'),
      webSearch: (body.tools ?? []).some((t) => String(t.type).startsWith('web_search')),
      content: toClaudeInput(body.messages),
      onClose: () => {
        clearTimeout(session.expiry);
        sessions.delete(session);
      },
    });
    sessions.add(session);
    return session;
  }

  /** 세션의 다음 응답 하나를 폰으로 흘린다. */
  function stream(session, res) {
    const started = Date.now();
    const bridge = new StreamBridge();
    let settled = false;
    const commit = () => {
      if (!res.headersSent) res.writeHead(200, { 'content-type': 'text/event-stream', 'cache-control': 'no-store' });
    };
    const commitTimer = setTimeout(commit, commitAfterMs);
    const ping = setInterval(() => res.headersSent && res.write('event: ping\ndata: {"type":"ping"}\n\n'), pingEveryMs);
    const settle = (result) => {
      settled = true;
      clearTimeout(commitTimer);
      clearInterval(ping);
      session.sink = null;
      session.waiting = false;
      log(`messages ${result} ${Date.now() - started}ms`);
    };
    session.sink = {
      event(event) {
        for (const out of bridge.push(event)) {
          commit();
          res.write(`event: ${out.type}\ndata: ${JSON.stringify(out)}\n\n`);
        }
        if (!bridge.ended) return;
        settle(bridge.ended);
        res.end();
        if (bridge.toolIds.length) {
          session.waiting = true;
          session.toolIds = bridge.toolIds;
          session.expiry = setTimeout(() => session.kill(), options.toolWaitMs);
        }
      },
      fail(code) {
        settle(`error:${code}`);
        const [status, type, message] = failureOf(code);
        if (code.startsWith('auth')) account.at = -Infinity;
        if (!res.headersSent) sendError(res, status, type, message);
        else res.end(`event: error\ndata: ${errorBody(type, message)}\n\n`);
      },
    };
    res.on('close', () => {
      if (settled) return;
      settle('aborted');
      session.kill();
    });
  }

  async function messages(req, res) {
    let body;
    try {
      body = JSON.parse(await readBody(req, bodyLimit));
    } catch (error) {
      const large = error instanceof RangeError;
      return sendError(res, large ? 413 : 400, 'invalid_request_error', large ? 'too large' : 'bad json');
    }
    if (!Array.isArray(body?.messages) || body.messages.length === 0 || body.messages.at(-1)?.role !== 'user') {
      return sendError(res, 400, 'invalid_request_error', 'messages');
    }
    const problem = await problemNow();
    if (problem) {
      log(`account ${problem}`);
      return sendError(res, 503, 'api_error', accountMessages[problem]);
    }
    if (res.destroyed) return;
    const results = toolResultsOf(body.messages);
    const waiting = results.length &&
      [...sessions].find((s) => s.waiting && s.toolIds.every((id) => results.some((r) => r.tool_use_id === id)));
    if (waiting) {
      clearTimeout(waiting.expiry);
      stream(waiting, res);
      results.forEach((r) => waiting.giveResult(r));
      return;
    }
    if ([...sessions].filter((s) => s.sink).length >= options.maxRunning) {
      return sendError(res, 529, 'overloaded_error', '맥북이 다른 요청을 처리하고 있어요.');
    }
    // 폰이 잊은 대기 세션이 쌓이지 않게 오래된 것부터 정리한다.
    [...sessions].filter((s) => s.waiting).slice(0, -options.maxRunning).forEach((s) => s.kill());
    stream(open(body), res);
  }

  const server = https.createServer({ key: options.tls.key, cert: options.tls.cert }, (req, res) => {
    const given = digest(String(req.headers['x-api-key'] ?? ''));
    if (!timingSafeEqual(given, expected)) return sendError(res, 401, 'authentication_error', '연결 코드가 맞지 않아요.');
    const { pathname } = new URL(req.url, 'https://relay');
    if (req.method === 'GET' && pathname === '/v1/models') {
      return void res.writeHead(200, { 'content-type': 'application/json' }).end(JSON.stringify({ data: models, has_more: false }));
    }
    if (req.method === 'POST' && pathname === '/v1/messages') return void messages(req, res);
    sendError(res, 404, 'not_found_error', 'not found');
  });

  const listening = (s, port, host) => new Promise((resolve, reject) => {
    s.once('error', reject);
    s.listen(port, host, () => resolve(s.address().port));
  });
  return {
    async listen(port, host) {
      await listening(mcp, 0, '127.0.0.1');
      return listening(server, port, host);
    },
    async close() {
      for (const s of sessions) s.kill();
      for (const s of [server, mcp]) {
        s.closeAllConnections();
        await new Promise((resolve) => s.close(resolve));
      }
    },
    problemNow,
  };
}
