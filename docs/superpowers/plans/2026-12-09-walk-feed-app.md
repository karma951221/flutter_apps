# 걷기 피드 탭(앱) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** walk 앱에 '피드' 탭을 넣는다. 수집기가 판단해 둔 웃긴 글을 쇼츠처럼 세로로 넘겨 보고, 좋아요 · 북마크 하고, 좋아요가 쌓이면 취향 순으로 보인다.

**Architecture:** 앱은 `FeedRepository` 만 안다. 구현은 `http` 로 로컬 Supabase PostgREST(anon 키)를 부르는 `RestFeedRepository` 다 — walk 는 `supabase_flutter` 를 쓰지 않는다는 기존 컨벤션(`apps/walk/test/convention/package_boundary_test.dart`)을 지킨다. 순서는 순수 함수 `FeedRanker`(시드 주입), 화면 상태는 `FeedCubit`.

**Tech Stack:** Flutter, flutter_bloc + freezed, injectable/get_it, `http`, `cached_network_image`(Referer 헤더), `url_launcher`, mocktail · bloc_test.

**Spec:** [docs/superpowers/specs/2026-12-08-walk-feed-design.md](../specs/2026-12-08-walk-feed-design.md) §5.3 · §6 · §7 · §8. 수집기 계획: [2026-12-08-walk-feed-collector.md](2026-12-08-walk-feed-collector.md).

## Global Constraints

- 코드 위치: `apps/walk/lib/{domain,data,presentation}/feed/`, 테스트는 `apps/walk/test/` 아래 같은 경로. fake 는 `apps/walk/test/support/`.
- walk 는 `supabase_flutter` · `feature_*` 패키지에 의존하지 않는다(`package_boundary_test.dart` 그대로 통과). Supabase 는 `http` + PostgREST REST 로 부른다.
- 접속 설정은 빌드 시 `--dart-define`: `FEED_SUPABASE_URL`(기본: 안드로이드 `http://10.0.2.2:54321`), `FEED_SUPABASE_ANON_KEY`(기본 없음 → 피드 탭이 설정 안내 `AppPlaceholder` 를 보인다). 템플릿 `apps/walk/config/feed.example.json`, 실제 `config/feed.json` 은 gitignore. 키를 커밋하지 않는다.
- 테이블 · 열은 [schema.md §20](../../../apps/trader/docs/schema.md) 그대로: `lifelog_feed_posts`(PK `source_id, post_no`; `title, board, url, posted_at, upvotes, comment_count, thumbnail_url, body_text, image_urls, best_comments jsonb [{text, replies}], status, funny, types, tags, reason`), `lifelog_feed_reactions`(PK 같음; `liked, bookmarked, seen_at, updated_at`, posts 로 FK). anon 은 posts select, reactions select/insert/update.
- 앱은 `status = 'judged'` 인 글만 보인다(판단 전 · 실패 · gone 제외 — 스펙 '판단 전 글은 뒤쪽' 대신 단순화, 내 판단).
- DC 이미지는 `Referer: https://m.dcinside.com/` 헤더가 있어야 받아진다 → `CachedNetworkImage(httpHeaders: …)`.
- UI 규칙: CLAUDE.md 'UI 공통 위젯 규칙' 과 [apps/walk/docs/ui-guide.md](../../../apps/walk/docs/ui-guide.md). `package:design_system/design_system.dart` 의 `AppLoading` · `AppPlaceholder` · `AppSnackBar` · `AppCountAction` · `AppOverflowMenu`. 색 · 여백 · 모서리는 토큰만. 아이콘 버튼에 tooltip.
- 문자열은 l10n 패키지 키(`walkShellTabFeed` 등). Freezed 는 CLAUDE.md 두 패턴만, 분기는 `switch`.
- 하단 탭 순서: 도구 · 기록 · **피드** · 물어보기 · 설정.
- 생성 파일은 `dart run build_runner build --delete-conflicting-outputs`(apps/walk)로만 갱신.
- 진행 상태는 `apps/walk/docs/status.md` 에만. 완료 시 `apps/walk/docs/features/feed/` 에 `history.md` · `testing.md`.

## Review Focus

1. 서버가 꺼져 있거나 키가 없음 → 크래시 없이 `AppPlaceholder`(다시 시도 · "맥에서 Supabase 가 켜져 있나요?"). Task 1 · 4 테스트.
2. 판단된 글이 0개 · 다 봄 → 빈 상태 안내, 무한 로딩 없음. Task 3 테스트.
3. 이미지 403 · 깨진 URL · 큰 이미지 → 카드가 깨지지 않고 자리만 표시, 메모리 폭주 없음(`memCacheWidth`). Task 4 테스트.
4. 좋아요 연타 · 쓰기 실패 → 화면 상태가 서버와 어긋나지 않게 되돌리고 `AppSnackBar.error`. Task 3 테스트.
5. 빠르게 넘김 → 1초 안에 지나간 장은 '본 것'으로 기록하지 않는다. 같은 글이 두 번 나오지 않는다. Task 3 테스트.

