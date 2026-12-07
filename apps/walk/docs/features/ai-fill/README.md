# AI로 채우기 — 기능에 붙이는 방법

> [걷기 허브](../../README.md) · [진행 현황](../../status.md) · [설계](../../../../../docs/superpowers/specs/2026-12-06-walk-ai-fill-design.md) ·
> [실행 계획](../../../../../docs/superpowers/plans/2026-12-06-walk-ai-fill.md)

사용자가 짧게 말하면 LLM 이 **작성 화면의 폼을 채우고, 저장은 사람이 누른다.** 진입은 두 곳이다.

1. **물어보기** — 모델이 `fill_<기능>_form` 도구를 부른다 → 답 말풍선 아래 칩 → 답이 끝나면 작성 화면이 한 번 열린다.
2. **작성 화면 안** — `AiFillBar` 입력 한 줄 → 지금 폼을 채운다.

둘 다 **같은 도구 스펙 · 같은 검증**을 쓴다. 기준 예시는 일정이다.

## 한눈에

```text
domain/ai_fill/                 공통 — 고치지 않는다(등록 목록 한 줄만)
  ai_fill_draft.dart            AiFillDraft (초안 인터페이스)
  ai_fill_form.dart             AiFillForm<D> · AiFillOutcome<D>
  ai_fill_forms.dart            ← 등록 목록 1 (도메인)
  ai_filler.dart                화면 안 한 번 호출 · 동의 · 사용량
presentation/ai_fill/
  ai_fill_opener.dart           AiFillOpener<D>
  ai_fill_openers.dart          ← 등록 목록 2 (화면)
  ai_fill_bar.dart              화면 안 입력 한 줄
  ai_fill_chip.dart             물어보기 칩 · openChatFormFill
```

물어보기 세션 · 채팅 상태 · 칩 · 자동 열기 · 진행 줄은 등록만 하면 따라온다. **채팅 코드는 고치지 않는다.**

## 붙이는 순서 (기능 하나)

1. **초안** — `XFillDraft implements AiFillDraft` (Freezed, 단일 모델 패턴). `formName` 은 도구 이름.
   `toString` 은 내용(제목 · 메모)을 찍지 않는다.
2. **도메인 폼** — `XFormTools extends AiFillForm<XFillDraft>` (`@lazySingleton`).
   - `name`: **`fill_<기능>_form`** 꼴(진행 줄이 이 이름으로 '작성 화면 채우는 중' 을 맞춘다).
   - `spec`: 모델은 정해진 값(날짜 `YYYY-MM-DD` · 벽시계 `HH:mm` · 분 · 짧은 글)만 준다. 말하지 않은 값은 빼게 쓴다.
   - `chatRule`: 물어보기 시스템 줄 한 줄 — 언제 부르나. "저장했다고 말하지 않는다" 를 넣는다.
   - `fill(input)`: 검증 · 계산(기본값 · 자정 넘김 · 길이 자르기 · 이름 맞추기)은 여기서. 틀리면
     `AiFillOutcome.rejected('invalid_x')`, 맞으면 `AiFillOutcome.filled(draft, echo)`. `echo` 는 모델이 다음 말에
     쓸 요약만(제목 · 날짜). `status` · `hint` · `tool_failed` 는 기반 `run` 이 붙인다.
   - 사용자 기록을 읽지 않는다 — 그래서 [내 기록 참고]와 상관없이, 임시 대화에도 실린다.
3. **도메인 등록** — `AiFillForms` 생성자에 인자를 더하고 `all` **끝에** 넣는다(캐시 접두부를 흔들지 않게).
4. **opener** — `XFillOpener extends AiFillOpener<XFillDraft>` (`presentation/<기능>/ai_fill/`).
   `formName` · 아이콘 셋 · `chipLabel`(열기 "X 작성 열기 — …" / 저장함 "저장함 — …") · `open(context, draft)`
   (작성 화면을 열고 저장했으면 true, 성공 스낵바는 여기서).
5. **화면 등록** — `aiFillOpeners` 에 `XFillOpener()` 한 줄.
6. **화면 안 진입** — 작성 화면(새로 쓰기만) 맨 위에:

   ```dart
   if (isNew && getIt.isRegistered<AiFiller>())
     AiFillBar<XFillDraft>(
       form: getIt<XFormTools>(),
       hintText: l10n.walkXAiFillHint,          // 예: "예: 내일 7시 기상"
       onFilled: (draft) => cubit.startNew(draft.x),   // 폼을 그 초안으로 다시 시작
       onFallback: (text) => cubit.startNew(state.draft.copyWith(title: clip(text))),
     ),
   ```

   키 없음 · 꺼짐이면 그리지 않고, 동의는 처음 보낼 때 한 번(물어보기 동의가 있으면 묻지 않음), 실패 ·
   오프라인 · 시간 초과면 `onFallback` 으로 조용히 직접 입력에 넘긴다. 이것들은 `AiFiller` · `AiFillBar` 몫이라
   기능에서 다시 하지 않는다.
7. **l10n** — 칩 라벨 둘(열기 · 저장함) · 입력 칸 안내 하나. 진행 줄 · 동의 · 설정 문구는 공통이 이미 있다.
8. **테스트** (구현 구조 그대로)
   - `test/domain/<…>/x_form_tools_test.dart` — 이름 꼴 · 필수 값 · 오류 코드 · 계산 · `toString` 에 내용 없음.
   - `test/presentation/<기능>/ai_fill/x_fill_opener_test.dart` — 칩 라벨 · 열고 저장하면 true.
   - 작성 화면에 줄을 붙였으면 `ScriptedFillModel` · `fakeAiFiller`(`test/support/ai_fill_fakes.dart`)로
     채우기 · 실패 · 키 없음 세 가지(예: `event_editor_page_ai_fill_test.dart`).

