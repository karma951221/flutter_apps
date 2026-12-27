# AI 모드 — 기능에 붙이는 방법

> [걷기 허브](../../README.md) · [진행 현황](../../status.md) · [설계](../../../../../docs/superpowers/specs/2026-12-18-walk-ai-mode-design.md) ·
> 앞 단계: [AI로 채우기](../ai-fill/README.md)

화면 어디서든 ✨ 를 누르면 아래에 입력 줄이 뜨고, 말로 시키면 **AI 가 바로 저장한다.** 한 일은 결과 카드로 남고
[되돌리기]로 되돌린다. 지우기 · 여러 회차 고치기는 확인 카드에서 사람이 [지우기 · 적용]을 눌러야 한다.

[AI로 채우기](../ai-fill/README.md)(폼만 채우고 저장은 사람)는 그대로 있다 — 키가 없을 때, 사용자가 "화면 열어 줘 · 내가 쓸게"
라고 할 때, 작성 화면 안 입력 줄에서 쓴다.

## 한눈에

```text
domain/ai_action/
  ai_action.dart          AiAction · AiActionGroup · AiActionOutcome(done · confirm · rejected)
                          AiActionReceipt(결과 카드 · undo) · AiActionPreview(확인 카드)
  ai_actions.dart         ← 등록 목록(기능마다 생성자 인자 + groups 끝에 한 줄)
domain/<기능>/ai_action/   기능별 도구 묶음(예: schedule/ai_action/event_actions.dart)
core/di/ai_mode_module.dart  AI 모드 전용 ChatSession(@Named aiModeSession, 임시 대화)
presentation/ai_mode/
  cubit/                  AiModeCubit · AiModeState(턴 · 카드 상태)
  widget/ai_mode_panel.dart   셸 아래 입력 줄 · 펼치기 · 키 없음 · 동의
  widget/ai_mode_card_view.dart  결과 · 확인 카드
presentation/shell/        탭바 가운데 ✨ 칸 · 패널 자리 · 물어보기(✨ 전체 화면) · 뒤로가기 · "지금 화면" 한 줄
```

세션 · 확인 기다리기 · 카드 · 되돌리기 · 진행 줄은 등록만 하면 따라온다. **채팅 · AI 모드 코드는 고치지 않는다.**

## 붙이는 순서 (기능 하나)

1. **도구 묶음** — `XActions extends AiActionGroup`(`@lazySingleton`, `domain/<기능>/ai_action/`).
   - `rule`: 시스템 줄 한 단락 — 언제 어느 도구를 부르나, 고치기 전 먼저 읽어 id 를 찾으라는 것, 지우기는 사용자 확인.
   - `actions`: 도구들. 이름은 **`<기능>_<동사>`**(`x_list` · `x_create` · `x_update` · `x_delete`).
2. **도구 하나** — `AiAction` 을 구현한다.
   - `readOnly`: 읽기만이면 참(다른 읽기와 함께 병렬). 쓰기는 호출 순서대로 하나씩 돈다.
   - `perform(input)`: 검증 · 계산 · 저장은 여기서. 틀리면 `AiActionOutcome.rejected('invalid_x')`.
   - 저장했으면 `AiActionOutcome.done(echo, receipt: AiActionReceipt(...))`. `echo` 는 모델이 다음 말에 쓸 것(id · 제목 · 날짜),
     `receipt.undo` 는 되돌리기 — **그사이 다른 곳에서 바뀌었으면 덮지 말고 false.**
   - 지우기 · 여러 개 · 반복 여러 회차처럼 되돌리기 어려운 것은 `AiActionOutcome.confirm(preview, apply)` — 확인 전에는 쓰지 않는다.
   - 만들기 검증은 그 기능의 `fill_<기능>_form`(`AiFillForm.fill`)을 그대로 쓴다 — 같은 말이면 같은 값이 된다.
   - 화면 갱신: 저장소의 `changes` 를 cubit 이 이미 들으면 그대로 된다. 아니면 그 cubit 이 저장소 변화를 듣게 고친다.
3. **도구 이름 접두사** — `tool_summary.dart` 의 `aiActionPrefixes` 에 `'x_'` 한 줄(진행 줄 · 사용량이 `appAction` 으로 잡는다).
4. **등록** — `AiActions` 생성자 인자와 `groups` **끝에** 넣는다.
5. **카드 문구** — `AiActionArea` 에 기능을 더하고, l10n `walkAiModeAction`(결과 카드 라벨) · `walkAiModeConfirmTitle`(확인 카드
   머리)의 select 에 `x_<동사>` 를 넣는다. 카드 아이콘은 `ai_mode_card_view.dart` 의 `_iconOf`.
6. **테스트** (구현 구조 그대로)
   - `test/domain/<기능>/ai_action/x_actions_test.dart` — 이름 꼴 · 읽기 결과 · 저장 · 되돌리기(성공 · 그사이 바뀜) · 확인 전 미저장 · 오류 코드.

## 보내는 데이터 · 동의

- AI 모드는 물어보기와 같은 키 · 같은 동의(`ChatSettings.consentedVendor`, 범위 4 = 앱을 바로 바꾼다 · 주고받기 기록 포함)를 쓴다. 동의가 없으면 패널이 한 번 묻는다
  (일정 · 할 일을 읽고 바로 넣고 고친다 · 카드로 되돌린다 · 지우기는 확인 뒤).