---

### Task 1: 도메인 · REST 저장소 · 설정

**Files:**
- Create: `apps/walk/lib/domain/feed/{feed_post.dart, feed_reaction.dart, feed_repository.dart, feed_failure.dart}`
- Create: `apps/walk/lib/data/feed/{rest_feed_repository.dart, feed_config.dart}`
- Modify: `apps/walk/lib/core/di/register_module.dart`(필요 시), `apps/walk/config/feed.example.json`, `apps/walk/.gitignore`(또는 기존 `config/*.json` 규칙 확인)
- Test: `apps/walk/test/data/feed/rest_feed_repository_test.dart`, `apps/walk/test/domain/feed/feed_post_test.dart`

**Interfaces (Produces):**
- `FeedPost`(freezed 단일 모델): `String sourceId, String postNo, String title, String board, Uri url, DateTime? postedAt, int upvotes, int commentCount, String bodyText, List<String> imageUrls, List<BestComment> bestComments, double funny, List<String> types, List<String> tags, String? reason`, getter `String key => '$sourceId:$postNo'`.
- `BestComment { String text; int replies; }`
- `FeedReaction { String key; bool liked; bool bookmarked; DateTime? seenAt; }`
- `abstract interface class FeedRepository`:
  - `Future<FeedSnapshot> load({int limit = 200})` — 판단된 글(최근 순 `limit` 개) + 모든 반응. `FeedSnapshot { List<FeedPost> posts; Map<String, FeedReaction> reactions; }`
  - `Future<void> setLiked(FeedPost post, bool liked)`
  - `Future<void> setBookmarked(FeedPost post, bool bookmarked)`
  - `Future<void> markSeen(FeedPost post)`
  - `Future<List<FeedPost>> bookmarks()` — 북마크한 글, 북마크 최신 순.
  - 실패는 `FeedFailure`(sealed: `notConfigured`, `unreachable`, `server(int status)`)를 던진다.
- `FeedConfig { Uri? baseUrl; String? anonKey; bool get isConfigured; }` — `String.fromEnvironment` 에서.

- [ ] **Step 1: 실패하는 테스트** — `MockClient`(package:http/testing) 로:
  - `load` 가 `GET {base}/rest/v1/lifelog_feed_posts?status=eq.judged&order=judged_at.desc&limit=200&select=...` 와 `GET .../lifelog_feed_reactions?select=*` 를 보내고 헤더 `apikey` · `Authorization: Bearer <anon>` 를 단다.
  - posts JSON(best_comments `[{"text":"ㅋㅋ","replies":3}]`, image_urls, types, tags, null 섞임)을 `FeedPost` 로 읽는다. 알 수 없는 필드는 무시, `funny` null 이면 그 행 건너뜀.
  - `setLiked` 는 `POST .../lifelog_feed_reactions` + `Prefer: resolution=merge-duplicates` 로 `{source_id, post_no, liked, updated_at}` upsert. `setBookmarked` · `markSeen`(seen_at) 동일 모양. 기존 다른 열을 덮지 않도록 바꾸는 열만 보낸다.
  - `bookmarks` 는 `lifelog_feed_reactions?bookmarked=is.true&select=*,lifelog_feed_posts(*)&order=updated_at.desc`.
  - 연결 실패(SocketException/ClientException) → `FeedFailure.unreachable`, 4xx/5xx → `server(status)`, 설정 없음 → `notConfigured`(요청 안 보냄).
- [ ] **Step 2:** `cd apps/walk && flutter test test/data/feed test/domain/feed` — FAIL.
- [ ] **Step 3: 구현.** `RestFeedRepository` 는 `@LazySingleton(as: FeedRepository)`, `http.Client` 와 `FeedConfig` 주입(기존 `register_module.dart` 에 `http.Client` 가 있으면 재사용). 타임아웃 10초.
- [ ] **Step 4:** 위 테스트 PASS, `flutter analyze` 깨끗, `flutter test test/convention` PASS.
- [ ] **Step 5: 커밋** `feat(walk-feed): 도메인 · REST 저장소 · 설정`

### Task 2: FeedRanker

**Files:** Create `apps/walk/lib/domain/feed/feed_ranker.dart`; Test `apps/walk/test/domain/feed/feed_ranker_test.dart`

