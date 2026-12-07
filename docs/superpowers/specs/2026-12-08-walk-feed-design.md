# 걷기(Life Log) 피드 — 웃긴 글 쇼츠 · 설계

> 2026-12-08 · 브레인스토밍 · 앱: [걷기](../../../apps/walk/docs/README.md) ·
> 진행 상태는 [걷기 status](../../../apps/walk/docs/status.md) 에만 적는다.

## 1. 의도

"웃긴 글 찾기 귀찮음." 커뮤니티를 직접 돌며 웃긴 글을 고르는 수고를 없앤다. 수집기가 디시인사이드
실시간 베스트(실베)를 가져와 AI 로 **웃긴 글만** 고르고, 앱은 그것을 쇼츠처럼 한 장씩 세로로 넘겨 보여 준다.
좋아요가 쌓이면 "나에게 웃긴" 순서로 바뀐다. 짤 · 댓글이 웃긴 글이 많으므로 판단과 카드 모두 이미지와
베스트 댓글을 포함한다. 혼자 쓰는 개인 피드다.

핵심 가치는 넘기기 UI 가 아니라 **고르기의 품질**이다. 직접 실베를 보는 것보다 낫지 않으면 실패다.

## 2. 목표 · 비목표 · 반목표

- **목표(1단계, 로컬 개발 환경)**
  - 맥북의 로컬 Supabase(Docker) 위 수집기: 실베 크롤링 → 본문 · 짤 · 베스트 댓글 → Ollama 판단 → 저장
  - 웃김 판단(좋아요 0개여도 동작) + 좋아요 기반 개인화
  - walk 새 하단 탭 '피드': 전체 화면 세로 넘기기, 카드에 짤 · 본문 · 베스트 댓글
  - 좋아요(취향 신호) · 북마크(나중에 보기, 취향 신호 아님) · 북마크 목록 · 원문 열기
- **확장(2단계, 코드는 지금부터 대비)**
  - 원격 Supabase 에 같은 수집기 배포, 판단기를 Claude 작은 모델로 교체(환경변수 하나)
  - 실베 외 게시판 · 커뮤니티 소스 추가(소스 구현 하나씩)
- **비목표(지금 안 함)**: 동영상 재생(원문 열기로), 댓글 전체 보기, 공유, 다중 사용자, 앱 안 크롤링.
- **반목표**
  - 크롤링한 글을 남에게 퍼뜨리는 것. 공유 버튼 없음. 원격 단계에서도 공개 읽기 테이블로 두지 않는다
  - 사이트를 세게 두드려 차단되는 것
  - 취향 글만 보여 줘 새 웃음을 못 만나는 것(탐색 몫을 늘 남긴다)
  - AI 가 꺼졌을 때 피드가 통째로 멈추는 것(판단 전 글은 규칙 점수로라도 보인다)

## 3. 접근(고른 것)

| 안 | 장단 | 결정 |
|---|---|---|
| A. 앱이 직접 크롤링(+앱이 판단) | 서버 없음. 판단을 넘길 때마다 기다리고, 앱을 열 때만 동작 | 뺌 |
| **A'. 서버 쪽 수집기가 크롤링 · 판단해 쌓고, 앱은 읽기만** | 열면 이미 골라져 있다. 로컬에선 비용 0(Ollama) · 집 IP. 맥이 켜져 있어야 쌓이고 폰이 맥에 닿아야 한다(에뮬레이터 · 같은 와이파이) | **채택** |
| B'. 앱이 크롤링, 판단만 맥 Ollama 에 요청 | 테이블 없음. 넘길 때 대기, 앱 열 때만 | 뺌 |

수집기 형태: **Supabase Edge Function(TypeScript/Deno)**. Dart CLI 도 가능하지만 원격 단계에서 결국 Edge
Function 이 되므로 처음부터 같은 코드로 로컬 · 원격을 돈다. 앱은 더 이상 크롤링하지 않으니 파서를 앱과
나눌 필요가 없다.

## 4. 확인한 사실 (2026-12-08 recon)

- 목록: `https://gall.dcinside.com/board/lists/?id=dcbest` · `https://m.dcinside.com/board/dcbest` 일반 UA 로 200.
  PC 행 `tr.ub-content[data-no]`, 제목 `td.gall_tit` 안 `<strong>[부갤]</strong> 제목`(원 갤러리 약칭),
  `td.gall_date[title]` 작성 시각, `td.gall_count` 조회, `td.gall_recommend` 추천, `span.reply_num` 댓글 수,
  `div.thumimg img` 썸네일.
