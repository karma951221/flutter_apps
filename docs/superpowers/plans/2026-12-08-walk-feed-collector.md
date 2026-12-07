# 걷기 피드 1단계 — 수집기 · 판단기 · 품질 관문 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 로컬 Supabase 위 Edge Function 이 실베를 수집해 Ollama 로 "웃긴가"를 판단해 쌓고, 50개 판단 결과 표를 사용자에게 보여 품질을 확인받는다.

**Architecture:** `supabase/functions/lifelog-feed-collect/` 한 함수가 호출마다 "목록 수집 한 번 + 판단 몇 개"만 하고 끝난다. 진행은 `lifelog_feed_posts.status` 로 이어진다. 소스(`FeedSource`) · 판단기(`FeedJudge`) · 저장(`FeedStore`)은 인터페이스 뒤에 있고, 파이프라인은 이 셋만 안다. 앱(피드 탭)은 이 계획 밖이다 — 품질 관문(Task 6) 통과 뒤 별도 계획.

**Tech Stack:** Deno 2(Supabase edge runtime) · TypeScript · `jsr:@supabase/supabase-js@2` · deno-dom(WASM) · Ollama HTTP API · Postgres 마이그레이션 · Python 3 검증 스크립트.

**Spec:** [docs/superpowers/specs/2026-12-08-walk-feed-design.md](../specs/2026-12-08-walk-feed-design.md)

## Global Constraints

- 테이블 접두사 `lifelog_feed_`(pawlog `walk_posts` 와 구분). 함수 이름 `lifelog-feed-collect`.
- 스키마는 `supabase migration new` 로만, 같은 커밋에서 [schema.md](../../../apps/trader/docs/schema.md) 새 절(§20) 갱신. 검증 스크립트 `supabase/tests/lifelog_feed_check.py`.
- 1단계 권한: anon 은 `lifelog_feed_posts` 읽기, `lifelog_feed_reactions` 읽기 · 쓰기. 원격 `db push` 없음 — 원격 전 인증 + RLS 전환이 첫 작업이라고 schema.md 에 적는다.
- cron 등록은 마이그레이션이 아니라 `supabase/scripts/lifelog_feed_cron.sql`.
- 판단기 선택은 환경변수 `FEED_JUDGE=ollama|claude|rules`(기본 `rules`). 모델 `FEED_JUDGE_MODEL`. Ollama 주소 `OLLAMA_URL`(로컬 기본 `http://host.docker.internal:11434`).
- 디시 요청: 모바일 UA(PC 목록 요청만 데스크톱 UA — 모바일 UA 는 302), 요청 사이 최소 1000ms, 호출당 목록 1쪽, 이미지 요청에 `Referer: https://m.dcinside.com/`. 이미지는 저장하지 않는다.
- 유해 글 거르기 없음. 판단은 "웃긴가"만.
- 진행 상태는 [walk status](../../../apps/walk/docs/status.md) 에만. feature 문서는 `apps/walk/docs/features/feed/`.

## Review Focus

- 목록과 본문 사이에 글이 지워짐(404 · 리다이렉트) → 그 글만 `gone`, 다시 시도하지 않고 나머지는 계속. (Task 5)
- 모델이 JSON 이 아닌 답 · 범위 밖 `funny` · 모르는 `types` 를 냄 → 고칠 수 있으면 고쳐(clamp · 버림) 저장, 못 고치면 그 글만 `judge_failed` + `attempts+1`. (Task 4)
- Ollama 가 꺼져 있거나 모델이 없음 → 글의 `attempts` 를 깎지 않고 `collected` 로 두며, 응답에 원인을 담는다. (Task 5)
- 디시가 막거나(403 · 429) 마크업이 바뀌어 목록이 0행 → 함수가 죽지 않고 쌓인 글 판단은 계속하며 응답에 `listError` 를 남긴다. (Task 5)
- 짤이 많거나 큼 · 이미지 요청 실패 → 앞 3장, 5MB 넘는 것 제외, 실패하면 글만으로 판단. (Task 4)

---

### Task 1: 함수 뼈대 · 설정 · 착수 문서

