# 모닥 디자인 · 화면 조립 규칙

> [모닥 허브](README.md) · [기획서](overview.md) · [브랜드](brand.md) · [아키텍처](../../../docs/architecture.md)

2단계(화면)의 기준 문서다. 색 · 로고 · 스플래시 순서는 [브랜드](brand.md)가 기준이고, 이 문서는
**어떤 화면이 있고 어떻게 잇고 무엇으로 조립하는지**를 정한다. 진행 상태는 [진행 현황](status.md)에만 적는다.

## 1. 인상

**North Star:** 밤에 피운 모닥불 둘레. 화면은 조용한 밤(남색 · 크림)이고, 불빛(주황)은 **누를 수 있는 것과
"지금 타고 있는 것"(다가오는 불 지피기 · 내 자리)** 에만 켠다.

- 사람이 주인공이다 — 목록 행은 아바타 · 닉네임 · 인원(곁에 앉은 사람 수)을 먼저 보여준다
- 앱 안 말은 [브랜드 어휘](brand.md)를 그대로: 모임 = **모닥**, 번개 = **불 지피기**(불), 가입 = **곁에 앉기**,
  나가기 = **자리 뜨기**, 모닥 닫기 = **모닥 끄기**, 불 취소 = **불 끄기**, 모임장 = **모닥지기**
- 카드 안에 카드 금지. 목록은 `AppListTile` 줄, 묶음은 `AppSectionHeader`
- 서체는 시스템 기본(v1). 서체 번들은 3단계에서 다시 본다

## 2. 화면 지도

```
스플래시 ─┬─ (로그인 안 함) → 둘러보기 탭만(찾기) — 곁에 앉기 · 만들기를 누르면 로그인으로
          └─ (로그인 함) ─┬─ 14세 확인 · 모닥 프로필 없음 → 시작하기(프로필 설정)
                          └─ 홈 셸(아래 탭 3개)
홈 셸
 ├ 내 모닥   /home            내가 앉은 모닥 목록 + 다가오는 내 불 묶음 · 빈 상태 → 찾기 / 만들기
 ├ 찾기      /explore         관심사 칩 · 동네 · 이름 검색, 커서 20개씩
 └ 나        /me              내 프로필 · 고치기 · 차단 목록 · 로그아웃
/groups/new                   모닥 만들기
/groups/:id                   모닥 상세(소개 · 인원 · 모닥지기 · 다가오는 불 · 곁에 앉기/채팅 열기)
/groups/:id/edit              모닥 고치기(모닥지기)
/groups/:id/members           멤버 목록(모닥지기는 내보내기, 누구나 신고 · 차단)
/groups/:id/chat              채팅
/groups/:id/events/new        불 지피기
/events/:id                   불 상세(때 · 곳 · 참여자 · 참여/취소 · 불 끄기)
/users/:id                    사람 프로필(닉네임 · 소개 · 동네 · 관심사 · 신고 · 차단)
/sign-in · /sign-up           로그인 · 가입(가입 화면에 14세 확인 체크)
/onboarding                   시작하기(동네 · 관심사 · 소개, 14세 확인을 아직 안 한 계정)
```

- 라우터는 `go_router` + `StatefulShellRoute.indexedStack`(탭 3개). 셸 밖 화면은 탭 위로 push 한다
- **인증 게이트**: `redirect` 하나가 세션 상태(로그인 여부 · 프로필 준비 여부)를 읽는다.
  - 로그인 안 함: `/explore` · `/groups/:id`(읽기만) · `/sign-in` · `/sign-up` 만 허용. 나머지는 `/sign-in?from=…`
  - 로그인 했지만 준비 안 됨(`ageConfirmed=false`): `/onboarding` 으로
  - `from` 은 `/` 로 시작하고 `//` 가 아닌 앱 안 경로만 믿는다(pawlog 와 같은 규칙)
- 세션 상태는 앱 전역 `SessionCubit`(authStateChanges + fetchMyProfile)이 들고, 라우터의 `refreshListenable` 로 묶는다

## 3. 화면별 상태 · 동작