- 본문: `https://m.dcinside.com/board/dcbest/<no>` 200. 본문 이미지는 `img[data-original]`(lazy).
- 이미지(`dcimg*.dcinside.co.kr/viewimage.php`)는 **Referer 없으면 403, `Referer: https://m.dcinside.com/` 면 200**.
  → 수집기는 판단용으로 받아 Ollama 에 넘기고, 앱은 표시할 때 같은 헤더를 붙인다. 이미지를 저장하지 않는다.
- 베스트 댓글: 마크업 · 요청 경로는 빌더가 확인(모바일 본문 페이지 또는 댓글 요청).
- 맥: M3 Pro 18GB, Ollama 에 `gemma4` · `qwen3.5` · `gemma:7b`. 이미지 판단 가능 모델과 속도는 빌더가 먼저 측정한다.
- 마크업은 바뀐다. 파서는 소스 구현 안에만 두고 저장한 HTML fixture 로 테스트한다.

## 5. 구조

### 5.1 수집기 (`supabase/functions/lifelog-feed-collect/`)

```
index.ts            진입: 한 번 호출에 '수집 한 번 + 판단 N개'만 하고 끝난다(타임아웃 대비)
sources/
  source.ts         interface FeedSource { id; fetchList(page); fetchDetail(postNo) → {body, images[], bestComments[]} }
  dc_best.ts        실베 구현 (dc_parser.ts 공유 → 나중 DcGallerySource(galleryId) 도 같은 파서)
judges/
  judge.ts          interface FeedJudge { judge(posts[], tasteSummary) → [{funny 0–1, types[], tags[], reason}] ;
                                          summarizeTaste(likedJudgements[]) → string }
  ollama.ts         로컬: http://host.docker.internal:11434, 이미지 base64 첨부
  claude.ts         원격: Anthropic Messages API, 작은 모델. 키는 Edge Function secret
  rules.ts          판단기 없음 · 실패 시 대체: 갤러리 · 키워드 점수
config.ts           FEED_JUDGE=ollama|claude|rules, FEED_JUDGE_MODEL, FEED_SOURCES=dc_best, 배치 크기 등 환경변수
```

- **파이프라인은 DB 상태로 이어진다**: `collected` → `judged`(또는 `judge_failed`, 재시도 횟수). 호출마다 새 목록을 넣고
  판단 안 된 것 중 최신 N개를 판단한다. 중간에 죽어도 다음 호출이 이어 간다.
- **트리거**: 로컬 · 원격 모두 `pg_cron` + `pg_net` 이 함수 URL 을 10분마다 부른다(로컬은 수동 호출 스크립트도).
- **취향 요약**: 좋아요가 바뀌면 다음 호출에서 `summarizeTaste` 로 다시 만들어 저장, 판단 프롬프트에 넣는다.
- **예의**: 모바일 UA, 요청 간 최소 1초, 한 번 호출에 목록 1~2쪽, 실패 시 백오프.

### 5.2 테이블 (마이그레이션 `lifelog_feed_*`)

`walk_posts` 는 pawlog 것이라 헷갈리지 않게 접두사를 `lifelog_feed_` 로 한다(내 판단).

- `lifelog_feed_posts(source_id, post_no, title, board, url, posted_at, upvotes, comment_count, thumbnail_url,
  body_text, image_urls[], best_comments jsonb, status, judged_at, funny, types[], tags[], reason, attempts, created_at)`
  PK `(source_id, post_no)`. 14일 지난 것 · 좋아요/북마크 없는 것은 정리.
- `lifelog_feed_reactions(source_id, post_no, liked bool, bookmarked bool, seen_at, updated_at)` — 개인 하나라 사용자 열 없음.
- `lifelog_feed_taste(id=1, summary text, liked_count, updated_at)`.
- **접근 권한**: 1단계(로컬)는 앱이 anon 키로 읽기 · 반응 쓰기. 원격 단계 전에 walk 에 인증(익명 로그인 등)을 붙이고
  RLS 를 사용자 기준으로 바꾼다 — 그때 `user_id` 열을 추가. 지금은 이 전환을 [schema.md](../../../apps/trader/docs/schema.md) 에 적어 둔다.
- 검증 스크립트 `supabase/tests/lifelog_feed_check.py`(CLAUDE.md 관례).

### 5.3 앱 (`apps/walk/lib/{domain,data,presentation}/feed/`)

```
domain/feed/  FeedPost(+판단 결과) · FeedReaction · FeedRepository(interface: 다음 장들, 좋아요, 북마크, 본 것, 북마크 목록)
data/feed/    SupabaseFeedRepository (supabase_flutter, URL · anon 키는 빌드 설정; 로컬은 10.0.2.2 / 맥 LAN IP)
presentation/feed/  feed_tab · feed_cubit · feed_card · bookmark_list_page
```

