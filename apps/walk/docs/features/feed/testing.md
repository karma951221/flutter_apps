# 피드 — 테스트

> **제거됨(2026-12-27).** 이 기능의 코드 · 수집 함수 · 표는 저장소에 없다 — [기록](../../history.md#2026-12-27--알람-qa--피드-제거). 아래는 당시 기록이다.

> [걷기 허브](../../README.md) · [진행 현황](../../status.md) · [계획](plan.md) · [기록](history.md)

## 자동 테스트

```bash
cd apps/walk && flutter test test/domain/feed test/data/feed test/presentation/feed   # 피드만
cd apps/walk && flutter test                                                          # 전체
cd apps/walk && flutter analyze
cd apps/trader && flutter test test/convention                                        # 문서 링크 · 컨벤션
python3 supabase/tests/lifelog_feed_check.py                                          # 테이블 · 권한(수집기)
```

백엔드 없이 돈다. 네트워크는 `MockClient`(저장소) · `FakeFeedRepository`(`test/support/`) · 이미지 `cacheManager` / `imageBuilder` · 링크 `openLink` 주입으로 막는다.

| 범위 | 위치 | 본 것 |
|---|---|---|
| 도메인 · 저장소 | `test/domain/feed` · `test/data/feed` | 행 파싱(`post_no` 숫자), 설정 없음 → `notConfigured`, 연결 실패 → `unreachable`, 4xx/5xx → `server`, upsert 본문 · 헤더, 북마크 · 좋아요 끼워 읽기 |
| 랭커 | `test/domain/feed/feed_ranker_test.dart` | 취향 점수(유형 · 태그 비율), 탐색 섞기, 시드 재현 |
| cubit | `test/presentation/feed/cubit` | 불러오기 · 이어 붙이기 · 겹친 load 의 낡은 결과 버림, 낙관적 좋아요 · 실패 되돌림, seen 타이머(보일 때만 · 숨으면 멈춤 · 돌아오면 0부터), 북마크 해제 |
| 화면 | `test/presentation/feed/page` · `widget` | 서버 꺼짐 · 키 없음 · 서버 오류 · 빈 큐 안내, 더블탭 좋아요, 북마크 목록, 원문 열기 실패 스낵바, 긴 카드 넘기기, 이미지 실패 · `Referer` · `ResizeImage` 디코드 상한, 끝 카드 |
| 셸 | `test/presentation/shell/page/main_shell_page_test.dart` | 탭 순서(도구 · 기록 · 피드 · 물어보기 · 설정), cubit `load` 는 처음 한 번, 복귀 시에는 끝 근처면 이어 붙이기 확인(저장소 `load` 2회) |
| 컨벤션 | `test/convention` (walk · trader) | `supabase_flutter` 금지 유지, 통근 네트워크 설정, 문서 링크 |

## 수동 확인 (2026-12-09)

### 실제 anon upsert

RLS · 첫 insert 기본값은 mock 으로 드러나지 않아, 로컬 Supabase 에 `RestFeedRepository` 와 같은 헤더 · 본문(`Prefer: resolution=merge-duplicates`,
바꾸는 열 + `updated_at`)으로 curl 을 보냈다(anon 키는 `supabase status -o env`). 대상은 판단된 실제 글 1개(`dc_best` / 485185).

| 단계 | HTTP | 결과 행(`liked` · `bookmarked` · `seen_at`) |
|---|---|---|
| 시작 | — | 반응 행 없음 |
| `liked: true` | 201 | true · false · null (첫 insert 가 나머지 열을 기본값으로 채운다) |
| `bookmarked: true` | 200 | true · true · null (liked 유지) |
| `seen_at` | 200 | true · true · 시각 (둘 다 유지) |
| 북마크 끼워 읽기 `reactions?bookmarked=is.true&select=*,lifelog_feed_posts(...)` | 200 | 글이 끼워져 나온다 |
| 좋아요 끼워 읽기 `reactions?liked=is.true&select=*,lifelog_feed_posts(...)` | 200 | 글이 끼워져 나온다 |
| `liked: false` → `bookmarked: false` | 200 | false · false · 시각 |
| `seen_at` 비우기(PATCH) | 204 | false · false · null |

결과: 통과. anon 은 삭제할 수 없어 행은 남아 있고, 값은 모두 원래대로(false · false · null)다.
(1단계 리뷰에서 "미검증"으로 남았던 항목이 닫혔다.)

### 에뮬레이터 실행

- 기기: 이미 떠 있던 `emulator-5554`(sdk gphone16k arm64).
- `apps/walk/config/feed.json` 을 로컬로 만들었다(`FEED_SUPABASE_URL=http://10.0.2.2:54321` + 로컬 anon 키). `git check-ignore` 가
  `apps/walk/.gitignore:51:/config/feed.json` 으로 잡아 커밋되지 않는다.
- `cd apps/walk && flutter run -d emulator-5554 --dart-define-from-file=config/feed.json` → 하단 피드 탭을 눌러 카드 확인.
- 결과: 통과. 판단된 실제 글 카드가 나왔다 — 갤러리 · 날짜 · 유형 칩("무갤 · 12/8 · 짤"), 제목, 본문 이미지(`Referer` 로 받아짐), 베스트 댓글 이미지,
  하단 좋아요(80) · 북마크 · 원문 열기. 하단 탭은 도구 · 기록 · 피드 · 물어보기 · 설정 순서.
- 이 확인에서는 카드를 넘기거나 좋아요를 누르지 않았다(반응 쓰기는 위 curl 로 확인). 실기기에서 손으로 넘기는 감은 [status](../../status.md#피드-2026-12-08) 의 남은 것.
- 스크린샷은 저장소 밖에 있다(`/private/tmp/claude-501/s/471414985637/scratchpad/feed.png`).

## 최근 결과 (2026-12-09)

| 명령 | 결과 |
|---|---|
| `apps/walk` `flutter test` | 6477 통과 · 1 skip |
| `apps/walk` `flutter analyze` | No issues found |
| `apps/trader` `flutter test test/convention` | 통과 |
