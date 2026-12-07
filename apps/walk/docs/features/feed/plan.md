# 피드 — 착수 계획

> [걷기 허브](../../README.md) · [진행 현황](../../status.md) · [설계](../../../../../docs/superpowers/specs/2026-12-08-walk-feed-design.md) ·
> [1단계 실행 계획](../../../../../docs/superpowers/plans/2026-12-08-walk-feed-collector.md)

"웃긴 글 찾기 귀찮음"을 없앤다. 서버 쪽 수집기가 디시인사이드 실시간 베스트(실베)를 가져와 AI 로 웃긴 글만
고르고, 앱은 그것을 쇼츠처럼 한 장씩 넘겨 보여 준다. 설계 근거와 결정은 위 설계 문서가 기준이다.

## 1단계 범위 (수집기 · 판단기)

- 로컬 Supabase 위 Edge Function `lifelog-feed-collect`(Deno/TypeScript, `supabase/functions/`).
- 호출마다 "목록 수집 한 번 + 판단 몇 개"만 하고 끝난다. 진행은 `lifelog_feed_posts.status` 로 이어진다.
- 소스(`FeedSource`) · 판단기(`FeedJudge`) · 저장(`FeedStore`)은 인터페이스 뒤에 둔다.
- 판단기는 `FEED_JUDGE=ollama|claude|rules`(기본 `rules`)로 고른다. 원격 반영은 하지 않는다.
- 이 단계에는 앱 화면이 없다. 피드 탭은 품질 관문 통과 뒤 별도 계획으로 진행한다.

## 품질 관문

앱 화면에 들어가기 전에 **실베 50개 판단 결과 표**(제목 · 갤러리 · funny · 유형 · 이유 · 링크)를 사용자에게 보여
"잘 고른다"는 확인을 받는다. 핵심 가치는 넘기기 UI 가 아니라 고르기의 품질이라, 직접 실베를 보는 것보다 낫지
않으면 실패다. 통과하지 못하면 모델 · 프롬프트를 바꾸거나 Claude 판단기를 먼저 붙인다.
