// Claude Code 프로세스 하나. 폰이 도구를 실행하는 동안 살아서 결과를 기다린다.
import { spawn } from 'node:child_process';
import { randomBytes } from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';

/** Claude Code 에 넘길 환경. API 키 · 다른 계정 설정이 섞이지 않게 필요한 것만 고른다. */
export const claudeEnv = ({ home, configDir, user }) => ({
  HOME: home,
  USER: user ?? process.env.USER ?? '',
  PATH: process.env.PATH ?? '/usr/bin:/bin',
  CLAUDE_CONFIG_DIR: configDir,
  CLAUDE_CODE_DISABLE_BACKGROUND_TASKS: '1',
  CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC: '1',
  ENABLE_TOOL_SEARCH: 'false',
  MCP_TOOL_TIMEOUT: '900000',
});

export class ClaudeSession {
  /** 이벤트 · 오류를 받을 곳. 응답마다 바뀐다. */
  sink = null;
  closed = false;
  path = `/mcp/${randomBytes(16).toString('hex')}`;
  #calls = new Map();
  #failure = null;

  constructor({ options, mcpPort, model, effort, system, tools, webSearch, content, onClose }) {
    this.tools = tools;
    this.onClose = onClose;
    this.dir = fs.mkdtempSync(path.join(options.workDir, 'run-'));
    const file = (name, text) => {
      const at = path.join(this.dir, name);
      fs.writeFileSync(at, text, { mode: 0o600 });
      return at;
    };
    const servers = tools.length ? { phone: { type: 'http', url: `http://127.0.0.1:${mcpPort}${this.path}` } } : {};
    const allowed = [tools.length && 'mcp__phone', webSearch && 'WebSearch'].filter(Boolean);
    this.proc = spawn(options.claudePath, [
      '-p', '--model', model, '--effort', effort,
      '--tools', webSearch ? 'WebSearch' : '',
      ...(allowed.length ? ['--allowedTools', allowed.join(',')] : []),
      '--permission-prompts', 'none',
      '--setting-sources', '', '--strict-mcp-config', '--mcp-config', file('mcp.json', JSON.stringify({ mcpServers: servers })),
      '--disable-slash-commands', '--no-session-persistence',
      '--system-prompt-file', file('system.txt', system),
      '--input-format', 'stream-json', '--output-format', 'stream-json', '--verbose', '--include-partial-messages',
    ], { cwd: this.dir, env: claudeEnv(options), stdio: ['pipe', 'pipe', 'ignore'] });
    this.proc.on('error', () => this.#exited());
    this.proc.on('close', () => this.#exited());
    this.proc.stdin.on('error', () => {});
    let rest = '';
    this.proc.stdout.setEncoding('utf8');
    this.proc.stdout.on('data', (chunk) => {
      const lines = (rest + chunk).split('\n');
      rest = lines.pop();
      for (const line of lines) this.#line(line);
    });
    this.proc.stdin.write(JSON.stringify({ type: 'user', message: { role: 'user', content } }) + '\n');
  }

  #line(line) {
    let message;
    try {
      message = JSON.parse(line);
    } catch {
      return;
    }
    if (message.type === 'stream_event' && !message.parent_tool_use_id) this.sink?.event(message.event);
    else if (message.type === 'assistant' && message.error) this.#failure = message.error;
    else if (message.type === 'result') {
      if (message.is_error) this.sink?.fail(this.#failure ?? 'unknown');
      this.proc.stdin.end();
      this.#stopSoon();
    }
  }

  #stopSoon() {
    setTimeout(() => this.proc.kill('SIGKILL'), 3000).unref();
  }

  #exited() {
    if (this.closed) return;
    this.closed = true;
    for (const call of this.#calls.values()) call.resolve(null);
    fs.rmSync(this.dir, { recursive: true, force: true });
    this.sink?.fail('exited');
    this.onClose();
  }

  #call(id) {
    let call = this.#calls.get(id);
    if (!call) {
      call = {};
      call.promise = new Promise((resolve) => (call.resolve = resolve));
      this.#calls.set(id, call);
    }
    return call;
  }

  /** Claude 가 도구를 불렀다 — 폰의 결과를 기다린다. 끝나 버리면 null. */
  waitForResult(id) {
    return this.#call(id).promise;
  }

  giveResult(result) {
    this.#call(result.tool_use_id).resolve(result);
  }

  kill() {
    if (this.closed) return;
    this.proc.kill('SIGTERM');
    this.#stopSoon();
  }
}