- **순서**: `funny`(기본) + 개인 점수(좋아요 태그 · 유형 겹침, §8) 높은 순 + 2~3장마다 탐색 1장(판단 점수 중간 · 새 갈래) +
  본 글 제외. 판단 전 글은 규칙 점수로 뒤쪽에. 순서 계산은 순수 함수 `FeedRanker`(시드 주입)로 테스트.
- 앱은 `FeedRepository` 만 안다 → 원격 전환은 URL · 키만 바뀐다.

## 6. 화면

```
┌──────────────────────────┐
│ [냥갤] · 01:31 · 😂 짤     │  ← 출처 · 시각 · 웃음 유형
│ 고양이가 이불 뺏어감        │  ← 제목
│                          │
│   (짤 · 본문)              │  ← 카드 안 스크롤
│                          │
│ 💬 베스트 댓글             │
│  "주인 서열 확인됨"  +312  │  ← 3~5개
│                    ♡  🔖 ↗│  ← 좋아요 · 북마크 · 원문
└──────────────────────────┘
       ↕ 세로로 넘기면 다음 글
```

- 하단 탭 순서: 도구 · 기록 · **피드** · 물어보기 · 설정(내 판단).
- 더블탭 = 좋아요. 앱바 ⋮ → 북마크 목록.
- 남은 장이 5장 이하면 다음 묶음을 읽는다. 화면에 1초 이상 머문 장은 본 것으로 기록.
- 상태: 로딩 `AppLoading`, 서버 못 닿음 · 비어 있음 `AppPlaceholder`(다시 시도 · "맥에서 Supabase 가 켜져 있나요?").
- 공통 위젯 · 토큰 규칙([CLAUDE.md](../../../CLAUDE.md) · [walk ui-guide](../../../apps/walk/docs/ui-guide.md))을 따른다.

## 7. 테스트

- 수집기: 파서(HTML fixture), 판단기는 가짜 HTTP 로 요청 모양 · 응답 해석, 파이프라인 상태 전이(Deno test).
- 앱: `FeedRanker` 단위, cubit · 카드 · 탭 · 북마크 목록 위젯 테스트(fake repository).
- 로컬 통합: `supabase/tests/lifelog_feed_check.py` 가 테이블 · 권한 · 반응 쓰기를 확인.
- 실제 디시 · Ollama 를 부르는 자동 테스트는 두지 않는다. 수동 실행 절차를 walk setup 문서에 적는다.

## 8. 결정 (빌더 확인 뒤)

- **점수 둘로 나눔(내 판단)**: 판단기는 글마다 `funny`(기본 웃김, 한 번만) · `types` · `tags` 를 매긴다. 개인 점수는
  좋아요한 글의 태그 · 유형 빈도와 겹침으로 앱의 `FeedRanker` 가 그때그때 계산한다 → 좋아요 즉시 안 본 글 순서가
  바뀌고 재판단이 없다. `lifelog_feed_taste.summary` 는 판단 프롬프트의 참고용(새 글 `funny` 보정)으로만 쓴다.
- **원격 반영 없음(사용자)**: 지금 `supabase/migrations` 를 원격에 `db push` 하지 않는다. 1단계는 anon 읽기 · 반응 쓰기
  권한을 마이그레이션에 둔다. 단 cron 등록(로컬 함수 URL)은 마이그레이션이 아니라 로컬 스크립트
  (`supabase/scripts/` 또는 seed)로 둔다. 원격 단계 첫 작업이 인증 + RLS 전환이다.
- **유해 글 거르기 없음(사용자)**: "웃긴가"만 판단한다.
- **품질 관문 먼저(사용자)**: 구현 순서는 ① 수집기 + Ollama 판단기 → ② 실베 50개 판단 결과 표(제목 · 갤러리 · funny ·
  유형 · 이유 · 링크)를 사용자에게 보여 주고 "잘 고른다" 확인 → ③ 앱 화면. ②에서 안 되면 모델 · 프롬프트를 바꾸거나
  Claude 판단기를 먼저 붙인다.

## 9. 빌더에게 맡기는 것

- Ollama 모델 선택(이미지 되는 것 중 속도 · 품질), 판단 프롬프트, 배치 크기, 웃김 임계값 첫 값.
- 베스트 댓글을 가져오는 정확한 경로와 파싱.
- 본문 정리(광고 · 디시콘 제거) 범위.
- 정리(cleanup) 주기의 세부.
