# walk UI 가이드 — 화면 조립 기준

화면마다 같은 역할의 틀을 다르게 쌓아 "feature별로 통일감이 없다"는 실기기 QA(2026-11)에서
정한 기준이다. 토큰 · 공통 위젯 규칙은 루트 [CLAUDE.md](../../../CLAUDE.md)의 'UI 공통 위젯
규칙'을 따르고, 여기서는 **조립 방식**만 정한다.

## 테마

`WalkTheme`(`lib/presentation/theme/walk_theme.dart`)이 공유 `AppTheme` 위에 걷기 앱에서만
컴포넌트 테마를 얹는다. 공유 테마에 넣으면 트레이더 · pawlog 모양이 바뀌기 때문이다.

색은 사용자가 고른 앱 색(`AppPalette`)에서 온다. 화면은 `Theme.of(context).colorScheme` 만 쓰고 특정 색을 가정하지
않는다. 라이트에서도 늘 어두운 자리는 `WalkTheme.darkOf(context)` 를 쓴다.

| 컴포넌트 | 값 |
|---|---|
| 바텀시트 | 손잡이 켬, 바탕 `surfaceContainerLow`, 위 모서리 `AppRadius.lg`(`appSheetShape`) |
| 카드 | elevation 0, `surfaceContainerLow`, `AppRadius.lgAll` |
| 다이얼로그 | `surfaceContainerHigh`, `AppRadius.lgAll` |
| 칩 | `AppRadius.smAll` |
| 스위치 | 켜짐에 체크 아이콘 |

## 틀별 기준

| 틀 | 쓰는 것 | 기준 |
|---|---|---|
| 하단 탭 안 상단 탭 | `TopTabs`(walk, `shell/widget/top_tabs.dart`) | 앱바 `title` 자리에 둔다(`titleSpacing: AppSpacing.sm`) — 앱바 제목은 하단 탭 이름과 겹치니 두지 않고, `AppBar.bottom` 의 `TabBar` 도 쓰지 않는다. 텍스트만(아이콘 없음), 고른 칸만 `secondaryContainer` 알약 · labelLarge. 폭이 모자라면 모든 칸을 한꺼번에 줄인다(도구 탭은 넷이라 en · 360dp · 1.3배에서 약 0.7배 — 그 탭만 검사 하한 0.65). 몸통은 같은 `TabController` 의 `TabBarView`(밀기 없음). 새 상단 탭 화면은 `expectTopTabsFit`(360dp · 1.3배 · ko/en/ja) 검사를 붙인다 |
| 시트 | `showAppSheet` + `AppSheetScaffold` | 손잡이 · 제목 `titleLarge` 왼쪽 정렬 · 좌우 `AppSpacing.lg`. 설명은 bodySmall · onSurfaceVariant. 높이는 '내용만큼'(기본)과 '끌기형'(`.draggable`, 긴 목록) 두 가지. 아래 버튼은 `primaryAction` · `secondaryAction` |
| 모달 아닌 시트 | `AppSheetHandle` + `appSheetShape` | 지도 위 `MapSheet` 처럼 직접 그리는 시트도 손잡이 · 모서리를 테마와 맞춘다 |
| 섹션 머리 | `AppSectionHeader` | `titleSmall` · primary, 여백 `(md, lg, md, xs)`. 묶음이 둘 이상이면 모든 묶음에 단다. 묶음 사이 `Divider` 는 두지 않는다 |
| 선택 행 | `AppSelectTile` | 오른쪽 체크, primary 색 |
| 스위치 행 | `AppSwitchTile` | 행 어디를 눌러도 바뀐다. `SwitchListTile` · `AppListTile + Switch` 는 쓰지 않는다 |
| 로딩 | `AppLoading` | 페이지 · 시트 단위는 모두. 대개 금방 끝나는 로컬 읽기는 `AppLoading(delayed: true)`. 버튼 안 · 썸네일 같은 작은 자리만 예외 |
| 빈 상태 · 오류 | `AppPlaceholder` | 늘 아이콘. 행동은 `actionLabel` · `onAction` 으로만 |
| 카드 | `Card` | 모양은 테마가 정한다. 화면에서 `shape` · `elevation` · `color` 를 다시 주지 않는다 |
| 안내 띠 | `AppBanner` | `tone: info / warning / error`, 행동 하나까지 |
| 보조 설명 | `AppFootnote` | bodySmall · onSurfaceVariant, 여백 `(md, xs, md, md)` |
| 상태 글자 | `StatusLabel`(walk) | labelLarge, 됨 primary · 보통 onSurfaceVariant · 조치 필요 error |
| 가린 키 입력 | `ObscuredKeyField` | 눈 아이콘으로 보기 · 가리기, 자동 고침 끔 |
| 다이얼로그 버튼 | `AppButton` | 확정 `primary(compact: true)`, 취소 `text(compact: true)`. 되돌리기 어려운 확인은 `AppConfirmDialog` |
| 상단 바 글자 버튼 | `AppButton.text(compact: true)` | `minimumSize: Size.zero` 같은 우회는 쓰지 않는다 |
| 파괴적 행 | `AppListTile` | 아이콘 · 제목 모두 `colorScheme.error` (⋮ 메뉴 `isDestructive` 와 같은 색) |
| 아이콘 | — | 테두리형(`_outlined`) 우선. 같은 역할에 꽉 찬 아이콘과 섞지 않는다 |
| 행 단위 동작 | `AppListTile(onLongPress:)`(켜고 끄는 행이면 `AppSwitchTile(onLongPress:)`) + `showRowActions`(walk) | 행 trailing 에 ⋮ 를 두지 않는다 — 앱바 ⋮ 는 화면 전체 동작만. 시트 제목은 그 행 이름, 파괴적 동작은 error 색. 발견할 수 있게 목록 아래 `AppFootnote` 한 줄('길게 누르면 …') 또는 눈에 보이는 대표 동작 아이콘 하나(+ tooltip) |
| 아이콘 전용 버튼 | `IconButton` | 모두 `tooltip`. 아이콘만으로 뜻이 흐리면 더 직관적인 아이콘으로, 자주 쓰는 주요 동작이면 글자 버튼(`AppButton.text(compact: true)`)으로 |
| 스토리 행 | `StoryRow`(walk) | 표지 원 + 이름 + '기간 · 기록 n개', 고른 행 primary 체크 |
| 기능 탭 ⋮ | `FeatureMenu` | 도구 탭의 기능도 화면별 항목 + "○○ 설정" 한 모양 |
| 탭 안 전환 | `SegmentedButton` | 탭바를 두 줄로 겹치지 않는다 |
| 모션 | `AppMotion` | 시간 · 곡선 · '애니메이션 줄이기' 판단은 `AppMotion`. `WalkMotion` 에는 목표 링 · 축하 같은 긴 연출 값만 |