- 앱 조작 도구는 [내 기록 참고]와 상관없이 싣는다(AI 모드를 켜며 동의했다). 일기 · 걸음 같은 기록 도구는 [내 기록 참고]를 따른다.
- 질문 앞에 "[지금 화면: 도구 › 일정]" 한 줄을 붙인다(셸의 `_aiScreen`).
- AI 모드 대화는 저장하지 않는다(임시 대화 — 위키 · 지난 대화 찾기 없음). 닫으면 비우고, 되돌리기는 열려 있는 동안만.
- 말로 한 글은 폰의 음성 인식기가 받아 적고, `SpeechRestorer` 가 그 글만(물어보기 동의가 있으면 저장한 사람 이름과 함께) 보내 바로잡는다. 목소리는 보내지 않는다.
- 물어보기 탭도 같은 도구를 싣는다(6단계). 그 대화는 저장되지만 카드는 기록에 남기지 않는다.

## 기능별 체크리스트

### 일정 · 할 일 (1단계, 2026-12-18)

- [x] `EventActions` — `event_list`(기간 · 검색) · `event_create` · `event_update`(옮기기 · 반복은 회차만 바로, 이후 모두 · 모두는 확인) · `event_delete`(늘 확인)
- [x] `TodoActions` — `todo_list` · `todo_create`(여러 개) · `todo_update`(끝냄 · 다시 · 제목 · 마감 · 메모) · `todo_delete`(여러 개, 확인)
- [ ] 실제 키 · 기기 — [AM-1~AM-8](../../testing.md#ai-모드-기기-시나리오--대기)

### 알람 · ＋ 에서 AI 먼저 (2단계, 2026-12-18)

- [x] `AlarmActions` — `alarm_list` · `alarm_create` · `alarm_update`(시각 · 요일 · 이름 · 켬/끔 · 다음 건너뛰기) · `alarm_delete`(확인)
- [x] 알람 목록은 저장소를 듣지 않는다 — 셸이 `AiModeCubit.changes` 를 듣고 다시 읽는다. **저장소를 듣지 않는 화면을 붙일 때는 같은 식으로 셸에서 다시 읽게 한다**
- [x] ＋ 에서 AI 먼저 — 기능의 ＋ 는 `openAiFirst(context, AiModeEntry.x, 지금까지의 열기)` 한 줄. `AiModeEntry` 와 l10n `walkAiModeEntryExample` 에 기능을 더한다
- [ ] 실제 키 · 기기 — [AM-9~AM-12](../../testing.md#ai-모드-기기-시나리오--대기)

### 일기 · 걸음 목표 · 일기 잠금 (3단계, 2026-12-18)

- [x] `DiaryActions` — `diary_create` · `diary_trash`(확인). 잠겨 있으면 `diary_locked` — **일기처럼 잠금이 있는 기능은 `AiDiaryAccess` 같은 게이트를 도구 안에서 본다**
- [x] AI 모드 세션은 일기가 잠긴 동안 기록 도구(일기 찾기 등)를 싣지 않는다(`AiModeCubit(diaryAccess:)`)
- [x] `WalkActions` — `walk_set_goal`. 앱 위 cubit 은 셸이 `changes` 를 듣고 `reload()`
- [x] 일기 ＋ 를 AI 먼저로
- [ ] 실제 키 · 기기 — [AM-13~AM-16](../../testing.md#ai-모드-기기-시나리오--대기)

### 화면 열기 · 테마 · 피드 (5단계, 2026-12-18)

- [x] `AppActions` — `screen_open`(탭 · 상단 탭 · 기능 설정) · `settings_update`(테마). **도구로 할 수 없는 일은 새 도구를 만들기 전에 `screen_open` 으로 화면을 연다** — 화면을 더하면 `AiScreen` 과 셸 `_openAiScreen` 에 한 줄
- [x] `FeedActions` — `feed_list` · `feed_bookmark` (2026-12-27 피드와 함께 제거)
- [ ] 실제 키 · 기기 — [AM-17~AM-19](../../testing.md#ai-모드-기기-시나리오--대기)

### 물어보기 탭에도 같은 도구 (6단계, 2026-12-18)

- [x] 물어보기 세션도 `AiActions` 를 싣고, 말풍선 아래에 같은 카드(`ChatBubble.actions`)를 그린다 — **도구를 붙이면 두 곳에 함께 실린다**
- [x] 변화 알림은 도메인 `AiActionChanges` 하나 — 저장소를 듣지 않는 화면은 셸에서 이것을 듣고 다시 읽게 한다
- [ ] 실제 키 · 기기 — [AM-20](../../testing.md#ai-모드-기기-시나리오--대기)

### 주고받기 (2026-12-27)

- [x] `GiftActions` — `gift_list`(사람 · 유형 · 방향 · 기간 · 합계는 앱이 셈) · `gift_create`(한 건, 이름이 비슷한 사람이 있으면 묻게 한다) · `gift_update`(방향 · 유형 · 금액 · 물건 · 메모) · `gift_delete`(확인). 행사 날짜 · 사람 · 유형 고치기는 `screen_open` 의 `gift`
- [x] ＋ 를 AI 먼저로. 동의 범위 4(사람 이름 · 금액) — 한 번 다시 묻는다. 전화번호는 보내지 않는다
- [ ] 실제 키 · 기기 — [AM-26~AM-30](../../testing.md#ai-모드-기기-시나리오--대기)

### 다음 (설계 §7)

- [x] 일기 고치기(`diary_update`, 늘 확인) · 알람 쉬는 기간(`alarm_pause`) (2026-12-19)
- [x] 말로 하기 — 입력 줄 마이크(`SpeechInput` · `speech_to_text`), 알아들은 말은 칸에만 적고 보내기는 사람이 (2026-12-19)
- [ ] 물어보기 탭에 같은 도구 싣기(확인 카드 · 결과 카드를 말풍선에)