**Interfaces:**
- Consumes: `FeedPost`, `FeedReaction`.
- Produces: `class FeedRanker { const FeedRanker(); List<FeedPost> rank(List<FeedPost> posts, Map<String, FeedReaction> reactions, {required int seed}); double personalScore(FeedPost post, TasteProfile taste); }`, `TasteProfile.fromLiked(Iterable<FeedPost> liked)` (태그 · 유형별 빈도).

규칙(이 값 그대로):
- 후보 = `seenAt == null && !liked` 인 글. 본 글 · 좋아요한 글은 빠진다.
- 개인 점수 = 글의 태그 · 유형 각각이 좋아요 글들에서 나온 빈도 비율의 합을 0..1 로 자른 값(유형 가중 0.5, 태그 가중 0.5). 좋아요 0개면 0.
- 종합 = `좋아요 수 < 3` 이면 `funny`, 아니면 `0.6 * funny + 0.4 * 개인`.
- 정렬은 종합 내림차순, 같으면 `postedAt` 최신 우선.
- 탐색: 결과 3번째 · 6번째 · 9번째 … 자리에 `0.3 <= funny < 0.6` 이고 지금까지 결과에 가장 적게 나온 유형을 가진 글 하나를 시드 난수로 골라 끼운다. 그런 글이 없으면 끼우지 않는다.
- 같은 글은 한 번만.

- [ ] **Step 1: 테스트**: 본 글 · 좋아요 글 제외 / 좋아요 0 → funny 순 / 좋아요 3+ 에서 같은 funny 라도 태그 겹치는 글이 앞 / 탐색 칸 위치 3,6,9 와 같은 시드 → 같은 결과, 다른 시드 → 탐색 글만 달라질 수 있음 / 중복 없음 / 빈 입력 → 빈 결과.
- [ ] **Step 2:** FAIL 확인 → **Step 3:** 구현 → **Step 4:** PASS
- [ ] **Step 5: 커밋** `feat(walk-feed): 취향 순서 FeedRanker`

### Task 3: FeedCubit · BookmarksCubit

**Files:** Create `apps/walk/lib/presentation/feed/cubit/{feed_cubit.dart, feed_state.dart, bookmarks_cubit.dart, bookmarks_state.dart}`; Test `apps/walk/test/presentation/feed/cubit/*_test.dart`; fake `apps/walk/test/support/fake_feed_repository.dart`

**Interfaces:**
- `FeedState`(freezed 단일 모델, diary_timeline_state 모양): `List<FeedPost> queue, Map<String, FeedReaction> reactions, bool loading = true, FeedFailure? failure, int index = 0`.
- `FeedCubit(FeedRepository repo, {FeedRanker ranker, int Function() seed, Duration seenDelay = const Duration(seconds: 1)})`:
  - `load()` — 저장소 load → ranker → queue. 실패 시 `failure`.
  - `onPageChanged(int index)` — index 갱신; 이전 장 타이머 취소, 새 장에 `seenDelay` 뒤 `markSeen`(그 사이 넘기면 기록 안 함). 남은 장 ≤ 5 이면 `load` 를 다시 불러 아직 queue 에 없는 새 후보만 뒤에 붙인다(이미 queue 에 있는 글 · 본 글 제외).
  - `toggleLike(FeedPost)` · `toggleBookmark(FeedPost)` — 낙관적 갱신, 실패 시 되돌리고 `FeedEvent` 스트림(또는 state 의 일회성 `message`)으로 오류를 알린다. 진행 중인 같은 글 요청이 있으면 새 탭은 무시(연타 방지).
  - 좋아요는 지금 보고 있는 queue 순서를 바꾸지 않는다(다음 `load` 부터 반영).
- `BookmarksCubit(FeedRepository)`: `load()`, `remove(FeedPost)`(북마크 해제), 상태 `List<FeedPost> items, bool loading, FeedFailure? failure`.

- [ ] **Step 1: 테스트(bloc_test + fake_async)**: load 성공/`unreachable`/`notConfigured`; 0.5초 만에 넘기면 markSeen 0회, 1초 머물면 1회; 남은 장 5 이하에서 추가 load 와 중복 없음; 좋아요 실패 → 되돌림 + 오류 알림; 연타 → 저장소 호출 1회; 전부 본 상태 → queue 빈 상태(무한 load 없음); 북마크 목록 load · remove.
- [ ] **Step 2:** FAIL → **Step 3:** 구현 → **Step 4:** PASS, analyze 깨끗
- [ ] **Step 5: 커밋** `feat(walk-feed): 피드 · 북마크 상태`