**Files:**
- Create: `supabase/functions/lifelog-feed-collect/deno.json` — imports(supabase-js, deno-dom, `@std/assert`) · `test` 태스크
- Create: `supabase/functions/lifelog-feed-collect/config.ts`
- Create: `supabase/functions/lifelog-feed-collect/.env.example`(`FEED_JUDGE=ollama` · `FEED_JUDGE_MODEL=` · `OLLAMA_URL=http://host.docker.internal:11434`); `.env` 는 `.gitignore` 에
- Create: `apps/walk/docs/features/feed/plan.md`(착수: 스펙 링크 · 1단계 범위 · 품질 관문), `apps/walk/docs/status.md` 에 '피드' 절 추가
- Test: `supabase/functions/lifelog-feed-collect/config_test.ts`

**Interfaces:**
- Produces: `type FeedConfig = { judge: "ollama"|"claude"|"rules"; judgeModel: string|null; ollamaUrl: string; anthropicKey: string|null; sources: string[]; judgeBatch: number; timeBudgetMs: number; maxAttempts: number; requestGapMs: number }`, `function loadConfig(env: (k: string) => string|undefined): FeedConfig`

- [ ] **Step 1:** deno 가 없으면 `brew install deno`. `deno --version` 이 2.x 인지 확인.
- [ ] **Step 2: 실패하는 테스트** — `config_test.ts`
  - 빈 env → `{judge:"rules", judgeModel:null, ollamaUrl:"http://host.docker.internal:11434", sources:["dc_best"], judgeBatch:5, timeBudgetMs:120000, maxAttempts:3, requestGapMs:1000}`
  - `FEED_JUDGE=claude` 인데 `ANTHROPIC_API_KEY` 없음 → `judge:"rules"` 로 내려간다
  - `FEED_JUDGE=bogus` → `"rules"`; `FEED_SOURCES="dc_best, x"` → `["dc_best","x"]`
- [ ] **Step 3:** `deno test` → FAIL(모듈 없음).
- [ ] **Step 4:** `config.ts` 구현. 숫자 env 는 양의 정수 아니면 기본값.
- [ ] **Step 5:** `cd supabase/functions/lifelog-feed-collect && deno test` → PASS.
- [ ] **Step 6: Commit** `feat(walk-feed): 수집 함수 뼈대 · 설정`

### Task 2: 테이블 마이그레이션 · schema.md · 권한 검사

**Files:**
- Create: `supabase migration new lifelog_feed` → `supabase/migrations/<ts>_lifelog_feed.sql`
- Modify: `apps/trader/docs/schema.md` — §20 `lifelog_feed_*` 추가, §1 관계 표에 한 줄
- Create: `supabase/tests/lifelog_feed_check.py`(기존 `walk_posts_rls_check.py` 의 `call` 패턴)

**Interfaces:**
- Produces(테이블):
  - `lifelog_feed_posts(source_id text, post_no bigint, title text not null, board text, url text not null, posted_at timestamptz, upvotes int, comment_count int, thumbnail_url text, body_text text, image_urls text[] not null default '{}', best_comments jsonb not null default '[]', status text not null default 'collected' check (status in ('collected','judged','judge_failed','gone')), funny real check (funny between 0 and 1), types text[] not null default '{}', tags text[] not null default '{}', reason text, judge text, attempts int not null default 0, judged_at timestamptz, created_at timestamptz not null default now(), primary key (source_id, post_no))` + 인덱스 `(status, created_at desc)`, `(funny desc) where status='judged'`
  - `lifelog_feed_reactions(source_id, post_no, liked bool not null default false, bookmarked bool not null default false, seen_at timestamptz, updated_at timestamptz not null default now(), primary key(...), foreign key → posts on delete cascade)`
  - `lifelog_feed_taste(id int primary key default 1 check (id = 1), summary text, liked_count int not null default 0, updated_at timestamptz not null default now())`
- RLS 켜고: anon/authenticated `select` posts · taste; anon/authenticated `select, insert, update` reactions. 쓰기(posts · taste)는 service_role 만. GRANT 는 기존 마이그레이션 관례대로 명시.

