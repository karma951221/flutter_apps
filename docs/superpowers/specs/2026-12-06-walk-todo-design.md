# 걷기(Life Log) 할 일 목록 — 설계

> 2026-12-06 · 브레인스토밍 승인("추천대로 진행") · 앱: [걷기](../../../apps/walk/docs/README.md) ·
> 진행 상태는 [걷기 status](../../../apps/walk/docs/status.md) 에만 적는다.
>
> **2026-12-19 바뀜** — 다섯째 보기(§3 · §4)는 없어지고 할 일이 월 · 일 · 목록 보기에 들어갔다.
> [할 일을 달력에 합치기](2026-12-19-walk-todo-calendar-merge-design.md) 를 본다. 모델 · 저장 · AI 는 이 문서 그대로다.

## 1. 의도

일정은 "언제" 가 정해진 것이다. 할 일은 "뭘 해야겠다" 를 적어 두는 목록이다 — 날짜가 없거나 마감만 있다.
사용자가 짧게 말하면("내일까지 보고서 쓰고 장보기 우유 계란") 연결된 LLM(물어보기의 Claude · GPT 키)이
항목 여러 개와 마감일로 나눠 미리 채운 확인 화면을 보이고, 사람이 고쳐 저장한다.

최근 QA 방향(크롬 · 탭 중첩 줄이기, 본문 강조)을 지킨다 — 새 상단 탭이나 새 탭 단계를 만들지 않는다.

## 2. 목표 · 비목표 · 반목표

- **목표(1단계)**: 할 일 추가 · 수정 · 완료/되살리기 · 삭제(되돌리기) · 순서 바꾸기 · 완료 접기/비우기 ·
  화면 안 AI 입력 · 물어보기 도구 · 백업 포함.
- **비목표(2단계로)**: 휴지통 · 검색 · 마감 알림 · 달력에 마감 표시 · 반복 · 분류 · 홈 화면 위젯.
- **반목표**: 키가 없거나 AI 가 실패해서 할 일을 못 넣는 일. AI 는 늘 "있으면 더 좋은 것" — 실패하면 적은
  줄 그대로 한 항목이 들어간다. 사람 확인 없이 AI 가 여러 항목을 쓰는 일도 없다.

## 3. 접근(고른 것)

| 안 | 장단 | 결정 |
|---|---|---|
| **A. 일정 보기 고르기 다섯째 칸 '할 일'** (월 · 주 · 일 · 목록 · 할 일) | 탭 단계가 늘지 않는다. `tools_tab.dart` 를 건드리지 않아 `walk-top-tabs` 작업과 겹치지 않는다. 보기 전환과 기억(lastView)을 그대로 쓴다 | **채택** |
| B. 도구 탭 넷째 상단 탭 '할 일' | 찾기 쉽다. 상단 탭이 넷이 되고 `tools_tab.dart` 를 고쳐 다른 세션을 기다려야 한다 | 뺌 |
| C. 목록 보기 위 섹션 | 화면 하나. 일정 목록과 섞여 길어지고 입력창 자리가 애매하다 | 뺌 |

## 4. 화면

```
┌ 월 │ 주 │ 일 │ 목록 │[할 일]┐   ← ScheduleHeader. 할 일 보기는 ‹ › · [오늘] 없음(목록과 같은 높이)
│ 지난 마감                     │   ← AppSectionHeader. 비어 있는 묶음은 그리지 않는다
│ ☐ 보고서 쓰기        12/5   │   ← 마감은 오른쪽 작은 글(지난 것은 error 색)
│ 오늘                          │
│ ☐ 우유 사기                   │
│ 앞으로                        │
│ ☐ 발표 준비      12/9 (화)  │
│ 날짜 없음                     │
│ ☐ 계란 사기                   │
│ ▸ 완료 3                     │   ← 누르면 펼침. 펼치면 [완료 비우기]
│[할 일을 짧게 적어 보세요   ➤]│   ← 아래 고정 입력창
└──────────────────────────────┘
```

- 묶음: **지난 마감**(마감 < 오늘) · **오늘** · **앞으로**(마감 > 오늘) · **날짜 없음** · **완료**(접힘, 기본 닫힘).
  지난 · 앞으로는 마감 날짜 순(같으면 순서값). 오늘 · 날짜 없음은 순서값 순이고 **길게 눌러 끌어** 순서를 바꾼다.
  완료는 완료 시각 최근 순.
- 행: 앞 체크박스(누르면 완료/되살리기) · 제목(완료면 취소선 · 흐리게) · 메모 있으면 한 줄 미리보기 · 마감.
  행을 누르면 **편집 시트**(제목 · 메모 · 마감일 고르기/지우기 · [삭제] · [저장]).
  왼쪽으로 밀면 삭제 + 되돌리기 스낵바(`AppSnackBar`, 셸 Scaffold).
- [완료 비우기]: `AppConfirmDialog`(되돌릴 수 없음) → 완료 항목 영구 삭제.
- 빈 상태: `AppPlaceholder`(아이콘 · "할 일을 적어 두세요"). 입력창은 늘 보인다.
- 할 일 보기에서는 셸의 새 일정 ＋(FAB) · 숨긴 분류 줄을 그리지 않는다. 일정 알림 띠는 그대로.
- 키보드: 입력창은 할 일 보기 아래에 붙고 셸 Scaffold 의 inset 처리를 따른다(물어보기 입력창처럼 보낸 뒤
  `KeyboardInsets.resync`).

## 5. 입력 — 화면 안 AI

보내기를 누르면(입력이 공백뿐이면 비활성):

1. **AI 를 쓸 수 있으면**(키 · 연결 벤더 · 전송 동의 · 일정 설정 "할 일 AI 정리" 켬): 입력창에 진행 표시,
   `TodoParser` 가 한 라운드 호출 → 항목 1~20개 → **확인 시트**.