| 화면 | 상태 | 핵심 동작 · 문구 |
|---|---|---|
| 스플래시 | 애니메이션 + 초기화 | [브랜드 §스플래시](brand.md). 끝나면 세션 상태로 첫 화면 결정 |
| 로그인 · 가입 | 폼 · 제출 중 · 실패 | `AuthTextField`. 가입: 이메일 · 비밀번호 · 닉네임 · "만 14세 이상이에요" 체크(없으면 버튼 비활성) |
| 시작하기 | 관심사 로딩 · 폼 | 동네(글자) · 관심사 칩(0~10) · 소개(≤150) · 14세 확인. 저장하면 홈 |
| 내 모닥 | 로딩 · 빈 · 목록 · 오류 | 빈 상태 `AppPlaceholder`: "아직 곁에 앉은 모닥이 없어요" + 찾기 · 만들기. 닫힌 모닥은 "꺼진 모닥" 표시 |
| 찾기 | 첫 로딩 · 목록 · 더 불러오기 · 빈 · 오류 | 관심사 칩(가로 스크롤, 하나만) · 검색어(이름) · 동네 입력. `AppLoadMoreListener` + `AppListFooter` |
| 모닥 상세 | 로딩 · 본문 · 오류 | 비멤버: 주 버튼 "곁에 앉기"(정원이면 비활성 "자리가 다 찼어요"). 멤버: "이야기하러 가기"(채팅) · 더보기(자리 뜨기 · 신고). 모닥지기: 고치기 · 모닥 끄기 |
| 채팅 | 첫 로딩 · 목록 · 이전 불러오기 · 보내는 중 | 아래부터 쌓는 `reverse` 목록. 시스템 메시지는 가운데 작은 글씨. 내 메시지 길게 눌러 지우기, 남의 메시지 길게 눌러 신고 · 차단. 닫힌 모닥은 입력창 대신 안내 띠 |
| 불 지피기 | 폼 | 제목 · 설명 · 날짜/시간 고르기 · 곳 · 정원(선택). `EventInputPolicy` 로 먼저 확인 |
| 불 상세 | 로딩 · 본문 | 참여/취소 주 버튼, 시작했으면 버튼 없음, 꺼진 불은 `AppBanner(warning)` "불이 꺼졌어요" |
| 멤버 목록 · 사람 | 로딩 · 목록 | 행 `AppListTile` + `AppAvatar`. 더보기 `AppOverflowMenu`(내보내기 · 신고 · 차단) |
| 나 | 프로필 · 메뉴 | 고치기(시작하기와 같은 폼 재사용) · 차단한 사람 · 로그아웃(`AppConfirmDialog`, `isDestructive: false`) |

- **신고**는 공용 시트 하나(`showReportSheet(target)`): 사유 `AppSelectTile` 6개 + 상세 입력(기타면 필수) → 보내면 `AppSnackBar.success("신고를 받았어요")`
- **되돌리기 어려운 동작**(자리 뜨기 · 내보내기 · 모닥 끄기 · 불 끄기 · 메시지 지우기 · 차단)은 `AppConfirmDialog.show`
- **실패 문구**는 `Failure.code` → `l10n` `failure_localizations` 로만 만든다. 화면에 오류 문자열을 직접 쓰지 않는다

## 4. 조립 규칙

- 루트 [CLAUDE.md](../../../CLAUDE.md)의 UI 공통 위젯 규칙을 그대로 따른다(`design_system` 위젯 · `AppSpacing` · `AppRadius` · `AppMotion`, `Colors.*` · 숫자 여백 금지)
- 모닥 전용 위젯은 `lib/presentation/common/widget/`(여러 화면) 또는 `lib/presentation/<feature>/widget/`
- 상태는 화면마다 `Cubit` + freezed 상태(sealed union 또는 primary constructor). 화면은 UseCase 파사드만 주입받는다(get_it)
- 페이지는 콜백으로 이동을 받는다(`onOpenGroup(id)` 등) — 라우터만 `context.push` 를 안다(pawlog 와 같은 모양). 위젯 테스트가 라우터 없이 돈다
- 폴더: `lib/presentation/{splash,auth,home,explore,group,chat,event,profile,safety,common}/{cubit,page,widget}` · 라우터 `lib/core/router/`
- 테스트는 `test/presentation/...` 에 같은 구조로. Cubit 은 `bloc_test`, 페이지는 위젯 테스트(가짜 UseCase)