- [ ] **Step 1: 실패하는 검사** — `lifelog_feed_check.py` 가 판정: (a) service 로 posts 삽입 성공 (b) anon 으로 posts 읽기 성공 (c) anon 으로 posts 삽입 · 수정 거부 (d) anon 으로 reactions upsert 성공 · 읽기 성공 (e) anon 으로 taste 쓰기 거부 (f) 없는 글에 reaction → 거부(FK) (g) `funny=1.5` → 거부(CHECK). 끝에 만든 행 정리.
- [ ] **Step 2:** `supabase db reset` 전 실행 → FAIL(테이블 없음).
- [ ] **Step 3:** 마이그레이션 작성(머리 주석: 의도 · 1단계 권한 · "원격 반영 금지, 원격 전 인증 + RLS 전환" · schema.md §20 링크).
- [ ] **Step 4:** `supabase db reset && python3 supabase/tests/lifelog_feed_check.py` → 모두 PASS.
- [ ] **Step 5:** schema.md §20 작성(열 · 상태 전이 · 권한 · 원격 전환 TODO). `cd apps/trader && flutter test test/convention` → PASS(문서 링크).
- [ ] **Step 6: Commit** `feat(walk-feed): lifelog_feed 테이블 · 권한 검사`

### Task 3: 실베 소스 · 파서

**Files:**
- Create: `supabase/functions/lifelog-feed-collect/sources/source.ts`, `sources/dc_parser.ts`, `sources/dc_best.ts`, `sources/http.ts`(UA · 간격 · 타임아웃 10s 를 지키는 `fetchText`)
- Create fixtures: `sources/testdata/dcbest_list_pc.html`(실제 목록을 받아 3행만 남김, 공지 · 광고 행 1개 포함), `sources/testdata/dcbest_post_m.html`(본문 · 이미지 2장), 댓글 응답 fixture 1개
- Test: `sources/dc_parser_test.ts`, `sources/dc_best_test.ts`

**Interfaces:**
- Produces:
  ```ts
  export type ListItem = { sourceId: string; postNo: number; title: string; board: string | null; url: string;
    postedAt: string | null; upvotes: number; commentCount: number; thumbnailUrl: string | null };
  export type BestComment = { text: string; replies: number };   // 디시 댓글엔 추천이 없어 답글 수
  export type PostDetail = { bodyText: string; imageUrls: string[]; bestComments: BestComment[] };
  export class PostGoneError extends Error {}
  export interface FeedSource { readonly id: string; readonly imageHeaders: Record<string, string>;
    fetchList(page: number): Promise<ListItem[]>; fetchDetail(postNo: number): Promise<PostDetail>; }
  export function parseDcList(html: string, sourceId: string): ListItem[];
  export function parseDcDetail(html: string): Omit<PostDetail, "bestComments">;
  export function parseDcComments(raw: string): BestComment[];   // 응답 형식은 Step 1 에서 정한다
  export function createSources(cfg: FeedConfig, fetchText?: FetchText): FeedSource[];  // id → 구현
  ```
- `DcBestSource` 는 `DcGallerySource(galleryId)` 의 특수형이 아니어도 되지만, 파서는 갤러리 id 를 받지 않는 순수 함수로 둔다(재사용).

- [ ] **Step 1: 조사** — 베스트 댓글을 가져오는 경로를 확인한다(모바일 본문 페이지에 박혀 있는지, 별도 요청인지). 정한 경로 · 형식을 `dc_parser.ts` 머리 주석에 적는다. 베스트 댓글 = 첫 댓글 페이지에서 추천 많은 순 5개(디시콘 · 이미지 댓글 제외, 빈 글 제외).
- [ ] **Step 2: 실패하는 테스트**
  - `parseDcList` → 공지 · 광고 행 빼고 3행. 첫 행 `postNo`, `board:"부갤"`(`[부갤]` 대괄호 제거), `title` 에 말머리 없음, `postedAt` 은 `title` 속성 ISO, `upvotes` · `commentCount` 숫자, `url = "https://m.dcinside.com/board/dcbest/<no>"`
  - `parseDcDetail` → `imageUrls` 는 `data-original` 값 2개(`&amp;` 풀림), `bodyText` 에 스크립트 · 광고 문구 없음, 연속 공백 줄 하나로
  - `parseDcComments` → 최대 5개, 추천 내림차순
  - `parseDcList("<html></html>")` → `[]`(던지지 않음)
  - `DcBestSource.fetchDetail` 이 404 를 받으면 `PostGoneError`
  - `fetchText` 두 번 연속 호출 사이 간격 ≥ `requestGapMs`(가짜 시계)
