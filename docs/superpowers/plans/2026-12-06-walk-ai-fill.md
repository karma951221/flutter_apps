# 걷기 — AI로 채우기(공통 구조) 실행 계획

> [설계](../specs/2026-12-06-walk-ai-fill-design.md) · [진행 현황](../../../apps/walk/docs/status.md)

범위: 공통 구조 + 일정. 할 일 · 알람 · 일기 파일은 건드리지 않는다(`todo_form_tools.dart` · `todo_form_chip.dart` ·
`TodoParser` 포함). 채팅 공용 파일의 할 일 필드는 그대로 둔다.

## 1. 도메인 계약

- `lib/domain/ai_fill/ai_fill_form.dart` — `AiFillDraft` · `AiFillOutcome<D>`(Freezed) · `AiFillForm<D>`(+ `run`).
- `lib/domain/ai_fill/ai_fill_forms.dart` — 등록 목록(`AiFillForms(EventFormTools)` · `AiFillForms.of`).
- `ToolResult.eventForm` → `fill`. `ChatToolKind.eventForm` → `fillForm`, `chatToolKindOf` 가 `fill_*_form` 을 맞춘다.
- 테스트: `test/domain/ai_fill/ai_fill_form_test.dart`(run 의 json · 오류 · 던짐).

## 2. 일정 옮기기

- `EventFormTools implements AiFillForm<EventFillDraft>` — `fill` 이 지금 `_run` 내용, `chatRule` 은 지금 `_eventFormRule`.
- 기존 `event_form_tools_test.dart` 를 새 이름(`r.fill`)으로 맞춘다 — 기대값은 그대로.

## 3. 채팅 공통화

- `ChatSession(forms:)` · `ChatEvent.formFill` · 도구/시스템 줄은 등록 순서대로(지금 순서 그대로).
- `ChatFormFill` · `bubble.forms` · `formRequest` · `consumeFormRequest` · `markFormSaved`.
- `AiFillOpener` · `aiFillOpeners` · `AiFillChip` · `openChatFormFill` · `ChatFormHost`. 진행 줄 문구 공통.
- `EventFillOpener`(`presentation/schedule/ai_fill/`)에 일정 칩 라벨 · 열기를 옮긴다.
- 기존 테스트(`chat_session_test` 일정 묶음 · `chat_cubit_event_form_test` · `event_form_chip_test` · `chat_tab_test`
  일정 묶음)를 새 이름으로 — 기대 동작은 그대로.

## 4. 화면 안 진입

- `AiFillSettings` + `PrefsAiFillSettings`(`walk.aiFill.enabled` · `walk.aiFill.vendor`).
- `AiFiller`(+ `AiFillPrompt`) · `ChatUsagePurpose.aiFill`(끝에 추가) · 사용량 화면 라벨.
- `AiFillBar` · 동의 다이얼로그. 물어보기 설정 '답' 묶음에 "AI로 채우기" 스위치.
- 일정 작성 화면(`isNew`)에 붙이기.
- 테스트: `test/domain/ai_fill/ai_filler_test.dart` · `test/presentation/ai_fill/ai_fill_bar_test.dart` ·
  `test/presentation/schedule/page/event_editor_page_ai_fill_test.dart`.

## 5. 문서 · 확인

- `apps/walk/docs/features/ai-fill/README.md`(붙이는 방법 · 할 일 · 알람 · 일기 체크리스트) · `status.md`.
- `flutter analyze` · `flutter test test/domain/chat test/domain/ai_fill test/presentation/chat test/presentation/ai_fill test/presentation/schedule`
  → 마지막에 전체 한 번 → 커밋.