## 5. 모양 · 움직임

- 모서리: 목록 아바타 원 · 모닥 대표사진 썸네일 `AppRadius.smAll` · 시트 상단 `appSheetShape` · 주 버튼은 design_system 기본
- 모닥 대표사진이 없으면 관심사 첫 글자를 `surfaceVariant` 위에 그린다(`CoverThumb`). 만들기 · 고치기 맨 위에 미리보기 · "사진 고르기/바꾸기" · "지우기"
- 프로필 사진은 시작하기 · 프로필 고치기 맨 위(`AppAvatar` + 같은 두 버튼). 고르면 바로 저장한다
- 다가오는 불은 왼쪽에 불씨 색(`accent`) 점으로 "타고 있음"을 표시한다. 꺼진 불은 점 없이 흐리게
- 움직임은 스플래시 하나에 몰아준다. 나머지는 design_system 의 선택형 애니메이션만, 모두 `AppMotion.enabled` 를 따른다

## 결정 기록

| 날짜 | 결정 | 근거 |
|---|---|---|
| 2026-11-22 | 아래 탭 3개(내 모닥 · 찾기 · 나) | 채팅은 모닥마다 하나라 탭으로 빼지 않고 모닥에서 들어간다 |
| 2026-11-22 | 로그인 없이 찾기 · 모닥 상세 읽기 허용 | 그룹 기획 결정 7(anon 둘러보기) |
| 2026-11-22 | 서체 번들 없이 시스템 서체 | 2단계는 흐름 완성이 먼저 |
| 2026-11-22 | 화면 바닥 구현에서 정한 것: `/me/edit` · `/me/blocked` 경로 추가, 가입 직후 시작하기에 한 번 들르고 준비된 사람에겐 "나중에", 세션 `loadFailed` 면 스플래시에서 다시 시도, 로그인한 사람도 `/sign-in` 에 머물 수 있음(화면 콜백과 부딪히지 않게), 스플래시 사람은 아이콘과 같은 넷 | 구현 중 판단, 문서를 코드에 맞춤 |
| 2026-11-22 | 화면 문구는 v1 한국어로 직접 적고, 실패 문구만 `l10n` | 다국어는 3단계 |
| 2026-11-22 | 다시 보일 때 새로 읽기: 경로 신호(`PathSignals`)로 내 모닥 · 모닥 상세 · 채팅이 탭 재선택 · 뒤로 오기에 조용히 새로 읽는다. 계정이 바뀌면 내 모닥을 처음부터 다시 읽는다 | 탭이 살아 있는 `StatefulShellRoute` 에서 낡은 목록 방지 |
| 2026-11-22 | **v1 은 한국어만**: `supportedLocales` · `locale` 을 ko 하나로. l10n 패키지의 en · ja 실패 문구는 지우지 않고 앱이 고르지 않을 뿐 | 화면 문구는 한국어로 직접 적혀 있어, 기기 언어를 따르면 실패 문구(en · ja)와 섞인다. 다국어는 화면 문구를 l10n 으로 옮길 때 다시 연다 |
| 2026-11-22 | 대표사진은 저장할 때 함께 올린다(만들기는 만든 뒤 올려 붙이고, 사진만 실패하면 모닥은 남기고 경고). 프로필 사진은 고르는 즉시 저장 | 모닥 id 는 만든 뒤에야 안다(Storage 경로 `{group_id}/…`). 프로필은 폼과 따로 바뀌는 게 자연스럽다 |
| 2026-11-22 | 사진 고르기는 `ModakImagePicker`(core `ImagePickerService` + `flutter_image_compress`)를 Cubit 에 주입한다 | 화면이 UseCase 만 아는 규칙의 예외 — 고르기는 기기 기능이라 UseCase 뒤에 둘 곳이 없고, 계약으로 감싸 시험에서 바꿔 끼운다 |
