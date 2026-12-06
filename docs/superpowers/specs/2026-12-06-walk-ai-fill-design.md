# 걷기 — AI로 채우기(공통 구조) 설계

> 2026-12-06 · [걷기 허브](../../../apps/walk/docs/README.md) · [진행 현황](../../../apps/walk/docs/status.md) ·
> 붙이는 방법: [AI로 채우기 가이드](../../../apps/walk/docs/features/ai-fill/README.md)

## 1. 의도

사용자가 짧게 말하면 LLM 이 **작성 화면의 폼을 채우고, 저장은 사람이 누른다.** 일정(`fill_event_form`)이 먼저 했고
할 일(`fill_todo_form`)이 같은 모양을 복제했다. 알람 · 일기도 같은 걸 원한다. 기능마다 채팅 코드(세션 이벤트 ·
상태 · 칩 · 호스트)를 또 복제하지 않도록 **코드베이스 수준 기능**으로 만든다.

진입은 두 곳이다.

1. **물어보기**: 모델이 도구를 부른다 → 답 말풍선 아래 칩 → 답이 끝나면 작성 화면이 한 번 저절로 열린다.
2. **작성 화면 안**: "AI로 채우기" 입력 한 줄 → 지금 폼을 채운다.

물어보기는 사용자가 앱에 넣은 Claude · GPT 키로 돈다.

## 2. 목표 · 비목표

- 목표: 기능이 **계약 두 개(도메인 폼 · 화면 opener)를 구현하고 등록 목록 두 곳에 한 줄씩** 넣으면 채팅 세션 ·
  상태 · 칩 · 자동 열기 · 진행 줄이 붙는다. 채팅 코드는 고치지 않는다.
- 목표: 채팅과 화면 안 진입이 **같은 도구 스펙 · 같은 검증**을 쓴다(모델은 값만, 앱이 검증 · 계산).
- 목표: 화면 안 진입의 동의 · 사용량 기록 · 보내는 데이터 범위를 한 곳(`AiFiller`)에서.
- 목표: 일정을 새 구조로 옮긴다(동작 동일). 일정 새 작성 화면에 화면 안 진입을 붙인다.
- 비목표: 할 일 · 알람 · 일기를 붙이는 일 — 각 기능 세션이 [가이드](../../../apps/walk/docs/features/ai-fill/README.md)를 보고 한다.
- 비목표: 할 일의 지금 경로(`fill_todo_form` · `ChatTodoForm` · `TodoParser`)를 옮기는 일. 공통 경로 옆에 그대로 둔다.
- 반목표: 실패가 사용자에게 오류로 보이는 것. 키 없음 · 동의 없음 · 실패 · 오프라인 · 시간 초과면 **조용히 직접
  입력으로** 떨어진다.
- 반목표: 모델이 저장까지 하는 것. 어떤 진입이든 저장 버튼은 사람이 누른다.

## 3. 접근

| 안 | 내용 | 판단 |
|---|---|---|
| A. sealed 초안 | `sealed class AiFillDraft` 아래 기능별 하위 타입 | Dart sealed 는 하위 타입이 한 라이브러리에 있어야 해 기능마다 같은 파일을 고친다 — 세션 사이 충돌. **안 씀** |
| B. 열린 기반 + 등록 목록 | `abstract class AiFillDraft` · `AiFillForm<D>` · `AiFillOpener<D>`, 목록 두 곳에 한 줄씩 | **고름**(사용자 승인 2026-12-06) |
| C. 기능마다 복제 | 지금 할 일처럼 | 채팅 파일이 기능 수만큼 자란다. 안 씀 |

## 4. 계약

### 도메인 — `lib/domain/ai_fill/`

- `AiFillDraft`(abstract): 채운 초안. `formName` 으로 어느 폼 것인지 안다. `toString` 은 내용을 찍지 않는다.
- `AiFillOutcome<D>`(Freezed union): `filled(D draft, Map echo)` · `rejected(String code)`.
- `AiFillForm<D extends AiFillDraft>`(abstract): `name`(도구 이름, **`fill_<기능>_form`** 꼴) · `spec` · `chatRule`
  (물어보기 시스템 줄) · `hint`(모델에 돌려줄 안내, 기본 문구 있음) · `fill(input)`(검증 → outcome).
  `run(input)` 은 기반이 구현한다 — 성공이면 `{"status":"form_ready", ...echo, "hint"}` 와 `ToolResult.fill`,
  실패면 `{"error": code}`, 던지면 `tool_failed`.