## 스낵바 자리

실기기 QA(2026-12)에서 "알람 탭 성공 스낵바가 ＋(FAB) 위 허공에 뜬다"를 받아 정한 기준이다. 스낵바는 늘
`AppSnackBar`(design_system)로 띄우고, 화면에서는 자리를 손대지 않는다.

| 상황 | 기준 |
|---|---|
| 기본 | 화면 내용의 **맨 아래**(하단 탭 · 키보드 바로 위)에 앉는다. `AppSnackBar` 가 `SnackBarBehavior.fixed` 로 띄우고 여백 · 둥근 모서리 카드(`AppSnackBarCard`)로 그린다 — floating 은 FAB 이 있으면 FAB 위 허공에 떠 탭마다 높이가 달랐다 |
| FAB(＋) | 스낵바가 뜬 `Scaffold` 의 FAB 만 스낵바 위로 **비킨다**. 그래서 하단 탭 화면의 ＋(알람 · 일기 · 일정)는 탭이 아니라 **셸 `Scaffold`** 의 `floatingActionButton` 에 둔다(`AlarmNewButton` · `DiaryNewEntryButton` · `ScheduleNewEventButton`). 탭 안에 따로 `ScaffoldMessenger` 를 두지 않는다 — 앱바 동작처럼 탭 바깥 context 로 띄운 스낵바가 셸에 떠 탭 안 ＋ 를 가렸다 |
| 맨 아래 입력 줄 · 도구줄 | 줄 **위** 영역을 `AppSnackBarArea` 로 감싼다 — 물어보기 대화(입력 줄) · 할 일 목록(입력창) · 일기 작성(도구줄). 같은 라우트의 앱바 · 셸에서 띄운 것, 그 위 시트 · 다이얼로그에서 닫으며 띄운 것도 영역이 보이면 그리로 온다 |
| 띄우고 바로 닫는 화면 | 영역이 있는 화면에서 "올렸어요"처럼 알리고 곧 닫으면 `Navigator.of(context).context`(라우트 밖)로 띄운다 — 닫히는 영역과 함께 사라지지 않고 아래 화면에 남는다 |
| 모달 시트 위 | 시트가 열린 채로는 스낵바가 시트 뒤(아래 화면)에 그려져 잘 보이지 않는다. 새 시트에서 시트를 닫지 않고 알릴 것(실패 등)은 시트 안에 보인다. 닫으며 알리는 것은 그대로 `AppSnackBar` |

## 입력 폼의 저장 · 삭제

폼 맨 아래 저장 · 삭제 버튼은 스크롤해야 닿았다(실기기 QA, 2026-12). 전체 화면 폼은 아래처럼 둔다.

| 동작 | 자리 |
|---|---|
| 저장 · 올리기 | 앱바 `actions` 의 `AppButton.text(compact: true)`. 저장할 수 없으면 꺼 두고, 까닭(`AppFootnote`)은 고칠 칸 바로 아래 |
| 삭제 · 복제 등 | 앱바 `AppOverflowMenu`(삭제는 `isDestructive`). 확인 · 되돌리기 동작은 화면마다 그대로 |
| 저장하는 동안 | 앱바 `bottom` 의 가는 `LinearProgressIndicator`(높이 `AppSpacing.xs`), 저장 버튼 · ⋮ 는 꺼 둔다 |
| 닫기 | 앱바 `leading` 의 ✕ 또는 뒤로. 고친 게 있으면 버리기 확인(화면마다 기존 규칙) |

예외 — 폼이 아니거나 짧아 맨 아래 버튼이 늘 보이는 화면은 그대로 둔다: 내용만큼 높이의 시트(`AppSheetScaffold` 의
`primaryAction`), 다이얼로그, 목록 밖에 고정된 하단 버튼(알람음 [선택]), 동의 · 잠금 설정 같은 한 단계 흐름의 주 버튼,
키 입력 칸 바로 아래의 [저장] — 길찾기 키. 새 폼을 만들면 360×640dp 에서 저장이 스크롤 없이 보이는지 테스트를 붙인다.