2. **동의만 없으면**: 일기 AI 스토리처럼 동의 다이얼로그를 한 번 → 동의면 1, 거절이면 3.
3. **쓸 수 없으면**(키 없음 · 설정 끔 · 거절): 적은 줄 그대로 한 항목(제목 최대 100자, 넘으면 자르고 나머지는
   메모로)을 바로 넣는다. 안내 없음.
4. **실패**(네트워크 · 오프라인 · 10초 초과 · 거절 · 형식 오류 · 빈 결과): 3 처럼 넣고 info 스낵바
   "AI 정리를 못 해 적은 그대로 넣었어요" 한 번.

**확인 시트**(`showAppSheet` + `AppSheetScaffold.draggable`): 항목마다 체크(기본 켬) · 제목 입력 · 마감 칩
(눌러 날짜 고르기/지우기). 아래 [N개 추가]. 닫으면 아무것도 쓰지 않고 입력창 글은 남는다. 추가하면 입력창을 비운다.

`TodoParser`(`StoryClassifier` 패턴): 연결 벤더의 초안 모델(`draftModelOf`), 도구 · 생각 없음,
`maxOutputTokens` 600, 시스템 규칙 + 오늘 날짜(요일 포함) + 사용자 글. 출력은 JSON
`{"items":[{"title":"…","due":"YYYY-MM-DD"|null,"note":"…"|null}]}` 만. 파싱은 앞뒤 코드 울타리를 벗기고
첫 `{`~끝 `}` 를 읽는다. 제목 빈 것은 버리고, 날짜가 틀리면 마감 없음. 던지지 않는다(실패는 결과값).
사용량은 `ChatUsagePurpose.todoParse` 로 기록, 잘못된 키면 키 상태를 invalid 로.

## 6. 입력 — 물어보기 도구

`fill_todo_form`(`fill_event_form` 과 같은 구조): 입력 `items: [{title, due_date?, note?}]`(1~20).
앱이 검증(빈 제목 · 날짜 형식 · 개수)해 틀리면 `{"error": code}`. 할 일을 쓰지 않는다 — 세션이
`ChatEvent.todoForm` 을 내고, cubit 이 답 말풍선에 **할 일 칩**("할 일 N개 확인")을 붙이고, 답이 끝나면 첫
요청을 한 번 연다(일정 작성과 같은 게이트 규칙, 호스트를 같이 쓴다). 칩/자동으로 같은 **확인 시트**를 열고,
추가하면 칩이 "추가함". 사용자 기록을 보내지 않으므로 기록 참고 · 임시 대화와 상관없이 도구 목록 맨 끝에
싣는다(`fill_event_form` 뒤). 시스템 규칙 한 줄: 해야 할 일 · 목록을 적어 두려 하면 `fill_todo_form`,
약속처럼 시각이 정해진 것은 `fill_event_form`.

## 7. 모델 · 저장

`TodoItem`(Freezed primary constructor): `id` · `title`(≤ 100자) · `note`(≤ 2000자, 빈 문자열 허용) ·
`due`(날짜만, nullable) · `doneAt`(nullable) · `sort`(int) · `createdAt` · `updatedAt`.
`TodoDraft`: `title` · `note` · `due` — 확인 시트 · 도구 · 파서가 주고받는다.

- 같은 일정 drift DB(`schedule`)에 `Todos` 표. `schemaVersion` 1 → 2, `onUpgrade` 에서 `createTable(todos)`.
  날짜 · 시각은 일정 표처럼 문자열(`due` 는 `YYYY-MM-DD`, 시각은 ISO).
- 새 항목의 `sort` = 지금 최대 + 1(목록 끝). 끌어 옮기면 그 묶음 항목의 `sort` 를 다시 매긴다.
- 삭제는 하드 삭제. 되돌리기는 지운 행을 그대로 다시 넣는다.
- 변경 알림 스트림(`changes`)으로 화면이 다시 읽는다.
- **백업**: 일정 영역의 `schedule/data.json` 에 `todos` 행을 더한다. 예전 백업(키 없음)은 할 일을 비운 채
  복원한다. 영역 schema 값은 DB `schemaVersion` 을 그대로 쓴다.

## 8. 설정

일정 설정 화면에 스위치 행 하나 — "할 일 AI 정리"(기본 켬, prefs). 백업의 일정 설정 키에 포함.

## 9. 계층 · 위치

- domain: `domain/schedule/entity/todo_item.dart` · `domain/schedule/repository/todo_repository.dart` ·
  `domain/schedule/usecase/todo_use_case.dart` · `domain/schedule/todo_ai/{todo_parser,todo_parse_prompt}.dart` ·
  `domain/chat/tool/todo_form_tools.dart`
- data: `data/schedule/database/tables.dart`(Todos) · `data/schedule/drift_todo_repository.dart` · 백업 영역
- presentation: `presentation/schedule/{cubit/todo_cubit.dart, widget/todo_view.dart, widget/todo_input_bar.dart,
  widget/todo_confirm_sheet.dart, widget/todo_edit_sheet.dart}` · 채팅 `widget/todo_form_chip.dart`
- 테스트는 같은 경로를 `test/` 아래에 비춘다.

## 10. 빌더에게 맡긴 것

문구(ko · en · ja), 아이콘, 시트 안 배치, 진행 표시 모양, 끌기 손잡이 유무는 `ui-guide.md` 와 공통 위젯
규칙 안에서 정한다.

## 11. 2단계 후보

휴지통 · 검색(일정 검색에 할 일 포함) · 마감 알림(마감일 아침) · 월 달력 칸에 마감 점 · 반복 · 분류 · 홈 위젯.