- [ ] **Step 3:** `deno test sources/` → FAIL.
- [ ] **Step 4:** 구현(deno-dom). `imageHeaders = { Referer: "https://m.dcinside.com/" }`.
- [ ] **Step 5:** `deno test` → PASS.
- [ ] **Step 6: Commit** `feat(walk-feed): 실베 소스 · 파서`

### Task 4: 판단기 — 인터페이스 · rules · ollama · claude

**Files:**
- Create: `judges/judge.ts`, `judges/prompt.ts`, `judges/parse.ts`, `judges/rules.ts`, `judges/ollama.ts`, `judges/claude.ts`, `judges/images.ts`
- Test: `judges/parse_test.ts`, `judges/rules_test.ts`, `judges/ollama_test.ts`, `judges/claude_test.ts`, `judges/images_test.ts`

**Interfaces:**
- Consumes: `BestComment`, `FeedConfig`
- Produces:
  ```ts
  export const FUNNY_TYPES = ["짤", "댓글", "반전", "동물", "공감", "상황", "드립", "기타"] as const;
  export type JudgeImage = { mime: string; base64: string };
  export type JudgeInput = { key: string; title: string; board: string | null; bodyText: string;
    bestComments: BestComment[]; images: JudgeImage[] };
  export type Judgement = { key: string; funny: number; types: string[]; tags: string[]; reason: string };
  export class JudgeUnavailableError extends Error {}   // 서버 꺼짐 · 모델 없음 · 키 오류: 글 탓 아님
  export interface FeedJudge { readonly name: string;
    judge(posts: JudgeInput[], tasteSummary: string | null): Promise<Map<string, Judgement | null>>; // null = 그 글만 실패
    summarizeTaste(liked: Judgement[], titles: string[]): Promise<string>; }
  export function createJudge(cfg: FeedConfig, http?: typeof fetch): FeedJudge;
  export function parseJudgement(key: string, raw: string): Judgement | null;
  export function loadJudgeImages(urls: string[], headers: Record<string,string>, http?: typeof fetch): Promise<JudgeImage[]>;
  ```
- 프롬프트(`prompt.ts`): 한국어. "커뮤니티 글 하나를 보고 웃긴 정도를 0~1로". 출력은 JSON 한 개 `{funny, types, tags, reason}` — `types` 는 `FUNNY_TYPES` 중, `tags` 는 주제 명사 1~5개, `reason` 한 문장. 취향 요약이 있으면 "이 사용자는 …를 좋아함"을 덧붙이되 기본 웃김을 매기라고 지시.

- [ ] **Step 1: 실패하는 테스트**
  - `parseJudgement`: 코드펜스 · 앞뒤 잡문 속 JSON 추출; `funny: 1.4 → 1`, `-0.2 → 0`, 문자열 `"0.7" → 0.7`; 모르는 `types` 버림(전부 버려지면 `["기타"]`); `tags` 6개 → 5개; JSON 없음 → `null`
  - `rules`: `funny` 는 추천 수 · 댓글 수 로그 정규화 0~1, `types` = 이미지 있으면 `["짤"]` 아니면 `["기타"]`, `tags` 는 제목 2글자 이상 토큰 최대 5개, `reason = "규칙"`
  - `ollama`: 가짜 fetch 로 `POST {ollamaUrl}/api/chat` 바디가 `{model, stream:false, format:"json", messages:[{role:"user", content, images:[base64…]}]}`; 글마다 한 번 호출; 연결 거부 · 404(모델 없음) → `JudgeUnavailableError`; 한 글의 응답이 엉망 → 그 키만 `null`
  - `claude`: `POST https://api.anthropic.com/v1/messages`, 헤더 `x-api-key` · `anthropic-version`, 이미지는 `{type:"image", source:{type:"base64", media_type, data}}`; 401 → `JudgeUnavailableError`
  - `loadJudgeImages`: 앞 3장만, `Referer` 붙음, 5MB 초과 · 실패 · 비이미지 content-type 은 건너뜀(던지지 않음)
  - `createJudge`: `cfg.judge` 대로 고른다. `judgeModel` 이 비었으면 ollama 는 `gemma4`, claude 는 `rules` 로 내려간다(claude 모델은 원격 단계에서 고른다)
