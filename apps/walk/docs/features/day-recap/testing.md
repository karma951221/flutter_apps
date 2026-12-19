# 하루 되짚기 — 테스트

> [계획](plan.md) · [기록](history.md)

## 자동

| 파일 | 확인하는 것 |
|---|---|
| `test/domain/day_recap/day_recap_rule_test.dart` | 새벽 4시 경계 · 달 · 해 경계 · 카드 시간 |
| `test/domain/day_recap/day_recap_prompt_test.dart` | 사실 줄(시간순 · 이름 없는 곳 · 걸음 끝) · 질문 파싱(코드 블록 · 모르는 · 겹친 번호 · 최대 3) · 초안 글 · 대체 글 |
| `test/domain/life_review/life_ai_test.dart` | 키 · 동의 · 초안 동의 · 모델 고르기(초안 / 고른 모델 / 추천) · 사용량 쓰임 · 실패 까닭 |
| `test/domain/life_review/life_facts_reader_test.dart` | `visited_places` JSON 읽기 · 자정 넘김 · 오류 결과 |
| `test/presentation/day_recap/day_recap_cubit_test.dart` | 어제 읽기 · 질문 · 답 · 건너뛰기 · 초안 실패 대체 · 키 없음 · 동의 · 다시 시도 |
| `test/presentation/day_recap/day_recap_page_test.dart` | 타임라인 · 질문 · 건너뛰기 · 동의 띠 · 키 없음 · 360dp · 글자 1.6배 |

## 기기(대기)

| # | 시나리오 |
|---|---|
| DR-1 | 밤 9시, 오늘 일기 없음 → 피드 맨 위 카드(다닌 곳 · 걸음). ✕ → 그날 다시 안 보임 |
| DR-2 | 카드 → 타임라인이 지도 하루 보기 · 걷기 탭 숫자와 같다 |
| DR-3 | 실제 키로 질문 1~3개, 답 두 개 · 건너뛰기 하나 → 초안이 답에 없는 일을 짓지 않는다 |
| DR-4 | 비행기 모드로 초안 → 경고 스낵바, 적은 답이 작성 화면에 그대로 |
| DR-5 | 새벽 2시 → '어제 되짚기', 저장한 기록 시각이 어제 23:59 |
| DR-6 | 되짚기 중 일기 잠금 → 풀면 적던 답이 남아 있다 |
