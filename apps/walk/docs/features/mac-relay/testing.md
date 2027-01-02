# 맥북 중계 — 테스트

> [계획](plan.md)

- 서버: `cd apps/walk/tool/mac_relay && npm test` — 가짜 Claude Code 로 HTTPS 부터 도구 왕복까지.
- 앱: `flutter test test/domain/chat/mac_relay_code_test.dart test/data/chat/mac_relay_client_test.dart` — 진짜 TLS 로 인증서 고정 확인.

## 기기 시나리오 — 대기

| # | 할 일 | 기대 |
|---|---|---|
| MR-1 | `pair` QR 을 폰 카메라로 읽어 설정 › AI 연결 › Claude 키 칸에 붙여 넣고 저장 | "맥북에 연결할까요?" → 연결됨 |
| MR-2 | 물어보기에서 "지난주에 몇 시에 일어났어?" | 도구 진행 줄 → 기록에 근거한 답 |
| MR-3 | AI 모드로 할 일 만들기 · 지우기(확인 카드에서 1분 기다렸다 적용) | 저장 · 삭제되고 답이 이어짐 |
| MR-4 | 사진 번역 · 일기 초안 | 답이 온다 |
| MR-5 | 답하는 중 [멈춤] | 바로 멈추고 맥북의 Claude 도 끝난다 |
| MR-6 | 맥북 덮개를 닫고 질문 → 열고 다시 | 연결 오류 → 정상 |
| MR-7 | 공유기에서 맥북 주소가 바뀐 뒤 | 연결 오류 → `pair` 다시 하면 정상 |