- [ ] **Step 2:** `deno test judges/` → FAIL.
- [ ] **Step 3:** 구현.
- [ ] **Step 4:** `deno test` → PASS.
- [ ] **Step 5: Commit** `feat(walk-feed): 판단기 rules · ollama · claude`

### Task 5: 파이프라인 · 저장 · 함수 진입점

**Files:**
- Create: `store.ts`(`FeedStore` 인터페이스 + `SupabaseFeedStore`), `pipeline.ts`, `index.ts`
- Test: `pipeline_test.ts`(메모리 `FakeFeedStore` · 가짜 소스 · 가짜 판단기)

**Interfaces:**
- Consumes: Task 1 `loadConfig`, Task 3 `FeedSource` · `PostGoneError`, Task 4 `FeedJudge` · `JudgeUnavailableError` · `loadJudgeImages`
- Produces:
  ```ts
  export type QueuedPost = { sourceId: string; postNo: number; title: string; board: string | null; attempts: number;
    detail: PostDetail | null };
  export interface FeedStore {
    insertNew(items: ListItem[]): Promise<number>;                       // 이미 있으면 무시, 새로 넣은 수
    nextToJudge(limit: number, maxAttempts: number): Promise<QueuedPost[]>; // collected · judge_failed(attempts<max), 최신 먼저
    saveDetail(p: QueuedPost, d: PostDetail): Promise<void>;
    markGone(p: QueuedPost): Promise<void>;
    saveJudgement(p: QueuedPost, j: Judgement, judge: string): Promise<void>;   // status=judged
    markJudgeFailed(p: QueuedPost): Promise<void>;                              // attempts+1
    tasteNeedsUpdate(): Promise<boolean>;   // reactions.liked 최신 updated_at > taste.updated_at
    likedForTaste(limit: number): Promise<{ judgement: Judgement; title: string }[]>;
    saveTaste(summary: string, likedCount: number): Promise<void>;
    tasteSummary(): Promise<string | null>;
    cleanup(olderThanDays: number): Promise<number>; }   // 좋아요 · 북마크 없는 글만 지운다
  export type RunReport = { collected: number; judged: number; failed: number; gone: number;
    listError: string | null; judgeError: string | null; tasteUpdated: boolean };
  export async function runOnce(deps: { cfg: FeedConfig; sources: FeedSource[]; judge: FeedJudge; store: FeedStore;
    now: () => number }): Promise<RunReport>;
  ```
- 순서: 소스마다 `fetchList(1)` → `insertNew` (실패 시 `listError`, 계속) → 취향 갱신 필요하면 `summarizeTaste`(좋아요 ≥ 3 일 때만) → `nextToJudge(cfg.judgeBatch)` 각 글: 상세 없으면 `fetchDetail`(`PostGoneError` → `markGone`) → 이미지 로드 → `judge` → 저장. `now()` 기준 `timeBudgetMs` 넘으면 남은 글을 건드리지 않고 멈춘다. 마지막에 `cleanup(14)`.
- `index.ts`: `Deno.serve` — `POST` 만, `RunReport` JSON 200. 함수 `verify_jwt` 기본(서비스 키로 호출). `SupabaseFeedStore` 는 `SUPABASE_URL` · `SUPABASE_SERVICE_ROLE_KEY`(edge runtime 이 넣어 줌).