- `AiFillForms`(lazySingleton): **등록 목록 1**. 순서가 도구 · 시스템 줄 순서다(캐시 접두부 — 뒤에 붙인다).
- `AiFillSettings`: 켬/끔 · 동의 벤더. 화면 안 진입 하나의 동의(물어보기 동의가 있으면 따로 묻지 않는다).
- `AiFiller`: 화면 안 한 번 호출. `availability()` → unavailable · needsConsent(vendor) · ready(vendor),
  `consent` · `decline`(끔), `fill(form, text)` → `AiFillResult.filled(draft)` · `failed()`. **던지지 않는다.**
  연결 벤더의 초안 모델 · 생각 끔 · 도구 하나(`form.spec`) · 10초 · 사용량 `ChatUsagePurpose.aiFill`.
  보내는 것: 적은 글 · 오늘 날짜(요일) · 도구 스펙뿐. 모델이 도구를 부르지 않거나 검증이 거절하면 failed.

### 화면 — `lib/presentation/ai_fill/`

- `AiFillOpener<D>`: `formName` · 칩 아이콘(열기 · 저장함) · `chipLabel(context, draft, saved)` ·
  `open(context, draft)` → 저장했나(성공 스낵바는 opener 몫).
- `aiFillOpeners`: **등록 목록 2**(`ai_fill_openers.dart`).
- `AiFillChip` · `openChatFormFill`(Navigator 당 하나만 열기) · `ChatFormHost`(답이 끝나면 한 번 열기).
- `AiFillBar<D>`: 입력 한 줄 + 보내기. 준비 안 됨이면 그리지 않는다. 동의가 필요하면 처음 보낼 때 한 번 묻는다
  (거절이면 끄고 숨긴다 — 물어보기 설정에서 다시 켠다). 채우면 `onFilled(draft)`, 실패면 `onFallback(text)`.

## 5. 채팅 공통화

| 전 | 후 |
|---|---|
| `ChatEvent.eventForm` / `ChatEventFormReady` | `ChatEvent.formFill(callId, draft)` / `ChatFormFillReady` |
| `ToolResult.eventForm` | `ToolResult.fill` (`AiFillDraft?`) |
| `ChatEventForm` · `bubble.eventForms` · `eventFormRequest` | `ChatFormFill` · `bubble.forms` · `formRequest` |
| `consumeEventFormRequest` · `markEventFormSaved` | `consumeFormRequest` · `markFormSaved` |
| `EventFormChip` · `openChatEventForm` · `EventFormHost` | `AiFillChip` · `openChatFormFill` · `ChatFormHost` |
| `ChatToolKind.eventForm` | `ChatToolKind.fillForm`(이름이 `fill_*_form` 이면, `fill_todo_form` 제외) |
| `ChatSession(eventForm:)` | `ChatSession(forms: AiFillForms)` |

할 일 필드(`todoForm` · `ChatTodoForm` · `todoFormRequest` …)는 그대로 둔다. 자동 열기는 지금처럼 공통 폼 첫 것 →
없으면 할 일.

진행 줄 문구는 기능 무관하게 "작성 화면 채우는 중" / "작성 화면 채움". 기능 이름은 칩이 보인다.

## 6. 일정

- `EventFormTools` 가 `AiFillForm<EventFillDraft>` 를 구현한다. 검증 · 계산 · json 은 그대로.
- `EventFillOpener`: 지금 `EventFormChip.label` · `openChatEventForm`(숨긴 분류 안내 · 성공 스낵바)을 옮긴다.
- 새 일정 작성 화면(`isNew`) 맨 위에 `AiFillBar`. 채우면 그 내용으로 다시 시작(`startNew`), 실패면 지금 내용에
  적은 글을 제목으로 넣는다. 고치기 화면에는 없다.

## 7. 빌더 몫

- 입력 칸 모양 · 문구, 설정 스위치 자리(물어보기 설정 '답' 묶음).
- 테스트 배치(구현 구조 그대로).