물어보기 쪽은 `chat_session_test` 에 따로 넣지 않아도 된다 — 공통 경로는 일정으로 시험한다. 지시 줄이 다른 도구와
부딪히면(예: 일정 vs 할 일) `chatRule` 에 "X 는 fill_y_form" 처럼 갈래를 적는다.

## 기능별 체크리스트

### 할 일 (walk-todo 세션)

지금 할 일은 공통 구조 **옆에 따로** 있다: `TodoFormTools`(`fill_todo_form`) · `ToolResult.todoForm` ·
`ChatEvent.todoForm` · `ChatTodoForm` · `bubble.todoForms` · `todoFormRequest` · `TodoFormChip` · `openChatTodoForm` ·
`ChatFormHost` 의 할 일 분기 · `ChatToolKind.todoForm` · 화면 안은 `TodoParser`(JSON 답 파싱).

- [ ] `TodoFillDraft(List<TodoDraft>)` · `TodoFormTools extends AiFillForm<TodoFillDraft>` — 검증은 지금 `_run` 그대로
- [ ] `AiFillForms` 에 등록(일정 뒤) — 도구 순서가 지금과 같다
- [ ] `TodoFillOpener` — 칩 "할 일 N개 확인" · `open` 은 확인 시트 → `addDrafts` → 스낵바
- [ ] 위 할 일 전용 필드 · 이벤트 · 칩 · 호스트 분기 · `ChatToolKind.todoForm` · 할 일 진행 줄 문구를 지운다
      (`chatToolKindOf` 의 `fill_todo_form` 줄도). 자동 열기 우선순위는 "한 답에 첫 초안 하나"로 같아진다
- [ ] 화면 안: `TodoParser` 를 `AiFiller.fill(todoForm, text)` 로 바꿀지 결정 — 동의 · 설정이 `AiFillSettings` 하나로
      모인다(지금 `SchedulePreferences.todoAiVendor/Enabled` 는 옮기거나 지운다). 확인 시트 흐름은 그대로
- [ ] 테스트: `chat_cubit_todo_form_test` · `todo_form_chip_test` · `chat_session_test` 할 일 묶음을 새 이름으로

### 알람 (새 세션)

- [ ] `AlarmFillDraft` — 알람 편집 화면이 받는 값(시각 · 반복 요일 · 이름 · 알람음은 빼기 권장)
- [ ] `AlarmFormTools`(`fill_alarm_form`) — 시각 `HH:mm`, 요일 배열 `mon`…`sun`, 라벨. 검증: 시각 범위 · 요일 값
- [ ] `chatRule`: "알람 · 기상 시각을 맞춰 달라고 하면" — 지금 읽기 도구 `list_alarms` 와 갈래를 적는다
- [ ] `AlarmFillOpener` — 칩 "알람 만들기 열기 — 7:00 · 평일", `open` 은 알람 편집 화면(새 알람)
- [ ] 알람 편집 화면(새 알람)에 `AiFillBar`

### 일기 (walk-diary-draft 세션) — 붙임(2026-12-08)

- [x] ✨ 자동 초안(`diaryDraft`)은 그대로 두고, 새 기록 작성 화면 맨 위에 `AiFillBar` 를 함께 둔다(편집 화면엔 없음).
      ✨ 는 지금 기록(사진 · 장소 · 날씨)으로 쓰고, 바는 사용자가 적은 말로 채운다
- [x] `DiaryFillDraft`(글 · 태그 · 시각 · 장소 이름) · `DiaryFormTools`(`fill_diary_form`) — 스토리는 담지 않는다
      (올릴 때 AI 스토리 고르기 · 기본 스토리가 맡는다). 태그는 `TagName.normalize` · 최대 5개, 일기 설정의
      **해시태그 자동 달기**를 껐으면 버린다. 날짜만이면 그날 정오, 시각만이면 오늘, 미래는 `future_time` 거절
- [x] `DiaryFillOpener` — 칩 "일기 쓰기 열기 — 첫 줄" · 올리면 "올림 — 첫 줄", `open` 은 작성 화면(새 기록, `pushDiaryRoute` 라 잠금이 먼저)
- [x] 일기 글은 사용자 기록이다 — **모델에 지난 일기를 보내지 않는다**(도구는 받은 값만 채운다). 실패하면 적은 글을 글 칸에
- [ ] 실제 키 · 기기 확인 — 바로 채우기 · 물어보기 "일기 써 줘" 칩 · 해시태그 자동 달기 끔

## 보내는 데이터 · 동의 · 사용량

- 화면 안: 적은 글(500자까지) · 오늘 날짜 · 요일 · 시간대 · 그 폼의 도구 스펙과 `chatRule` 만(`AiFillPrompt`).
  지금 폼 내용 · 사용자 기록은 보내지 않는다.
- 동의: `AiFillSettings.consentedVendor` 또는 물어보기 동의 중 하나. 끄기 · 켜기는 물어보기 설정 '답' 묶음의
  "AI로 채우기" 스위치 하나(기능마다 따로 두지 않는다).
- 사용량: `ChatUsagePurpose.aiFill` — 사용량 화면에 "AI로 채우기" 꼬리표.
- 모델: 연결 벤더의 초안 모델(`draftModelOf`) · 생각 끔 · 10초.