- [ ] **Step 1: 실패하는 테스트** (`pipeline_test.ts`)
  - 새 목록 3개 → `collected:3`, 같은 목록 다시 → `collected:0`
  - 판단 성공 → `judged`, 상세 · 판단 결과 저장
  - `fetchDetail` 이 `PostGoneError` → `gone:1`, 다음 호출에서 다시 안 고름
  - 판단기가 한 글에 `null` → 그 글 `attempts 1`, `failed:1`; `maxAttempts` 번 실패한 글은 더는 안 고름
  - 판단기가 `JudgeUnavailableError` → `judgeError` 채워지고 `attempts` 그대로, 상태 `collected`
  - `fetchList` 가 던짐 → `listError` 채워지고 쌓인 글 판단은 진행
  - 시간 예산 초과(가짜 `now`) → 남은 글은 상태 그대로
  - 좋아요 2개면 취향 갱신 안 함, 3개 이상이고 `tasteNeedsUpdate` 면 `tasteUpdated:true`
  - 15일 된 글 둘 중 북마크한 것은 남고 다른 하나는 지워진다
- [ ] **Step 2:** `deno test pipeline_test.ts` → FAIL.
- [ ] **Step 3:** `pipeline.ts` · `store.ts` · `index.ts` 구현.
- [ ] **Step 4:** `deno test` 전체 → PASS.
- [ ] **Step 5: 로컬 확인** — Docker Desktop 켜고 `supabase start`, `.env` 에 `FEED_JUDGE=rules`, `supabase functions serve lifelog-feed-collect --env-file supabase/functions/lifelog-feed-collect/.env`, 서비스 키로 `curl -X POST .../functions/v1/lifelog-feed-collect` → `collected>0` · `judged>0`. Studio 아닌 `psql` 이나 REST 로 행 확인.
- [ ] **Step 6: Commit** `feat(walk-feed): 수집 파이프라인 · 함수 진입점`

### Task 6: 로컬 실행 도구 · 모델 측정 · 품질 관문

**Files:**
- Create: `supabase/scripts/lifelog_feed_cron.sql`(`create extension if not exists pg_cron, pg_net`; 10분마다 `net.http_post('http://kong:8000/functions/v1/lifelog-feed-collect', 서비스 키 헤더)`; 해제 구문 주석으로)
- Create: `supabase/scripts/lifelog_feed_report.py` — `--until N`(기본 50): 판단된 글이 N 개가 될 때까지 함수를 호출(호출 사이 5초, 최대 60번), 그다음 마크다운 표 출력(funny 내림차순, 전부 — 낮은 것도): `| funny | 갤 | 제목 | 유형 | 이유 | 링크 |` + 끝에 판단기 · 모델 · 글당 평균 시간
- Modify: `apps/walk/docs/features/feed/plan.md`(로컬 실행 절차), `apps/walk/docs/status.md`

- [ ] **Step 1: 모델 측정** — `ollama show gemma4` 로 vision 지원 확인. 짤 있는 글 3개로 `FEED_JUDGE=ollama FEED_JUDGE_MODEL=gemma4` 실행, 글당 시간 · JSON 성공률 기록. vision 이 안 되거나 글당 30초 넘으면 `qwen3.5` 로 같은 측정. 둘 다 안 되면 **멈추고 사용자에게** 새 모델 받기(예: 이미지 지원 7B급, 용량 명시)를 묻는다.
- [ ] **Step 2:** 고른 모델을 `.env.example` 과 `createJudge` 기본값에 반영, `deno test` PASS.
- [ ] **Step 3:** `python3 supabase/scripts/lifelog_feed_report.py --until 50` 출력을 세션 scratchpad 의 `feed_report.md` 로 저장. 50개가 다 판단됐는지 확인.
- [ ] **Step 4:** cron 스크립트를 `psql` 로 적용해 10분 뒤 `cron.job_run_details` 에 성공 1건 확인, 그다음 해제(개발 중 계속 돌지 않게).
- [ ] **Step 5:** feature plan.md 에 실행 절차(Docker · `supabase start` · `functions serve` · report · cron 켜고 끄기), status.md 갱신. `cd apps/trader && flutter test test/convention` → PASS.
- [ ] **Step 6: Commit** `feat(walk-feed): 로컬 실행 도구 · 품질 리포트`
- [ ] **Step 7: 품질 관문** — 표를 사용자에게 보여 주고 "웃긴 걸 잘 골랐나" 판정을 받는다. 통과 전에는 앱 계획을 쓰지 않는다. 안 되면 프롬프트 · 모델 조정 후 Step 3 반복.