### Task 4: 화면 · 탭 연결

**Files:**
- Create: `apps/walk/lib/presentation/feed/page/{feed_tab.dart, bookmarks_page.dart}`, `apps/walk/lib/presentation/feed/widget/{feed_card.dart, feed_image.dart, best_comment_list.dart}`
- Modify: `apps/walk/lib/presentation/shell/page/main_shell_page.dart`(`ShellTab.feed` 를 log 와 chat 사이), l10n 패키지 arb(키: `walkShellTabFeed`, 피드 안내 문구들), `apps/walk/pubspec.yaml`(`cached_network_image`, `url_launcher`), `apps/walk/android/app/src/debug/`(pawlog 처럼 debug 전용 `network_security_config.xml` 로 10.0.2.2 · localhost · 127.0.0.1 cleartext, debug `AndroidManifest.xml` 에서 override — main 쪽 파일은 건드리지 않는다), android `<queries>` 에 https VIEW intent(url_launcher 요구 시)
- Test: `apps/walk/test/presentation/feed/**`, `apps/walk/test/presentation/shell/page/main_shell_page_test.dart`(탭 목록 갱신)

화면(스펙 §6):
- `FeedTab`: 세로 `PageView.builder`. 상태별 — loading `AppLoading`, `notConfigured` `AppPlaceholder`("피드 서버 설정이 없어요" + `config/feed.json` 안내), `unreachable` `AppPlaceholder`("맥에서 Supabase 가 켜져 있나요?" + 다시 시도), 빈 queue `AppPlaceholder`("새 글이 없어요" + 다시 시도). 앱바 `AppOverflowMenu` → 북마크 목록.
- `FeedCard`: 머리줄 `[갤] · 시각 · 유형 칩(첫 유형)`, 제목, 카드 안 스크롤(본문 → 이미지들 → 베스트 댓글 3~5개, 각 댓글 옆 `답글 N`), 하단 `AppCountAction` 좋아요(♡, isActive) · 북마크(🔖) · 원문(↗, `url_launcher` 외부 앱). 더블탭 = 좋아요(이미 좋아요면 유지).
- `FeedImage`: `CachedNetworkImage(httpHeaders: {'Referer': 'https://m.dcinside.com/'}, memCacheWidth: 화면 폭 * devicePixelRatio)`; 오류 시 토큰 색 자리 표시 + 아이콘, 로딩 중 고정 비율 자리.
- `BookmarksPage`: `AppListTile` 목록(제목 · 갤 · 유형), 탭 → 원문, 길게 눌러 해제(`showRowActions` 관례), 빈 상태 `AppPlaceholder`.
- 오류 알림은 `AppSnackBar.error`.

- [ ] **Step 1: 위젯 테스트(fake repository)**: 로딩 → 카드 표시(제목 · 갤 · 댓글 답글 수); notConfigured/unreachable/빈 상태 문구와 다시 시도 동작; 좋아요 버튼 · 더블탭 → 활성 표시; 북마크 → 북마크 목록에 나타남 · 길게 눌러 해제; 이미지 오류 시 카드 유지; 셸 탭 순서 `[tools, log, feed, chat, settings]` 와 피드 라벨.
- [ ] **Step 2:** FAIL → **Step 3:** 구현(+ build_runner, l10n gen) → **Step 4:** `cd apps/walk && flutter test && flutter analyze` 전체 PASS(컨벤션 포함)
- [ ] **Step 5: 커밋** `feat(walk-feed): 피드 탭 · 카드 · 북마크 화면`

### Task 5: 문서 · 실행 확인

**Files:** Modify `apps/walk/docs/status.md`(피드 행), `apps/walk/docs/features/feed/plan.md`(앱 실행: `flutter run --dart-define-from-file=config/feed.json`, 로컬 anon 키는 `supabase status` 의 값), Create `apps/walk/docs/features/feed/history.md` · `testing.md`, `docs/setup.md` 또는 walk setup 에 피드 한 줄(필요 시).

- [ ] **Step 1:** 문서 갱신. 링크는 상대 Markdown 링크.
- [ ] **Step 2:** `cd apps/trader && flutter test test/convention` (문서 링크 검사) PASS, `cd apps/walk && flutter test` PASS.
- [ ] **Step 3:** 에뮬레이터가 떠 있으면(또는 android-emulator 스킬로 띄울 수 있으면) 피드 탭에 실제 로컬 글이 보이는지 스크린샷 1장으로 확인. 안 되면 그 이유를 testing.md 에 적는다.
- [ ] **Step 4: 커밋** `docs(walk-feed): 피드 탭 문서 · 상태`
