# 피드 — 기록

> **제거됨(2026-12-27).** 이 기능의 코드 · 수집 함수 · 표는 저장소에 없다 — [기록](../../history.md#2026-12-27--알람-qa--피드-제거). 아래는 당시 기록이다.

> [걷기 허브](../../README.md) · [진행 현황](../../status.md) · [계획](plan.md) · [테스트](testing.md) ·
> [설계](../../../../../docs/superpowers/specs/2026-12-08-walk-feed-design.md)

디시 실베에서 웃긴 글을 골라 쇼츠처럼 넘겨 보는 탭. 1단계 수집기(2026-12-08)와 앱 탭(2026-12-09)을 순서대로 적는다.
설계 근거는 [설계 문서](../../../../../docs/superpowers/specs/2026-12-08-walk-feed-design.md), 계획은
[수집기](../../../../../docs/superpowers/plans/2026-12-08-walk-feed-collector.md) · [앱](../../../../../docs/superpowers/plans/2026-12-09-walk-feed-app.md).

## 2026-12-08 — 1단계 수집기

로컬 Supabase Edge Function `lifelog-feed-collect`(Deno). 호출마다 목록 수집 한 번 + 판단 몇 개.

| 순서 | 한 일 | 커밋 |
|---|---|---|
| 1 | 설계 · 1단계 계획 | `efecb39a` |
| 2 | 함수 뼈대 · 설정 | `f1ce5fa8` |
| 3 | `lifelog_feed_*` 테이블 · 권한 검사 | `3d02c4e3` `289a68c4` |
| 4 | 실베 소스 · 파서(목록 · 본문 · 베스트 댓글) | `8c3e5ecd` `f5f0a502` |
| 5 | 판단기 rules · ollama · claude | `1be6ad9f` |
| 6 | 수집 파이프라인 · 함수 진입점 | `641def32` `819b5f5c` |
| 7 | 로컬 실행 도구 · 품질 리포트 | `e533bcaf` `d997c221` `0280b5bf` |
| 8 | 품질 리포트 v2 · v3(Claude Haiku) | `3d8a82b8` `5a1e037e` |
| 9 | Claude 월 예산 상한 · 모델 허용 목록 · 원자적 예약 · 정산 | `2d8279fa` `c1908e88` |
| 10 | 8000px 초과 이미지 제외 · 4xx 로그 · 마무리(service_role 만 · 실행 임대) | `4193d957` `c356e08e` `3fee246c` |

### 결정

- **디시 요청 규칙** — PC 목록만 데스크톱 UA 를 쓴다(모바일 UA 는 302). 요청 간격은 1초 이상을 강제한다.
- **`BestComment.upvotes` → `replies`** — 디시에는 댓글 추천이 없어 값은 답글 수다. 이름 혼동을 막으려고 바꿨다.
- **로컬 DB 는 `db reset` 대신 `migration up --local`** — 로컬 스택이 메인 체크아웃 것이라 사용자 데이터를 지키기 위해서다.
- **판단기는 `claude-haiku-5-5`** — 품질 관문(실베 50개)을 통과했고 50개에 $0.036(글당 약 $0.0007). 비교는
  [v2](../../../../../docs/superpowers/specs/2026-12-08-walk-feed-quality-report-v2.md)(gemma4) ·
  [v3](../../../../../docs/superpowers/specs/2026-12-08-walk-feed-quality-report-v3-haiku.md)(Haiku).
- **비용 상한은 DB 장부** — 허용 모델 셋 · 가격표 한 곳, 호출 전 최악 비용을 원자적으로 예약하고 뒤에 정산한다. 환경변수 예산은 낮추기만 한다.
- **`claude.ts` 는 raw fetch 유지** — 이미 리뷰된 구조라 SDK 로 바꾸지 않았다.
- **앱 계획의 저장소는 `http` + PostgREST** — 설계 문서의 `supabase_flutter` 대신. walk 의 `package_boundary_test` 가 금지한다.
- **앱은 `status = 'judged'` 글만** 보인다(판단 전 글을 뒤에 두는 것은 단순화로 뺐다).

## 2026-12-09 — 앱 피드 탭

| 순서 | 한 일 | 커밋 |
|---|---|---|
| 1 | 앱 계획 · 품질 리포트 v1 | `068501fc` |
| 2 | 도메인 · REST 저장소 · 설정(`FeedConfig`, `config/feed.json`) | `5d499381` |
| 3 | 취향 순서 `FeedRanker` | `375efc29` |
| 4 | `FeedCubit` · `BookmarksCubit` | `d02e7bfa` |
| 5 | 겹친 load · 이어 붙이기는 세대로 낡은 결과를 버린다 | `dfe1622e` |
| 6 | 피드 탭 · 카드 · 북마크 화면 · 셸 탭(기록과 물어보기 사이) | `569775d0` |
| 7 | 긴 짤 디코드 높이 상한 · 피드 끝 카드 | `93472811` |
| 8 | 문서 · 실행 확인 | 이 문서를 담은 커밋 |

### 결정

- **`http` + PostgREST** — `RestFeedRepository`. 바꾸는 열만 보내고 `Prefer: resolution=merge-duplicates` 로 나머지 열을 지킨다
  (로컬 anon 으로 [확인](testing.md#실제-anon-upsert)).
- **취향 = 좋아요 쌓인 것** — `FeedRanker` 는 시드를 주입받는 순수 함수다. 좋아요 글의 유형 · 태그 비율로 점수를 내고, 가끔 덜 웃긴(0.3~0.6) 글을 섞어 탐색한다.
  `load` 는 최근 200개라 오래된 좋아요가 취향에서 빠지므로 `FeedRepository.likedPosts()`(반응에 글을 끼워 가져옴)를 더해 랭커에 합쳐 넘긴다.
- **seen 타이머는 탭이 보일 때만** — 셸이 `IndexedStack` 이라 숨은 탭에서도 타이머가 돌 수 있어서 `FeedCubit.setVisible` 을 두었다.
  처음 보일 때 한 번만 `load` 하고, 숨으면 타이머를 멈추고, 돌아오면 현재 카드부터 다시 센다. 북마크 화면이 덮어도 멈춘다.
- **겹친 load 방지** — load · 이어 붙이기마다 세대를 매겨 낡은 결과를 버린다(리뷰에서 낡은 글이 붙는 경합을 잡았다).
- **카드** — 세로 `PageView`. 긴 카드는 안에서 스크롤하고 가장자리를 `AppSpacing.xl * 2` 넘겨 당기면 다음 장으로 넘어간다.
  더블탭 = 좋아요(이미 좋아요면 그대로). 좋아요 숫자는 디시 추천 수다. 북마크 · 원문 열기는 개수가 없어 `AppCountAction` 대신 tooltip `IconButton`.
- **이미지** — `CachedNetworkImage` + `Referer` 헤더, `ResizeImage`(폭 · 높이 각 4096 상한, `policy: fit` 이라 키우지 않는다)로 디코드 크기를 묶는다. 실패해도 카드는 남고 깨진 이미지 아이콘.
- **디버그 전용 평문 HTTP** — `src/debug/res/xml/network_security_config.xml` 이 같은 이름으로 main 을 덮어 `10.0.2.2` · `localhost` · `127.0.0.1` 만 허용한다
  (통근 지하철 도메인은 유지). main 설정은 건드리지 않아 `commute_network_config_test` 가 그대로 통과한다.
- **l10n 접두어 `walkFunFeed*`** — `walkFeed*` 는 pawlog 가 쓴다.
- **막다른 길 없음** — 서버 꺼짐 · 키 없음 · 서버 오류 · 빈 큐 모두 `AppPlaceholder` 로 안내하고, 카드를 다 보면 끝 카드가 다시 불러오기를 낸다.

### 알려진 한계

- 북마크 화면에서 해제해도 열린 피드 카드는 다음 load 까지 북마크로 보인다(다시 누르면 `false` 로 맞춘다).
- 반응 표는 anon 이 함께 쓴다 — 계정 구분 없음. 인증 · RLS 전환은 [status](../../status.md#피드-2026-12-08) 의 남은 것.

- **좋아요 반영 시점(스펙 §8 과 차이)** — 스펙은 좋아요가 안 본 글 순서를 바로 바꾼다고 했지만, 지금 카드 순서는 그대로 두고 좋아요는 다음 load(와 이어 붙이기)부터 반영한다. 손가락 아래에서 카드가 튀지 않게 하려는 결정이다.
