# walk 테스트

> [테스트 가이드](../../../docs/testing/README.md) · [계획](plan.md) · [기록](history.md) · [진행 현황](status.md)

```bash
cd apps/walk && flutter test   # 도메인 · 데이터 · cubit · 위젯 · 경계 (2026-11-08 기준 3144건 통과 · 1건 skip)
```

백엔드가 없어 로컬 Supabase 없이 돈다. Health Connect 는 `HealthGateway` 를 mock 해서 본다
— `HealthPluginGateway`(플러그인 호출 자체)는 단위 테스트하지 않고 기기에서 확인한다. 알람은
`AlarmScheduler` 를 가짜(`_FakeScheduler`)로, 시간은 `Clock` 을 주입해서 본다 — `alarm` 패키지의 실제
호출(`set` · `getAlarms` 등)과 Kotlin 채널 · 수신기는 에뮬레이터로 확인한다.

`alarm` 은 `third_party/alarm` 포크다([FORK.md](../third_party/alarm/FORK.md)). 포크 자체의 `test/` 는 돌리지
않는다. 포크의 Dart 모델은 앱의 `test/third_party/alarm/…`(포크 경로와 1:1)에서, 포크 Kotlin 의 순수 규칙
(`audioCandidates` · `shouldMuteForRinger` · `EngineRegistry` · `smallIconResId` · 설정 저장)은 포크 JUnit 으로 본다. 앱 Kotlin 의 순수
규칙(`replaceVerified` · `BackgroundQueue` · `ReminderRules` · `HolidayCalendarRules`)은 앱 JUnit 이다. `AudioService.playAudio` 가 실제로 대체음으로 다시 트는지,
무음 · 진동 모드에서 진동만 하는지, 하루 sync 가 헤드리스로 도는지는 에뮬레이터로 본다.

```bash
cd apps/walk/android
export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
./gradlew :alarm:testDebugUnitTest   # 포크 — AudioFallbackTest · RingerMuteTest · EngineRegistryTest · SnoozeRuleTest · AutoStopTest · HostAlarmEventTest · RingLogTest · AlarmApiImplTest 등
./gradlew :app:testDebugUnitTest     # 앱 — VerifiedReplaceTest · BackgroundQueueTest · HeadlessIdleGateTest · ReminderRulesTest · HolidayCalendarRulesTest · CalendarPermissionRulesTest · NextAlarmWidgetRulesTest · EventReminderRulesTest
```

skip 1건은 서머타임 테스트다. 기기 시간대에 3월 서머타임 전환이 없으면(KST) 스스로 건너뛴다 —
`TZ=America/New_York flutter test test/domain/alarm/upcoming_triggers_test.dart` 로 돌린다.

## `apps/walk/test/` — `lib/` 와 1:1

### 걷기

| 파일 | 대상 | 확인 |
|---|---|---|
| `domain/walk/entity/period_range_test.dart` | `periodRange` · `daysBetween` | 주는 월요일 시작 · 일요일에 연 이번 주 · 지난 주가 달을 넘음 · 윤년 2월 · 지난 달이 연도를 넘음 · 양 끝 포함 |
| `domain/walk/entity/activity_period_test.dart` | `ActivityPeriod` | 합계 · 일평균은 오늘까지 지난 날로 나눔 · `isCurrent` · 지난 기간은 전체 일수 |
| `domain/walk/usecase/walk_use_case_test.dart` | `DefaultWalkUseCase` | 오늘 하루만 읽기 · 이번 주는 오늘까지 읽고 나머지 0보 · 지난 달 전체 · 실패 전파 |
| `data/walk/health/health_permission_source_test.dart` | `HealthPermissionSource` | 걸음 권한 기준 granted/denied(permanentlyDenied 없음) · 걸음만 요청 · 걸음을 거부하면 기록 이력은 묻지 않음 · 설정 열기 |
| `data/walk/repository/health_connect_activity_repository_test.dart` | `HealthConnectActivityRepository` | SDK 없음/모름/업데이트 필요 매핑 · 걸음 권한만으로 granted · **이번 세션에 한 번만 묻기** · 거부 후 다시 요청 · **동시 확인은 요청 한 번** · 걸음만 묻고 모든 날 채우기 · 예외 → `Err` |
| `presentation/walk/format/walk_format_test.dart` | `WalkFormat` | `6,240` · 주/월/요일/일 라벨 |
| `presentation/walk/cubit/health_access_cubit_test.dart` | `HealthAccessCubit` | 확인 중(null) · 확인 결과와 `canOpenSettings` · 요청 · 설치/설정은 화면만 연다 |
| `presentation/walk/cubit/today_activity_cubit_test.dart` | `TodayActivityCubit` | loading → loaded · failure · 새로고침은 로딩 없이 |
| `presentation/walk/cubit/period_activity_cubit_test.dart` | `PeriodActivityCubit` | 현재 기간 · 이전 · 현재에서 다음 불가 · 새로고침은 같은 offset · 늦은 응답 버림 · 실패해도 offset 유지 |
| `presentation/walk/widget/activity_bar_chart_test.dart` | `ActivityBarChart` | 요일 7개 · 최댓값 막대가 가장 높음 · 미래 날은 막대 없음 · 탭하면 그날 걸음 · **새로고침 뒤 선택 값 갱신** · 목표선 · 높이 기준 `max(최댓값, 목표)` · **목표의 1.5배를 넘는 날은 잘리고 물결선, 눌러도 실제 걸음** · 달성일/미달일 색 · 오늘 테두리(**달성하면 `onPrimaryContainer`**) · 선택 줄의 목표 % · 막대 성장 · **마지막 막대와 라벨 겹침 없음(주간 · 월간) · 목표 높이의 마지막 막대 선택 · 좁은 월간의 두 자리 날짜도 한 줄 · 날짜 글자가 막대 가운데** |
| `presentation/walk/page/walk_home_page_test.dart` | `WalkHomePage` | 오늘 걸음(km · kcal 없음) · **오늘 · 기록 한 스크롤(섹션 머리 둘 · 주간 | 월간 세그먼트 하나 · 안쪽 탭 없음, 2026-12-06), 권한이 없으면 기록 묶음 없음** · **360dp · 글자 1.3배 ko/en/ja 넘침 · 머리 글자 잘림 없음** · 현재 기간 다음 버튼 꺼짐 · 월간 탭 · 권한 요청 · 설정 열기 유무 · 설치 안내 · 오늘 실패 재시도 · **복귀 시 재확인 · 새로고침** · **복귀 중 허용되면 한 번만 읽기** · 값 읽는 동안 스켈레톤(오늘 · 기간, 높이 비슷) · 주간/월간 세그먼트 · **축하 날짜 1회**(처음 달성하면 저장 · 같은 날 재진입 무연출 · 미달이면 저장 안 함 · 목표 변경 · 실패 뒤 재시도 · 날이 바뀐 뒤 · 어제 값에서 오늘 값) · **숨은 탭이면 판정 · 저장 안 함, 보이게 되면 한 번**(달성 값 · 목표 낮춤) · **오늘 카드 접기(2026-12-16)**: 맨 위는 펼친 카드만(머리 왼쪽 · 카드 폭 채움) · 기록이 짧아도 내리면 접힌 막대만(걸음 · "목표 N 걸음 · P%") · 기록 머리가 막대 아래에 붙음 · 막대 접근성(버튼 · 펼치기) · 막대를 누르면 맨 위로(애니메이션 켬/끔) · 접힌 채 주간 → 월간 · 애니메이션 줄이기면 교차 없음 / 켜면 교차 후 중간에 멈추면 끝으로 붙음 · 접힌 동안 달성하면 펼칠 때 한 번 축하 · 당겨서 새로고침 · 불러오는 동안 접지 않음 · 360dp · 글자 1.0/1.6배 ko/en/ja 펼침 · 접힘 넘침 없음 · 붙은 두 줄이 화면 위 절반 안 |
| `domain/walk/entity/goal_progress_test.dart` | `GoalProgress` | 범위 밖 목표는 끝값 · 1,000 단위 반올림 · 0보 · 정확히 목표면 달성 · 초과 비율 · 축하 여부(기록 없음 / 어제 / 오늘 이미) |
| `presentation/walk/cubit/step_goal_cubit_test.dart` | `StepGoalCubit` | 처음 값은 저장된 목표 · `select` 는 1,000 단위로 맞춰 반영 · 저장 · 다른 필드 유지 · 같은 값이면 무시 · **실제 SharedPreferences 에서 목표 변경 직후 축하일 저장해도 새 목표 유지** |
| `presentation/walk/widget/step_goal_ring_test.dart` | `StepGoalRing` | 진입 시 0 → 비율, 바뀌면 직전 → 새 값 · 넘침은 1 에서 멈춤 · 애니메이션 끄기면 끝 값 · 트랙 · 진행 색 |
| `presentation/walk/widget/today_goal_card_test.dart` | `TodayGoalCard` | 걸음 · 목표 문구 · 링 접근성 비율 · "오늘" 제목 없음 · 링 · 아래 줄이 카드 가운데 · 아래 줄은 늘 남은 걸음(km · kcal 없음) · 달성 배지와 초과 문구 |
| `presentation/walk/widget/today_compact_bar_test.dart` | `TodayCompactBar` | 작은 링(비율 · 크기) · 걸음 · "목표 N 걸음 · P%" 한 줄 · 누르면 펼치기 콜백 · 글자 1.6배에서도 글자 한 줄씩(말줄임) · 높이가 걸음 수와 상관없음 |
| `presentation/walk/widget/today_header_test.dart` | `TodayHeaderDelegate` | 교차 구간(xl × 2, 접을 거리가 짧으면 그만큼) · 애니메이션이면 0 → 1 연속 · 줄이기면 구간 가운데서 한 번에 · 접을 거리 0 이면 늘 펼침 · 구간 가운데서 멈추면 가까운 끝으로, 밖이면 그대로 |
| `presentation/walk/widget/period_summary_test.dart` | `PeriodSummary` | 달성 n/m일(오늘 이후 제외, 지난 기간은 전부) · 합계 · 일평균 두 타일(거리 · 칼로리 없음) |
| `convention/package_boundary_test.dart` | `pubspec.yaml` | `feature_*` · `supabase_flutter` 의존 없음 · `alarm` 은 `third_party/alarm` path 의존(FORK.md · LICENSE 있음) · 포크는 루트 workspace 멤버 아님 · walk 는 일기 위치에 workspace `location` 을 의존 |
| `convention/alarm_assets_test.dart` | `assets/alarm/` | `BundledAlarmSounds.all` 파일이 모두 있음 · OGG 는 `OggS` 머리 · OGG 합계 500KB 미만 · 아침 차임이 첫째 · 옛 `chime.wav` · `rising.wav` 도 남아 있음 |
| `convention/android_icon_resources_test.dart` | `android/app/src/main/res` 알림 아이콘 | **`PackageAlarmScheduler.notificationIcon` 이름의 `drawable/<이름>.xml` 이 있고 `raw/keep.xml` 의 `tools:keep` 이 `@drawable/<이름>` 을 남긴다**(포크는 못 찾으면 조용히 대체 아이콘으로 넘어간다) |
| `convention/android_health_privacy_test.dart` | `AndroidManifest.xml` · `strings.xml` | **Health Connect 권한 창의 개인정보(`VIEW_PERMISSION_USAGE`) · 이유 보기 인텐트는 MainActivity 가 아닌 `HealthPrivacyActivity` 가 받는다**(QA ⑦) · 안내 문구 ko/en/ja |
| `convention/android_splash_resources_test.dart` | `android/app/src/main/res` 시작 화면 리소스 | 배경 색 라이트 #1D9E75 · 다크 #0F6E56 · **`splash_icon` 은 레이어 리스트가 아닌 288 뷰포트 벡터 하나 · 전경 경로 그대로 · 중심 (54,54)→(144,144) · 안전 원이 지름 192 원 안**(QA: 12+ 스플래시 확대 · 잘림) · `values(-night)-v31` `LaunchTheme` 의 스플래시 배경 · 아이콘(아이콘 배경 없음) · 12 미만 `launch_background`(drawable · v21 · night) 초록 바탕 가운데 아이콘 · `NormalTheme` 은 `?android:colorBackground` 유지 |

걷기 표의 굵은 항목은 최종 리뷰에서 고친 것의 회귀 테스트다([기록](history.md#2026-09-27--최종-리뷰에서-고친-것)).

### 알람 — 도메인 · 데이터

| 파일 | 대상 | 확인 |
|---|---|---|
| `domain/alarm/entity/alarm_test.dart` | `Alarm` · `Weekday` | JSON 왕복(1회성 `oneShotAt` 은 로컬 시각 그대로) · `fromJson` 기본값 · 깨진 값은 던짐(저장소가 건너뜀) · `draft` · `sound`(기본 시스템 · 3종 왕복) · `silentWhenRingerMuted`(옛 `vibrate` 키는 읽고 버림) · **울림 세부 · 건너뛰기**(기본 볼륨 80 · 점점 커지기 끔 · 스누즈 5분 무제한 · 자동 멈춤 없음 · 미리 알림 끔 · 건너뛰기 없음 · 기본값은 선택지 안 · 새 필드 왕복(`skippedAt` 은 로컬 ISO) · null 왕복 · 키 없는 옛 알람은 기본값 · 선택지 밖/타입 다름은 기본값 · 볼륨 10 단위) · **복제**(`duplicate(now)` — id · `skippedAt` 비움 · 1회성의 지난 `oneShotAt` 은 비우고 **아직 오지 않은 것은 그대로**) |
| `domain/alarm/entity/alarm_sound_test.dart` | `AlarmSound` · `BundledAlarmSounds` | 시스템 · 내장 · 기기 JSON 왕복 · 값 없음/모르는 type/맵 아님/필드 빠짐 → 시스템(던지지 않음) · 비프는 `default.wav` 이름 그대로 · 내장음은 22.05kHz 모노 16bit 3초 WAV · **(11-16) `file` JSON 왕복 · path 없는 file → 시스템 · 옛 `chime.wav` → 아침 차임 · `rising.wav` → 클래식 벨 · `default.wav` 그대로 · `all` 순서(아침 차임 첫째)** |
| `domain/alarm/entity/alarm_trigger_test.dart` | `packageId` · `triggerIndex` | `alarmId * 100 + index` 왕복 · 날짜 index 는 14일 안에서 겹치지 않음 |
| `domain/alarm/entity/repeat_preset_test.dart` | `RepeatPreset` | 매일 · 평일 · 주말의 요일 · 요일 집합이 묶음과 같으면 그 묶음(순서 무관) · 빈 집합 · 일부 · 넘침은 null |
| `domain/alarm/one_shot_draft_test.dart` | `OneShotDraft` | 버튼 상수 · 상한 23시간 59분 · 상대 모드는 offset 에 쌓기 · 고정 모드는 fixedAt 에 더하기(자정 넘김) · reset · `fixAt`(오늘/내일, 초 0) · `ringAt`(**상대 모드는 지금이 든 분 초 0 + offset — 같은 분이면 몇 초든 같은 시각 · 내림으로 1분 미만이면 한 분 미룸 · 자정 넘김**) · `remaining`(지난 시각은 0) · `canSave` 1분 경계(두 모드) · `fromAlarm`(미래면 고정, 지났거나 없으면 상대 0) |
| `domain/alarm/alarm_order_test.dart` | `alarmsInListOrder` | 켜진 것 먼저 · 남은 시간 순(하루 중 시각 아님) · 스누즈 · 건너뛴 회차는 걸린 예약으로 · 예약 없는 켜진 알람은 켜진 묶음 뒤 · 꺼진 알람은 켰다면 울릴 시각 순(쉬는 기간 뺌 · 모르면 하루 중 시각) · 동률은 id · 기준 시각이 지나면 바뀜 |
| `domain/alarm/upcoming_triggers_test.dart` | `upcomingTriggers` · `nextOccurrence` · `triggersOf` | 꺼짐 · 반복 요일만 오름차순 · 오늘 지남/아직 · `now` 와 같은 시각 제외 · 자정 · 14일 경계 포함/제외 · 월말 · 연말 · 윤년 · 1회성 · 서머타임(skip 조건부) · `skippedAt` 과 같은 순간의 회차만 뺌(다른 시각이면 그대로 · UTC 로 와도 같은 순간이면 뺌) · **쉬는 기간**(기간 안 날짜의 회차 제외 · 시작 · 끝 날 포함 · 끝 날 23:59 는 빠지고 다음 날 0시는 남음 · 1회성도 · `triggersOf` 도) |
| `domain/alarm/reminders_test.dart` | `remindersOf` · `reminderId` · 리드 시간 | 기본 리드 30분 · 24시간 · id 는 `1_000_000 + packageId * 2 + 종류`(패키지 id · 포크 자리표시 알림 973422 와 겹치지 않음) · **soon**(remindBefore 꺼짐이면 없음 · 회차마다 30분 전 · 1회성도 · 30분 안이면 안 만듦(경계 포함) · 리드 바꾸기) · **holiday**(반복 알람의 공휴일 회차는 24시간 전 이름과 함께 · 24시간 전이 지났으면 지금 · 1회성 없음 · 설정 끄면 없음 · 지난 회차 없음 · soon 과 둘 다) |
| `domain/alarm/holiday/korean_holidays_test.dart` | `KoreanHolidays`(내장 표) | 출처는 내장 표 2026–2027 · 2026(정규 · 대체 · 선거일 · 주말과 겹친 공휴일 · 22일) · 2027(설 연휴와 대체 · 노동절 · 제헌절 대체 · 부처님 오신 날 5/13 · 24일) · 평일 · 기념일은 null · 시각이 있어도 날짜로 · 표 밖의 해는 null |
| `domain/alarm/holiday/holiday_calendar_access_test.dart` | `HolidayCalendarAccess`(캘린더 권한) | ensure 로 새로 허용되면 바로 다시 읽음(force) · 이미 허용/거부면 안 읽음 · check 는 상태 그대로 · `requestAgain` 은 세션 기억과 상관없이 묻고 허용되면 다시 읽음 · `ensureIfReminding` 은 공휴일 미리 알림이 켜졌을 때만 묻기 |
| `domain/alarm/permission/alarm_permissions_test.dart` | `AlarmPermissions` | 알림 → 정확한 알람 순서 · `canRing` 은 둘 다 허용일 때만 |
| `domain/alarm/usecase/alarm_use_case_test.dart` | `DefaultAlarmUseCase` | **save**(새 id · 최대 id/9999 가득 · 1회성 `oneShotAt` · 14일 예약 · 수정 시 예전 회차(5분 안 · 스누즈 포함) 정리) · **toggle** · **delete** · **sync**(빠진 회차 걸기 · 남은 것 취소 · 멱등(스누즈 · 울림 있어도) · **(12-16) 울린 1회성은 지움(앱이 꺼진 채 울렸어도 다음 sync) · 반복은 안 지움 · 지우면 예약 · 미리 알림도 사라짐 · 꺼 둔 1회성은 안 지움 · 지우기 전 울림 기록을 라벨과 함께 보관 · 보관 실패해도 지움 · 쉬는 기간이라 안 울린 1회성은 끄기만** · **스누즈 중 1회성 유지** · **마지막 스누즈를 끄면 지움** · **막 된 1회성 유지** · **꺼진 알람의 5분 안 예약 취소** · 울리는 회차 보존 · 스누즈 보존 창 경계 · 자정 넘은 스누즈 · 시간대 변경 재설정) · **지문**(시각 · 지문이 같으면 그대로 · 지문이 다르면 다시 걸기 · 옛 payload 는 한 번 다시 걸기 · 울리는 회차는 건드리지 않음) · **snooze/stop**(5분 뒤 · **꺼진/지운 알람은 멈춤** · **stop 은 1회성을 지우고, 도중에 읽어도 지운 1회성은 안 보임**) · **스누즈 세부**(알람의 간격 · 센 횟수 + 1 · 한도를 다 쓰면 멈춤 · `canSnooze`(무제한 · 한도 전 · 한도 · 지움/꺼짐) · 보존 창은 알람의 간격 · sync 가 거는 회차는 0회) · **건너뛰기**(skipNext 는 다음 회차를 `skippedAt` 으로 · 보존 창 안 회차도 지움 · 두 번 불러도 하나 · 1회성/꺼짐/없는 id · unskip · skipOccurrence(반복 · 다음이 아닌 공휴일 회차 · 1회성은 끄기 · 지운 알람은 예약만) · 지난 `skippedAt` 정리 · **시각 · 요일을 바꿔 저장하면 남지 않는 건너뛰기를 지움(되돌려도 안 살아남) · 라벨만 바꾸면 둠**) · **미리 알림 diff**(30분 전 걸기 · 꺼짐 · 멱등 · 끄면 지움 · 시각 바꾸면 다시 걸기 · 정의에 없으면 지움 · 떠 있는 것 유지 · 떠 있어도 울릴 시각이 바뀌면 다시 걸거나 리드 안이면 지움 · 건너뛰거나 remindBefore 를 끄면 지움 · 공휴일 24시간 전 · 설정 끄면 지움 · 지났으면 지금 띄우고 다시 안 띄움 · 1회성 없음 · 실패해도 알람 예약은 끝남) · **nextRings**(알람별 최솟값 · 스누즈 포함 · 지난 것 · 꺼짐 · 예약 없음) · `timeZoneChanged` · 직렬 줄이 실패 뒤에도 풀림 · **쉬는 기간**(`setPause` 뒤 sync 가 기간 회차 · 미리 알림을 거두고 지난 기간은 지움) · **건너뛰기 기록**(반복은 회차가 지난 sync 에서 한 번 · **취소(unskip) · 시각 변경으로 지워진 건너뛰기는 기록하지 않음** · 1회성 skipOccurrence 는 바로 · 기록 실패해도 건너뛰기 · 정리는 됨) · **새 id 는 울림 기록에 남은 지운 알람 id 를 피함** · **홈 화면 위젯**(sync 끝에 켜진 알람의 걸린 예약을 이른 순 (시각, 라벨) · **두 알람이 섞인 가장 이른 20개(자른 뒤 정렬하면 실패)** · 바꾸는 동작도 갱신 · 실패 삼킴) · **restore**(설정 · 예약 · 미리 알림 그대로 · 꺼짐 · 건너뛰기 · 스누즈 회차와 횟수 · 지난 1회성은 꺼진 채 · id 가 쓰이면 새 id · 그 사이 쉬는 기간 · 예약 실패 `scheduled` false · 저장 실패 · 여럿) |
| `domain/alarm/entity/alarm_pause_test.dart` | `AlarmPause` | `contains` 경계(시작 날 0시 · 끝 날 23:59 포함, 앞뒤 날 제외 · 시각 붙은 값도 날짜로) · `isOver`(끝 날이 오늘이면 아직) · 빠른 기간(오늘만 · 내일까지 · 이번 주말 — 평일 · 토 · 일 · 달 넘김) |
| `domain/alarm/ring_log_test.dart` | `ringLogGroups` | 한 회차의 울림 · 스누즈 · 다시 울림 · 끔을 한 묶음 · 자동 멈춤 · 끔 없음 · 건너뜀 · 건너뛰었다가 울리면 울림 · 지운 알람 · 회차마다 나누고 최근 먼저 · 100일 뒤 같은 packageId 는 다른 회차 · **자정을 넘긴 스누즈 · 끔도 한 회차** |
| `data/alarm/channel_ring_log_source_test.dart` | `ChannelRingLogSource`(`walk/ring_log`) | JSON 줄 → 기록 · since 이전 뺌 · 깨진 줄 · 모르는 종류 건너뜀 · append 인자 · 채널 없으면 빈 목록/무시 · 네이티브 오류는 던짐 |
| `data/alarm/channel_next_alarm_widget_test.dart` | `ChannelNextAlarmWidget`(`walk/widget`) | update 에 `{atMillis, title}` 목록(빈 목록도) · `takeLaunch` 응답 · 채널 없으면 무시/false · 네이티브 오류는 던짐 |
| `data/alarm/package_alarm_scheduler_test.dart` | `PackageAlarmScheduler.settingsFor` · 지문 | 스펙 §5 설정(반복 재생 · 전체 화면 · 스와이프해도 계속) · 진동 항상 · 무음 모드 체크 전달 · 기본 제목 · 본문은 기기 언어 시각 · 버튼 문구(ko/en/ja) · 알림 작은 아이콘 `ic_stat_alarm`(`notificationIcon`) · **울림 세부**(점점 커지기 끔이면 고정 볼륨 · 켜면 그 시간 동안 그 볼륨까지 · 스누즈 간격과 버튼 문구의 분 · 한도와 센 횟수 전달 · 한도에 닿으면 스누즈 간격 · 버튼 없음 · 무제한 · 자동 멈춤 Duration/null · 포크 `nextAfterSnooze` 와 같은 결과) · **소리**(시스템은 경로 없음 · 내장은 에셋 · 기기는 복사본이 있으면 그 경로, 없으면 시스템 · 대체음은 항상 비프) · **지문**(결정적 8자리 hex · 소리/무음 모드 체크/라벨 · 볼륨 · 점점 커지기 · 스누즈 간격 · 한도 · 자동 멈춤이 바뀌면 바뀜 · 미리 알림 · 건너뛰기는 무관 · **웨이브 1 전(vibrate 자리) · 알림 아이콘 전 · 웨이브 3 전 지문과 겹치지 않음(한 번 다시 건다)** · 켜짐/시각/로캘 문구는 무관 · payload `'<id>\|<지문>'` 읽기, 옛 payload 는 빈 지문) · **(11-16) 내 파일: 복사본 있으면 경로 · 없으면 null + 비프 대체 · 같은 경로의 device/file 지문이 다름** |
| `data/alarm/channel_alarm_sound_source_test.dart` | `ChannelAlarmSoundSource`(`walk/alarm_sounds`) | `list` → 제목 · uri, null 은 빈 목록 · `preview` 의 kind(system · asset · uri, 복사본은 `file://`) · `stopPreview`(채널 없으면 조용히) · `import` 경로 → `AlarmSound.device`, 빈 경로 · 오류 · 채널 없음 → `AlarmSoundException` · **(11-16) file 미리 듣기는 `uri`(file://) · `pickFile` 결과 → `AlarmSound.file`, null → 취소, 오류 → `AlarmSoundException`, `fallbackTitle` 인자** |
| `data/alarm/channel_reminder_scheduler_test.dart` | `ChannelReminderScheduler`(`walk/reminders`) | 채널 이름 · `argumentsFor`(soon: epoch millis · 문구 · [이번만 끄기] · 라벨 없으면 기본 제목 / holiday: 날짜 · 이름 · 시각 · [다음 알람 건너뛰기] · [울리기] · 이름 없으면 날짜만 · 영어는 이름 없이) · `scheduled` 맵 · `schedule` 은 기기 언어 문구 · `cancel` id · 채널 없으면 빈 맵/무시 |
| `data/alarm/channel_reminder_scheduler_symbols_test.dart` | `ChannelReminderScheduler.prepareArguments` | **날짜 기호를 아무도 올리지 않은 상태(헤드리스)에서도 `오전 7:00` · `10월 9일` 로 만든다(대체 문구 `07:00` · `10/9` 아님)** — 다른 테스트의 `initializeDateFormatting` 에 가리지 않게 파일을 나눴다 |
| `data/alarm/channel_device_holiday_source_test.dart` | `ChannelDeviceHolidaySource`(`walk/holidays`) | 채널 이름 · `read` 는 범위를 날짜 문자열로 넘기고 날짜 · 이름으로 옮김 · 깨진 행 건너뜀 · 권한 없음/캘린더 없음(null) · 오류 · 채널 없음은 null · `calendarName` 그대로 · 오류/채널 없음 null · **`canRead`(읽기 권한) 그대로, 모르면(null · 오류 · 채널 없음) true** |
| `data/alarm/cached_holiday_calendar_test.dart` | `CachedHolidayCalendar` | 캐시 없으면 내장 표 · refresh 는 오늘부터 400일을 캐시하고 폰 캘린더로 답함 · 새 인스턴스(헤드리스)도 캐시를 읽음 · 하루 한 번(같은 날 건너뜀 · 다음 날 · force) · 폰 캘린더 없음(null)이면 내장 표, 그날은 다시 안 읽음 · 이름 없어도 폰 캘린더 출처 · 읽기가 던져도 끝나고 캐시 유지 · 오래된 캐시(maxAge) · 범위 밖 날짜 · 깨진 캐시는 내장 표 · **캐시를 새로 쓰면 `refreshed` 로 알림(같은 날 건너뜀 · 읽기 실패는 안 알림, force 는 알림)** · **권한 회수: 오늘 읽은 폰 캘린더 캐시가 있어도 권한이 없으면 다시 읽어 내장 표(새 인스턴스도) · 그때 `refreshed` 알림 · 권한이 그대로면 같은 날 안 읽음 · 캐시가 내장 표면 권한을 묻지 않음 · 권한 확인이 던지면 지난 캐시** |
| `data/alarm/prefs_alarm_repository_test.dart` | `PrefsAlarmRepository` | 없음 · 왕복 · 비우기 · **다른 isolate(헤드리스 엔진)가 쓴 값을 읽음(읽을 때마다 `reload`)** · **깨진 JSON/배열 아님/항목 하나 깨짐/문자열 아님 → 던지지 않고 읽을 수 있는 것만, 원본은 `walk.alarms.corrupt`** · 백업 덮어쓰기 · 정상 저장 복구 |
| `data/alarm/calendar_permission_source_test.dart` | 캘린더 읽기 권한 채널(`walk/calendar_permission`) | `granted` · `denied` · `permanentlyDenied` 매핑 · 모르는 값 · null 은 거부 · request 는 네이티브 요청 · openSettings · 채널 없으면 거부(던지지 않음) · `HolidayCalendarAccess` 와 엮어 거부 → 다시 묻기 → 허용이면 캐시를 force 로 다시 읽음 |
| `data/alarm/full_screen_intent_permission_source_test.dart` | 전체 화면 알림 채널 | `canUse` true/false · 요청은 설정을 열고 다시 읽음 · 채널 없으면 허용 |
| `data/alarm/permission_handler_source_test.dart` | `permission_handler` 래퍼 | 상태 매핑 |
| `data/settings/prefs_settings_repository_test.dart` | `PrefsSettingsRepository` | 없음/저장/모르는 값 → 시스템 · **문자열 아닌 값 → 시스템** · 목표 · 축하일 왕복 · 깨진 값 기본/clamp · 축하일 null 은 키 삭제 · **저장 도중 읽어 다시 저장해도 앞선 목표 유지** · **쉬는 기간**(`pauseFrom` · `pauseUntil` 날짜만 왕복 · 없으면/한쪽만/날짜 아님 null · null 로 지움 · 다른 설정을 바꿔도 유지) |

### 알람 · 설정 · 셸 — 화면

| 파일 | 대상 | 확인 |
|---|---|---|
| `presentation/alarm/format/alarm_format_test.dart` | `AlarmFormat` | 분 올림 · 시간/일 · `N 뒤` 표(스펙 §4.3, ko 는 '뒤'로 통일) · 단위 경계 · 음수 → 1분 · **1초 미만 자투리 올림** · 오늘/내일/월일 · 자정 · 달/해 넘김 · `earliest` 동률은 작은 id · 반복 요약 · 기기 언어 시각 |
| `presentation/alarm/cubit/alarm_list_cubit_test.dart` | `AlarmListCubit` | load(목록 · `nextAt` · `now` · 권한) · **읽기 실패 → failure(던지지 않음)** · 권한/다음 울림 실패에도 목록 · 다시 load · `tick` 은 저장소를 안 읽음 · 회차 지나면 다시 읽음 · 토글(낙관적 반영 · 권한 · 남은 시간 · **권한 예외여도 성공** · 실패 시 되돌림 · **저장+재읽기 실패 → failure**) · **공휴일 칩**(규칙의 다음 회차가 24시간 안 공휴일인 반복 알람 · 멀면 tick 에서 · **스누즈된 울림이 아니라 건너뛰기가 고를 회차로** · 건너뛴 공휴일 회차에도 · 1회성 없음) · 건너뛰기(skipNext · unskip 뒤 다시 읽기 · 실패하면 읽고 던짐) · **쉬는 기간**(load 가 담음 · 기간 안 공휴일 칩 없음 — **tick 도 같음** · 쉬는 중 켜면 남은 시간은 기간 뒤 · 읽기 실패는 쉬지 않음 · setPause · delete · **tick 이 끝난 쉬는 기간을 보면(앱을 띄운 채 자정) sync 뒤 다시 읽음 · sync 실패해도 읽음 · 끝 날 안에서는 sync 없음** · **기간 때문에 예약이 없는 켜진 알람은 `pausedOut`**) · **순서**(load · 켜고 끄면 저장 전에 제자리 · 실패하면 되돌아옴 · 권한 없음/쉬는 기간은 켜진 묶음 뒤 · tick 에서 다시 매김) · **되돌리기**(모두 · 일부 실패 · expired · unscheduled) |
| `presentation/alarm/cubit/alarm_edit_cubit_test.dart` | `AlarmEditCubit` | isNew · 값 바꾸기(시각 · 요일 · 라벨 · 무음 모드 체크 · 알람음) · 저장 → 권한(거부돼도 계속) → 남은 시간 · **권한 예외여도 저장 성공** · 저장 실패면 권한 안 물음 · 삭제 · **한 번**(새 알람은 상대 0 · 저장 불가, 미래 `oneShotAt` 은 고정으로 열기, 더하기 · 초기화 · 시각 고정, 상대 모드 저장은 지금 + offset, **고정 모드 저장은 그 시각 · id 그대로**, 저장 불가면 던짐) · **반복**(묶음 · 요일 없으면 저장 불가 · 던짐) · 울림 설정(볼륨 · 점점 커지기 · 스누즈 간격 · 횟수 · 자동 멈춤 · 30분 전 알림) 저장 · 캘린더 권한(반복만 · 예외여도 저장 성공) · **쉬는 기간 안의 한 번 알람을 저장하면 `pausedOut`** |
| `presentation/alarm/cubit/alarm_save_result_test.dart` | `AlarmSaveResult.of` | 쉬지 않으면 남은 시간 · 기간 안의 한 번 알람은 `pausedOut` · 반복은 기간 뒤 첫 회차까지 · 꺼짐 · 지난 한 번 알람은 null |
| `presentation/alarm/cubit/alarm_sound_cubit_test.dart` | `AlarmSoundCubit` | 처음 선택(시스템 · 내장 · 기기) · 목록을 읽으면 같은 제목 줄로 표시 이동, 없으면 현재 값 · **목록을 읽는 동안 고른 선택 유지**(Completer) · 목록 실패 · 탭하면 미리 듣기(기기는 uri) · 미리 듣기 실패 무시 · confirm(시스템 · 내장 그대로 · 기기는 import, 그동안 importing · 실패면 던짐 · 복사 중 선택 무시) · **현재 기기 소리 줄을 그대로(또는 돌아와) 고르면 import 없이 원래 값** · `pausePreview` · 닫으면 미리 듣기 멈춤 · **(11-16) 파일 고르기 성공(내 파일 · 선택 · 미리 듣기) · 취소 · 실패 · 파일 아닌 결과는 실패 · 복사 중 `importing` · 내 파일로 열면 그 줄 선택, 그대로 선택하면 다시 복사하지 않음** |
| `presentation/alarm/format/alarm_sound_format_test.dart` | `AlarmSoundFormat` | 시스템 기본 · 내장음은 에셋 경로로 이름(`default.wav` 는 "비프") · 모르는 에셋은 파일 이름 · 기기는 제목 · **(11-16) 새 소리 4개 이름 · 내 파일은 제목** |
| `presentation/alarm/cubit/alarm_ringing_cubit_test.dart` | `AlarmRingingCubit` | 회차의 알람 찾기 · `canSnooze`(한도를 다 쓰면 false · 읽기 실패면 남김 · 처리 중에도 그대로) · snooze · stop |
| `presentation/alarm/page/alarm_list_page_test.dart` | `AlarmListPage` | 빈 상태(카드 숨김) · 요약 카드(가장 이른 알람 · 동률 · 모두 꺼짐 · **켜졌는데 예약 없음 → 예약 없음 · 권한 안내, 배너가 위**) · 행(켜진 것만 남은 시간 · 꺼진 행 흐림) · 스위치 켜기/끄기 → 카드 · 행 갱신 · 실패 되돌림 + 스낵바 · 자정 tick · 행 탭 → 편집 → 스낵바 · 카드 누를 수 없음 · 분 경계 타이머(0초 · 가려지면 건너뜀) · 읽기 실패 → 다시 시도 · 권한 배너 → 알람 설정(`onOpenSettings`) · FAB · 길게 누르기 → 건너뛰기 시트 → 건너뜀 칩 · 건너뛴 알람은 취소 · 한 번/꺼진 반복은 길게 누르기 없음(남은 값은 취소 가능) · 시트 그냥 닫기 · 실패 스낵바 · 공휴일 칩 → 시트 · **알람 메뉴**(모든 행 길게 누름 · [복제] → 저장 전 편집 · 한 번 알람의 지난 시각은 0분 뒤 · **아직 오지 않은 한 번 알람은 같은 날짜 · 시각** · [삭제] 확인 · 취소 · 실패) · **쉬는 기간**(도구 탭 앱바 `AlarmPauseAction` → 시트 → 배너가 카드 위 · 시작 · 끝 문구 · 알람이 없어도 배너 · [그만 쉬기] · **기간이 회차를 덮으면 카드에 권한 안내 없음** · **기간 때문에 예약이 없는 행에 `쉬는 중`(한 번은 `한 번 · 쉬는 중`) · 쉬는 중에 기간 안의 한 번 알람을 저장하면 `쉬는 기간이라 울리지 않아요` 스낵바**) · 앱바 [울림 기록] (`openAlarmHistory` — 실제 앱에서는 도구 탭 ⋮) · **확인 없이 삭제 + 되돌리기**(연달아 지우면 개수 · 시간/X 로 닫히면 따로 · 실패 → 다시 시도 · 다음 삭제와 합침 · 예약 실패 · 지난 1회성) · 켜면 행이 올라가고 key 유지 · 편집 화면 삭제도 목록 스낵바에서 되돌리고 목록 삭제와 묶임 |
| `presentation/alarm/page/alarm_edit_page_test.dart` | `AlarmEditPage` | **한 번**: 0분 뒤 · 저장 잠금 + 안내 · 더하기 · 초기화 · 시각 칩 → 휠 시트 고정 · 상대 모드는 분이 지나도 N 뒤 그대로 · 기존 알람은 그 시각으로 열고 저장 · 칩으로 고정한 시각으로 저장 · **연 초와 상관없이 다음 분 0초에 맞춰 갱신 · 그 뒤 매분** · **고정 모드 남은 시간이 줄고 1분 밑으로 내려가는 순간 잠금 · 안내** · **기준 시각이 늦어도 저장 때 다시 보고 오류 대신 잠금 · 안내** · **칩으로 고정하면 기준 시각을 새로 읽음** · **분 중간에 저장해도 칩에 보인 분(초 0)으로 저장** · **오늘이 아니면 칩에 날짜(`내일 (월) 오전 12:08에 울림`)** / **반복**: 휠 · 빠른 버튼 ↔ 요일 · 요일 없으면 잠금 + 안내(**요약 줄 자리 유지 — 제목 칸이 뛰지 않음**) · 저장 흐름 · 기존 알람 id · 라벨 유지 / **(12-16) 앱바**: 저장은 앱바 글자 버튼(compact) · 몸통에 저장 · 삭제 버튼 없음 · 360×640 에서 맨 아래 행이 안 보여도 저장 · 삭제(⋮)가 닿음 · 삭제는 ⋮ 의 파괴적 항목(복제 아래) · 저장 중 진행 막대 · ⋮ 잠금 / 공통: 제목 · 소리 묶음 · 울림 설정 묶음 순서(스위치 · 슬라이더 · 펼치는 영역 · 세그먼트 없음) · **설정 행마다 바텀시트로 골라 그 값으로 저장** · 실패 스낵바 · **권한 실패여도 닫히고 중복 저장 없음** · 저장 중 잠금 · 알람음 선택 시트 반영 · **제목 입력 중 알람음 줄을 누르면 포커스를 풀고 돌아와도(뒤로 · 선택) 다시 잡지 않음** · 320dp(요일 한 줄 · ko/en/ja) / 한 번 알람도 울림 설정 행이 있고 캘린더 권한은 안 물음 · **앱바 [복제]**(새 알람엔 메뉴 없음 · 복제 편집을 위에 열고 저장하면 두 화면이 닫힘 · 그냥 닫으면 돌아옴) · **⋮ [삭제] 확인 없이**(되돌릴 값으로 닫힘 · 저장 안 한 변경이 있어도 · 이미 없으면 null · 실패하면 안 닫힘 · 복제 위에서는 삭제 없음) |

| `presentation/alarm/page/alarm_list_page_test.dart` | `AlarmListPage` | 빈 상태(카드 숨김) · 요약 카드(가장 이른 알람 · 동률 · 모두 꺼짐 · **켜졌는데 예약 없음 → 예약 없음 · 권한 안내, 배너가 위**) · 행(켜진 것만 남은 시간 · 꺼진 행 흐림) · 스위치 켜기/끄기 → 카드 · 행 갱신 · 실패 되돌림 + 스낵바 · 자정 tick · 행 탭 → 편집 → 스낵바(＋ 를 가리지 않고 ＋ 가 위로 비킴) · 카드 누를 수 없음 · 분 경계 타이머(0초 · 가려지면 건너뜀) · 읽기 실패 → 다시 시도 · 권한 배너 → 알람 설정(`onOpenSettings`) · FAB(`AlarmNewButton`, 저장하면 스낵바는 맨 아래 · ＋ 는 그 위, 2026-12-17) · 길게 누르기 → 건너뛰기 시트 → 건너뜀 칩 · 건너뛴 알람은 취소 · 한 번/꺼진 반복은 길게 누르기 없음(남은 값은 취소 가능) · 시트 그냥 닫기 · 실패 스낵바 · 공휴일 칩 → 시트 · **알람 메뉴**(모든 행 길게 누름 · [복제] → 저장 전 편집 · 한 번 알람의 지난 시각은 0분 뒤 · **아직 오지 않은 한 번 알람은 같은 날짜 · 시각** · [삭제] 확인 · 취소 · 실패) · **쉬는 기간**(도구 탭 앱바 `AlarmPauseAction` → 시트 → 배너가 카드 위 · 시작 · 끝 문구 · 알람이 없어도 배너 · [그만 쉬기] · **기간이 회차를 덮으면 카드에 권한 안내 없음** · **기간 때문에 예약이 없는 행에 `쉬는 중`(한 번은 `한 번 · 쉬는 중`) · 쉬는 중에 기간 안의 한 번 알람을 저장하면 `쉬는 기간이라 울리지 않아요` 스낵바**) · 앱바 [울림 기록] (`openAlarmHistory` — 실제 앱에서는 도구 탭 ⋮) · **확인 없이 삭제 + 되돌리기**(연달아 지우면 개수 · 시간/X 로 닫히면 따로 · 실패 → 다시 시도 · 다음 삭제와 합침 · 예약 실패 · 지난 1회성) · 켜면 행이 올라가고 key 유지 · 편집 화면 삭제도 목록 스낵바에서 되돌리고 목록 삭제와 묶임 |
| `presentation/alarm/page/alarm_edit_page_test.dart` | `AlarmEditPage` | **한 번**: 0분 뒤 · 저장 잠금 + 안내 · 더하기 · 초기화 · 시각 칩 → 휠 시트 고정 · 상대 모드는 분이 지나도 N 뒤 그대로 · 기존 알람은 그 시각으로 열고 저장 · 칩으로 고정한 시각으로 저장 · **연 초와 상관없이 다음 분 0초에 맞춰 갱신 · 그 뒤 매분** · **고정 모드 남은 시간이 줄고 1분 밑으로 내려가는 순간 잠금 · 안내** · **기준 시각이 늦어도 저장 때 다시 보고 오류 대신 잠금 · 안내** · **칩으로 고정하면 기준 시각을 새로 읽음** · **분 중간에 저장해도 칩에 보인 분(초 0)으로 저장** · **오늘이 아니면 칩에 날짜(`내일 (월) 오전 12:08에 울림`)** / **반복**: 휠 · 빠른 버튼 ↔ 요일 · 요일 없으면 잠금 + 안내(**요약 줄 자리 유지 — 제목 칸이 뛰지 않음**) · 저장 흐름 · 기존 알람 id · 라벨 유지 / 공통: 제목 · 알람음 · 무음 모드 체크 줄 순서(진동 토글 없음) · 체크 값 저장 · 실패 스낵바 · **권한 실패여도 닫히고 중복 저장 없음** · 저장 중 잠금 · 알람음 선택 반영 · **제목 입력 중 알람음 줄을 누르면 포커스를 풀고 돌아와도(뒤로 · 선택) 다시 잡지 않음** · 320dp(요일 한 줄 · ko/en/ja) / **울림 설정**: 체크 줄 아래에 접힘 · 요약 · 펼쳐 고른 값으로 저장 · 한 번 알람도 있고 캘린더 권한은 안 물음 · **앱바 저장 · ⋮ 삭제**(2026-12-17 — 360×640 에서 스크롤 없이 닿음 · 폼 아래 버튼 없음 · 저장 중 진행 막대 · 저장할 수 없으면 꺼짐 + 까닭은 고칠 자리 아래) · **앱바 [복제]**(새 알람엔 메뉴 없음 · 복제 편집을 위에 열고 저장하면 두 화면이 닫힘 · 그냥 닫으면 돌아옴) · **확인 없이 삭제**(되돌릴 값으로 닫힘 · 저장 안 한 변경이 있어도 · 이미 없으면 null · 실패하면 안 닫힘 · 복제 위에서는 삭제 없음) |
| `presentation/alarm/cubit/alarm_history_cubit_test.dart` | `AlarmHistoryCubit` | 최근 30일을 회차로 묶음(앞날 회차는 뺌) · **회차가 지났지만 아직 sync 전인 `skippedAt` 도 건너뜀** · 실패 → 다시 읽기 |
| `presentation/alarm/page/alarm_history_page_test.dart` | `AlarmHistoryPage` | 날짜 머리 · 회차 한 줄(울림 · 스누즈 · 끔) · 건너뜀 · 지운 알람 · 빈 상태 · 오류와 다시 시도 |
| `presentation/alarm/widget/reorder_motion_test.dart` | `ReorderMotion` | 첫 프레임은 옛 자리 → 새 자리로 · 도중에 또 바뀌면 보이던 자리에서 · 애니메이션 줄이기면 바로 · 새 행은 그대로 · 탭 자리는 처음부터 새 자리 |
| `presentation/alarm/widget/alarm_menu_sheet_test.dart` | `AlarmMenuSheet` | 켜진 반복은 [복제 · 다음 알람 건너뛰기 · 삭제] · 쉬는 중이면 기간 뒤 회차 · 한 번 · 꺼진 반복은 건너뛰기 없음 · 건너뛴 알람은 [건너뛰기 취소] · 각 동작 · 삭제는 오류 색 · 320dp(ko · en · ja) |
| `presentation/alarm/widget/alarm_pause_sheet_test.dart` | `AlarmPauseSheet` | 빠른 기간 셋과 문구 · 고르면 그 기간 · [날짜 고르기] 달력 · 취소 · 그냥 닫으면 null |
| `presentation/alarm/widget/alarm_pause_banner_test.dart` | `AlarmPauseBanner` | 쉬는 중이면 끝 날만 · 시작이 뒤면 시작 · 끝 · [그만 쉬기] |
| `presentation/alarm/widget/alarm_sound_sheet_test.dart` | `AlarmSoundSheet` | **(12-16) 끌기형 바텀시트로 열림 · 바깥을 눌러 닫으면 null · 실패는 스낵바 대신 시트 위 오류 안내 띠, 다른 줄을 고르면 걷힘** · 세 구역(시스템 · 앱 소리 3줄 · 기기 목록) · 복사해 둔 소리는 같은 제목 줄에 표시 · 목록 실패/빈 목록은 그 구역만 안내 · 탭 → 표시 이동 · 미리 듣기 → 선택하면 그 소리로 닫힘 · 복사 중 버튼 로딩 · 복사 실패 스낵바 · 뒤로 가면 null · 미리 듣기 멈춤 · **앱이 가려지면(홈 · 잠금) 미리 듣기 멈춤** · **(11-16) 앱 소리 5줄 · `내 파일` 구역과 "파일에서 고르기" 줄 · 내 파일 줄 선택 표시 · 실패 스낵바** |
| `presentation/alarm/page/alarm_ringing_page_test.dart` | `AlarmRingingPage` | 시각 · 라벨 · 뒤로가기 막힘 · 기본 제목 · 끄기 · N분 뒤(알람의 스누즈 간격) 후 닫힘 · **스누즈 한도를 다 쓰면 스누즈 버튼 없이 끄기만 전체 폭** · 리스너가 먼저 걷어도 아래 화면 유지 · 320dp 버튼 문구(ko/en/ja) |
| `presentation/settings/cubit/*_test.dart` | 테마 · 권한 · 공휴일 cubit | 저장된 테마로 동기 시작 · 선택 즉시 반영/저장 · 네 권한 읽기 · 알림 다시 묻기/설정 · 정확한 알람 · 전체 화면 · Health Connect 요청/설정/스토어 · **공휴일**(`HolidaySettingsCubit`: 저장된 설정 · 출처 · 캘린더 권한 읽기 · 권한 실패여도 출처 · 시스템 설정에서 허용하고 돌아오면 다시 읽고 알람 맞추기(처음 확인은 안 읽음) · 끄면 저장 · 맞추기 · 안 물음 · 켜면 저장 → 권한 → 맞추기 → 출처 · 실패해도 설정은 바뀜 · 거부면 다시 묻고 영구 거부 · 허용이면 앱 설정 · **캐시 갱신(`refreshed`)이면 확인 없이 출처를 다시 읽음 · 닫으면 구독 해제**) |
| `presentation/theme/walk_theme_test.dart` | `WalkTheme` · `WalkMotion` | 초록 시드 · 앱 색마다 다른 색 · 글자 대비 · 애니메이션 끄기 읽기 |
| `presentation/alarm/widget/alarm_summary_card_test.dart` | `AlarmSummaryCard` | 초록 컨테이너 색 · 남은 시간 색 · 시간이 바뀌면 `AnimatedSwitcher` |
| `presentation/alarm/widget/alarm_tile_test.dart` | `AlarmTile` | 둥근 카드 행 · 반복(시각 · 제목 · 요약 · 요일 점) · 한 번(모래시계 · N 뒤) · 꺼진 알람 흐림 · 꺼져도 행 탭 동작 · 스위치 햅틱 후 `onToggle` · 320dp 긴 제목 · 건너뛴 반복 알람은 "건너뜀" 칩(꺼지면 없음) · 공휴일 칩 → `onHolidayTap` · 길게 누르기 → `onLongPress` · 320dp 칩 둘 · **쉬는 기간 때문에 예약이 없으면 한 번은 `한 번 · 쉬는 중`, 반복은 "쉬는 중" 칩(꺼지면 없음)** |
| `presentation/alarm/widget/alarm_kind_sheet_test.dart` | `AlarmKindSheet` | 손잡이 · 제목 · 두 행 · 한 번/반복을 고르면 그 종류로 닫힘 · 그냥 닫으면 null · 320dp(ko/en/ja) |
| `presentation/alarm/widget/alarm_skip_sheet_test.dart` | `AlarmSkipSheet` | 손잡이 · 알람 · [다음 알람 건너뛰기 · 다음 회차] → skip · 건너뛴 알람은 [건너뛰기 취소 · 건너뛴 회차] → unskip · 라벨 없으면 시각만 · 그냥 닫으면 null · 320dp(ko/en/ja) |
| `presentation/alarm/widget/alarm_time_wheel_test.dart` | `AlarmTimeWheel` | 시 열 화면 읽기 라벨에 '정각' 없음(`12시` · `12 hours` · `12時`, QA: 분 43 인데 `12시 정각`) · 휠 전체 라벨은 고른 시각(`오전 12:43`)이고 바꾸면 따라감 · `onChanged` · `maximum` 뒤 시각은 고를 수 없음(일기 미래 시각 금지) |
| `presentation/alarm/widget/alarm_settings_section_test.dart` | `AlarmSettingsSection` | 두 묶음 머리(소리 · 울림 설정) · 행마다 지금 값 보조 글(알람음 · 볼륨 · 점점 커지기 · 무음 모드 · 스누즈 간격 · 횟수 · 자동 멈춤 · 30분 전 알림) · 펼치는 영역 · 스위치 · 슬라이더 · 세그먼트 없음 · 알람음 행은 `onPickSound` · 행을 누르면 바텀시트(지금 값 체크) · 켜고 끄는 행도 설명 + 켬 · 끔 시트 · 고르면 닫히고 그 값(무제한 · 안 함은 null) · 같은 값 · 그냥 닫으면 안 알림 · 저장 중 잠금 · 320dp 행 · 시트 안 넘침(ko/en/ja) |
| `presentation/alarm/widget/weekday_dots_test.dart` | `WeekdayDots` | 월~일 7개 · 켜진 요일 primary, 나머지 outlineVariant · 흐리게면 onSurfaceVariant |
| `presentation/alarm/widget/ringing_ripple_test.dart` | `RingingRipple` | 켜면 위상이 변함 · 애니메이션 제거면 정지 |
| `presentation/settings/widget/step_goal_sheet_test.dart` | `StepGoalSheet` | 슬라이더 2,000~30,000 · 1,000 단위 · 저장하면 값 반환 |
| `presentation/settings/page/{app,alarm,walk,diary}_settings_page_test.dart` · `settings/widget/lock_settings_section_test.dart` | 설정 화면 넷 · 잠금 섹션 | 앱 설정(잠금 · 테마 선택 · 기능별 바로가기 → 해당 설정, 일기 · 물어보기는 잠금 게이트) · 알람 설정(공휴일 그룹 · 권한 행 동작 · 확인 중 문구) · 걷기 설정(하루 목표 시트 저장/취소 · Health Connect 권한) · 일기 설정(용량 문구 · 보관 기간 · 열 때마다 다시 읽기 · 잠기면 열리지 않음) · 잠금(재잠금 시간 · 잠금 꺼짐이면 재잠금 행 닫힘 · 패턴 표시). 물어보기 설정 화면은 아래 `open_settings_test` 가 본다 |
| `presentation/settings/open_settings_test.dart` | `openSettings` · `SettingsTarget` | 기능별 설정 화면 구성: 알람(공휴일 · 알람 권한, 걷기 항목 없음) · 걷기(걸음 목표 · Health Connect, 공휴일 없음) · 일기(풀리면 보관 기간 · 저장 공간, 잠기면 잠금 화면 먼저) · 물어보기(풀리면 키 행, 잠기면 잠금 화면 먼저) · 앱 설정(잠금 · 테마 · 기능별 바로가기 넷) · 앱 설정 › 알람 설정에서 뒤로 가면 앱 설정 · 앱 설정 › 일기 설정은 잠겨 있으면 잠금 화면을 거침 |
| `presentation/shell/page/tools_tab_test.dart` · `shell/widget/feature_menu_test.dart` | `ToolsTab` · `FeatureMenu` | 도구: 처음 알람 · 걷기 · 길찾기 탭 전환 · 가로로 밀어도 안 넘어감 · 선택별 ⋮ · 걷기 화면 active 전달 / ⋮ 메뉴: 항목 순서(기능 항목 → "○○ 설정" → "앱 설정") · 잠기면 앱 설정만 |
| `presentation/shell/page/main_shell_page_test.dart` | `MainShellPage` | **탭 구성**: 첫 탭 도구 › 알람 · 시작할 때 sync · 선택 탭 채움 아이콘 · 하단 탭은 도구 · 기록 · 물어보기 셋(통근 · 설정 탭 없음) · 탭 전환(도구는 알람 상단 탭부터) · 도구에서 고른 상단 탭은 다른 탭에 다녀와도 그대로 · 기록 › 일기 스낵바가 ＋ 를 가리지 않음 · 도구 › 알람 앱바에서 띄운 스낵바가 하단 탭 바로 위 · ＋ 가 비킴(2026-12-17) · **설정 진입**: 물어보기 [설정 열기] → 물어보기 설정 · 일기 ⋮ 는 잠긴 동안 앱 설정만 · 알람 권한 배너 → 알람 설정(돌아오면 권한 다시 읽기) · 알람 설정을 연 채 복귀하면 권한 행 다시 읽기 · 알람 설정의 공휴일 출처 · 캘린더 권한(시스템 설정에서 허용하고 돌아오면 다시 읽기) · **알람 동기화**: 시작 · 복귀 때 울림 기록 옮기기 · 복귀 sync · 울림 화면이 걷히면 sync 뒤 목록 · sync 뒤 목록 · sync 실패해도 목록(시작 때 빈 목록) · 네이티브 `resync` → 재설정 · 목록 · 응답(실패해도) · 사라지면 핸들러 해제 · 시작 · resync 때 공휴일 캐시 갱신 → 예약(갱신 실패해도 예약) · 네이티브 `reminderAction` → 건너뛰고 목록 · true(실패면 false, 알림 남김) · **홈 화면 위젯**: 눌러 열면 도구 › 알람 · 걷기를 보던 앱을 위젯으로 다시 열면 도구 › 알람 · 위젯이 아닌 복귀는 탭 그대로 · **축하**: 앱 설정 › 걷기 설정에서 목표를 낮춰 달성해도 기록 › 걷기를 열 때 한 번 · **기록 › 걷기 ⋮ › 걷기 설정에서 목표를 낮춰 달성하면 설정이 덮는 동안 0번, 돌아오면 한 번** · **헤드리스 기다리기**: 시작 · 복귀 sync 는 네이티브 `awaitIdle` 응답 뒤 · 응답이 없으면 10초 뒤 그냥 sync · 네이티브 `resync` 는 `awaitIdle` 을 묻지 않음 · **일기**: 시작 때 고아 청소 한 번(실패해도 화면) · 잠긴 채 시작, 풀었다 백그라운드에 오래 있으면 다시 잠김 · 일기가 잠겨 있어도 알람 울림 화면 |
| `core/alarm_ring_listener_test.dart` | `AlarmRingListener` | 한 번만 띄움 · 밖에서 끄면 걷음 · 화면이 먼저 닫힘 · 스누즈 뒤 다시 띄움 · 가려진 화면만 걷음 · 내비게이터 전 값 · 첫 프레임 전 시작→끝이면 안 띄움 · 중복 start · dispose · **앱 복귀 안전망: 플랫폼이 안 울린다는 화면을 걷음 · 아직 울리면 둠 · 걷은 뒤 늦은 같은 울림 값으로 다시 띄우지 않음(끝 값 뒤 다시 울리면 띄움)** |
| `core/app_test.dart` | `WalkApp` · `themeModeOf` | 테마 매핑 · 저장된 다크로 첫 프레임 · **앱 설정에서 다크를 고르면 바로 어두워짐** |
| `core/background/background_task_test.dart` | `runBackgroundTask` · `resyncTask` · `reminderActionPackageId` | init → task → done(true) · init 실패면 task 건너뛰고 done(false) · task 실패면 done(false) · done 실패도 삼킴 · done 한 번 · 공휴일 갱신 → sync(갱신 실패해도 sync) · 진입점 인자 `["skip", id]` · **`awaitBackgroundIdle`: `awaitIdle` 을 부르고 응답까지 기다림 · 시간 한도(10초) 뒤 그냥 끝남 · 채널 없음/오류면 바로 끝남** |

### 일기 — 도메인 · 데이터

DB 는 `NativeDatabase.memory()`(진짜 SQLite — 제약 · 트랜잭션 · FK 연쇄), 파일은 임시 디렉터리, 압축은
`FakeMediaProcessor`(`test/support/`), 위치 · 역지오코딩은 가짜 함수, 시간은 `Clock` 주입. 픽스처는 `test/support/diary_fixtures.dart`.
저장소 테스트는 `DriftDiaryRepository` 하나를 관심사별 파일로 나눴다(설계 §9.3). 괄호 안은 2026-10-13 기준 건수.

| 파일 | 대상 | 확인 |
|---|---|---|
| `domain/diary/entity/tag_name_test.dart` (9) | `TagName` | 앞뒤 공백 · `#`(여러 개) · 안쪽 공백 제거 · 소문자 · `#` 뿐이거나 빈 값은 null · 30자 되고 31자 null · 이모지 그대로 · `searchKey` 는 30자를 넘어도 다듬은 값(어떤 태그와도 안 맞음) |
| `domain/diary/entity/entry_time_test.dart` (12) | `EntryDraft.validate` · `DiaryEntry` | now 와 같은 시각 OK · +1초 `futureTime` · 빈 글/공백 글 + 미디어 0 은 `emptyEntry` · 미디어만 OK · 11개 `tooManyMedia` · 30,001ms `videoTooLong` · 검사 순서 · `timeEdited` · `isTrashed` |
| `domain/diary/entity/media_limits_test.dart` (3) | `MediaLimits` | 합 10 이하만 추가 · 영상 30초까지 · 상수 |
| `domain/diary/entity/story_test.dart` (9) | `Story` | 닫으면 `endedAt` · 기본 스토리 거절 · 시작 전 시각 거절 · 시작과 같은 시각 허용 · 다시 열기 · `covers` 경계 포함 · `endedAt` 없으면 미래 전부 |
| `domain/diary/entity/trash_retention_test.dart` (4) | `TrashRetention` | 7일: 6일 23:59:59 아직 · 정확히 7일 만료 · 안 함은 1000일도 아님 · 모르는 값은 7일 |
| `domain/diary/usecase/story_suggestion_test.dart` (11) | `StorySuggestion` | 작성 기본: 열린 것 중 `lastPostedAt` 최신 · 닫힌 것 제외 · 없으면 일상 · 같으면 최근 생성 · 시각 제안: 기간 안 열린 것 · 여럿이면 최신 · `endedAt` 없음은 시작 이후 전부 · 양 끝 포함 · 닫힌 것 제외 · 없으면 일상 |
| `domain/diary/usecase/story_order_test.dart` (3) | `StoryOrder` | 열린 것 `lastPostedAt` 내림차순(없으면 `createdAt`) · 같으면 최근 생성 · 닫힌 것은 보관함 `endedAt` 내림차순 |
| `domain/diary/usecase/story_cover_test.dart` (8) | `StoryCoverRule` | 지정 표지 · 없으면 최신 기록의 첫 사진 · **지정 표지의 기록이 휴지통이면 자동 표지** · 휴지통 미디어 안 씀 · 영상만이면 썸네일 · 사진 먼저 · 미디어 없으면 이니셜 · **유일한 사진이 휴지통이면 이니셜** |
| `domain/diary/usecase/diary_use_case_test.dart` (22) | `DiaryUseCase` | 저장: 새 미디어 tmp → media 이동 · **DB 실패면 옮긴 파일을 되돌림** · 규칙 위반이면 안 옮김 · 수정에서 뺀 파일은 성공 뒤에만 지움 · 취소는 tmp 정리 · 휴지통: 파일 그대로 · 복원하면 같은 경로가 열림 · **사진 2 + 영상 1 영구 삭제 → 썸네일까지 파일 0, 다른 기록 파일 유지** · 비우기 · 파일 삭제가 던져도 Ok(고아 청소가 회수) · 스토리 삭제 · 정리: 휴지통 기한 · 장소 이름 채우기(오프라인이면 멈춤 · `noName` 은 건너뜀 · 한 번에 20곳 · 겹쳐 부르면 한 번) · 고아 청소(저장 중인 파일 남김) |
| `data/diary/database/diary_database_test.dart` (8) | `DiaryDatabase` | 첫 실행 "일상" 한 행 · 다시 열어도 하나 · 지워도 되살아남 · `foreign_keys` · `tags.name` · `places.name` UNIQUE · 기록 삭제 시 `media` · `entry_tags` 연쇄 · 없는 스토리 FK |
| `data/diary/drift_diary_repository_entry_test.dart` (38) | 기록 CRUD · `watchEntries` | 미디어 순서 · 태그 · 장소 기존 행 재사용 · 표기만 다른 태그 하나 · 좌표만 있는 위치 · `lastPostedAt` · 닫힌 스토리에 새 기록 `storyClosed` · 이모지 · 1만 자 왕복 · 수정은 `updatedAt` 만 · 위치 끄면 장소 · 좌표 null · 정렬 · **닫힌 스토리로 옮기기(R23)** · 휴지통 기록은 고칠 수 없음 · `moveEntries` · **트랜잭션 중간 실패면 아무 행도 안 남음** · 태그 · 미디어 · 장소만 바뀌어도 다시 내보냄 · 필터 5종 |
| `data/diary/drift_diary_repository_story_test.dart` (15) | 스토리 | 만들기(open/closed · `endBeforeStart`) · 닫기 · 다시 열기 · 이름 · 표지 · 기본 스토리 닫기 거절 · 스토리 바 순서 · `entriesBetween` · **스토리 삭제 = 기록 전부 휴지통 + 행 삭제** · 처음 `deletedAt` 유지 · 기본 스토리 삭제 거절 |
| `data/diary/drift_diary_repository_trash_test.dart` (16) | 휴지통 · 연쇄 삭제 | `deletedAt` 만 채움 · 모든 목록 · 검색에서 빠짐 · **영구 삭제 → 기록 · 미디어 · 태그 연결 행 삭제, 원본 · 썸네일 경로 반환** · 다른 기록의 미디어 · 공유 태그 · 장소 유지 · 휴지통 기록이 쓰는 태그 · 장소 유지 · 지운 표지 → `coverMediaId` null · 살아 있는 기록은 안 지움 · 트랜잭션 실패 · 닫힌 DB → `Err` · 비우기 · 기한(같은 시각 포함) · `allMediaPaths` |
| `data/diary/drift_diary_repository_trash_restore_test.dart` (9) | 휴지통 → 복원(설계 §9.3.1) | 삭제해도 미디어 행 · 경로 그대로 · 복원 뒤 스토리 · 전체 · 검색 · 태그 · 장소에 다시 · 지정 표지 되돌아옴 · 닫힌 스토리로 복원(보관함) · 지워진 스토리면 일상으로 · 영구 삭제 뒤 `notFound` · `updatedAt` 불변 |
| `data/diary/drift_diary_repository_tag_sync_test.dart` (8) | 해시태그 반영(§9.3.2) | 추가 +1 · 스토리를 넘나드는 모아보기 · 휴지통 -1 · 마지막도 휴지통이면 숨김(행은 남음) · 복원은 같은 `tags.id` · `#제주` → `#부산` · 영구 삭제 정리 · 휴지통 기록만 가진 태그 검색 0 |
| `data/diary/drift_diary_repository_place_sync_test.dart` (7) | 장소 반영(§9.3.3) | 같은 장소 행 하나 · 휴지통 → 복원 같은 `places.id` · 모두 휴지통이면 숨김 · 수정으로 바꾸기 · 빼기 · 영구 삭제 정리 · 오프라인 기록 이름이 나중에 채워지면 합쳐짐 · 휴지통 오프라인 기록 제외 |
| `data/diary/drift_diary_repository_search_test.dart` (13) | 검색 | 부분 일치 · ASCII 대소문자 무시 · **`%` · `_` · `\` 글자 그대로** · 휴지통 제외 · 최신순 · 스토리를 넘나듦 · **한글 · 이모지 · 1만 자** · 태그 · 장소 모아보기 · 스토리 제목(일상 · 바꾼 기본 이름 · 순서 · 개수 갱신) |
| `data/diary/drift_diary_repository_suggest_test.dart` (12) | 추천 | 포함 일치 · 개수 → 최근 사용 순 · `lastUsedAt` 은 휴지통 아닌 기록 기준 · 빈 입력이면 상위 N · **`#Jeju` · `jeju` · ` 제 주 ` 는 하나** · 휴지통 제외 개수 · 0개 숨김 · 30자 초과 입력 · `%` · `_` 글자 그대로 · 장소 앞뒤 공백 |
| `data/diary/drift_diary_repository_place_fill_test.dart` (8) | 장소 지연 채우기 | 좌표만 있는 기록만(스토리 무관 · 휴지통 제외, 복원하면 다시) · 채우면 좌표 · `updatedAt` 그대로 · 같은 이름과 합침 · 빈 이름 무시 · 이미 장소가 있으면 안 덮음 |
| `data/diary/drift_diary_repository_usage_test.dart` (4) | 용량 | 0 · 사진 · 영상 개수와 바이트 · 휴지통 몫 따로(합계 포함) · 영구 삭제하면 빠짐 |
| `data/diary/media/file_media_store_test.dart` (20) | `FileMediaStore` | 원본 그대로 `tmp/<id>` 사본 · 겹치지 않는 경로 · 처리 실패면 `Err` + tmp 정리 · 영상 30초 받고 31초 `videoTooLong` · 길이 못 읽음 · **폴더를 못 만들면 던지지 않고 `Err`** · promote · demote · discard · deleteFiles · 고아 청소(keep · **24시간 안 바뀐 `media/` 남김** · tmp 는 24시간 지난 것만) |
| `data/diary/media/plugin_media_processor_test.dart` (19) | `PluginMediaProcessor`(플랫폼 인스턴스 가짜) | 긴 변 1600 목표 표 · 키우지 않음 · JPEG 85 · EXIF 제거 · 회전 보정 · 가로/세로 짧은 변 목표 · 영상 길이 ms 반올림 · 720p 압축 뒤 결과 · 썸네일 이동과 캐시 비우기 · **동시 호출은 차례로** · 앞 실패 뒤 다음 처리 · 실패해도 캐시 비움 |
| `data/diary/location/current_place_source_test.dart` (7) | `CurrentPlaceSource` | 좌표 + 이름 · 위치 서비스 꺼짐 · 권한 거부 · 예외 · 타임아웃 → null(오류 아님) · 이름 못 얻으면 좌표만 |
| `data/diary/location/geocoding_place_namer_test.dart` (9) | `composePlaceName` · `GeocodingPlaceNamer` | 앞의 두 필드 · 빈 값 건너뜀 · 호출마다 `locale` · 다음 결과로 넘어감 · 빈 목록 · 조합 불가 → `noName` · 예외 · 타임아웃 → `offline` |
| `data/diary/prefs_diary_preferences_test.dart` (4) | `PrefsDiaryPreferences` | 기본 7일 · 새 인스턴스로 왕복 · 타입이 다르거나 모르는 값은 기본값(보기 모드 저장은 화면 재기획으로 없어짐) |
| `domain/chat/chat_model_rules_test.dart` 초안 모델 | `draftModelOf` · 생각 끄기 모양 | 최신 Haiku · `*-mini` / `*-terra`(nano · luna 제외) · 목록 없으면 상수 · 모델별 thinking/effort |
| `domain/diary/draft/draft_length_test.dart` (7) | `DraftLength` | 기본 2~4 · 짧은 메모 1~2 · 경계 20/21자 · 사진 3/4장 · 99/100자 · 앞뒤 공백 |
| `domain/diary/draft/draft_prompt_test.dart` (21) | 초안 프롬프트 | 맥락 줄 · 빈 값 생략 · 촬영 시각 범위 · **좌표 없음** · 공통 지시 · 문장 수 · 다듬기 · 문체별 지시 · 사진 지시 · 메모 언어 / 비면 앱 언어 · 촬영 시각이 3시간 넘게 다르고 자동 위치면 장소 빼기 · 직접 넣은 장소는 보냄 · 해시태그 지시(켬 / 끔, 문체 지시 뒤) · 자주 쓴 태그 줄 |
| `domain/diary/draft/draft_tags_test.dart` (10) | `DraftTags` | 끝 줄 태그 떼기 · 정규화 · 중복 · 쉼표 · 최대 5 · 태그 줄 없음 / 섞인 줄 / `# 제목` 은 무시 · 30자 초과 · 빈 태그 버림 · 태그 줄만 · 흘리는 중 끝 줄 가리기 |
| `domain/diary/draft/draft_writer_test.dart` (26) | `DraftWriter` | 가능 여부 · 키 없음 · 동의 없음 · 스트림 조각 → 끝 · 초안 모델(Haiku · mini) · 출력 상한 600 · 생각 끔 · fastMode 끔 · 빈 글 · 거절 · 오류 매핑 · invalidKey 기록 · 사용량 `diaryDraft` · 사진 끔 / 켬(4장까지) / 읽기 실패 · `canSeePhotos` · 구독을 끊으면 요청도 끊김 · 해시태그 자동 달기: 끝 줄 태그를 `done.tags` 로 · 조각에 태그 줄 안 보임 · 태그 줄 없음 · `#`로 시작한 본문 줄은 늦게 흘림 · 태그만이면 실패 · 끄면 지시 · 떼기 · 자주 쓴 태그 조회 없음 · 자주 쓴 태그 10개까지 · 못 읽으면 없이 |
| `domain/diary/draft/photo_meta_test.dart` (5) | `PhotoMeta` | 촬영 범위 · `takenFarFromNow`(3시간 경계) |
| `data/diary/media/exif_photo_meta_reader_test.dart` (9) | `ExifPhotoMetaReader` | 테스트 안에서 만든 EXIF JPEG: 촬영 시각 · GPS 도 · 분 · 초(S · W 음수) · GPS 만 있어도 좌표 · EXIF 없음 · 깨진 파일 · 없는 파일 · 0 시각 → null · `gpsDegrees` 0 · 범위 밖 · 조각 수 틀림 → null (2026-12-17 부터 GPS 를 읽는다) |
| `data/diary/prefs_diary_preferences_test.dart` 자동 초안 (7) | `PrefsDiaryPreferences` | 기본값(일기체 · 꺼짐) · 왕복 · 키 이름 · 모르는 값 · 다른 타입 · 해시태그 자동 달기 기본 켬 · 왕복 · 다른 타입이면 켬 |
| `data/diary/prefs_diary_preferences_test.dart` AI 스토리 (3) | `PrefsDiaryPreferences` | 기본(켬 · 동의 없음) · 왕복 · 다른 타입 · 모르는 벤더 → 기본값 |
| `domain/diary/classify/story_classify_prompt_test.dart` (16) | `StoryClassifyPrompt` | 목록에 있는 `story_id` → existing · 기본 스토리 · **없는 id → null** · 코드 블록 · 앞뒤 말 · 이유 없음 / 숫자 · 이유 공백 정리 · 80자 자르기 · 두 키가 함께면 id 우선 · `new_story` → create · 기존 이름과 같으면(대소문자 · 공백 · '일상') existing · 이름 30자(이모지 단위) · 빈 이름 · **JSON 아님 · 배열 · 키 없음 → null** · user 글(스토리 id · 이름 · 최근 기록 · 시각 · 장소 · 태그 · 본문, 길이 자르기) · system(두 JSON 모양 · 언어) |
| `domain/diary/classify/story_classifier_test.dart` (19) | `StoryClassifier` | 가능 여부: 키 없음 · 키 저장소 실패 · 설정 꺼짐 → unavailable, 동의 없음 → needsConsent, 이 기능 동의 또는 물어보기 동의 → ready · 동의 / 끄기 저장 · 고르기: 초안 모델 · 도구 없음 · 생각 끔 · 출력 200 · 열린 스토리만(닫힌 것 빼고) 최근 기록과 함께 · 새 스토리 · 사용량 `storyClassify` · **실패면 fallback**: 없는 id · 잘못된 답(주지 않으면 `defaultFor`) · 키 없음 · 동의 없음 · 꺼짐 · 빈 본문(부르지 않음) · 네트워크 · invalidKey(상태 기록) · 예외 · 거절 · 완료 없음 · 시간 초과 |
| `domain/diary/classify/story_bundle_rule_test.dart` (6) | `StoryBundleRule` | 같은 날 이웃 간격 4시간 이하로 잇기(정확히 4시간 잇고 넘으면 끊음) · 새 기록보다 늦은 기록도 · 다른 날 · 다른 스토리 · 휴지통 제외 · 가까운 것부터 8개 · `endOfDay` |
| `domain/diary/classify/story_classify_prompt_test.dart` 묶기 (8) | `StoryClassifyPrompt` | 짧은 id → 실제 id · 겹친 id 하나로 · 모르는 id(실제 uuid 포함) · 빈 목록 · 목록 아님 · 후보 없음 · 빈 / 숫자 / '일상' 이름 · 깨진 JSON → null · `story_id` 우선 · user 글의 후보 줄(짧은 id · 시각 · 장소 · 앞부분, uuid 없음) · 후보 없으면 줄 없음 · system 에 셋째 모양 |
| `domain/diary/classify/story_classifier_test.dart` 묶기 (3) | `StoryClassifier` | 같은 날 이어진 일상 기록만 짧은 id 로 싣고(4시간 넘게 떨어진 것 · 다른 스토리 빼고) 묶기 답 → `StoryPick.bundle`(실제 id) · 사용량 한 줄 · 모르는 id → fallback · 후보 없으면 목록 없음 |
| `data/diary/drift_diary_repository_bundle_test.dart` (7) | `bundleEntries` · `unbundleEntries` | 열린 자동 스토리(시작 = 가장 이른 기록 · `lastPostedAt`) · 옮기기 전 스토리 기억 · 휴지통 · 없는 기록 빼고 둘 미만이면 아무것도 안 바꿈 · 되돌리면 원래 스토리로 · 빈 자동 스토리 삭제 · 그사이 들어온 기록 · 다른 곳으로 옮긴 기록은 그대로 · 지워진 스토리면 일상 · 휴지통 기록이 가리키면 스토리 남김 |
| `data/diary/database/diary_database_migration_test.dart` (3) | 일기 DB 스키마 1 → 2 → 3 | 스토리 · 기록 남음 · `auto_created` 생김(예전 행은 자동 아님) · 2 → 3 에서 `spots` 표 · `address_detail` · `spot_id`(빈 값) 생김 · `user_version` 3 |
| `domain/diary/spot/spot_rule_test.dart` (8) | `SpotRule` | 150m 경계 포함 · 가장 가까운 곳 · 다듬은 이름 맞추기(먼저 만든 곳) · 이동 평균 · 처음 자리에서 75m 넘지 않게 |
| `data/diary/drift_diary_repository_spot_test.dart` (20) | `DriftDiaryRepository` 장소 묶음 | 150m 안 묶기 · 밖은 새 장소 · 이름만 맞추기 · 고칠 때 같은 위치면 유지 · 옮기기 · 따로 두기 · 이름 바꾸기(묶인 기록 모두) · 빈 이름 거절 · 요약(개수 · 처음 · 마지막) · 이름 없는 장소 채우기 · 영구 삭제 뒤 빈 장소 지움 · 업그레이드 묶기 두 번 불러도 같음 |
| `domain/diary/usecase/diary_use_case_test.dart` 자동 스토리 닫기 (2) | `closeEndedAutoStories` | 그날 안에는 열림 · 다음 날 `maintain` 이 그날 끝으로 닫음(자동 표시 유지) · 사용자 스토리 · 다시 연 자동 스토리(`autoCreated` 지워짐)는 안 닫음 |
| `domain/diary/ai_fill/diary_form_tools_test.dart` (14) | `DiaryFormTools` | 이름 · 스펙(body 필수) · 시스템 줄(`fill_event_form` 갈래 · 올렸다고 말하지 않기) · 빈 글 `invalid_body` · 3000자 자르기 · 태그 정규화 · 중복 · 5개 · 목록 아님 · 해시태그 자동 달기 끄면 없음 · 날짜만 정오 · 오늘 날짜만 null · 시각만 오늘 · 잘못된 날짜 · 시각 · 미래 거절 · 장소 · `run` json 에 글 없음 · `toString` 에 내용 없음 |

### 일기 — 화면

| 파일 | 대상 | 확인 |
|---|---|---|
| `presentation/diary/widget/entry_place_sheet_test.dart` (3) | `EntryPlaceSheet` | 1km 안 장소 거리순 · 지금 장소 항상 포함 · 따로 두기 |
| `presentation/diary/widget/place_input_test.dart` (2) | `PlaceInput` | 사진에서 잡은 장소면 "사진을 찍은 곳" 표시 |
| `presentation/diary/cubit/diary_timeline_cubit_test.dart` (6) | `DiaryTimelineCubit` | 열린 스토리와 보관함을 나눠 둠 · 항상 모든 스토리의 기록을 최신순으로 · 저장 · 삭제 · 복원 즉시 반영 · 전체 필터 하나만 구독 · 기록 · 스토리 스트림 실패 |
| `presentation/diary/cubit/entry_editor_cubit_test.dart` (31) | `EntryEditorCubit` | 기본 스토리 · 지금 위치 · 위치 실패면 직접 입력 · **같은 분이면 안 바뀐 것** · 과거면 위치 빼기 · 미래 무시 · 스토리 제안 · 되돌리기 · 늦게 온 위치 버림 · 칩 · 위치 빼기 · 11개째 `tooManyMedia` · **한 번에 하나씩 가져오기** · 31초 거절 · **가져오기가 던져도 표시가 풀림** · 순서 바꾸기 · 빈 기록 · 중복 탭 · 취소 정리 · 뺀 미디어는 저장 뒤에만 · 가져올 때 원본 촬영 시각을 미디어 id 로 · 빼면 함께 뺌 · `draftContext`(자동 위치 · 지금 · 언어) · AI 스토리: 새 기록 · 글 있음 · 직접 안 고름일 때만(시각으로 바뀐 스토리는 고른 것 아님 · 고치기 · 분류기 없음) · 고르는 동안 저장 무시 · 새 스토리 만들고(시작 = 기록 시각) 그리로 저장 · 빈 이름 무시 · 같은 날 묶기: `saveBundled` 가 저장 뒤 자동 스토리로 옮김(되돌리면 일상 · 스토리 삭제) · 묶기 실패면 지금 스토리로 저장 · `save` 는 묶지 않음 |
| `presentation/diary/cubit/diary_search_cubit_test.dart` (12) | `DiarySearchCubit` | 빈 입력은 조회 없음 · 입력 하나로 네 묶음 함께 조회 · 첫 결과가 다 모여야 표시(뒤 변경은 바로) · 299ms 조회 없음 / 300ms 한 번 · 마지막 입력만 · 공백 입력은 비움 · 늦은 응답 버림 · 한 묶음 실패면 실패 → 입력 바꾸면 다시 · **메모리 DB 에서 휴지통 · 복원하면 태그 · 장소 개수 · 결과 갱신** |
| `presentation/diary/cubit/filtered_entries_cubit_test.dart` (4) | `FilteredEntriesCubit`(태그 · 장소) | 열린 채 추가 +1 · 휴지통 -1 · 복원 +1 · 마지막이 사라지면 빈 상태 · 스토리를 넘나듦 |
| `presentation/diary/cubit/story_manage_cubit_test.dart` (18) | `StoryManageCubit` | 만들기(열림 · 닫힘 · 종료일 오류) · 지난 기간의 일상 기록만 제안 · 고른 것만 옮김 · 닫기(지금 · 고른 날 · 시작 전 거절) · 다시 열기 · 기본 스토리 닫기 거절 · 이름(기본 스토리 비우면 기본 이름) · 표지 · 후보는 살아 있는 기록 미디어 · 삭제 |
| `presentation/diary/cubit/story_covers_cubit_test.dart` (3) | `StoryCoversCubit` | 이니셜 → 사진 · 고른 표지와 휴지통이면 자동 · 스토리마다 자기 기록 |
| `presentation/diary/cubit/trash_cubit_test.dart` (12) | `TrashCubit` | 최신순 · 살아 있는 기록 안 보임 · 남은 일수(올림 · 0 아래 없음 · 안 함 null · 30일) · 복원 · 영구 삭제 · 비우기 · 실패 표시 |
| `presentation/diary/format/diary_format_test.dart` (11) | `DiaryFormat` | 오늘 · 어제 · 올해 · 지난해 날짜 머리 · 1월 1일의 어제 · 규칙 위반 문구 · 같은 날 · 1분 안이면 지금 · 스토리 기간 · 자동 스토리 '자동 · ' 표시 |
| `presentation/diary/media_picker_test.dart` (2) | `MediaPicker` | 앨범 · 카메라 고르기가 잠금 예외(`MediaPickGuard`) 안에서 · 남은 칸만큼 · 취소면 빈 목록 |
| `presentation/diary/page/diary_tab_test.dart` (22) | `DiaryTab` | **잠긴 동안 타임라인 · ＋ 가 트리에 없음 · 가려진 탭은 다른 탭 팝업을 안 닫음** · 동그라미 줄 없음 · 모든 스토리 피드 · 빈 상태 ＋ 안내 · 읽는 중 `AppLoading` · ＋ 가 바로 작성 화면 · 사진 탭 → 그 기록만 · 자동 넘김 없이 뷰어 · 카드 머리 스토리 이름 → 스토리 페이지(닫힌 스토리도) · 카드 ⋮ 팝업이 다시 잠기면 닫힘 · 피드 영상 자동재생 안 함 · 앱바 ⋮ · 🔍 · 잠긴 동안 앱 설정만 · 오류 · 정리 한 번 · 잠긴 동안 정리 안 함 · 정리 실패해도 화면 |
| `presentation/diary/page/entry_editor_page_test.dart` (64) | `EntryEditorPage` | 배치(글 → 사진 줄 → 태그 · 장소 · 시각 → 스토리 행, 도구줄은 맨 아래) · **키보드가 올라와도 도구줄이 그 위에** · 새 기록은 글 칸 자동 포커스 · 앨범 → 썸네일 → ✕ · 한도면 꺼짐 · 스토리 행 → 시트 · ＋ 새 스토리 · 지난 스토리 · 저장 스낵바(일상 "올렸어요" / 다른 스토리면 이름) · ✨ 한 번에 글 칸 스트리밍 · 되돌리기 · 그대로 저장 · 실패면 원래 메모 · 멈추기 · 다시 쓰기 두 갈래 · 재료 없으면 ✨ 꺼짐 · 사진 토글 확인 · 기억 · 못 보는 모델 · 키 없음 · 동의 · **생성 중 다시 잠기면 취소, 풀면 그때까지의 글** · 찍은 시각 칩 · 장소 빼기 · 시각 행 · 태그 · 위치 · 규칙 위반 · 닫기 전 확인 · 고치기 · 잠금 · 임시 사본 정리 · AI 스토리: 추천 시트(이름 · 이유) → 한 번에 그 스토리로 저장 · 새 스토리 이름 고쳐 만들고 저장 · 빈 이름이면 버튼 꺼짐 · 다른 스토리 고르기 · 시트 내리면 저장 안 함 · fallback · unavailable 은 시트 없이 저장 · 직접 고르면 묻지 않음 · 첫 동의 안 함(끄고 저장) / 켜기 · 해시태그 자동 달기(초안 태그가 칩으로 · 되돌리면 빠짐 · 끄면 없이 요청) · **AI로 채우기**: 바로 글 · 태그 · 장소 · 시각 채움 → 올리기 · 해시태그 자동 달기 끄면 태그 없음 · 실패면 적은 글 · 키 없으면 바 없음 · 칩에서 열어 올리면 true · 같은 날 묶기: 시트 없이 저장 · 묶기 → 스낵바 "기록 3개를 … 묶었어요" → 되돌리기가 `unbundleEntries` |

| `presentation/diary/page/entry_editor_page_test.dart` (64) | `EntryEditorPage` | 배치(글 → 사진 줄 → 태그 · 장소 · 시각 → 스토리 행, 도구줄은 맨 아래) · **키보드가 올라와도 도구줄이 그 위에** · 새 기록은 글 칸 자동 포커스 · 앨범 → 썸네일 → ✕ · 한도면 꺼짐 · 스토리 행 → 시트 · ＋ 새 스토리 · 지난 스토리 · 저장 스낵바(일상 "올렸어요" / 다른 스토리면 이름, 닫힌 뒤 아래 화면에 남음) · 스낵바는 도구줄 바로 위(2026-12-17) · ✨ 한 번에 글 칸 스트리밍 · 되돌리기 · 그대로 저장 · 실패면 원래 메모 · 멈추기 · 다시 쓰기 두 갈래 · 재료 없으면 ✨ 꺼짐 · 사진 토글 확인 · 기억 · 못 보는 모델 · 키 없음 · 동의 · **생성 중 다시 잠기면 취소, 풀면 그때까지의 글** · 찍은 시각 칩 · 장소 빼기 · 시각 행 · 태그 · 위치 · 규칙 위반 · 닫기 전 확인 · 고치기 · 잠금 · 임시 사본 정리 · AI 스토리: 추천 시트(이름 · 이유) → 한 번에 그 스토리로 저장 · 새 스토리 이름 고쳐 만들고 저장 · 빈 이름이면 버튼 꺼짐 · 다른 스토리 고르기 · 시트 내리면 저장 안 함 · fallback · unavailable 은 시트 없이 저장 · 직접 고르면 묻지 않음 · 첫 동의 안 함(끄고 저장) / 켜기 · 해시태그 자동 달기(초안 태그가 칩으로 · 되돌리면 빠짐 · 끄면 없이 요청) · **AI로 채우기**: 바로 글 · 태그 · 장소 · 시각 채움 → 올리기 · 해시태그 자동 달기 끄면 태그 없음 · 실패면 적은 글 · 키 없으면 바 없음 · 칩에서 열어 올리면 true |
| `presentation/diary/page/entry_actions_test.dart` (9) | `entry_actions` | 휴지통(확인 → 되돌리기 스낵바 · 5초 뒤 저절로 닫힘 · 실패 · `confirm: false` 면 바로 · 취소) · 스토리 옮기기(스낵바 · 되돌리기 · 같은 스토리 · 실패) · 고치기 화면 |
| `presentation/diary/page/story_page_test.dart` (15) | `StoryPage` | 머리 통계 · 처음부터 보기 → 뷰어 · 칸 탭 → 그 기록 · 기록 없는 스토리 · ⋮ 메뉴(일상 · 열린 · 닫힌) · 이름 · 닫기 · 다시 열기 · 삭제 확인 · 규칙 위반 스낵바 · 표지 시트(그 스토리 사진만) · **다시 잠기면 표지 시트 · 삭제 다이얼로그가 닫히고 지우지 않음** |
| `presentation/diary/page/all_stories_page_test.dart` (4) | `AllStoriesPage` | 진행 중 · 지난 구역 카드 → 스토리 페이지 · 지난 스토리 없으면 구역 없음 · ＋ 만들기 · 지난 기간이면 일상 옮기기 제안 · 오늘 시작이면 제안 없음 |
| `presentation/diary/page/story_form_sheet_test.dart` (8) | `StoryFormSheet` | 시작일 기본 오늘 · 제목 필수 · 종료일은 그날 끝 · 지우면 진행 중 · 시작일을 종료일 뒤로 · 이름 바꾸기(기본 스토리만 비우기 허용) |
| `presentation/diary/page/diary_search_page_test.dart` (16) | `DiarySearchPage` | 탭 없음 · 입력 안내 정중앙 · 키보드 위 영역 정중앙 · 네 묶음 머리 · 개수 · 순서 · 빈 묶음 숨김 · 글 카드 본문 강조 · 스토리 더 보기 펼침 · 결과 없음 · 오류 정중앙 · 지우기 버튼 · 글 카드 → 그 기록부터 뷰어 · 스토리 → 스토리 페이지 · 태그 · 장소 칩 → 모아보기 · 360dp · 글자 1.3배 · ko/en/ja 넘침 없음 |
| `presentation/diary/page/filtered_entries_page_test.dart` (6) | `FilteredEntriesPage` | 태그 · 장소 제목과 개수 · 3열 그리드 · 열린 채 늘고 줄어듦 · ▶ 보기 → 모아보기 소스 뷰어 · 칸 탭 → 그 기록부터 · 오류 |
| `presentation/diary/page/trash_page_test.dart` (10) | `TrashPage` | 남은 일수 · 안 함이면 없음 · 오늘 삭제 · 복원 · 영구 삭제 · 비우기 확인 · 복원 · 삭제 실패 문구 따로 · 빈 상태 |
| `presentation/diary/viewer/viewer_model_test.dart` (9) | `buildViewerGroup` · `startPos` · `nextPos` · `prevPos` · `nextEntryPos` · `prevEntryPos` · `dayNumber` | 날짜별 묶음 · 기록 안 미디어마다 조각 · 휴지통 기록 제외 · 진행 중은 마지막 날 · 닫힘은 첫날 · entryId 시작 · 날 · 그룹 넘김 · 끝에서 null · 빈 그룹 건너뜀 · n일차 · 기록 단위 이동(같은 기록 다른 미디어 건너뜀 · 그룹 넘음 · 이전은 그 기록 첫 조각 · 맨 앞 · 끝 null) |
| `presentation/diary/viewer/story_viewer_page_test.dart` (37) | `StoryViewerPage` | 머리(이름 · n일차 · 날짜) · 5초 자동 넘김(글 6초 · 영상은 끝에서) · 마지막이면 닫힘 · 영상 실패 · 길이 0 · 탭 이전 · 다음 · 길게 눌러 멈춤 · 가로 스와이프로 다음 스토리 · **그룹이 하나(지도 · 모아보기)면 좌우 스와이프가 앞뒤 기록, 끝에서 그대로** · **위로 넘기면 다음 기록** · **머리 ⋮ · ✕ 는 오른쪽 끝(✕ 끝 = 화면 폭 − sm = 진행 막대 끝), 글자 1.6배 · 긴 날짜에도 넘침 없음** · 아래로 끌어 닫기 · ✕ · ⋮ 휴지통 · 위에 화면이 얹히면 멈춤 · **다시 잠겼다 풀리면 이어 감** · 일상 · 모아보기 소스 · 머리 이름 → 스토리 페이지 · 기록이 모두 사라지면 닫힘 · 날이 바뀌면 새 날에서 찾음 · 읽기 실패 · 처음 영상에서 이전이면 다시 틂 · `autoAdvance: false` 면 기다려도 안 넘어가고 진행 막대 없음 · 영상이 끝나도 그대로 · 손으로 넘기기는 됨 |
| `presentation/diary/widget/entry_grid_test.dart` (5) | `EntryGrid` | 최신 위 3열 · 영상 ▶ · 글 타일 · 탭 · 슬리버로도 사용 · 칸에 미디어 3장까지: 2장 좌우 반반 · 3장 왼쪽 큰 칸 + 오른쪽 위아래(작은 칸 영상 ▶) · 4장 이상 앞 3장 + 겹침 아이콘 |
| `presentation/diary/widget/feed_view_test.dart` (13) | `FeedView` | 머리(날짜 · 시각 + 장소 + 작은 스토리 이름, 일상은 이름 숨김) · 4:5 미디어 · 1/n · 영상은 자동재생 없이 ▶ · 카드 어디를 눌러도 `onOpen` · 해시태그 · 수정 버튼 없음 · 길게 누르기 시트 · 3줄 접기 · 더 보기 · 모르는 스토리 |
| `presentation/diary/widget/composer_toolbar_test.dart` (10) | `ComposerToolbar` | 앨범 · 사진 · 영상 · 한도 · 가져오는 중 꺼짐 · ✨ / 다시 쓰기 / ■ 멈추기 툴팁 · 재료 없으면 꺼짐과 안내 툴팁 · 사진 보여 주기 토글(사진 있을 때만) · 못 보는 모델이면 꺼짐과 이유 |
| `presentation/diary/widget/time_row_test.dart` (3) | `TimeRow` | 찍은 시각 칩이 뜨는 조건 · 누르면 그 시각 |
| `presentation/diary/widget/composer_media_strip_test.dart` (4) | `ComposerMediaStrip` | 썸네일과 ✕ 빼기 · 순서 바꾸기 인덱스 · 진행 표시 |
| `presentation/diary/widget/story_picker_sheet_test.dart` (2) | `StoryPickerSheet` | `allowCreate` 면 ＋ 새 스토리 항목 · 누르면 `createNew` |
| `presentation/diary/ai_fill/diary_fill_opener_test.dart` (3) | `DiaryFillOpener` | 등록 목록에서 `fill_diary_form` 으로 찾음 · 첫 줄 미리보기(20자 자르기) · 칩 문구(열기 · 올림) |
| `presentation/diary/draft/draft_cubit_test.dart` (19) | `DraftCubit` | 생성 · 조각 누적 · 끝 · 실패면 원래 메모 · 멈추기는 그때까지의 글 · 다시 쓰기(그대로면 원래 메모 / 고쳤으면 다듬기) · 되돌리기 · 동의 · 키 없음 · 사진 보여 주기 기억 · 해시태그 자동 달기: 설정 켬이면 자주 쓴 태그와 요청 · 끄면 없이 · 붙일 곳 없으면 없이 · 새로 붙은 태그만 기억 · 되돌리기가 그것만 뗌 · 태그 없는 초안 |
| `presentation/diary/widget/tag_chip_input_test.dart` (5) | `TagChipInput` | 완료 · 띄어쓰기로 칩 · 같은 태그 무시 · ✕ · 추천 |
| `presentation/diary/widget/highlighted_text_test.dart` (7) | `matchRanges` · `matchSnippet` | 대소문자 무시 · 한글 · 이모지 · `%` · `_` · `\` · 겹치지 않게 · 긴 본문 자르기 · 이모지를 깨지 않음 · 굵게 |
| `presentation/settings/cubit/diary_settings_cubit_test.dart` (10) | `DiarySettingsCubit` | 잠금 설정 · 보관 기간 · 저장 공간 읽기 · 용량을 못 읽어도 나머지 · 다시 잠기는 시간은 방금 읽은 설정에 얹어 저장 · 보관 기간 · 자동 초안 기본 문체 · 사진 기본값 읽기 · 저장 · 해시태그 자동 달기(처음 켬 · 읽기 · 저장) · AI 스토리 고르기 읽기 · 저장 |

굵은 항목은 Review Focus(저장 도중 실패 · 같은 태그 · 이모지와 1만 자 · 휴지통 표지 · 잠금 우회)나 리뷰에서 고친 것의 회귀 테스트다
([기록](history.md#2026-10-13--일기)).

### 잠금

| 파일 | 대상 | 확인 |
|---|---|---|
| `domain/lock/lock_policy_test.dart` (14) | `LockPolicy` · `PatternRule` | 4회까지 차단 없음 · 5회째 30초 + 횟수 0 · 30초 뒤 풀림 · 폰 인증 실패 24시간(24시간 - 1초까지) · 성공하면 초기화 · **시계가 거꾸로 가면 남은 시간을 전체로** · 건너뛴 가운데 점(가로 · 세로 · 대각선 · 이미 쓴 점) |
| `domain/lock/relock_timer_test.dart` (8) | `RelockTimer` | 기본 꺼짐 · PIN · 1분 · 즉시 · 30초 · 1분 · 5분 경계 · 미디어 고르는 동안 10분도 안 잠금 · 백그라운드 없으면 안 잠금 · **시계 역행이면 잠금** |
| `data/lock/secret_hasher_test.dart` (4) | `SecretHasher` | salt 16바이트 · 매번 다름 · SHA-256 10,000번 · 상수 시간 비교 |
| `data/lock/prefs_lock_repository_test.dart` (17) | `PrefsLockRepository` | **원문 PIN 이 prefs 어디에도 없음** · 같은 PIN 도 해시 다름 · 검증 · 패턴 순서 · 재시작 뒤 검증 · **실패 횟수 · 차단 해제 시각 재시작 뒤 유지** · **깨진 prefs(해시만 · salt 만 · 타입 다름)는 켜진 채 검증 거절** · 모르는 값은 기본값 |
| `data/lock/local_auth_device_auth_test.dart` (10) | `LocalAuthDeviceAuth` | 화면 잠금 유무 · 기기 PIN 허용 · true 성공 · false 실패 · 사용자 · 시스템 닫힘 · 시간 초과는 취소 · 잠금 없음 → unavailable · 폰 잠김 → lockedOut · 채널 오류 |
| `presentation/lock/cubit/diary_lock_cubit_test.dart` (32) | `DiaryLockCubit` | 시작 상태 · 해제 · 5회째 30초 · 차단 중 맞는 비밀 무시 · 24시간 차단을 30초로 덮지 않음 · **재시작 뒤 차단 유지(30초 · 24시간)** · tick · 폰 인증 성공 → 재설정 · 실패 · lockedOut → 24시간 · 취소 · 쓸 수 없음 · 다시 잠그기(70초 잠김 / 50초 열림 · 미디어 고르는 동안 3분 · 시계 역행 · 꺼짐) · `configChanged` |
| `presentation/lock/cubit/lock_setup_cubit_test.dart` (17) | `LockSetupCubit` | 화면 잠금 없음 · PIN 두 번 · 불일치 · 패턴 3점 · PIN 길이 · 켜져 있으면 현재 비밀 먼저 · 틀린 횟수를 잠금 화면과 같이 · 30초 · 24시간 차단 · 끄기 · 방식 변경 · 재설정은 onSave 로 |
| `presentation/lock/media_pick_guard_test.dart` (3) | `MediaPickGuard` | run 동안만 active · 겹침 · 던져도 풀림 |
| `presentation/lock/widget/diary_lock_gate_test.dart` (9) | `DiaryLockGate` | 꺼짐이면 기록 · **잠기면 기록 위젯이 트리에 없음** · 패턴 · 맞는 PIN · 틀림 · 30초 남은 초 · 24시간 시간 · 분 · 잊어버렸어요 → 폰 인증 → 새 PIN · 쓸 수 없으면 안내 |
| `presentation/lock/widget/pin_pad_test.dart` (5) | `PinPad` | 점 4개 · 4번째에 완료 · 지우기 · 막힘 · 오류 색 |
| `presentation/lock/widget/pattern_lock_test.dart` (6) | `PatternLock` | 연결 · 건너뛴 점 넣기 · 재방문 무시 · 3점 오류 · 막힘 |
| `presentation/lock/widget/lock_secret_input_test.dart` (4) | `lockBlockedMessage` · 패턴 입력 | 차단 아님 null · 30초 올림 · 24시간 시간 · 분 · 패턴은 `-` 로 이어 넘김 |
| `presentation/lock/page/lock_setup_page_test.dart` (6) | `LockSetupPage` | 화면 잠금 없음 안내 · PIN 두 번 → true · 불일치 문구 · **PIN 길이는 PIN 문구** · 패턴 입력 · 현재 PIN 확인 뒤 끄기 |

설정 · 셸 · 앱 시작의 일기 · 잠금 연결은 위 "알람 · 설정 · 셸 — 화면" 표의 `*_settings_page_test` · `open_settings_test` · `main_shell_page_test` ·
`app_test` 행에, `location` 의존은 걷기 표의 `package_boundary_test` 행에 있다.

### 포크 · 네이티브(JUnit)

| 파일 | 대상 | 확인 |
|---|---|---|
| `test/third_party/alarm/model/alarm_settings_test.dart` | 포크 `AlarmSettings.androidFallbackAudioPath` · `androidSilentWhenRingerMuted` | 기본 null/false · json 왕복 · 키 없는 옛 json 은 null/false · 값이 다르면 다른 설정 · 네이티브로 넘김 · `copyWith` |
| `test/third_party/alarm/alarm_set_test.dart` | 포크 `Alarm.set` | 울리는 알람을 같은 id 로 다시 걸면 `stopAlarm` 없이 네이티브 교체 · 울리지 않으면 먼저 멈춤 |
| `test/third_party/alarm/alarm_stopped_test.dart` | 포크 호스트 울림 · 끔 콜백과 Dart 대체 타이머(`PlatformTimers`) | **백그라운드에서 울리고 알림으로 끈 알람이 앱 복귀 뒤 다시 `ringing` 에 들지 않음 · 울림 소식 없이 끔만 받아도 같음** · 끄기 전에 돌아오면 울림은 한 번 |
| `third_party/alarm/android/src/test/…/services/RingLogTest.kt` | 포크 `RingLog`(울림 기록 저장 형식) | 한 줄 JSON(at · packageId · kind) · 모든 종류의 wire 이름 · 덧붙이기 순서 · 최근 200줄만 · 빈 줄 버림 · 끔은 울리는 알람에만 |
| `third_party/alarm/android/src/test/…/api/AlarmApiImplTest.kt` | 포크 같은 id 다시 걸기 | 이 프로세스가 건 알람 · 예전 프로세스가 건 울리는 알람은 지움 · 새 id 는 그대로 |
| `android/app/src/test/…/HealthSettingsRulesTest.kt` | 앱 `HealthSettingsRules`(걸음 권한 "설정 열기") | **14 이상은 프레임워크 Health Connect 첫 화면 · 13 이하는 Health Connect 앱 설정**(QA ②) |
| `android/app/src/test/…/NextAlarmWidgetRulesTest.kt` | 앱 `NextAlarmWidgetRules`(홈 화면 위젯) | `pick` 은 지금 뒤 가장 이른 회차(지금과 같으면 뺌) · `dayOf` 오늘 · 내일 · 그 뒤(시간대 따름) · `nextRefreshAt` 은 보이는 회차와 다음 자정 중 이른 것 |
| `test/third_party/alarm/model/alarm_event_test.dart` | 포크 `AlarmMoved.applyTo` | 스누즈는 시각을 옮기고 횟수를 올림 · 한도에 닿으면 다음 울림의 스누즈를 끔 · 플랫폼 거부로 옮긴 것은 시각만 · **호스트가 센 횟수**(wire 값 그대로 · 표식 하나가 여러 번을 대신하면 호스트 값 · 한도 전이면 스누즈 남김 · 같은 표식 두 번 세지 않음 · 횟수 없는 옛 표식은 Dart 가 하나) |
| `third_party/alarm/android/src/test/…/AudioFallbackTest.kt` | 포크 `audioCandidates` · 설정 저장 | 대체음 없음/있음 × 기본음/파일 · 1차와 같은 대체음은 한 번 · 저장 왕복 · 옛 저장값 · 명시적 null · 전달 |
| `third_party/alarm/android/src/test/…/alarm/RingerMuteTest.kt` | 포크 `shouldMuteForRinger` · 설정 저장 | 켰을 때 일반 모드는 소리, 진동 · 무음 모드는 음소거 · 껐으면 모드와 상관없이 소리 · 저장 왕복 · 옛 저장값은 무시 · 전달 |
| `third_party/alarm/android/src/test/…/services/NotificationIconTest.kt` | 포크 `smallIconResId`(알림 작은 아이콘) | 찾은 이름은 그 drawable · **이름 없음 · 못 찾은 이름은 앱(적응형) 아이콘 대신 플랫폼 단색 `ic_lock_idle_alarm`** |
| `third_party/alarm/android/src/test/…/alarm/EngineRegistryTest.kt` | 포크 `EngineRegistry`(`AlarmPlugin.alarmTriggerApi`) | 가장 나중에 붙은 엔진이 현재 · **먼저 붙은 헤드리스 엔진을 내려도 앱 엔진 유지** · 현재 엔진을 내리면 남은 엔진으로 · 마지막을 내리면 없음 · 같은 엔진 다시 붙기 · 모르는 엔진 무시 |
| `third_party/alarm/android/src/test/…/models/SnoozeRuleTest.kt` | 포크 스누즈 횟수 · 한도(`nextAfterSnooze`) | 스누즈는 옮기고 셈 · 한도 없으면 계속 · 한도 3 이면 두 번째까지 스누즈 남고 세 번째 뒤 없음 · 저장 왕복 · 세기 전 옛 저장값은 횟수 · 한도 없음 · wire 전달 · 스누즈 표식이 호스트가 센 횟수를 실음 |
| `third_party/alarm/android/src/test/…/alarm/AutoStopTest.kt` | 포크 자동 멈춤 | 기본 없음 · 10분이면 울림 시작 10분 뒤 · 0/음수는 멈추지 않음 · 저장 왕복 · 옛 저장값은 멈추지 않음 |
| `third_party/alarm/android/src/test/…/models/HostAlarmEventTest.kt` | 포크 호스트 표식(`HostAlarmEvent`) | `toWire` 모든 필드 · 동사 · 원인 매핑 · 저장 형식 왕복 · 디스크의 기존 형식 · **호스트가 센 스누즈 횟수**(wire · 옛 표식은 없음 · 저장 왕복) |
| `android/app/src/test/…/BackgroundQueueTest.kt` | 앱 `BackgroundQueue`(`BackgroundDispatcher`) | 첫 요청은 실행 · 도는 중 같은 일 요청은 끝난 뒤 한 번 더(여러 개는 하나로) · 그 실행 중 요청은 또 한 번 · 쉬면 새 실행 · 취소한 대기자는 받지 않지만 실행은 함 · 지금 실행의 대기자 · 다른 일은 들어온 순서대로 하나씩 · 기다리는 같은 일은 하나로 묶음 |
| `android/app/src/test/…/HeadlessIdleGateTest.kt` | 앱 `HeadlessIdleGate`(`BackgroundDispatcher` 의 `awaitIdle`) | 도는 일이 없으면 바로 답함 · 헤드리스 일이 도는 동안은 기다리고 끝나면(`stopped`) 풀어 줌 · 다음 실행이 메인 엔진이면 풀어 줌 · 다음도 헤드리스면 계속 기다림 · 대기자는 한 번만 풀림 |
| `android/app/src/test/…/ReminderRulesTest.kt` | 앱 `ReminderBook` · `ReminderRules` | `scheduled` 는 울릴 시각 전 걸린 것 · 띄운 것 · 덮어쓰면 shown 해제 · 닫은(shown) 항목은 울릴 시각까지 남고 `remove` · 경과만 지움 · 지난 띄울 시각은 바로 띄움 · **알림 버튼(`onAction`)**: `dismiss` 버튼([울리기])은 알림만 닫고 항목 · shown 유지 · skip 은 Dart 로(항목 그대로) · **울릴 시각이 지난 · 취소된 · 모르는 버튼은 STALE(Dart 에 안 보냄, 지난 항목 지움)** · 띄운 알림은 울릴 시각에 저절로 닫힘(`timeoutAfter`) · 재부팅: 지난 것 버림 · 띄운 것 유지 · 미래는 다시 걺 · 놓친 것은 1분보다 남았을 때만 바로 띄움 |
| `android/app/src/test/…/HolidayCalendarRulesTest.kt` | 앱 `HolidayCalendarRules`(폰 캘린더 휴일) | 구글 한국 휴일 캘린더를 `OWNER_ACCOUNT` · `CAL_SYNC1` · `_SYNC_ID` 로 고름 · official · 영어 피드 · 다른 나라 · 구글 아닌 계정 · 동기화 꺼짐은 id 로 안 고름 · 구글 것이 있으면 이름 규칙 안 씀 · 없으면 이름(대한민국의 휴일 · 공휴일 · Holidays in South Korea) · **이름 규칙은 한국 휴일만(United States holidays · 미국의 휴일 · Holidays in Japan 은 안 고름)** · 이름으로 찾은 캘린더의 설명 없는 일정은 쉬는 날, 기념일은 뺌 · 설명 첫 줄 판정 · 모르는 설명은 official 만 · 종일 공휴일만 날짜 → 이름 · 여러 날 · 같은 날은 먼저 온 이름 · 없으면 null |
| `android/app/src/test/…/CalendarPermissionRulesTest.kt` | 앱 `CalendarPermissionRules`(`READ_CALENDAR` 만 묻는 채널) | 허용이 먼저 · rationale 을 본 적 없으면 거부(대화상자 띄움) · rationale 이 보이면 거부 · 본 뒤 사라지면 영구 거부 · rationale 본 기록은 남음 |
| `android/app/src/test/…/VerifiedReplaceTest.kt` | 앱 `replaceVerified`(기기 알람음 복사) | 임시 파일에 쓰고 검증한 뒤 바꿈 · 기존 복사본 덮어쓰기 · **쓰기 · 검증이 실패하면 기존 복사본은 그대로, 임시 파일만 지움** · 임시 파일은 확장자가 끝 |
| `android/app/src/test/…/AlarmFileRulesTest.kt` | 앱 `AlarmFileRules` · `PendingSlot`(내 파일 고르기) | 30MB 상한(같으면 통과 · 넘으면 거절 · 크기 모름은 통과) · 표시 이름에서 확장자 떼기 · 비면 기본 이름 · 복사 중 상한을 넘으면 멈춤 · 남은 선택 호출을 새 호출로 바꾸며 돌려줌 · 비우면 늦은 결과 없음 |

굵은 항목은 확인하며 고친 버그의 회귀 테스트다([기록](history.md#알람--확인하며-고친-것)).

### 통근 — 도메인 · 데이터

픽스처(`test/fixtures/commute/*.json`)는 키가 없어 **문서 기준으로 손으로 만든 것**이다. 실제 응답 확인 때 교체하고 파서 · 매핑 테스트를 맞춘다([진행 현황](status.md#통근)).

| 파일 | 확인 |
|---|---|
| `domain/commute/entity/transit_route_test` | 경로 · 구간(지하철/도보) 값, 첫 승차 구간 |
| `domain/commute/commute_policy_test` | 탈 수 있나(걷는 시간 기준: 걸어가면 이번 열차 / 다음 열차 기준 / 두 열차 모두 어려움) · 탈 열차 고르기 · 도착 예상 계산 |
| `domain/commute/subway_line_codes_test` | 노선 → 서울 지하철 ID, 역 이름 정규화 |
| `domain/commute/usecase/commute_use_case_test` | 조회 · 경로 선택(같은 승차역은 재조회 없이 판단만) · 장소 저장 |
| `data/commute/seoul_subway_arrival_source_test` | 서울 실시간 응답 파싱 · 키 오류 · 데이터 없음 · 정렬 · 서버 시각이 앞서도 분이 늘지 않음 · 네트워크(소켓 · TLS)/타임아웃 · 비 2xx → `HTTP <code>` |
| `data/commute/odsay_route_finder_test` | ODsay 경로 파싱 · 키 오류 · 근처 없음 · 오류 분류 · TLS → 네트워크 · 비 2xx → `HTTP <code>` · 모든 경로 해석 실패 → `parse` |
| `data/commute/prefs_place_repository_test` · `prefs_route_preference_repository_test` | 장소 · 경로 선호 저장/복원 |
| `data/commute/geocoding_address_search_test` | 주소 검색 후보 · 실패 |
| `core/config/commute_api_keys_test` · `convention/commute_network_config_test` | 키 주입(`fromEnvironment`) · http/인터넷 권한 설정 |

### 통근 — 화면

| 파일 | 확인 |
|---|---|
| `presentation/commute/cubit/commute_cubit_test` | 방향 전환 시 옛 요청 버림 · 위치 예외 · 조회 · 경로 선택 · 알 수 없는 예외는 타입 이름 · 장소 저장 시 결과 비움(진행 중 요청도 버림) · close |
| `presentation/commute/page/commute_tab_test` | 상태별 화면(미설정 · 키 없음 · 오류 · 경로 없음 · 실시간 없음) · 장소 시트 · 위치 실패가 시트 안에 보임 |
| `presentation/commute/widget/{arrival_card,verdict_banner,route_options_sheet,place_setup_sheet}_test` | 도착 카드 · 판단 배너 · 경로 고르기 · 장소 설정(검색 상태 정리) · 영어 복수형 |

통근 테스트 중 네트워크 · 위치 · 키는 모두 가짜(`RouteFinder` · `SubwayArrivalSource` · `AddressSearch` · `Clock`)다. 실제 API 호출은 아래 시나리오로 본다.

### 길찾기 — 도메인 · 데이터

ODsay · 위치 · 시계 · 보안 저장소는 모두 가짜다. 픽스처(`test/fixtures/transit/*.json`)는 키가 없어 **문서 기준으로 손으로 만든 것**이다 — 실제 응답 확인 때 교체한다([진행 현황](status.md#길찾기)).

| 파일 | 확인 |
|---|---|
| `domain/transit/entity/transit_path_test` · `transit_point_test` | 도보 합(`walkMinutes`) · 장소 · 역 json 왕복 · 깨진 json 거절 · 캐시 키 소수 넷째 자리 반올림 |
| `domain/transit/transit_failure_test` | `maskTransitKey`(쿼리 값 · 원문 · 인코딩 · 짧은 값은 원문 치환 안 함) · `describeError` 타입 한 번만 · 종류별 `detail` |
| `domain/transit/transit_sort_test` | 총 시간 → 환승 → 도보 순 정렬 |
| `domain/transit/usecase/find_transit_routes_test` | 같은 쌍 10분 안 캐시(소스 1회) · 새로고침은 캐시 건너뜀 · 키 없음은 호출 없이 `missingKey` · 거부 → 상태 거부 · 성공 → 연결됨 · 정렬 |
| `domain/transit/usecase/search_stations_test` | 1글자 호출 없음 · 캐시 적중 호출 없음 · 키 없음 · 거부/성공이 키 상태 기록 · 캐시 적중은 상태 불변 |
| `domain/transit/usecase/verify_transit_key_test` | 연결되면 저장 · 거부는 저장 안 함 · 네트워크 실패 시 "그래도 저장"일 때만 확인 안 됨으로 저장 · **키와 무관한 서버 오류(`-8`)도 네트워크처럼 "그래도 저장"이면 확인 안 됨으로 저장** · 한도 초과는 저장 안 함 |
| `domain/transit/usecase/transit_api_key_test` | 저장 키 우선 · 없으면 define 기본값 · 빈 기본값은 없음 |
| `domain/transit/usecase/transit_point_suggestions_test` | 집/회사(통근 `PlaceRepository`) · 최근 · 자주 간 곳 상위(30일, 이름 포함) · 기록 꺼짐 · 위치 저장소 예외 · 오프라인이면 빈 라벨로 유지 · 이름 조회 시간 한도 · 집/회사로 저장 |
| `data/transit/odsay_transit_client_test` | 경로 파싱(지하철 · 버스 · 혼합 · 여러 번호 · 요금 없음) · 환승 수 · 오류 분류(키 거부 · 가까움 · 경로 없음 · 한도 · 알 수 없음)와 원문(`code · msg`, `HTTP · code · msg`) · 소켓/타임아웃/TLS/`ClientException` → 네트워크(예외 타입 · 메시지, `TimeoutException 1s`) · **원문에 키 없음(URL 의 `apiKey=` · 키 원문 · 인코딩 모양 가림)** · 비 2xx → `HTTP <code> · 본문` · 전부 해석 실패 · 키 URL 인코딩 · 역 검색(**`stationClass=1:2` 콜론 구분** · 지하철 먼저 · 20개 · 정류장 설명 빈 칸) · **`-8` 은 `server`(키 거부 아님) · `isOdsayKeyError` 는 `ApiKeyAuthFailed` 만 키 오류, `-8` · `-9` · `500 서버 내부 오류`는 아님** |
| `data/transit/prefs_transit_cache_test` | 경로 10분 · 역 7일 만료 · 새 인스턴스에서도 유지 · 검색어 정규화 · 최대 100개 · 깨진 json 은 미스 |
| `data/transit/prefs_recent_points_test` | 최근 10개 · 중복 제거 · 깨진 항목 건너뜀 |
| `data/transit/secure_transit_key_store_test` | 상태 저장 · 삭제 · 읽을 수 없는 키스토어는 키 없음 · 빈 키 거절 · 변경 스트림은 저장 · 삭제에만 |
| `data/backup/area/settings_backup_area_test` | 길찾기 키 · 캐시 · 최근은 허용 목록에 없음 · 키 상태만 들어가고 복원 뒤 키가 없으면 `transitKeyNeeded` 안내 |
| `domain/chat/api_key_mask_test` | 앞 4자 + 점 마스킹(벤더 중립 도우미) |
| `core/di/transit_di_test` | 길찾기 유스케이스 · cubit 이 DI 그래프에서 만들어짐 |

### 길찾기 — 화면

| 파일 | 확인 |
|---|---|
| `presentation/transit/cubit/transit_cubit_test` | 둘 다 차면 조회 · 빈 칸 채우기 · 바꾸기 · 새로고침 · 옛 응답 무시 · 위치 실패/예외 · 키 없음/거부 상태에서 키 변경 시 다시 조회(그 밖의 상태는 무시) · close 때 구독 해제 |
| `presentation/transit/cubit/point_picker_cubit_test` | 후보 채움 · 500ms 디바운스 1회 · **조합 입력은 900ms** · 조합 후 확정은 500ms 다시 · 제출 시 즉시 역 검색 · 1글자 호출 없음 · 주소는 요청할 때만 · 역 검색 실패가 상태에 남고 새 검색에서 지워짐 · 키 변경 후 재검색 |
| `presentation/transit/cubit/transit_key_cubit_test` | 키 없음 · 저장 키 마스킹 · 저장 → 연결됨 · 거부 · 네트워크 · 한도 실패를 상태에 원문째 남김/지움 · 저장소 실패 → `unexpected('StateError: …')`(키 가림) · 성공하면 지난 실패 지움 · 네트워크 실패 후 그래도 저장 · 삭제 |
| `presentation/transit/page/transit_page_test` | 출발 · 도착 칸 · 키 없음 안내 · 거부(콘솔 안내 + 선택 가능한 원인) · 한도 · 가까움 · 경로 없음 · 네트워크 문구 · 네트워크 · 예상 못 한 오류 원인 칸(원문 없으면 칸 없음) · 로딩 · 경로 목록 순서 · 새로고침 · 상세 열기 · 빠른 칩 · 위치 실패 힌트 · 키 설정에서 돌아오면 다시 조회 |
| `presentation/transit/page/point_picker_page_test` | 자주 간 곳 없으면 숨김 · 이름 없으면 대체 문구 · 역 탭 선택 · 주소 검색 · 키보드 검색은 역만 · 집으로 길게 눌러 저장 · 실패 다시 시도 |
| `presentation/transit/page/transit_path_detail_page_test` · `widget/transit_path_tile_test` | 요약 · 구간 타임라인(도보 · 지하철 · 환승 도보 · 버스) · 영어 복수형 · 요금 없음 생략 · 정시 분 생략 |
| `presentation/settings/page/transit_settings_page_test` | 마스킹 · 저장하면 연결됨 스낵바 · 거부는 요약 · 콘솔 안내 · 선택 가능한 원인 · 한도 · 저장소 실패 원인 · 입력하면 실패 영역 지움 · 네트워크면 확인 창에 원인을 넣어 묻고 저장 · 키와 무관한 서버 오류(`code -8`)도 같은 확인 창 · 취소하면 원인 칸 남음 · 삭제 확인 · 앱 설정의 길찾기 키 행 |
| `presentation/shell/page/tools_tab_test` | 상단 탭 알람 · 일정 · 날씨 · 길찾기 · 길찾기 탭 본문 · 길찾기 ⋮ (키 설정 · 앱 설정) · **360dp · 글자 1.3배에서 상단 탭과 길찾기 본문이 넘치지 않음(탭 디자인 A) · ko/en/ja 탭 라벨이 칸 안에 다 그려짐(잘림 없음)** |

### 물어보기 — 채팅 · 기상 기록 보관

모델 호출은 모두 가짜(`ChatModel` · `ChatSettings`)다. 실제 `AnthropicChatModel` 은 가짜 HTTP 스트림으로 이벤트 파싱 · fallback · 오류 매핑을 본다.

| 대상 | 테스트 |
|---|---|
| 기상 기록 보관 | `data/alarm/archive/drift_ring_archive_test` · `domain/alarm/usecase/ring_archiver_test` · `domain/alarm/ring_log_test` · 알람 기록 `cubit` / `page` 테스트(보관소 읽기 · 지워진 알람 라벨) |
| 일기 기간 검색 | `data/diary/drift_diary_repository_range_search_test` |
| 키 · 동의 설정 | `data/chat/secure_chat_settings_test`(옛 키 이전 · 읽기 실패 정리 · 쓰기 순서(보안 저장소 먼저) · prefs 쓰기 실패면 벤더 · 상태 · 고른 모델 지움(다음 읽기가 키 접두사로 벤더를 다시 정함) · 저장된 키가 다르면 상태 안 씀) · `test/support/fake_chat_settings`(지난 키에 대한 상태 기록은 버림) · `presentation/settings/cubit/chat_settings_cubit_test`(쓸 모델이 없는 목록은 adopt 하지 않고 강제 갱신) · `widget/chat_settings_section_test`(읽는 중에는 제목만 있는 중립 행) |
| 키 마스킹 · 연결 | `domain/chat/api_key_mask_test`(접두사 표 · 알 수 없는 접두사는 4글자까지) · `domain/chat/chat_connection_test` |
| 키 확인 | `domain/chat/usecase/chat_key_verifier_test`(10초 상한 · 예외 → unreachable · 확인 전 재확인 · 키가 바뀌면 상태 안 씀) |
| 키 대화상자 · 연결 행 | `presentation/settings/widget/chat_key_dialog_test`(치는 중 접두사 안내 · 확인 → 요금 경고 → 저장 · 쓰는 동안 잠금) · `chat_settings_section_test`(상태별 연결 행) · `page/chat_settings_page_test` |
| 로고 · 강조 | `presentation/chat/widget/chat_vendor_icon_test`(모노그램) · `presentation/settings/widget/row_highlight_test`(glow 두 번 · 줄인 움직임 · `play` 가 꺼지면 재생 중 glow 를 내리고 예약을 거둠) · `open_settings_test` · `page/alarm_settings_page_test`(권한 행 강조) |
| API 클라이언트 | `data/chat/anthropic_chat_model_test`(스트리밍 · `message_stop` 없는 종료 · 오류 · 중립 ↔ Messages 변환 · usage · 취소 시 abort · `listModels` · 오류 `type` 매핑) |
| SSE 줄 · 취소 | `data/chat/sse_lines_test`(SSE 줄 · 대기 시간 · `abortableSend`) |
| 계측 | `data/chat/dev_chat_trace_test`(요약 줄 · 허용 키) |
| 기록 도구 5개 | `domain/chat/tool/life_tools_test` |
| 세션 · cubit | `domain/chat/usecase/chat_session_test`(사용량 기록 · 멈춤 (a)~(f)) · `presentation/chat/cubit/chat_cubit_test`(멈춤 · 질문 되돌림 · ready 면 확인 전 키 재확인 · `recheck: false` 면 안 함) |
| 입력 · 말풍선 | `presentation/chat/widget/chat_input_test`([■ 멈춤] 전환 · 줄바꿈 키 · 5줄까지 커짐 · 버튼 아래 정렬 · [＋] 입력칸 바깥) · `chat_bubble_view_test`('멈춤' 표시 · 실패 말풍선 [설정 열기]) · `chat_failure_text_test`(크레딧 부족 · 모델 없음 문구 · 빈 문구 없음) |
| 진행 표시 · 지연 줄이기 | `domain/chat/tool/tool_summary_test`(도구 입력 · 결과 요약 · 검색어 20자 · `toString` 에 값 없음) · `domain/chat/tool/life_tools_test`(검색어는 grapheme 20자 · 21자면 20자 + … · 공백뿐이면 null) · `data/chat/anthropic_chat_model_test`(진행 이벤트 · `display` 파라미터 · beta 헤더 · 목록 밖 모델이면 `thinking` 없음 · `claude-sonnet-50` 은 노트 없음 · 중단 문구 걸러내기 · 누적 노트 · top-level `cache_control`) · `domain/chat/usecase/chat_session_test`(진행 순서 · 안 알린 도구 호출도 `toolStarted` · started 만 오고 ready 가 없으면 입력과 함께 다시 · 도구 병렬 · 결과 호출 순서 · 라운드 경계 줄바꿈 · `phase(sending)` 이 try 안 · `markNoImages` 가 던져도 사진 없이 재전송 · `ChatEvent.text` 의 `toString` 은 길이만) · `presentation/chat/cubit/chat_cubit_test`(단계 · 경과 초 · 글 모으기 · 쓰기 단계는 하나(다시 쓰면 맨 뒤로) · 진행 노트도 `firstVisible`) · `presentation/chat/cubit/chat_progress_test` · `presentation/chat/widget/chat_progress_view_test` · `chat_progress_text_test` · `chat_jump_to_latest_test`(스크린 리더엔 화살표 없이 "새 답" 버튼) · `chat_bubble_view_test`(흐르는 중 커서 · 자리 표시엔 없음) · `presentation/chat/page/chat_tab_test`(진행 줄 자리 · [↓ 새 답] · 마지막 항목만 다시 그리기 · 펼친 요약은 새 답이 붙어도 제 말풍선에 · 글 뒤 도구 동안 커서 없음 · **읽던 자리**: 위로 올려 둔 채 글 · 진행 줄 · 요약으로 바뀌어도 앞 말풍선 y 그대로(±0.5, 프레임마다) · 맨 아래면 따라 내려감 · 다시 내리면 [↓ 새 답] 숨김) |
| 화면 · 셸 | `presentation/chat/page/chat_tab_test`(⋮ 는 잠긴 동안 앱 설정만, 풀리면 물어보기 설정 · 앱 설정 · 위에 얹힌 물어보기 설정에서 키를 넣고 돌아오면 `didPopNext` 로 키를 다시 읽음 · 키 확인 중 로딩 · 키 없으면 설정 버튼 · 실패 말풍선 [설정 열기] · 보이지 않는 탭은 돌아와도 다시 읽지 않고 앱 시작에 키 확인도 안 함, 보이게 되면 함 · 탭 앱바에서 띄운 스낵바도 입력 줄 바로 위 — 키보드가 열려도, 2026-12-17) · `presentation/shell/page/main_shell_page_test`(탭 구성 · 잠금 · 물어보기 [설정 열기]로 연 연결 행 glow · ⋮ 로 열면 glow 없음 · 알람 권한 배너 → 거부된 알림 권한 행 glow) |
| 모델 규칙 · 선택 | `domain/chat/chat_model_rules_test`(채팅용 거르기 · 최신순 · 추천(GPT 는 접미 없는 이름 · `-sol`) · 이미지 · effort(5.x · 4.6 이상 · Opus 4.5, 날짜 붙은 id) · fallbacks(Fable 5.1 · Opus 5 / 5.5 · Sonnet 5.5) · 빠른 출력 표 주입) · `domain/chat/usecase/chat_model_choice_test`(추천을 따라감 · 고른 모델 · 사라진 모델 알림 · 하루 1회 갱신 · 확인 전 24시간 무시 · 빈 목록은 `fetchedAt` 안 찍음(refresh · adopt)) · `data/chat/prefs_chat_model_catalog_test`(벤더별 목록 · `chat.models.vendor` · `noImages` 가 갱신에 안 지워짐) · `data/chat/chat_model_registry_test`(벤더 → 어댑터 · 목록 받기) |
| GPT 어댑터 | `data/chat/openai_chat_model_test`(`store: false` · 추론 항목 왕복 · 도구 호출 · 사진(뒤따르는 user 입력 / 배열) · 오류 `code` 매핑 · 취소 · 잘린 응답 정리 · 목록) · `data/chat/vendor_error_test`(오류 본문에서 `type` · `code` 만 읽기 · 크기 · 시간 상한 · abort — 종류 매핑은 두 어댑터 테스트) |
| Claude 어댑터 추가 | `anthropic_chat_model_test`(목록 페이지 넘기기 · effort · fallbacks · beta 헤더는 받는 모델에만(옛 모델엔 헤더 없음) · 빠른 출력 상수 · 다른 모델 턴을 parts 로 다시 만들기 · 실제 모델 id) |
| 세션 — 모델 | `chat_session_test`(고른 모델 · 빠른 출력 · 사진 못 보는 모델에서 사진 빼기 · 이미지 거절 → 기록 후 한 번 재전송 · 접기는 벤더가 바뀔 때만 · 모델 바뀜 알림) |
| 앱바 대화 설정 · 시트 | `presentation/chat/widget/chat_settings_action_test`(툴팁 · 새 모델 점) · `chat_settings_sheet_test`(모델 행 · 점 · 번개 · 스위치 설명 · 답하는 중 꺼짐) · `model_picker_sheet_test`(NEW · 추천 · 빠른 출력 스위치와 요금 안내) · `presentation/chat/cubit/model_picker_cubit_test` · `chat_tab_test`(앱바엔 설정 버튼 하나 · 제목 아래 모델 이름 · 시트에서 모델 바꾸기 · 내 기록 스위치 켬/끔 · 저장 · 물어보기 설정 열기 · 답하는 중 꺼짐 · 목록 없음 · 사라진 모델 알림) · `chat_cubit_test`(보이지 않게 시작한 뒤 처음 받는 동안 checking → ready / noModels · `modelReplaced` 면 칩 알림을 지워 말풍선만) |
| 벤더 고르기 · 동의 | `presentation/settings/widget/vendor_picker_sheet_test` · `chat_key_dialog_test`(벤더 바꾸기 · 확인 못 하고 바꾸면 `switchedUnverified` · GPT 힌트) · `chat_settings_section_test`(확인 못 한 바꾸기 스낵바) · `presentation/chat/widget/chat_consent_view_test`(벤더별 문구 · 이어가는 대화 한 줄) · `chat_cubit_test`(벤더별 전송 동의) |
| 대화 기록 — 도메인 · 저장소 | `domain/chat/entity/conversation_test`(제목 만들기 30자 · 공백 접기 · 말줄임 · toString 에 글 없음) · `data/chat/database/chat_database_test`(스키마 v1 · TEXT 날짜 · 외래 키 켜짐) · `drift_chat_history_repository_test`(목록 순서 · 턴 수 · appendTurn 롤백 · 턴 지우기 · 삭제 cascade · `deleteOlderThan` · `watchExists`, `deleteAll` · `deleteOlderThan` 로 지워져도 false) |
| 사용량 기록 | `data/chat/database/drift_chat_usage_log_test`(요청마다 한 행 · 임시는 숫자만 · 하루 묶음(로컬 날짜 · 자정 경계 · 벤더 · 모델 · 쓰임 · 빠른 출력) · 기간의 위키 숫자 · 13개월 정리 · `fast_mode`) · `domain/chat/chat_usage_log_test` |
| 보관 기간 · 정리 | `data/chat/prefs_chat_history_settings_test` · `domain/chat/usecase/chat_history_pruner_test`(기간 지난 대화 삭제 · 열린 대화 건너뜀 · 사용량 13개월 · 줄 세우기 · 설정 읽기가 던져도 다음 호출은 돈다) |
| 보안 창 | `data/chat/channel_secure_window_test`(`FLAG_SECURE` 채널 호출 · 채널 없으면 무시) |
| 이어가기 · 접기 | `chat_session_test`(`resume` 글만 문맥 · 최근 20턴 · 멈춘 턴 `stoppedNote` · 사진 0부터 · 벤더/모델이 바뀌면 글로 접기(라운드 사이 빈 줄) · temporary) |
| 저장 · 열기 cubit | `chat_cubit_test`(턴 끝 저장 · 멈춘 턴 저장 · 글 없는 멈춤/실패 저장 안 함 · 열기 · 열리는 동안 보낸 질문 무시 · 임시 대화 저장 0 · 턴 지우기 · 열린 대화가 밖에서 지워지면 새 대화 · 열거나 턴을 지워 다시 읽는 동안에도 `OpenConversation.id` 는 그 대화, 턴이 없으면 비움 · 인용을 읽는 사이 새 대화여도 끝난 답 저장 · 줄 선 저장 뒤 같은 대화를 다시 열면 그 턴까지) · `chat_history_cubit_test`(목록 · 이름 바꾸기 · 삭제 · 모두 지우기 · 목록 스트림 오류면 failed · 실패는 false) |
| 대화 목록 · 임시 배너 | `presentation/chat/page/chat_history_page_test`(이름 바꾸기 취소 · 같은 이름이면 저장소 안 부름 · 실패 스낵바 셋 · 목록 오류 안내) · `presentation/chat/widget/temporary_chat_banner_test`(회사 이름) · `chat_tab_test`(⋮ [대화 목록] · [임시 대화로 시작] 위치 · 잠긴 동안 앱 설정만 · 임시 배너 · 보이는 동안 보안 창 켬/끔 · 임시 대화에서 지난 대화를 열면 끔 · 키 없음 · 동의 전엔 [대화 목록]도 없음 · 시트 · 턴 지우기 · [더보기] 선택 메뉴) |
| 물어보기 설정 — 기록 · 사용량 | `presentation/settings/cubit/chat_history_settings_cubit_test` · `widget/chat_history_settings_section_test`(보관 기간 · 대화 모두 지우기 확인 · 보관 기간 저장 실패 스낵바 · 지운 뒤 수 읽기 실패는 0 · 실패 스낵바 없음) · `cubit/chat_usage_cubit_test` · `page/chat_usage_page_test`([AI 추정 비용 화면](#ai-추정-비용-화면-2026-12-17)) · `open_settings_test`(대화 기록 행은 잠금이 풀려야 보임) |
| 위키 — 도메인 · 저장소 | `domain/chat/entity/wiki_note_test`(링크 파싱 · `stripWikiLinks` 이음 · 상한) · `data/chat/database/chat_database_migration_test`(v1 → v2 `PRAGMA` 열 · 색인 · 한 트랜잭션) · `drift_wiki_repository_test` · `domain/chat/wiki/wiki_index_test`(상한 · 처음 안 맞는 메모에서 멈춤 · 한 줄 개행 접기) · `wiki_context_policy_test` |
| 위키 — 도구 · 세션 | `domain/chat/tool/wiki_tools_test`(ids 배열 · 숫자 문자열 · 없는 id · links · 일기 날짜 · 중복 id) · `chat_session_test`(위키 정책 · 임시 대화는 색인 · `read_wiki` 없음 · 정책 실패 시 위키 없이 · 사용량 숫자) · 두 어댑터의 array 스키마 |
| 위키 정리 | `domain/chat/usecase/wiki_distiller_test`(후보 8개 · 파싱 · 링크 normalize · update → create · 잘못된 키 기록 · `modelUnavailable` 복구 · 벤더 불일치 → noKey · 취소 · `toString` 에 글 없음) |
| 위키 — 화면 | `presentation/chat/wiki/**`(cubit 넷: 목록 · 보기 · 편집 · 정리 / 화면 셋: `wiki_page` · `wiki_note_page` · `wiki_note_edit_page` / 위젯 넷: `wiki_link_text` · 메모 · 일기 고르기 시트 · 후보 시트) · `chat_tab_test`(⋮ [위키] · [위키로 정리] · 말풍선 [위키에 추가]) |
| 위키 — 설정 · 사용량 | `presentation/settings/…`(색인 크기 시트 · 위키 모두 지우기 · 대화 모두 지우기 문구 · 사용량의 위키 절) |
| 첨부 — 규칙 · 모델 | `domain/chat/attachment/attachment_rules_test`(형식 · 크기 경계 · `(첨부: …)` 줄 · ref JSON) · `answer_file_test`(파일 이름 · 슬러그 · 마크다운 모양) · `domain/chat/chat_model_test`(user 첨부 기본 빈 목록) |
| 작업 폴더 | `data/chat/workspace/file_workspace_test`(inbox 이름 · 겹치면 `-2` · out 쓰기 · 최신순 · 이름 정리 · 길이 상한 · `..` / 절대 경로 / 밖을 가리키는 링크 / 링크된 inbox 거부 · 처음 부르는 `absolutePath`) |
| 첨부 — 어댑터 | `anthropic_chat_model_test` · `openai_chat_model_test`(사진 · PDF · 글 블록과 순서 · 첨부 없으면 본문 그대로) |
| 첨부 — 세션 | `domain/chat/usecase/chat_session_attachment_test`(사진 · 문서 · 18MB 세기 · 실패 · 멈춤 되돌림 · 한도 넘으면 `ArgumentError` · 사진 못 보는 모델은 글 줄 · 도구 사진과 12장 공유 · `resume` 첨부 이름 줄 · 시스템 프롬프트 줄 위치 · 접기에서 첨부 유지) |
| 첨부 — 기록 | `data/chat/database/drift_chat_history_repository_test`(첨부 ref 왕복 · 깨진 JSON · 잘못된 항목 건너뜀) · `chat_database_migration_test`(v2 → v3) |
| 첨부 — 읽기 · 입력 | `data/chat/attachment/file_attachment_loader_test`(사진 압축 · 크기 거절 · UTF-8 · BOM · 원본 읽기 · 압축기 오류) · `presentation/chat/cubit/chat_cubit_attachment_test`(한도 · 알림 · inbox 원본 사본 · 임시 대화 사본 없음 · 사본 실패에도 보냄 · 보내지 못한 질문 되돌림 · 실패 · 멈춤 뒤 첨부 되돌림 · 선택기 캐시 정리 · 답 저장과 모델) · `widget/chat_input_test`(칩 · ✕ · 첨부만으로 보내기 · 준비 중 보내기 막힘) · `widget/chat_bubble_view_test`(경로 없는 칩은 표시만 · 지운 파일) · `widget/bubble_actions_sheet_test`([파일로 저장]) |
| 위치 · 알람 · 날씨 조회 | `domain/chat/tool/location_tools_test`(점 없음 · 로컬 시각 · 좌표 없음 · 자정 넘김 `end_date` · 이름 없음 · 캐시 이름 · 새 조회 20곳 · 150곳 자르기 · 31일 · 기록 상태 · 수거 실패 · 자주 간 곳 · 31일 덩어리) · `alarm_tools_test` · `weather_tools_test`(10분 캐시 · 받아 쓰기 · 벽시계 · 캐시 좌표 · `stale` · `weather_unavailable`) · `tool_input_test` · `life_tools_test`(정의 아홉 · 넘기기) · `domain/location/usecase/open_end_test` · `chat_session_test`(기록 규약 줄) · `data/chat/secure_chat_settings_test`(범위 버전 · 다시 동의) · `chat_progress_text_test`(라벨 넷) |
| 작업 폴더 읽기 도구(2단계) | `domain/chat/tool/workspace_tools_test`(목록 최신순 · 100개 · `area` · 글 20,000자 · `next_offset` · 서로게이트 경계 · 사진 · PDF · 오류 코드 · 실제 폴더에서 `..` / 절대 경로 / 밖 링크 / 디렉터리 링크 · inbox · out 밖 · 숨김 이름) · `domain/chat/usecase/chat_session_workspace_tools_test`(기록 켜짐에만 도구 · 꺼짐이면 실행 안 함 · PDF 문서 한도 · 18MB · 글 120,000자 · 실패 · 멈춤 · 접기 되돌림 · `images_unsupported` · 프롬프트 줄) · 두 어댑터 테스트(tool_result 안 document · 결과 뒤 `input_file` · `imagesInToolOutput`) · `presentation/chat/widget/chat_progress_text_test`(작업 폴더 라벨 · 빈 폴더) |
| 작업 폴더 쓰기 도구 · 승인(3단계) | `data/chat/workspace/file_workspace_test`(`writeText` 새로 · 덮어쓰기 · 있음 예외 · 경계 · 임시 파일 안 남음) · `domain/chat/tool/workspace_tools_write_test`(경로 규칙 · 255바이트 · 보이지 않는 글자 · `read_only` · 100,000자 · `exists` · `no_match` · `not_unique` · `changed` · 실제 폴더 경계 · 바뀜 알림) · `domain/chat/usecase/chat_session_write_tools_test`(기록 켜짐에만 · 승인 · 거절 · 멈춤 · 초기화 · 승인과 멈춤 겹침 · 쓰기 둘 + 읽기 순서 · 엉뚱한 callId · 프롬프트 줄) · `presentation/chat/cubit/chat_cubit_approval_test`(pendingApproval · 한 번만 · 실제 세션으로 중단 네 경로) · `presentation/chat/workspace/widget/write_approval_sheet_test` · `format/reveal_invisible_test` · `chat_tab_test`(시트 열고 닫기 · 잠금 · 두 쓰기 · 스낵바) · `chat_progress_text_test`(쓰기 라벨) |
| 답 모양 — 마크다운 · SVG | `domain/chat/answer/answer_segments_test`(닫힌 ```svg · ~~~ · 정보 없음/xml · 닫히지 않음(흐르는 중) · `</svg>` 없음 · 다른 울타리 안 · 크기 상한) · `presentation/chat/widget/answer_markdown_test`(커서 붙이기 · 표 줄 뒤 새 문단 · 작업 폴더 경로만 · `..` 거부) · `chat_bubble_view_test`(답은 마크다운 · 질문은 평문 · `SelectionArea` · SVG 그림 · 작업 폴더 그림 읽기 · 누르면 열기 · 없는 그림 · 웹 그림은 안 불러옴 · [더보기]) · `bubble_actions_sheet_test`([글 복사] 맨 위) · `chat_tab_test`(멈춘 부분 답은 마크다운 문단) |
| 답 모양 — 그림 만들기 | `domain/chat/tool/image_tools_test`(out/ 저장 · 그림 줄 · 사용량 · 변경 알림 · shape · 잘못된 prompt · 생성 · 저장 실패 · alt 정리 · 경로 인코딩) · `data/chat/openai_image_generator_test`(요청 모양 · PNG · 사용량 · 404 면 다음 모델 · 다른 실패는 그대로 · 네트워크 · 오류 코드 매핑) · `chat_session_test`(OpenAI · 스위치 켬에만 도구 · 기록 꺼도 실림 · Anthropic · 도구 없음 · 성공하면 답 글에 그림 줄 + `imageGenerate` 사용량 · 실패면 오류 결과만) · `chat_progress_text_test`(그림 그리는 중 · 만듦 · 못 만듦) |
| 대화 자동 기억 | `domain/chat/memory/chat_memorizer_test`(새 턴 정리 · 자동 표시 · 출처 · 끔 · 키 · 동의 · 잠금 · 예전 대화 제외 · 새 턴만 + 앞 턴 둘 · 새 턴 없으면 안 돎 · 같은 제목은 더하기 · update · 돌던 중 다시 부르면 한 번 더 · 지운 제목 · 실패는 표시 없음 · 못 읽음 3번 · 정리 사이 잠김 · 다시 켜면 지금까지를 정리한 것으로) · `usecase/wiki_distiller_test`(초안 모델 · `autoMemory` 사용량 · `<earlier>` · 지운 주제 · 4개 · cancel 무관 · 키 없음) · `data/chat/database/drift_chat_memory_store_test`(backlog · 표시 · null 제외 · 순서 · 모두 표시 · 찾기 · 이스케이프 · 날짜) · `chat_database_migration_test`(v3 → v4) · `presentation/chat/cubit/chat_cubit_test`(새 대화 · leave · 열기 · 임시 · 저장 전 · 잠김) · `wiki/cubit/wiki_note_cubit_test`(지운 자동 메모 제목) · 설정 cubit · 섹션(스위치) |
| 자동 기억 알림 · 일기 자동 기억 · 내 취향 | `domain/chat/memory/chat_memorizer_test`(결과 알림 · 지금 정리는 스위치 무시 · 고정 메모 안 건드림) · `diary_memorizer_test`(끔 · 잠금 · 하루 한 번 · 연결 · 14일 · 워터마크 · 글자 · 편수 상한 · 지운 제목 · 실패 · 못 읽음 3번 · 다시 켜면 지금부터) · `taste_profiler_test`(주 1회 · 고정 메모 만들기 · 고치기 · 재료 없음 · 실패 하루 뒤 · 끈 사이 · 글자 상한 · 링크 id) · `taste_signals_test`(태그 · 장소 · 알람 끈 시각 · 피드 좋아요 · 소스 실패) · `auto_memory_test` · `usecase/wiki_distiller_test`(memorizeDiary · profileTaste) · `data/diary/drift_diary_repository_changed_since_test` · `data/chat/prefs_memory_schedule_test` · `drift_wiki_repository_test`(고정 먼저 · kind) · `chat_database_migration_test`(v4 → v5) · `backup/area/wiki_backup_area_test`(kind 왕복 · 옛 백업) · `presentation/shell/page/main_shell_page_test`(시작 · 잠금 풀림 실행 · 모은 스낵바 · [보기] · 잠김/답하는 중 미룸) · `wiki/page/wiki_page_test`(지금 정리 · 고정 배지) · `wiki_note_cubit_test`(고정 메모 지우면 스위치 끔) · `chat_tab_test`(⋮ 에 정리 없음 · 대화 열기 요청) · 설정 섹션(스위치 둘) |
| 지난 대화 찾기 · 기억과 기록 분리 | `domain/chat/tool/chat_search_tools_test`(낱말 · 날짜 · 결과 모양 · 글자 한도 · 오류 · 발췌) · `chat_session_test`(기록 꺼도 위키 · read_wiki 실행 · search_chats 켬/끔 · 기록 끈 질문에서 실행 · 임시 대화 제외 · 안내 줄) |
| 답 평가 · 성향 배우기 | `domain/chat/persona/persona_learner_test`(평가 · 새 턴 보냄 · add/reinforce/weaken/revise · 2번 이상 확정 · 60일 감쇠 · 30개 · 지운 항목 · 끔 · 키 · 동의 · 잠금 · 못 읽음 3번 · 배운 평가 표시 · 다시 켜면 지금까지 본 것으로) · `persona_prompt_test`(지시 · 파싱 4개 · `<about_user>` 절 · 강도 2 미만 제외) · `data/chat/database/drift_answer_feedback_repository_test` · `drift_persona_repository_test` · `data/chat/prefs_persona_settings_test` · `chat_database_migration_test`(v4 → v5) · `wiki_backup_area_test`(성향 왕복 · v5 전 백업) · `chat_session_test`(AI가 아는 나: 저장 대화 · 임시 제외 · AI 모드 · 끔 · 기록 끔에도) · `presentation/chat/cubit/chat_cubit_test`(답 평가: 토글 · 싫어요 이유 · 다시 배우기 표시 · 실패 되돌림 · 임시 · 열기 · 새 대화 · leave) · `widget/answer_feedback_test`(바 · 이유 시트) · `persona/page/persona_page_test`(빈 상태 · 분류 · 확인 중 · 지우기 · 되돌리기 · 모두 지우기 · 스위치) |
| 글에서 가져오기 | `domain/chat/persona/import/persona_source_test`(주소 · https 올림 · 로컬 · 사설 IP · 고루 자르기 · 서로게이트) · `persona_import_prompt_test`(단일 · 여러 글 지시 · 태그 흉내 · 12개 · 지시문 · 주소 거름 · 잘린 응답) · `persona_importer_test`(키 · 동의 · 초안 모델 · 사용량 · 지운 글 · existingId · 키 거절 · 실패 · 강도 2 · 유지만 · 빈 자리만) · `persona_learner_test`(serialized) · `data/chat/persona/html_text_test` · `http_persona_source_fetcher_test`(네이버 주소 · RSS → 모바일 본문 · 요약 대체 · 글 주소 우선 · RSS 없음 · naver.me · 일반 페이지 · 404 · 500 · 형식 · EUC-KR · 2MB · 시간 초과) · `prefs_persona_settings_test`(가져오기 확인) · `presentation/chat/persona/cubit/persona_import_cubit_test` · `page/persona_import_page_test`(확인 · 후보 · 기본 체크 · 저장 · 오류 · 키 없음 · 붙여넣기 · 후보 없음) |
| 답 모양 — 말투 | `domain/chat/chat_style_settings_test`(말투 문장 · 직접 입력 정리 · 상한) · `data/chat/prefs_chat_style_settings_test`(기본값 · 잘못된 값 · 저장 · 직접 입력 유지) · `chat_session_test`(말투 줄은 날짜 줄 바로 앞 · 직접 입력 · 기본이면 없음 · 같으면 system 같음 · 답 스타일 마크다운/svg 줄) · `chat_settings_sheet_test`(말투 행 · 고르기 · 직접 입력 저장/취소) · `presentation/settings/widget/chat_style_settings_section_test`('답' 묶음 · 그림 만들기 스위치) |
| 작업 폴더 화면 | `presentation/chat/workspace/cubit/workspace_cubit_test` · `page/workspace_page_test`(구역 순서 · 사용량 줄 · 빈 상태 · 지우기 확인 · [물어보기에 첨부] · [공유] · 보기: 글 · 사진 · 그 밖은 공유) · `chat_tab_test`(⋮ [작업 폴더] · 작업 폴더에서 첨부 · 저장 → [보기]) |

**픽스처**: 벤더 응답은 `test/fixtures/chat/<벤더>/` 에 있고 `chatFixture(path)`(`test/support/chat_fixtures.dart`)로 읽는다. 손으로 만든 것은 SSE 는 첫 줄 주석으로, 나머지는 `handMadeFixtures`(경로 → 확인 번호)로 표시한다. 실제 응답을 녹화하면 키 · 계정 id 를 지우고 표에서 뺀다 — 목록은 [기록](history.md#남은-손-픽스처).

### 지도 · 위치 기록

| 파일 | 대상 | 확인 |
|---|---|---|
| `domain/location/entity/map_period_test.dart` | `MapPeriod` | 하루 경계는 현지 자정 · 월 · 스토리 기간 · 앞뒤 기간 |
| `domain/location/geo/geo_math_test.dart` | 거리 · 격자 키 | 하버사인 · 격자 키 소수 3자리 |
| `presentation/map/widget/spot_pin_test.dart` (3) | `SpotPin` · 장소 핀 묶기 | 개수 배지 · 로그 눈금 진하기 · 같은 장소 기록은 핀 하나 |
| `presentation/map/widget/spot_sheet_test.dart` (2) | `SpotSheet` | 이름 · 개수 · 기간 · 자세한 주소 · 기록 목록 · 이름 바꾸기 |
| `presentation/map/widget/spot_ranking_sheet_test.dart` (3) | `SpotRankingSheet` | 개수 순 · 빈 안내 · 행을 누르면 그 장소를 돌려줌 |
| `domain/location/usecase/track_analyzer_test.dart` | `TrackAnalyzer` | 머문 곳(반경 100m · 10분) · 30분 넘는 빈 구간 끊기 · `stillStart` 뒤 가까운 점은 한 번의 머문 곳 · 뒤 점이 멀면 다음 점 −1ms 에서 닫기 · 자정을 걸친 머문 곳은 하루 경계로 자름 · 촘촘 구간 구분 |
| `domain/location/usecase/frequent_places_test.dart` | `FrequentPlaces` | 격자 묶기 · 방문 횟수 순 · 같으면 머문 시간 · 상위 10 |
| `domain/location/usecase/track_simplifier_test.dart` | `TrackSimplifier` | 한 달 선 단순화 · 끝점 유지 |
| `domain/location/usecase/stay_namer_test.dart` | `StayNamer` | 격자 캐시 먼저 · 없으면 `PlaceNamer` · 오프라인이면 이름 없음(저장 안 함) |
| `domain/location/usecase/location_sync_test.dart` | `LocationSync` | 비워질 때까지 수거 · 마지막 id 로 ack · ack 실패 뒤 다시 돌려도 중복 없음 · 보관 기간으로 정리 · 동시 실행은 한 번 |
| `data/location/drift_location_repository_test.dart` | `DriftLocationRepository` | `insertAll` 중복 무시 · 기간 읽기 · 장소 이름 캐시 · 정리 · `hasAnyPoint` · 모두 지우기 |
| `domain/location/usecase/location_eraser_test.dart` | `LocationEraser`(실제 drift) | 현지 하루 경계 · 여러 날 · 수거 전 점 · 수거 도중 지우기 · 오늘(늦게 온 점 버림, 뒤 점은 쌓임) · 미래 · 네이티브 마지막 점 · 수거 실패면 안 지움 · 자정 걸친 머문 곳(정지 감지 켬/끔) · 앞뒤 점이 지운 날을 되살리지 않음 · 이어서 다른 날 지우기 |
| `domain/location/usecase/timeline_builder_test.dart` | `buildTimeline` · `buildStops` | 이동의 시각 · 거리 · 시간 · 머문 곳 없는 날 · 앞뒤 이동 · 끊김(30분 · 1km) · 정지 감지 풀림 · 주기 바꿈 · 점 없는 머문 곳 · 지운 기간 · 출발/도착/지금 · 다시 들른 곳 합치기 |
| `data/location/database/location_database_migration_test.dart` | 스키마 1 → 2 | 점은 남고 `erased_ranges` 가 생긴다 |
| `data/location/prefs_location_preferences_test.dart` | 보관 기간 설정 | 기본 지우지 않음 · 깨진 값 |
| `data/location/prefs_map_style_preferences_test.dart` | 지도 종류 설정 | 기본은 단순 · 다시 읽기 · 깨진 값 · 없앤 `plain` 은 기본값 |
| `domain/location/entity/record_interval_test.dart` | `RecordInterval` · `recordIntervalOf` | 평소 = normal · 고정 주기 = dense · 프리셋 5 · 10 · 30 · 60초 · 범위 5~600초(네이티브와 같음) · 30초 이하만 자세히 · 예전 설정 이전(normal → 평소, dense 주기 없음 → 5초) · 상태의 초를 프리셋에 맞추지 않고 그대로(범위 밖은 끝값) |
| `domain/location/entity/track_segment_test.dart` | `isDetailedSegment` | 평소는 얇게 · 5/10/30초 간격 굵게 · 1분 얇게 · 간격 중앙값(긴 틈 하나에 흔들리지 않음) · 점 둘 이하는 모드만 |
| `data/location/channel_location_recorder_test.dart` | `ChannelLocationRecorder` | 채널 호출 모양 · 상태 매핑(off / running / blocked) · `setInterval` → `setMode {mode, intervalSec?}` · `status.intervalSec`(없으면 5초) · 시각 UTC · 모르는 값 폴백 · 배터리 화면 · `clearInbox` |
| `presentation/map/cubit/map_record_cubit_test.dart` | `MapRecordCubit` | 켜기 순서(권한) · 거부 / 설정 필요 · 항상 허용 회수 → blocked · 실제 권한 읽기 · 촘촘 · 보관 기간 · 모두 지우기(inbox 를 먼저 비움 · 비우기 실패면 저장소 그대로) · 처음 안내 판정(`hasPoints`) |
| `presentation/map/cubit/map_view_cubit_test.dart` | `MapViewCubit` | 하루 · 한 달 · 스토리 · 일기 핀(`locatedEntriesBetween`, 기간 경계) · 이름 붙이기(오늘은 묻고, 한 달 · 스토리는 캐시만 · 같은 격자 한 번) · 긴 스토리(이틀 넘음 · 진행 중은 지금까지) 단순화 · 짧은 스토리 그대로 · 실패 variant · **처음 show 도 수거 뒤 읽기(로딩 유지)** · sync 실패해도 저장분 · 느린 sync 중 새 기간 우선 |
| `presentation/map/cubit/map_style_cubit_test.dart` | `MapStyleCubit` | 처음 값은 저장값 · 고르면 바로 반영하고 저장 · 같은 모양이면 저장 안 함 |
| `presentation/map/widget/track_map_test.dart` | `TrackMap` | 같은 이동선이면 선 좌표 재사용 · 바뀌면 다시 만듦 · 같은 기간에 새 점이 화면 밖이면 카메라를 다시 맞춤 · 화면 안이면 그대로 · 손으로 옮긴 뒤엔 따라가지 않음 · 위성은 밝은 · 어두운 테마 모두 더 밝고 진한 선 + 테두리 · 출처 표기 없음: 다섯 종류 모두 "©" · "flutter_map" · 타일 출처 이름이 없음 |
| `presentation/map/widget/route_lines_test.dart` · `route_palette_test.dart` | 동선 선 · 색 | 처음 → 끝 색 칸 · 오간 길 · 자세히 굵게 · 강조/흐림 · 2만 점 비용 · 다섯 모양의 바탕 · 테두리 대비 3:1 |
| `presentation/map/widget/route_arrows_test.dart` | 진행 화살표 | 간격 · 방향 · 짧은 길 · 잔떨림 · 줌 · 화면 밖 · 겹친 길 · 2만 점 비용 |
| `presentation/map/widget/stop_marker_test.dart` | 번호 마커 글자 | 출발 · 도착 · 지금 · 합치기 · 많을 때 |
| `presentation/map/widget/timeline_sheet_test.dart` | `TimelineSheet` | 머문 곳 · 이동 · 기록 없음 행 · 모르는 끝 · 지금 · 강조/해제 · 시트 내리기 · 날짜 |
| `presentation/map/widget/map_menu_test.dart` | `MapMenu` | 확인 뒤 그날만 지우고 다시 읽기 · 취소 · 기록 없는 날/한 달/잠금엔 없음 |
| `presentation/map/widget/entry_pin_test.dart` | `EntryPinLayer` · `EntryPinPreview` | 핀은 사진 없이 점 · 숫자 · 누르면 64px 정사각 미리보기(묶음이면 기록마다 칸, 사진 · 글) · 칸을 누르면 그 기록 열기 · 같은 핀 · 지도 빈 곳이면 닫힘 · 다른 핀이면 바꿈 |
| `presentation/map/widget/period_pill_test.dart` | `PeriodPill` · `showMapPeriodSheet` | 360dp × 글자 1.3배 × ko/en/ja 에서 하루 · 한 달 · 긴 스토리 알약이 오른쪽 버튼 열 앞에서 멈추고 넘치지 않음 · 시트 세 행 · 지금 종류 표시 · 고른 종류 반환 |
| `presentation/map/widget/story_picker_sheet_test.dart` | `StoryPickerSheet` | 행마다 표지 사진 · 기록 수 · 누르면 그 스토리 |
| `presentation/map/widget/record_interval_sheet_test.dart` | 기록 주기 시트 · 직접 정하기 | 아무 초나 이름("45초마다" · "2분마다" · "2분 30초마다") · 프리셋에 없는 지금 주기는 따로 고른 행 · 프리셋이면 행을 더하지 않음 · 직접 정하기: 범위 밖(4 · 601)은 칸 아래 오류 + 저장 막음 · 맞는 값은 이름 미리 보기 · 저장하면 `setInterval(fixed)` 후 시트까지 닫힘 · 숫자만 · 지금 고정 주기를 채워 둠 · 취소면 시트에 남음 · 같은 값이면 안 보냄 |
| `presentation/map/page/map_tab_test.dart` | `MapTab` | 잠기면 PIN · 열면 읽기 · 처음 안내 · 켜기 실패 오류 스낵바 · 기록이 켜지면 다시 읽기(첫 load 는 제외) · 기간 알약 → 기간 시트(지난 날에서 오늘로 · 닫으면 그대로) · 지도가 탭을 채우고 알약 · 오른쪽 열이 겹치지 않음 · 스토리 고르기 · ‹ › · 기록 표시(기록 중엔 지도 종류 버튼 아래 원형 버튼 — 평소/자세히 아이콘이 다름 · 스위치는 숨김 → 누르면 기록 주기 시트: 제목 · 설명 · 평소 + 네 프리셋 · 직접 정하기 · 지금 주기 체크 · 고르면 `setInterval` 후 닫힘 · 같은 값은 안 보냄 · busy 면 비활성 · 다시 잠기면 닫힘 · 고정 주기면 경로 아이콘 + "N초마다" 툴팁 · 꺼짐/권한 필요 칩 + 툴팁) · 전체화면(버튼 → 시트 · 기간 머리 · 기록 표시 · 지도 종류 숨김 + 몰입 모드 → 나가기 버튼으로 복귀 + `edgeToEdge` · 뒤로가기로 복귀하며 카메라 유지) · 핀 → 미리보기 → 뷰어 · 묶음 미리보기에서 고른 기록부터 뷰어 · 가까운 핀 묶기 · 빈 · 실패 [다시 시도] · 다시 잠기면 시트 닫기 · 지도 종류: 기본값 단순은 OSM + 필터 · 시트에 다섯 종류 · 버튼 → 기본으로 바꾸고 저장(필터 없음) · 저장된 종류로 열림 · 설정에서 어둡게로 바꾸면 같은 타일에 다른 필터 · 지형은 OpenTopoMap(줌 17 · 출처 글자 없음) · 위성은 Esri World Imagery(z/y/x · 줌 18 · 출처 글자 없음) · 어느 종류도 키 · CARTO 주소 없음 |
| `presentation/settings/page/map_settings_page_test.dart` | `MapSettingsPage` | 켜기 · 끄기 · 기록 주기 행(지금 값 · 시트에서 고르면 `setInterval` · 꺼져 있으면 비활성) · 권한 행 · 배터리 · 보관 기간 · 모두 지우기(inbox → 저장소 순) · 지도 종류 행(지금 종류 · 고르면 저장 · 닫으면 그대로) · 권한 거부: 안내 · [설정 열기] · 다시 켜면 다시 묻기 · 항상 허용을 못 받으면 켜지 않음 · 묻기 전 이유 설명(취소면 묻지 않음 · 계속이면 묻기 · 이미 항상 허용이면 생략) |
| `presentation/settings/open_settings_test.dart` | 앱 설정 › 지도 설정 | 잠금 화면을 거쳐 지도 설정이 열린다(지도 기록 cubit 을 다시 건다) |
| `data/diary/drift_diary_repository_range_search_test.dart` | `locatedEntriesBetween` | 좌표 있는 기록만 · 양 끝 포함 오래된 순 · 휴지통 제외 · limit 은 좌표 있는 기록에 · 기본 1000 |
| `presentation/shell/page/tools_tab_test.dart` · `main_shell_page_test.dart` | 도구 셋째 탭 · 셸 | 탭 3개 · 지도 ⋮ · 잠긴 ⋮ · 다시 잠길 때 팝업 닫기 · 재개 시 새로 읽기 · 뷰어 › 지도 요청으로 탭 이동 · 셸 위에 얹힌 화면에서 온 요청이면 걷어 내고 지도 |
| `presentation/diary/viewer/story_viewer_page_test.dart` | 스토리 뷰어 ⋮ | 스토리 기간이 있으면 "지도로 보기" |
| `android/app/.../LocationRecordRulesTest.kt` | `LocationRecordRules`(JUnit, 38건) | 알림 주기 이름(초 · 분 · 분 + 초) · 평소 · 촘촘 요청 값(우선순위 · 간격 · 최소 이동 · 최대 지연) · 고정 주기 → 요청 간격(10 · 30 · 60초) · 평소는 주기 무시 · 주기 5~600초 자르기 · 기본 5초 · 모르는 모드는 평소 · 부팅 재시작 판단(`shouldRestartOnBoot`) · 상태 계산(off / running / blocked) · 정지 전환(진입 → 멈춤, 이탈 → 재개 + 한 점, 같은 단계 반복은 무시, 촘촘 · 정지 감지 없음이면 늘 MOVING) · 되살리기 판단(`shouldRevive`) · 새 인스턴스는 MOVING(같은 인스턴스는 저장 단계 유지) · 5분 안의 lastLocation 대체만 허용 · 정지 중 감시 요청(passive · 15분) · 감시 위치가 100m 넘으면 재개 · 6시간 넘은 정지(미래 · 모르는 시각 포함) · 요청 실패 재시도(60초, 같은 세대 · 살아 있을 때만) |

서비스 자체(`LocationRecordService` · inbox · 전환 리시버 · 부트 리시버 · 채널)는 규칙만 JUnit 이고 나머지는 아래 기기 시나리오 몫이다.

### 날씨

| 파일 | 대상 | 확인 |
|---|---|---|
| `domain/weather/entity/weather_condition_test.dart` | WMO 날씨 코드 | 코드 → 상태 · 밤 변형 |
| `domain/weather/rain_summary_test.dart` | 비 요약 | 지금 비 · 곧 비 · 소식 없음 · 눈 · 창 경계 |
| `data/weather/open_meteo_weather_repository_test.dart` | 저장소 | 요청 · 응답 파싱 · 오류 변환 |
| `data/weather/weather_location_source_test.dart` | 날씨용 위치 | 권한 · 서비스 꺼짐 · 장소 이름 |
| `data/weather/prefs_weather_cache_test.dart` | 캐시 | 마지막 성공 한 벌 저장 · 읽기 |
| `presentation/weather/cubit/weather_cubit_test.dart` | `WeatherCubit` | 캐시 먼저 · 실패 시 마지막 성공 · 24시간 · 10분 규칙 |
| `presentation/weather/format/weather_format_test.dart` | 표시 형식 | 기온 · 시각 · 갱신 문구 |
| `presentation/weather/page/weather_page_test.dart` | `WeatherPage` | loaded · empty · 배너 · 당겨서 새로고침 · `active` 로 shown |
| `presentation/shell/page/tools_tab_test.dart` · `main_shell_page_test.dart` | 도구 탭 · 셸 | 상단 탭 [알람 · 걷기 · 날씨] — 지도는 기록 탭 · 날씨 ⋮ 는 앱 설정만 · 날씨를 보던 중 복귀하면 `resumed` · 다른 탭이면 부르지 않음 |
| `presentation/shell/page/log_tab_test.dart` | 기록 탭 `LogTab` | 제목 기록 · 상단 탭 [일기 · 지도] · 일기면 🔍 · ⋮(모든 스토리 · 휴지통 · 일기 설정 · 앱 설정), 잠기면 🔍 없이 앱 설정만 · 지도면 ⋮ 지도 설정 · 앱 설정(잠기면 앱 설정만) · 보이는 상단 탭만 `active` · 하단 탭이 기록이 아니면 둘 다 아님 · 셸이 지도로 바꾸면 넘어감 · 밀어도 넘어가지 않음 |

### 일정

| 파일 | 대상 | 확인 |
|---|---|---|
| `domain/schedule/entity/*` | 벽시계 · 반복 규칙 글 · 일정 · 분류 | 왕복 · 부분집합 밖은 null · DST 로 없는 시각 · 알림 값 정규화(5개 · 365일) |
| `domain/schedule/usecase/occurrences_test` | 펼치기 | 자정 걸침 · 종일 포함 끝 · 매일/매주/매월/매년 · WKST · 없는 날 · `COUNT` · `UNTIL` · 예외 · **하루씩 세는 계산과 대조** |
| `domain/schedule/usecase/series_edit_test` | 이 일정만 · 이후 · 모두 | 설계 §5.3 표 · 날짜 옮김 · 지운 날 · 따로 고친 회차 · 되돌리기 · **무작위 시드로 성질 검사** |
| `domain/schedule/usecase/reminder_plan_test` | 알림 계획 | `future` · `due` · 30일 · 100개 · 큰 값 · 자정 넘어 닫힘 · 반복 |
| `domain/schedule/usecase/schedule_search_test` · `schedule_use_case_test` · `new_event_start_test` | 검색 · 유스케이스 · 새 일정 시각 | 옛 구현과 무작위 대조 · sync 줄 세우기 · 휴지통 확인 · 범위를 못 쓰게 됨 |
| `data/schedule/*` · `data/backup/area/schedule_backup_area_test` · `core/di/schedule_di_test` | 저장소 · 연결 · 채널 · 백업 · DI | 벽시계 글 저장 · 두 연결 경합 · 30일 정리 · 깨진 행 건너뛰기 · Entry 계약 · 10초 한도 · 화면 없이 조립 |
| `presentation/schedule/**` · `presentation/theme/schedule_colors_test` | cubit · 화면 · 위젯 · 표기 · 색 | 네 보기 · 작성 · 범위 고르기 · 되돌리기 · 첫 사용 안내 · 숨긴 분류 · 360dp 1.3배 ko/en/ja · 다크 · 대비 |
| `presentation/shell/**` · `core/background/background_task_test` | 셸 · 백그라운드 | 걷기 이동 · 축하 · 알림으로 열기(편집 보존 · 울림 중 대기) · 알람 먼저 · 남은 시간 |
| `android/app/src/test/…/EventReminderRulesTest.kt` | 네이티브 알림 규칙 | 설계 §7 표의 모든 칸 · 동/서 시간대 · 재부팅 · 스누즈 · 띄우기 실패 · 틀린 항목 |
| `domain/chat/tool/event_form_tools_test` | 채팅으로 일정 넣기 — `fill_event_form` 입력 | 시각 · 종일 · 시작 없으면 종일 · 여러 날 · 자정 넘김 · 끝 없으면 1시간 · 기본 알림(시각 · 종일 · 없음) · 종일 알림 하루 단위 · 분류 이름 맞추기(숨긴 분류 포함 · 모르면 기본 · 읽기 실패) · 글자 자르기 · 오류 코드(`invalid_title` · `invalid_date` · `invalid_time` · `invalid_range` · `invalid_reminder`) · 분류 목록을 결과에 싣지 않음 · `toString` 에 내용 없음 |
| `chat_session_test`(일정 작성 채우기) · `presentation/chat/cubit/chat_cubit_event_form_test` | 채팅으로 일정 넣기 — 세션 · cubit | 늘 맨 끝에 싣고 안내 줄 · 기록 참고 꺼도 · 임시 대화에도 · `eventForm` 이 `toolFinished` 앞 · 오류면 없음 / 말풍선 `eventForms` · 답이 끝나면 첫 폼을 한 번 요청 · 멈춤 · 실패 · 새 대화엔 요청 없음 · 저장함 표시 |
| `presentation/chat/widget/event_form_chip_test` · `chat_tab_test`(일정 작성 채우기) | 채팅으로 일정 넣기 — 칩 · 자동 열기 | 칩 라벨(제목 · 날짜 시각 · 종일) · 누르면 채운 값으로 작성 화면 · 열기만으로는 쓰지 않음 · 저장 → 일정 · 성공 스낵바 · 숨긴 분류면 스낵바 덮지 않음 · 저장함 칩은 눌리지 않음 / 답 끝에 한 번 자동으로 열림 · 닫은 뒤 칩으로 다시 · 가린 탭은 보일 때 · 잠기면 풀린 뒤 |

### 백업 · 복원

| 파일 | 대상 | 확인 |
|---|---|---|
| `domain/backup/backup_manifest_test.dart` | manifest | 버전 · 영역 목록 · 만든 시각 UTC · 깨진 값 |
| `data/backup/crypto/backup_cipher_test.dart` | `BackupCipher` | `LLBK` 헤더 · 틀린 비밀번호 · 덩어리 순서 바꾸기 · 잘라내기 · 반복 횟수 제한 · 덩어리마다 진행 비율 · 빈 파일 |
| `data/backup/archive/backup_archive_test.dart` | `BackupArchive` | zip 묶기 · 풀기 · 해시 · 파일별 진행 비율 |
| `data/backup/area/diary_backup_area_test.dart` | 일기 영역 | DB · 미디어 내보내기 · 바꿔 넣기 · 기본 스토리(DB 시계) · 영역 밖 경로 차단 · 일기 설정(문체 · 사진 · 해시태그 자동 달기) 왕복 · 자동 스토리 표시 왕복 · `auto_created` 없는 스키마 1 백업은 자동 아님으로 |
| `data/backup/area/chat_backup_area_test.dart` | 대화 영역 | 대화 · 턴 · 사용량 · 작업 폴더 · 위키 출처 연결 · 동의 제외 |
| `data/backup/area/wiki_backup_area_test.dart` | 위키 영역 | 노트 · 색인 크기 |
| `data/backup/area/alarm_backup_area_test.dart` | 알람 영역 | 목록 · 내 파일 알람음 경로 다시 맞추기 · 파일 없으면 기본음 · 울림 보관 |
| `data/backup/area/settings_backup_area_test.dart` | 앱 설정 영역 | 허용 목록만(키 · 잠금 · 동의 · 캐시 · 벤더 · 모델 · 빠른 모드 제외) |
| `data/backup/area/location_backup_area_test.dart` | 위치 영역 | 점 · 머문 곳 · 서비스는 켜지 않음 · 실제로 꺼져 있을 때만 안내 |
| `data/backup/area/prefs_snapshot_test.dart` | prefs 스냅샷 | `{type,value}` 모양 · 읽기 · 바꿔 넣기 |
| `data/backup/area/dir_swap_test.dart` | 폴더 바꿔 넣기 | `.lifelog-folder` 표식 · 빈 폴더 · 이미 쓰인 폴더는 건너뜀 |
| `data/backup/default_backup_service_test.dart` | `DefaultBackupService` | 내보내기 · 검사 · 영역별 복원 · 되돌리기 한 번 · 실패 영역 되돌림 · 되돌리기 멱등 · 삭제 도중 종료(`.trash-*`) · 시작 복구 · 복원 후 처리 · 여유 공간 · 암호는 호출 isolate · 진행 비율 |
| `data/backup/channel_backup_files_test.dart` | `ChannelBackupFiles` | 저장 · 열기 · 재시작 · 여유 공간 채널 호출 모양 · 오류 매핑 |
| `data/backup/prefs_backup_preferences_test.dart` | 마지막 백업 시각 | 기본 없음 · 저장 · 깨진 값 |
| `presentation/backup/cubit/backup_cubit_test.dart` | `BackupCubit` | 내보내기 · 열기 · 복원 · 되돌리기 · 진행 퍼센트(바뀔 때만) · 마지막 백업은 성공 때만 · 오류 상태 |
| `presentation/backup/page/backup_page_test.dart` | `BackupPage` | 행 · 진행 오버레이 · 안내 · 되돌리기 행 · 잠금 · 고르는 동안 다시 잠기지 않음 |
| `presentation/backup/widget/export_sheet_test.dart` | 내보내기 시트 | 영역 선택 · 위치 기본 끔 · 잠그기 기본 켬 · 비밀번호 8자 · 확인란 · 선택 없으면 저장 꺼짐 |
| `presentation/backup/widget/restore_areas_sheet_test.dart` | 복원 영역 시트 | 영역 개수 단위 · 선택 · 비밀번호 재시도 |
| `presentation/backup/widget/backup_area_labels_test.dart` | 영역 라벨 | 이름 · 설명 문구 |
| `presentation/backup/backup_fakes.dart` · `backup_test_app.dart` | 지원 파일 | 가짜 서비스 · 파일 채널 · 테스트 앱 |
| `android/app/.../BackupFileRulesTest.kt` | `BackupFileRules`(JUnit) | 영역 밖 · 경로 규칙 · 파일 채널 규칙 |

### 사진 번역 (2026-12-18)

[기록](history.md#2026-12-18--사진-번역) · [설계](../../../docs/superpowers/specs/2026-12-17-walk-photo-translate-design.md). 모델은 가짜(`ScriptedTranslateModel`), 사진 저장소는 가짜(`FakeTranslatePhotoStore`) — 실제 호출 · 사진 처리는 기기 시나리오.

| 파일 | 확인 |
|---|---|
| `domain/translate/translation_parser_test.dart` | 끝 판정 표 16경우(정상 · 펜스 · 머리말 · 끊김 · 상한 · 거절 · same · none · 깨진 줄 · 한 줄 여러 객체 · CRLF · 섹션만) · 조각 크기 무관 · 필드 · 길이 자르기 |
| `domain/translate/translate_prompt_test.dart` | 지시문이 `tool/translate_spike/system_prompt.md` 와 같음 · 한국어면 한글 발음 · 끄면 read 뺌 |
| `domain/translate/translate_rect_test.dart` | 뒤집힌 변 · 최소 크기 · encode/decode |
| `domain/translate/translator_test.dart` | 키 · 자체 동의 · 요청 모양(초안 모델 · 생각 끔 · 이미지 첨부 · 사용량 translate) · 데이터 절약 · 정확하게 · partial · failed · none · 첫 조각 시간 초과 · 취소 · 다시 · 받는 중 다시 · 사진 실패 · 끊긴 건 정리 |
| `domain/translate/translation_digest_test.dart` · `translation_search_test.dart` | 이어서 묻기 글 · 검색 범위 · 맞은 줄 · 언어 조합 세기 · 코드 변형 모으기 |
| `data/translate/drift_translation_repository_test.dart` | 만들기 · 메타 · 줄 · 끝 · watchAll 순서 · restart · 지우기 · 되돌리기 · 대화 잇기 |
| `data/backup/area/translate_backup_area_test.dart` | 다른 기기 폴더로 복원(사진 경로 고침) · 바꿔 넣기 · 동의 제외 · 무결성 |
| `data/shortcut/channel_app_shortcuts_test.dart` | `take` · 모르는 이름 · 오류 · 채널 없음 |
| `presentation/translate/page/translate_page_test.dart` | 키 없음 안내 · ＋ 시트(언어 · 찍기 · 앨범 · GPT 미검증 줄) · 기록 순서 · 언어 조합 칩으로 거르기 · 찾기(맞은 줄 · 조합 안에서) · 키 없어도 기록 보기 · 길게 눌러 지우기 · 되돌리기 · 사진 지우기 |
| `presentation/translate/page/translate_crop_page_test.dart` | 모서리 끌기 → 0~1 영역 |
| `presentation/translate/page/translation_result_page_test.dart` | 섹션 · 항목 · 글 · 고르기 · 수량 · 보여주기 · 복사 · 부분/받는 중/글자 없음 · 이어서 묻기 · 대화 열기 |
| `presentation/chat/chat_open_requests_test.dart` · `chat/page/chat_tab_test.dart`(ChatSeed) | 시드 남기기 · 탭 전환 · 첨부 · 사진 칩 한 번 · 첫 답에 대화 id · 다른 대화 열면 버림 |
| `presentation/shell/page/tools_tab_test.dart` · `main_shell_page_test.dart` | 상단 탭 넷 · 🔍 · ⋮ · 360dp 1.3배 ko/en/ja(하한 0.65) · 시드 · 바로가기로 번역 탭 |
| `android/app/.../ShortcutRulesTest.kt` | 바로가기 인텐트 → 이름 · 최근 앱 인텐트 제외(JUnit) |

### 스낵바 자리 · 폼 저장 버튼 (2026-12-17)

[기록](history.md#2026-12-17--스낵바-자리--폼-저장-버튼). 겹침은 카드(`AppSnackBarCard` 안 `Material`)와 FAB · 하단 탭 · 입력 줄의 사각형으로 본다.

| 파일 | 확인 |
|---|---|
| `packages/design_system/test/widget/app_snack_bar_test.dart` | FAB 이 있으면 스낵바는 하단 탭 바로 위, FAB 이 그 위로 비켰다가 닫히면 제자리 · 시스템 내비 여백 위 · `AppSnackBarArea`: 영역 안 · 같은 라우트 바깥 context · 그 위 시트에서 닫으며 띄운 것은 입력 줄 위, 가려진 탭(IndexedStack)의 영역 · 닫히는 다른 라우트의 영역으로는 보내지 않음 · 유형 색 · X · 동작 · persist 기존 검사 |
| `presentation/alarm/page/alarm_edit_page_test.dart` | 360×640 에서 앱바 저장이 스크롤 없이 보이고 폼 아래 버튼 없음 · ⋮ 에 복제 · 삭제 · 저장 중 진행 막대 · 저장할 수 없으면 꺼짐 + 까닭 |
| `presentation/alarm/page/alarm_list_page_test.dart` | 360×640 에서 ＋ 로 만든 알람 저장 → 스낵바는 ＋ 가 있던 맨 아래, ＋ 는 위로 · 행 편집 저장도 겹치지 않음 |
| `presentation/shell/page/main_shell_page_test.dart` | 도구 › 알람 앱바 context 로 띄운 스낵바가 하단 탭 바로 위 · 셸의 ＋ 가 비킴 · 기록 › 일기 ＋ |
| `presentation/chat/page/chat_tab_test.dart` | 탭 앱바 context 로 띄운 스낵바가 입력 줄 바로 위(키보드 열림 · 닫힘) |
| `presentation/schedule/widget/todo_view_test.dart` | AI 정리 실패 안내가 입력창 바로 위 |
| `presentation/diary/page/entry_editor_page_test.dart` | 초안 실패 스낵바가 도구줄 바로 위 · "올렸어요"는 닫힌 뒤 아래 화면에 남음 |

## 테스트가 없는 것

사진 번역: 실제 Messages API 호출 · 사진 들여오기(`flutter_image_compress`) · `dart:ui` 자르기 · 시스템 카메라 · 안드로이드 바로가기는
[사진 번역 기기 시나리오](#사진-번역-기기-시나리오--대기)로 본다.

물어보기: 실제 Messages API 호출(네트워크 · 키 · 서버 fallback) · 실제 사진을 모델에 보내기 · `RingLog` 네이티브가 채우는 실제 기록은
테스트하지 않고 아래 [물어보기 기기 시나리오](#물어보기-기기-시나리오--대기)로 본다.

걷기: 당겨서 새로고침 · 이전 기간 넘기기(페이지 수준) · 업데이트 필요 화면 · 기간 읽기 실패 ·
월간 차트의 기간 전환. 코드 검토로는 맞지만 테스트는 없다.

알람: `PackageAlarmScheduler` 의 실제 패키지 호출(`set` · `stop` · `getAlarms` · `checkAlarm`) ·
`MainActivity` 채널 · `AlarmSoundsChannel`(목록 · 미리 듣기 · 복사와 `MediaPlayer` 검증 — 파일 바꾸기 규칙만 JUnit) · `TimeZoneChangedReceiver` ·
`DailyAlarmSyncWorker` · `BackgroundDispatcher`(Kotlin, 대기 규칙만 JUnit) · 포크 `AlarmService` 의 무음 판단 적용(규칙만 JUnit) · 헤드리스 진입점 `alarmResyncMain` 은 단위
테스트하지 않고 아래 에뮬레이터 시나리오로 확인했다. 편집 화면 시각 휠 테스트는 드래그 대신
`onDateTimeChanged` 를 직접 불러 연결만 본다. 볼륨 패널을 끄는 `showSystemUI: false` 는 설정값만
`package_alarm_scheduler_test` 에서 고정하고, 실제로 패널이 뜨지 않는지는 A11 로 본다.
미리 알림 네이티브(`ReminderChannel` · `ReminderAlarms` · `ReminderStore` · 수신기 셋)와 헤드리스 진입점
`alarmReminderActionMain` 도 규칙(`ReminderRules`)만 JUnit 이고 나머지는 에뮬레이터 시나리오(스파이크 R1~R8) 몫이다.
웨이브 4 네이티브도 규칙만 JUnit 이다: 포크 `AlarmService` 의 울림 기록 호출 지점(울림 · 끔 · 자동 멈춤 · 스누즈 — 형식은
`RingLogTest`) · `RingLogChannel` · `WidgetChannel` · `NextAlarmWidgetProvider`(그리기 · 날짜 변경 수신 · 다시 그리기 알람이
`setWindow` 10분 창으로 걸리는지 — `AlarmManager` 호출이라 JUnit 으로 지킬 수 없다) · 위젯 미리보기 레이아웃 · 위젯을
눌러 연 뒤 재개 시 `takeLaunch` 로 도구 › 알람 열기는 에뮬레이터 시나리오로 본다. 앱이 꺼진 채 알림에서 누른 스누즈는 다음
sync 까지 위젯에 없다(알고 둔 한계, 웨이브 4 스펙 C5).

시각 강화(2026-10-03): `walk_theme` 다크 변형 · `WalkMotion.off` 의 거짓 경로, `WalkSkeleton` · `GoalCelebration` 의 애니메이션 켜진 경로와 햅틱 호출, 링 아래 줄 위젯 단독(`today_goal_footer`), 울림 파동의 런타임 `disableAnimations` 전환은 직접 테스트가 없다. 목표 달성 · 축하는 2026-10-21 에뮬레이터(시드한 걸음)에서 봤고, 햅틱 체감 · 울림 파동은 실제 폰 몫이다.

걷기 네이티브(2026-10-21): `MainActivity` 의 "설정 열기" 채널 호출(시도 순서는 `HealthSettingsRules` JUnit) · `HealthPrivacyActivity` 대화상자(매니페스트 연결은 convention 테스트) 는 에뮬레이터 ② · ⑦ 로 본다.

일기(2026-10-13): 실제 플러그인 호출 — `flutter_image_compress` · `video_compress`(처리기는 플랫폼 인스턴스를 가짜로) · `geolocator`
(`location` 패키지) · `geocoding` · `local_auth`(채널 결과 매핑만) · `image_picker` · `video_player`(`videoSurface`, 테스트는 가짜 영상 면) —
는 단위 테스트하지 않고 아래 [일기 기기 시나리오](#일기-기기-시나리오--대기)로 본다. drift 의 파일 DB · 실제 앱 문서 폴더도 기기 몫이다.
상태 · 매퍼 · 표 정의처럼 테스트 파일이 따로 없는 `lib/` 파일은 쓰는 쪽(저장소 · cubit · 페이지) 테스트가 덮는다.

## 걷기 기기 시나리오

2026-10-21 에뮬레이터 AVD Medium_Phone_2(API 37, `emulator-5556`). 걸음은 같은 AVD 에 설치한 일회용 시드 앱
(`health` 13.3.2 로 오늘부터 40일 거슬러 STEPS 기록을 쓰고, 버튼마다 오늘 이른 시간대에 1,500보를 더 쓴다 —
저장소 밖 스크래치)으로 넣었다. 같은 시간대에 다시 쓰면 Health Connect 집계가 겹침을 걸러 값이 늘지 않는다.

| # | 시나리오 | 기대 | 결과 |
|---|---|---|---|
| ⓪ | 걸음이 Health Connect 에 있는가 | 헬스 앱 숫자와 같음 | **실제 폰 대기**. 거리 · 칼로리는 폰에서 오지 않아 읽지 않기로 했다(사용자 확인, [기록](history.md#2026-10-21--걷기-기기-qa)) — 칼로리 타입 결정은 필요 없어졌다 |
| ① | 첫 실행 → 권한 허용 | 오늘 걸음이 헬스 앱과 같은 숫자, 권한 창은 한 번만 | **실제 폰 대기**. 에뮬레이터에서는 권한 창에 걸음 한 항목만 뜨는 것을 봤다 |
| ② | 권한 거부 | 안내 + 권한 허용 + 설정 열기 → 풀림 | **수정 후 통과**(에뮬레이터). "설정 열기"가 14+ 에서 아무 일도 안 하던 것을 Health Connect 첫 화면으로(`17f819e` `643ea05`). 거부 → 설정 열기 → Life Tool 연결 → 복귀하면 풀림 |
| ③ | 주간 · 월간 탭, ‹ 로 지난 기간 | 막대 · 합계 · 일평균이 맞고 날짜가 밀리지 않음, 현재 기간에서 › 꺼짐 | **수정 후 통과**(에뮬레이터). 10/12–18 합계 79,200 · 일평균 11,314 · 달성 3/7, 10월 203,700 · 9,700 · 8/21 이 시드와 같다. 고친 것: 큰 날이 그래프를 다 차지 → 1.5배 물결선(`8453886`), 월간 두 자리 날짜가 두 줄(`0c07bc1` `7d545c7`) |
| ④ | 막대 선택 → 홈 → 조금 걷기 → 복귀 | 오늘 걸음 · 선택 줄 갱신 | **통과**(에뮬레이터, 시드 앱으로 1,500보 추가 → 복귀하자 선택 줄 3,200 → 4,700 · 합계 갱신) |
| ⑤ | 거리 · 칼로리 없는 날 | `–` | **해당 없음** — 거리 · 칼로리를 뺐다(`ec16aae`) |
| ⑥ | 다크 모드 | 대비 정상 | **통과**(에뮬레이터, 오늘 · 주간 · 월간 · 물결 띠) |
| ⑦ | 권한 창의 개인정보/사용 내역 링크 | 앱이 두 번 뜨거나 권한 창이 겹치지 않음 | **수정 후 통과**(에뮬레이터). 링크가 Flutter 앱을 하나 더 띄우고 그 앱이 권한 창을 또 띄웠다 → 대화상자 하나로 끝나는 `HealthPrivacyActivity`(`a7a48fd`) |

그 밖에 에뮬레이터에서 본 것: 오늘 · 기록 두 탭(`2244dac`) · 목표 달성 축하(링 둘레 점 · 달성 배지 · 초과 문구).
실제 폰 대기: ⓪ · ①(헬스 앱 숫자와 비교) · 햅틱 체감.

## 일정 기기 시나리오 — 대기

스펙: [일정](../../../docs/superpowers/specs/2026-11-24-walk-schedule-design.md). 알림 전달은 자동 테스트로 볼 수 없어 실제 폰에서 본다.

| # | 시나리오 | 기대 | 결과 |
|---|---|---|---|
| SC-1 | 10분 뒤 일정(알림 5분 전)을 저장하고 앱을 밀어 닫는다 | 제때 헤드업 알림 | 대기 |
| SC-2 | 알림을 건 뒤 재부팅, 앱을 열지 않는다 | 제때 알림(수신기 `exported=false` 로 받는지) | 대기 |
| SC-3 | 폰을 끈 사이 알림 시각이 지나고 일정이 끝나기 전에 켠다 | 켠 뒤 바로 알림, 끝났으면 없음 | 대기 |
| SC-4 | [10분 뒤 다시] · [닫기], 그 사이 앱을 연다 | 스누즈가 지워지지 않고 다시 울림, 닫은 것은 다시 안 뜸 | 대기 |
| SC-5 | 앱이 꺼진 채 · 다른 탭 · 알람 편집 중 · 알람 울림 중에 알림을 누른다 | 상세가 열림, 편집 값 보존, 울림은 덮지 않고 끝난 뒤 열림 | 대기 |
| SC-6 | 시간대를 동쪽 · 서쪽으로, 시계를 앞 · 뒤로 바꾼다 | 새 현지 시각에 알림, 이미 뜬 것은 다시 안 뜸. `TIME_SET` resync 가 너무 잦지 않은지 로그 | 대기 |
| SC-7 | 절전(Doze) · 제조사 배터리 제한에서 밤새 둔다 | 알림이 빠지지 않음 | 대기 |
| SC-8 | 알람과 일정 알림이 같은 시각 | 둘 다 울림, 서로 지우지 않음 | 대기 |
| SC-9 | 백업 → 지우기 → 복원 | 일정 · 설정 · 알림이 돌아옴 | 대기 |
| SC-10 | 잠금 화면 "민감한 내용 숨기기" | "일정 알림"만 보임 | 대기 |
| SC-11 | 알림 · 정확한 알람 권한 끄기, 12/24시간제 바꾸기 | 띠 + 설정 열기, 알림 글의 시각 형식이 따라감 | 대기 |
| SC-12 | 네 보기 · 작성 · 반복 · 범위 고르기 · 되돌리기를 라이트/다크 · 큰 글씨 · TalkBack 으로 | 잘림 없음, 밀기 · 길게 누르기가 다투지 않음, 빈 칸 만들기가 낭독됨 | 대기 |

## 사진 번역 기기 시나리오 — 대기

실제 키(Claude)와 실제 메뉴판 · 안내문으로 본다. 시간은 개발 빌드 로그로 잰다.

| # | 시나리오 | 기대 | 결과 |
|---|---|---|---|
| TR-1 | 대만 번체 메뉴판을 찍어 사각형으로 반쯤 고르고 번역(Wi-Fi) | 첫 항목 2초 · 전체 6초 안팎, 항목 · 가격이 맞고 한글 발음 | 대기 |
| TR-2 | 작게 · 기울여 · 반사 있게 찍기, 손글씨 메뉴 | 빠르게로 대부분 읽음, 놓치면 [더 정확하게 다시] 로 나아짐 | 대기 |
| TR-3 | 로밍 · 느린 망 · 데이터 절약 켜기 · 비행기 모드 | 업로드 표시 · 느려도 받음 · 오프라인은 실패 + [다시], 사진은 남음 | 대기 |
| TR-4 | 받는 중 화면 닫기 · 앱 내리기 · 앱 강제 종료 | 닫아도 끝까지 저장, 강제 종료 뒤 열면 부분 · 실패로 정리 | 대기 |
| TR-5 | 일본어 메뉴 · 영어 안내문 · 한국어 글 · 글자 없는 사진 | 원문 언어 자동 · 이미 한국어면 안내 · 글자 없음 안내 | 대기 |
| TR-6 | 항목 고르기 · 수량 · 보여주기 · 가로 돌리기 | 원문이 크게, 수량 표시 | 대기 |
| TR-7 | 이어서 묻기 → "안 매운 것" → 사진 붙이기 → 다른 질문 · 결과에서 대화 열기 | 첨부 칩 · 답 · 사진 한 번만 · 대화로 오감 | 대기 |
| TR-8 | 앱 아이콘 길게 눌러 "번역"(앱 꺼짐 · 다른 탭 · 위 화면) · 최근 앱에서 다시 열기 | 번역 탭 + 카메라, 최근 앱에선 카메라 안 뜸 | 대기 |
| TR-9 | 백업 → 지우기 → 복원(다른 폰 포함) | 기록 · 사진 · 설정 돌아옴, 처음 번역 때 동의 다시 묻기 | 대기 |
| TR-10 | 360dp · 큰 글씨 · 다크 · TalkBack 으로 탭 · 영역 · 결과 · 보여주기 | 잘림 없음, 버튼 이름 읽힘 | 대기 |
| TR-11 | 두 언어 이상 번역한 뒤 기록의 언어 조합 칩 · 찾기 칸 | 개수가 맞고, 고른 조합 안에서 찾은 말이 든 줄이 보인다. 키보드가 결과를 다 가리지 않는다 | 대기 |

## 날씨 기기 시나리오 — 대기

스펙: [도구 › 날씨](../../../docs/superpowers/specs/2026-11-14-walk-weather-design.md). 위치 권한 · 비행기 모드는 실제 폰에서 본다. (ID 는 물어보기의 W2 와 겹치지 않게 WT- 를 쓴다.)

| # | 시나리오 | 기대 | 결과 |
|---|---|---|---|
| WT-1 | 설치 직후 도구 › 날씨를 처음 연다(위치 권한 없음) | 처음 열면 시스템 위치 권한 창이 한 번 뜬다. 허용하면 예보가 보이고, 거부하면 안내와 [권한 허용] 버튼이 나온다. 같은 세션에서 탭을 오가도 창은 다시 뜨지 않는다 | 대기 |
| WT-2 | 비 오는 날(또는 비 예보가 있는 시간)에 연다 | 비 요약 카드의 시각 · 최대 확률 · 강수량이 기본 날씨 앱 · 시간별 띠와 맞고, 비 시간대만 강조된다 | 대기 |
| WT-3 | 예보를 본 뒤 비행기 모드로 다른 탭을 갔다 날씨로 돌아오기 · 당겨서 새로고침 | 마지막 예보가 그대로 남고 위에 "○시간 전 예보" 류 한 줄이 뜬다. 인터넷이 돌아오면 다시 읽힌다 | 대기 |
| WT-4 | 위치 서비스를 끄고 연다 | 캐시가 있으면 그 예보 + 안내 줄, 없으면 [위치 켜기]. 켜고 돌아오면 다시 읽힌다 | 대기 |
| WT-5 | 위치 정확도 꺼진 기기에서 날씨 열기 → Google 위치 정확도 창 → 'No thanks' | 창이 다시 뜨지 않고 안내(위치를 못 읽음)가 보인다 | 대기 |

## 알람 기기 시나리오

에뮬레이터 Medium_Phone(Android 17). 실제 폰은 대기.

| # | 시나리오 | 기대 | 결과 |
|---|---|---|---|
| A1 | 알람을 1~3분 뒤로 저장 → 화면 끄고 잠금 | 화면이 켜지고 전체 화면 울림 · 소리 · 진동, [알람 끄기] 로 멈춤 | 통과(09-27 · 09-30) |
| A2 | 재부팅 | 부팅 뒤 패키지 BootReceiver 가 예약 복원, 그 시각에 울림 | 통과(09-27) |
| A3 | 홈 화면(다른 앱 사용 중)에서 울림 | 헤드업 알림에 [알람 끄기] · [5분 뒤 다시 울림], 본문 `오전 12:29` | 통과(09-30) |
| A4 | 헤드업에서 5분 뒤 | 1회성 스위치 켜진 채 · 카드 `5분 후 · 오전 12:34` · 5분 뒤 전체 화면 재울림 | 통과(09-30) |
| A5 | 앱을 띄운 채 울림 → [알람 끄기] | 1회성 스위치가 바로 꺼지고 카드 갱신 | 통과(09-30, 경합 수정 뒤) |
| A6 | 스위치 켜기 · 분 경계 | 카드 · 행 남은 시간 즉시 표시, 매분 0초에 1분 줄어듦 | 통과(09-30) |
| A7 | 앱 종료 상태에서 시간대 서울 → 파리 | 수신기 → 헤드리스 엔진 → 예약이 파리 07:00 으로 이동 | 통과(09-30) |
| A8 | 앱을 띄운 채 시간대 변경 | 헤드리스 없이 메인 엔진 `resync`, 카드 즉시 갱신 | 통과(09-30) |
| A9 | PIN 잠금 위 울림 | 잠금을 풀지 않고 울림 화면이 위에 뜸 | 대기(실제 폰) |
| A10 | 설정: 테마 전환 · 권한 행 → 설정 이동 | 즉시 반영 · 해당 설정 화면 | 테마 통과, 권한 행 대기 |
| A11 | 릴리스 APK 로 앱을 띄운 채 울림 → [알람 끄기] | 울림 화면 · 소리, 시스템 볼륨 패널이 뜨지 않음(울릴 때 · 끌 때) | 통과(10-05, 에뮬레이터 — 울림 8초 · 끈 뒤 `VolumeDialog` 창 없음. 헤드업은 함께 뜸) |
| A12 | 벨소리 모드(소리 · 진동 · 무음) × 무음 모드 체크(켬 · 끔)로 울림 | 체크를 켜고 진동 · 무음 모드면 소리 없이 진동만, 나머지는 소리 + 진동 | 대기 |
| A13 | 앱을 내린 채 `adb shell am broadcast -a com.karma.walk.DEBUG_DAILY_SYNC -p com.karma.walk`(디버그) | 헤드리스 엔진으로 sync 뒤 `finish: headless done`, 14일 창 끝 회차가 채워짐 | 대기 |
| A14 | A13 직후 1~2초 안에 앱을 열고 1분 뒤 알람 → 울림 → 알림의 [알람 끄기] | 헤드리스 엔진을 내린 뒤에도 앱의 울림 화면이 뜨고 끄면 닫힘(포크 `EngineRegistry`) | 대기 |
| A15 | `pm revoke … READ_CALENDAR` 뒤 새 APK → 설정 탭 "공휴일 출처 · 캘린더 허용 필요" 행 → 허용 | 읽기 권한 대화상자가 뜸(쓰기 권한 없이), 허용하면 캐시를 다시 읽고 "캘린더 허용됨" · 휴일 캘린더가 있으면 "폰 캘린더: …" · 콜드 스타트 첫 화면도 최신 출처 | 통과(10-07, 에뮬레이터 — 휴일 캘린더를 지운 상태라 내장 표 · 로컬 "대한민국의 휴일" 캘린더를 넣고 캐시를 지운 콜드 스타트는 첫 화면부터 폰 캘린더) |
| A16 | 오늘 "폰 캘린더: …" 캐시가 있는 채 `pm revoke com.karma.walk android.permission.READ_CALENDAR` → 앱 실행 → 설정 탭 | 다음 날까지 기다리지 않고 바로 "내장 표 2026–2027 · 캘린더 허용 필요"(시작 refresh 가 권한 회수를 보고 캐시를 내장 표 기록으로 바꿈) | 통과(10-07, 에뮬레이터 — 로컬 "대한민국의 휴일" 캘린더) |
| A17 | 앱 프로세스를 내린 채(force-stop 아님) 반복 알람의 30분 전 미리 알림 [이번만 끄기] → 0.2초 안에 앱 실행 | 로그 `awaitIdle: waiting for headless run` → `finish: headless done`, 그 회차는 `skippedAt` 으로 남고 예약 · 다음 알람 카드는 다음 회차 | 통과(10-07, 에뮬레이터 — 오늘 22:45 회차 건너뜀, 카드 "내일 (목) 오후 10:45") |
| A18 | 앱 프로세스가 살아 있는 채 홈 화면 → 1분 뒤 한 번 알람 → 헤드업 [알람 끄기] → 런처로 앱 열기 | 꺼진 알람의 울림 화면이 다시 뜨지 않고 알람 탭이 보임(포크 콜백이 Dart 대체 타이머를 지움) | 통과(10-08, 에뮬레이터 — 고치기 전엔 복귀 ~1초 뒤 `ringing` 에 다시 들어 울림 화면이 떴음) |
| A19 | [알람 쉬기] 오늘만 → 한 번 알람 +5분 저장 | 스낵바 `쉬는 기간이라 울리지 않아요`, 행 `한 번 · 쉬는 중` | 통과(10-08, 에뮬레이터) |
| A20 | 새 한 번 알람 → 알람음 줄 · 선택 화면에서 마림바 누르기 | 기본이 "아침 차임", 앱 소리 5줄(아침 차임 · 마림바 · 클래식 벨 · 새소리 · 비프), 누르면 `USAGE_ALARM` 44.1kHz 로 미리 듣기 | 통과(11-16, 에뮬레이터 `dumpsys audio`) |
| A21 | 내 파일 → 파일에서 고르기 → 문서 선택기 Downloads 의 `my_song.ogg` | `내 파일` 구역에 `my_song` 선택 · 미리 듣기 · `app_flutter/alarm_sounds/<해시>.oga` 복사본, 저장하면 알람음 줄 `my_song` | 통과(11-16) |
| A22 | A21 알람 +2분 → 홈 화면에서 울림 · 아침 차임 알람도 같은 방법 | 알림 [알람 끄기] · 알람 서비스 MediaPlayer `USAGE_ALARM` 44.1kHz 모노(내 파일 · 아침 차임) | 통과(11-16) |
| A23 | 내 파일 알람을 건 뒤 복사본을 `run-as … rm` 으로 지우고 울림 | 무음이 아니라 대체음(비프, 22.05kHz)으로 울림, 로그에 열기 실패 | 통과(11-16) |
| A24 | 실제 폰에서 MP3 · 클라우드(드라이브) 문서 · 30MB 넘는 파일 고르기 | MP3 울림 · 30MB 초과는 스낵바 "이 파일은 알람음으로 쓸 수 없어요" | 대기(실제 폰) |
| A25 | 알람 여러 개(켜짐 · 꺼짐 섞어) | 켜진 것이 위에 남은 시간 순, 꺼진 것이 아래. 스위치를 바꾸면 행이 부드럽게 제자리로 옮겨 가고 다른 행의 스위치와 섞이지 않음(애니메이션 줄이기면 바로) | 대기(실제 폰) |
| A26 | 행 길게 누르기 → [삭제] → [되돌리기] | 확인 창 없이 사라지고 스낵바 "알람을 삭제했어요", 되돌리면 같은 설정으로 돌아오고 카드 · 남은 시간도 그대로. 그 시각에 실제로 울림 | 대기(실제 폰) |
| A27 | 셋을 연달아 삭제 → [되돌리기] · 6초 그냥 두기 | "알람 3개를 삭제했어요" → 셋 다 돌아옴. 그냥 두면 6초 뒤 닫히고 FAB 가 제자리로 | 대기(실제 폰) |
| A28 | 1~2분 뒤 한 번 알람 삭제 → 시각이 지나기 직전/직후 [되돌리기] · 스누즈 중 알람 삭제 → [되돌리기] | 직전이면 그 시각에 울림, 지났으면 꺼진 채 + 경고 스낵바. 스누즈는 남은 시간이 이어져 울림 | 대기(실제 폰) |
| A29 | 반복 알람의 다음 회차를 건너뛴 뒤 · 쉬는 중에 · 자정을 넘긴 뒤 목록 | 건너뛴 알람은 그다음 회차 자리, 쉬는 중이라 안 울릴 알람은 켜진 묶음 맨 뒤, 자정 뒤에도 순서가 맞음 | 대기(실제 폰) |
| A30 | 편집 화면에서 제목을 고치다 [삭제] → 목록의 [되돌리기] · [복제]로 연 새 알람 편집 | 확인 창 없이 닫히고 목록에 스낵바, 되돌리면 고치기 전 저장된 알람. 복제 편집에는 [삭제]가 없음 | 대기(실제 폰) |

## 일기 기기 시나리오 — 대기

설계 §9.7 의 9개(D1~D9)에, 단위 테스트 · 에뮬레이터 스파이크로 확인하지 못한 것(D10~D15)을 더했고, 2026-10-21 화면 재기획의 기기 확인(D16~D18)을 더했다([설계](../../../docs/superpowers/specs/2026-10-21-walk-diary-story-redesign-design.md)). 재기획으로 D2 · D8 · D13 · D15 의 기대 화면이 바뀌어 재확인 대기다. 에뮬레이터에서는
`geocoding` 이 응답하지 않을 수 있어 장소 이름(D3 · D10)은 실제 폰에서도 본다.

| # | 시나리오 | 기대 | 결과 |
|---|---|---|---|
| D1 | 갤러리 사진 3장 첨부 → 저장 | 사본 긴 변 ≤ 1600px · EXIF GPS 없음 · 갤러리 원본 그대로 | **통과**(에뮬레이터, 2026-10-13): 4000×3000 → 1600×1200 · 3000×4000 → 1200×1600 · 1000×800 그대로, 사본 EXIF 0개, 원본 md5 불변. **발견**: `image_picker` 가 고른 원본을 앱 `cache/<uuid>/` 에 GPS 포함 그대로 복사해 두고 지우지 않음 → **고침**(`1c57f67`): 가져오기가 끝나면 앱 캐시 안의 복사본만 지운다 · **재확인(에뮬레이터, 2026-10-13, `f13bee2`)**: 다시 고른 뒤 `cache/` 에 새 복사본이 남지 않음, 작성 취소 시 `diary/tmp` 도 비워짐 |
| D2 | 40초 영상 첨부 / 25초 영상 첨부 | 거절 안내 / 720p 압축 · 뷰어에서 재생 | **재확인 대기(화면 재기획)** — 기대를 뷰어 기준으로 바꿈. 이전 결과: **통과**(에뮬레이터, 2026-10-13): 40.01초 → "30초 이하 영상만 넣을 수 있어요" 스낵바 · 0/10 그대로. 24.99초 1080×2400(6.83MB) → 576×1280 · 25.0초 · 2.4MB, 압축 약 24초 · 썸네일 생성, 릴스에서 재생(프레임 변화 확인). **발견(경미)**: 압축 중 `사진·영상 추가` 버튼 안의 진행 표시가 잘려 보임 → **고침**(`d5956c6`) |
| D3 | 비행기 모드에서 기록 → 연결 후 일기 탭 | 장소 이름 없음 → 채워짐 | **에뮬레이터 판정 불가**(2026-10-13): 온라인에서도 역지오코딩 이름이 오지 않아 "이름 없는 위치"(좌표만 저장)로 남음 → 실제 폰에서 D10 과 함께 |
| D4 | 잠금(1분) → 홈 → 50초 / 70초 뒤 복귀 | 열림 / 잠김 | **통과**(에뮬레이터, 2026-10-14): 일기 잠금 PIN · 1분 설정 → 홈 50초 뒤 복귀 열림 / 70초 뒤 복귀 잠김. 잠긴 동안 ＋ 숨김 |
| D5 | 즉시 설정에서 사진 고르는 중 3분 | 잠기지 않음 | **통과**(에뮬레이터, 2026-10-14): "바로" 설정에서 작성 화면 → 앨범 고르기 화면에 3분 머문 뒤 돌아와도 열림. 대조: 홈 갔다 오면 즉시 잠김(작성 화면 위에도 잠금) |
| D6 | 폰 인증 실패 → 앱 재시작 | 24시간 차단 유지 | **부분 통과**(에뮬레이터, 2026-10-14): 틀린 PIN 5회 → "29초 뒤에 다시 시도할 수 있어요" · 키패드 · 잊어버렸어요 비활성. 잊어버렸어요 → 폰 인증 **성공** → 잠금 방식 다시 고르기 → 새 PIN 등록 → 열림(2회). 폰 인증 **실패 → 24시간 차단 · 재시작 유지**는 두 번 모두 인증이 성공해 기기에서 미확인(규칙은 `diary_lock_cubit_test` · `lock_policy_test` 가 확인) |
| D7 | 삭제 → 휴지통 1일 → 시계 다음 날 → 일기 탭 | 행 · 파일 모두 사라짐 | **통과**(에뮬레이터, 2026-10-13): 설정 보관 기간 1일 → 기록 삭제 → 시스템 시계 대신 앱 DB 의 `deleted_at` 을 이틀 전으로 바꿔 넣음 → 일기 탭 진입 → `entries` · `media` 행과 사진 파일 모두 삭제, 다른 기록 파일 유지 |
| D8 | 삭제 → 복원 | 사진 · 영상이 피드 · 뷰어에서 그대로 보이고 재생 | **재확인 대기(화면 재기획)** — 이전 결과(릴스 · 상세 기준): **통과**(에뮬레이터, 2026-10-13): 영상 기록 상세 ⋮ → 삭제 → 확인 → 피드에서 사라짐 · 파일 유지 · 휴지통 "7일 남음" → 복원 → 원래 시각 자리로 돌아옴, 미디어 5개 파일 md5 삭제 전과 동일, 피드 · 릴스 재생 확인. **발견(경미)**: 스낵바가 + 버튼을 가림 · 휴지통 행에 썸네일 없음 → **고침**(`346cef4` ＋ 를 셸 Scaffold 로 · `06e19b9` 썸네일) |
| D9 | 일기 잠금 중 알람 울림 | 울림 화면 정상 | **통과**(에뮬레이터, 2026-10-14): 일기 잠긴 채 한 번 알람 → 전체 화면 울림 화면 정상 표시 · 알람 끄기 뒤 일기는 계속 잠김 |
| D10 | 위치를 켜고 새 기록(실제 폰, 도시 · 동네 몇 곳) | `Placemark` 의 `locality` · `subLocality` · `thoroughfare` 중 무엇이 채워지는지 기록, 장소 이름이 "시 동"처럼 읽힘 | 대기 |
| D11 | EXIF 회전 값이 있는 세로 JPEG(폰으로 세로 촬영) 첨부 | 사본이 바로 선 방향 · **긴 변**(세로)이 1600 이하 | **통과**(에뮬레이터, 합성 JPEG 4000×3000 + Orientation=6, 2026-10-13): 사본 1200×1600 · 표식이 오른쪽 위(바로 선 방향) · 회전 태그 제거, 상세 화면도 바로 섬. 실제 폰 촬영본은 미확인 |
| D12 | HEIC 원본 첨부 | 오류 없이 JPEG 사본, 갤러리 원본 그대로 | 대기 |
| D13 | 세로로 찍은 영상 첨부 | 압축본이 세로 비율 그대로(눕지 않음) · 뷰어에서 비율 맞게 재생 | **부분 통과**(에뮬레이터, 2026-10-13): 화면 녹화 1080×2400 → 576×1280, 에뮬레이터 카메라 5초 → 720×1280 · 변환 행렬 단위(세로 그대로). 회전 메타데이터가 붙는 실제 폰 세로 영상은 미확인 |
| D14 | `image_picker` 앨범 여러 장 고르기 · 카메라 사진 · 카메라 영상 | 고르기 화면이 뜨고 남은 칸만큼 들어옴, 카메라에 다녀와도 잠기지 않음 | **부분 통과**(에뮬레이터, 2026-10-13): 앨범 3장 다중 선택 · 카메라 사진 · 카메라 영상(5초) 모두 들어옴. 잠금 예외는 기기 화면 잠금이 없어 미확인(D4~D6 과 함께) |
| D15 | 태그 · 장소 모아보기를 릴스로 보기 | 모아보기 화면 안에서 릴스가 화면을 채우고 넘기기 · 영상 재생 · 위 화면이 얹히면 멈춤 | **부분 통과**(에뮬레이터, 2026-10-13): 검색 해시태그 탭 `#jeju 기록 2개` → 모아보기 → 릴스, 세로 넘기기 동작. 머리줄 아래에 그려져 꽉 채우지는 않음 · 카메라 영상이 정지 장면이라 재생 여부는 화면 비교로 판정 못 함. **발견(경미)**: 밝은 영상 위 릴스 하단 시각 글자 대비 낮음 → **고침**(`a887c15`): 글 뒤 전체에 그늘 |
| D19 | ＋ → 글 · 앨범 사진 → 올리기, 키보드가 올라와도 도구줄 | 바로 작성 화면 · 글 칸 포커스 · 도구줄이 키보드 위 · "올렸어요" · 카드 머리 날짜 · 시각 + 장소, 동그라미 줄 없음 | **통과**(에뮬레이터, 2026-11-15, debug) |
| D20 | 키 없이 ✨ | 키 없음 다이얼로그 + 설정 열기 → 물어보기 설정. 빈 글 · 사진 보여 주기 꺼짐이면 ✨ 꺼짐 | **통과**(에뮬레이터, 2026-11-15) |
| D21 | 실제 키(Claude · GPT)로 ✨ | 글 칸에 흘러 들어옴 · ■ 멈추기 · 되돌리기 · 다시 쓰기(그대로 / 고친 뒤 다듬기) · 문체가 설정대로 · 2~4문장 기본 | 대기 |
| D22 | 사진 보여 주기 켜기 확인 → 메모 없이 ✨ | 확인 다이얼로그 한 번 · 사진 내용으로 초안 · 사용량 화면 "일기 초안" · 요청 모델이 Haiku/mini(400 없이) | 확인 다이얼로그 **통과**(에뮬레이터) · 나머지 대기 |
| D23 | 어제 찍은 사진 → "찍은 시각으로" 칩 | 칩 문구 · 누르면 그 시각 · 자동 위치는 프롬프트에서 빠짐 · 실제 폰 EXIF 촬영 시각 | 칩 **통과**(에뮬레이터, 합성 EXIF) · 실제 폰 대기 |
| D24 | 생성 중 홈 → 다시 잠김 → 풀기 | 생성 멈춤 · 글 칸에 그때까지의 글(없으면 원래 메모) | 대기 |
| D25 | 영어 메모로 ✨ · 메모 없이(사진만) ✨ | 영어 초안 · 앱 언어 초안 | 대기 |
| D26 | 실제 키로 새 기록 올리기(스토리 안 고름) — 물어보기 동의 없이 | 첫 동의 다이얼로그(켜기 / 안 함) · 켜면 진행 막대 뒤 추천 시트 · 여기에 올리기 한 번이면 그 스토리 · 사용량 "스토리 고르기" | 대기 |
| D27 | 열린 스토리('제주 여행')가 있을 때 제주 이야기 · 평범한 하루 · 새 주제(예: 첫 출근) | 제주 → '제주 여행', 평범 → '일상', 새 주제 → 새 스토리 제안(이름 고쳐 만들기) · 이유 문구가 자연스러운지 · 새 스토리를 너무 자주 제안하지 않는지 | 대기 |
| D28 | 비행기 모드 · 잘못된 키 · 일기 설정에서 끄기 · 스토리를 직접 고른 뒤 올리기 | 시트 없이 바로 저장(기본 스토리 · 고른 스토리), 오프라인은 최대 10초 진행 막대 뒤 저장 | 대기 |
| D29 | 실제 키(Claude · GPT)로 ✨ — 해시태그 자동 달기 켬(기본) · 자주 쓴 태그가 있는 상태 · 끈 뒤 다시 | 흘리는 동안 `#` 줄이 글 칸에 비치지 않음 · 끝나면 태그 칩 2~4개(자주 쓴 것 우선) · 되돌리기로 칩도 빠짐 · 끄면 칩 없음 | 대기 |
| D30 | 사진 2장 · 3장 · 5장(영상 섞어) 기록을 모아보기 · 스토리 페이지에서 보기 | 2장 좌우 · 3장 왼쪽 큰 칸 + 오른쪽 위아래 · 5장은 3장 + 겹침 아이콘 · 작은 칸 ▶ 가 너무 크지 않은지 | 대기 |
| D31 | 실제 키(Claude · GPT)로 새 기록 맨 위 바에 "어제 저녁 한강에서 친구랑 자전거 탔어" · 물어보기에서 "오늘 일기 써 줘 …" · 해시태그 자동 달기 끈 뒤 다시 | 글 · 태그 칩 · 어제 시각 · 장소 이름이 채워지고 저장은 하지 않음 · 칩 "일기 쓰기 열기 — 첫 줄" → 작성 화면(잠겨 있으면 잠금 먼저) → 올리면 "올림" · 끄면 태그 없음 · 오프라인이면 적은 글이 글 칸에 | 대기 |
| D32 | 실제 키로 같은 날 경복궁(11시) · 토속촌(12시 반) · 서촌 카페(14시)에서 따로 올리기(스토리 안 고름) | 셋째(또는 둘째)를 올릴 때 시트 없이 저장 · 스낵바 "기록 N개를 '…' 스토리로 묶었어요" · 스토리 줄에 '자동 · 기간' · 넷째도 그날이면 그 스토리 추천 · 되돌리기면 모두 '일상'으로 · 사용량 "스토리 고르기" 한 줄씩 | 대기 |
| D33 | 같은 날 상관없는 일상 메모 둘(아침 출근길 · 점심 메뉴) · 다음 날 일기 탭 열기 | 묶지 않음(일상) · 전날 자동 스토리는 닫혀 보관함으로, 오늘 작성 기본값이 되지 않음 | 대기 |
| D34 | 위치 권한을 허용한 채 새 기록 / 권한을 허용하지 않은 채 새 기록 / 일기 설정 › 위치 자동 기록 끈 채 새 기록 | 허용: 장소가 자동으로 붙음(권한 창 없음) · 미허용: 권한 창 없이 직접 입력 · 끔: 찾지 않고 직접 입력 | 대기 |
| D35 | 실제 폰에서 찍은 GPS 사진(다른 동네)을 앨범으로 첨부 | 장소가 그 사진의 자리로 바뀌고 "사진을 찍은 곳" 표시 · Android 13+ 사진 선택기가 GPS 를 지우면 지금 위치 그대로 — 어느 쪽인지 기록 | 대기 |
| D36 | 카페 · 공원 · 주택가 몇 곳에서 새 기록 | 짧은 이름이 POI 또는 `동 · 길` · 장소 시트의 자세한 주소가 나라 이름 없는 주소 첫 줄 — 실제 `Placemark.name` · `street` 값 기록 | 대기 |
| D37 | 같은 건물 안 · 길 건너(약 100m) · 한 정거장 떨어져(300m+) 기록 | 앞 둘은 한 장소로 묶이고 셋째는 새 장소 · 지도에 핀 하나 + 개수 | 대기 |
| D38 | 지도 장소 핀 → 시트에서 이름 바꾸기 → 피드 · 장소 모아보기 / 피드 길게 누르기 › 장소 정리 › 다른 장소 · 따로 두기 | 묶인 모든 기록 이름이 바뀜 · 옮긴 기록은 그 장소 이름 · 따로 둔 기록은 고쳐 저장해도 다시 묶이지 않음 | 대기 |
| D39 | 기록 1 · 5 · 30개 장소가 있는 기간의 지도 · '기록 많은 곳' 버튼 | 핀 크기 · 진하기가 개수대로(가장 많은 곳 최대) · 순위 행을 누르면 카메라가 그 장소로 | 대기 |
| D40 | 스키마 2 의 앱에 좌표 있는 기록이 있는 상태로 업데이트 → 일기 탭 | 기존 기록이 장소로 묶임(한 번만) · 지도에 장소 핀 · 이전 백업 복원 뒤에도 다시 묶임 | 대기 |

## 지도 · 위치 기록 기기 시나리오 — 대기

스펙: [위치 기록 · 지도](../../../docs/superpowers/specs/2026-11-08-walk-location-map-design.md). 서비스 · 정지 감지 · 재부팅은 에뮬레이터로 믿기 어려워 **실제 폰**에서 본다(`adb shell dumpsys deviceidle` 로 시뮬한 Doze 는 참고만).

| # | 시나리오 | 기대 | 결과 |
|---|---|---|---|
| L-QA1 | 지도 › 위치 기록 켜기 → 앱 사용 중 허용 → 항상 허용(설정 화면으로 이동) → 신체 활동 → 알림 | 이유가 먼저 설명되고 단계마다 넘어간다. 켜면 상시 알림 "위치 기록 중 · 평소"가 뜬다 | **부분 통과**(에뮬레이터 Android 17, 2026-11-14): 단계마다 넘어가고 위치 유형 포그라운드 서비스 · 상시 알림이 뜸. 설정 화면으로 가기 전 이유 설명은 그때 없었고 L47 로 넣음(다시 확인: 에뮬레이터, 2026-11-14) |
| L-QA2 | 기록 켠 채 앱을 최근 앱에서 밀어 닫고 30분 걷기 → 앱 다시 열기 | 상시 알림이 그대로고, 지도에 그 동선이 보인다 | 대기 |
| L-QA3 | 기록 켠 채 재부팅 → 앱을 열지 않고 이동 → 나중에 앱 열기 | 재부팅 직후 알림이 다시 뜨고, 이동한 구간이 기록돼 있다 | 대기 |
| L-QA4 | 평소 모드로 하루 지낸 뒤 설정 › 배터리 | Life Log 사용 비율을 기록한다(수치로 간격 · 정지 감지 조정 근거) | 대기 |
| L-QA5 | 지도 "자세히 기록" 토글(2026-11-17 전 이름 "촘촘 기록") 켜고 걷기 → 끄기 | 선이 길을 따라가고(진하고 굵게) 알림이 "촘촘"으로 바뀐다. 끄면 성긴 점으로 돌아가고 알림이 "평소" | **부분 통과**(에뮬레이터, 2026-11-14, 가짜 경로 `geo fix`): 칩이 "촘촘 기록 중"으로 바뀌고 진한 선 · 광화문 11분 머문 곳(오늘 타임라인) · 한 달 자주 간 곳이 나옴. **발견 → 고침**: 새 경로가 화면 밖으로 나감(L43) · "1 visits"(L44). 실제 걷기 · 끄기는 기기에서 |
| L-QA6 | 장소가 태그된 사진 일기를 쓴다 → 지도 하루 보기 → 핀 누르기 → 일기 잠그기 | 핀이 보이고(가까운 핀은 묶여 개수 배지) 누르면 뷰어가 열린다. 잠그면 지도가 가려진다 | 대기 |
| L-QA7 | 평소 모드에서 책상에 폰을 두고 1시간 → 들고 걷기 | 그 사이 inbox 점이 늘지 않고(디버그 로그) 지도에는 머문 곳 하나로 보인다. 들고 걸으면 몇 분 안에 다시 점이 찍힌다 | 대기 |
| L-QA8 | 기록 켠 채 지도 열기 → 왼쪽 위 기록 버튼 누르기 → 자세히 기록 켜고 끄기(2026-11-19 접힌 버튼) | 지도 종류 버튼 아래 원형 버튼 하나만 보이고 지도를 거의 가리지 않는다. 시트의 스위치로 바꾸면 버튼 색 · 아이콘이 바뀐다(옅은 위치 ↔ 진한 경로). 권한을 끄면 "권한 필요" 칩, 기록을 끄면 "기록 꺼짐" 칩 | 대기 |
| L-QA9 | 지도 왼쪽 위 전체화면 버튼 → 지도를 옮기고 확대 → 나가기 버튼, 다시 들어가 뒤로가기 | 탭바 · 기간 머리 · 시트 · 상태바/내비게이션 바가 숨고 지도와 나가기 버튼만 보인다. 나오면 옮긴 자리 · 확대 그대로이고 시스템 바가 돌아온다 | 대기 |
| L-QA10 | 지도 기록 버튼 → 기록 주기 10초 → 걷기 → 1분 → 걷기 → 평소. 예전 버전에서 자세히 기록을 켠 채 업데이트 | 알림이 "N초마다"로 바뀌고 점 간격이 고른 주기를 따른다(10m 안에서는 늘지 않음). 10초 구간은 굵게, 1분 구간은 얇게. 업데이트 뒤에는 5초로 이어진다 | 대기 |
| L-QA11 | 이동이 있는 날 지도 하루 보기(단순 · 기본 · 지형 · 위성 · 어둡게, 라이트/다크) | 파랑 → 빨강 선 위 화살표가 가는 방향을 가리키고, 출발 · 번호 · 도착(오늘 기록 중이면 지금)이 시간순이다. 다섯 모양 모두 선 · 화살표 · 번호가 바탕과 구분되고, 줌을 바꿔도 화살표가 빽빽하지 않으며 끌기 · 확대가 버벅이지 않는다 | 대기 |
| L-QA12 | 타임라인의 이동 행 누르기 → 다시 누르기 → 다른 이동 → 지도 빈 곳 누르기, 전체화면에서도 | 그 구간만 진하고 지도가 맞춰진다. 다시 누르거나 빈 곳을 누르면 풀린다. 시트를 올린 채 누르면 내려온다. 시각 · 거리가 실제와 맞는다 | 대기 |
| L-QA13 | 번호 마커 누르기(일기 핀과 같은 자리 · 지도 가장자리 포함) | 이름 · 시각 카드가 화면 안에 뜨고 핀 띠와 동시에 열리지 않는다. 핀이 가려지지 않는다 | 대기 |
| L-QA14 | 지난 하루 보기 ⋮ › 이 날의 위치 기록 지우기 → 앞뒤 날 · 한 달 보기 확인 → 앱을 완전히 껐다 켜기 | 그날만 비고 앞뒤 날의 밤 머문 곳은 자정까지 그대로다. 다시 켜도 되살아나지 않는다. 일기 핀 · 장소 이름은 남는다 | 대기 |
| L-QA15 | 기록 켠 채 걷다가 오늘을 지우고 계속 걷기(10분 넘게) → 지도 열기. 집에 머무는 중에도 | 지운 뒤의 점부터 쌓이고 지우기 전 점 · 0시부터의 머문 곳이 나오지 않는다 | 대기 |
| L-QA16 | 지도 설정 › 날짜 골라 지우기 — 하루(같은 날 두 번) · 기간 · 기록 없는 기간 | 달력이 깨지지 않고, 확인 문구에 고른 날짜 · 되돌릴 수 없음이 보인다. 없으면 "그 기간에는 위치 기록이 없어요" | 대기 |
| L-QA17 | 예전 버전(스키마 1) 위에 덮어 설치 → 지도 열기, 예전 위치 백업 복원 | 예전 기록이 그대로 보이고 복원도 된다 | 대기 |
| L-QA18 | 지도 기록 버튼 › 직접 정하기 → 4 · 601 적기 → 45 저장 → 걷기 → 다시 열어 150(2분 30초) 저장 → 지도 설정 · 설정 탭 확인 | 범위 밖은 칸 아래 오류로 저장되지 않는다. 45초는 시트에 "45초마다" 고른 행으로 남고, 알림이 "위치 기록 중 · 45초마다" → "2분 30초마다"로 바뀐다. 지도 설정 행 · 설정 탭 "켜짐 · 2분 30초마다". 45초 구간은 얇은 선(30초 넘음). 키보드는 숫자 자판 | 대기 |
| L8 | 기록 중 프로세스를 죽인다(`adb shell am kill` · STILL 인 채로) | 서비스가 다시 떠서 STILL 에 갇히지 않고 기록을 이어간다 | 대기 |
| L9 | 서비스를 죽인 뒤 앱을 연다 | `status` 가 죽은 서비스를 되살린다(알림 다시 뜸) | 대기 |
| L10 | Android 12+ · 14+ 에서 sticky 재시작(서비스를 시스템이 죽였다 다시 띄움) | 전경 승격이 막혀 기록이 조용히 멈추지 않는다. 막히면 어떤 경로로 복구되는지 기록 | 대기 |
| L11 | 상시 알림 [끄기] | 앱을 열지 않고 바로 꺼지고 지도 칩이 "기록 꺼짐" | 대기 |
| L12 | 알림 권한을 거부한 채 기록 켜기 | 알림 없이도 기록이 돈다(켜기 흐름은 막히지 않음) | 대기 |
| L13 | 기록 중 시스템 설정에서 위치 "항상 허용" 회수 | 서비스가 멈추고 칩이 "기록 꺼짐 · 권한 필요", 설정 행도 같은 상태 | 대기 |
| L14 | 평소 모드로 STILL 에 들어간 뒤(책상 10분+) 폰을 그대로 들고 차 · 버스로 이동(걷지 않아 STILL 이탈을 놓치기 쉬움) | 이탈 전환이 오지 않아도 감시(passive · 15분)가 100m 넘는 이동을 보면 다시 점이 찍힌다. `adb logcat -s LocationRecord` 에 "watchdog saw movement" — 다른 앱(지도 등)이 위치를 받지 않으면 감시 위치가 안 올 수 있으니 그때는 L15 경로로 복구되는지 기록 | 대기 |
| L15 | STILL 인 채로 6시간 넘게 둔 뒤 앱(지도)을 연다 | `status` 가 `ACTION_RESUME` 을 보내 위치 요청이 다시 걸리고 한 점이 찍힌다(로그 · 다음 수거에 새 점) | 대기 |
| L16 | 기록 중 지도 설정 › 기록 모두 지우기 → 지도로 돌아오기 → 앱을 백그라운드에 뒀다 다시 열기 | 지도가 비고, 돌아오거나 다시 열어도 지운 동선이 되살아나지 않는다(inbox 를 먼저 비움). 지운 뒤 새로 받은 점만 보인다 | 대기 |
| L17 | 일기 탭 ⋮ › 앱 설정 › 지도 설정(잠금 켜 둠) | 잠금을 묻고, 풀면 지도 설정이 열린다(오류 없음) | 대기 |
| L18 | 스토리 페이지(또는 검색 · 모아 보기)에서 뷰어 → ⋮ › 지도로 보기 | 뷰어와 그 아래 화면이 걷히고 기록 › 지도에 그 스토리 기간이 보인다 | 대기 |
| L19 | 기록을 처음 켠 직후 · 앱을 닫아 둔 사이 쌓인 점이 있을 때 지도를 처음 연다 | 열자마자(로딩 표시 뒤) inbox 의 점까지 보인다 | 대기 |
| L20 | 평소 모드로 책상에 STILL(10분+) 둔 채 실내에서 몇 시간 — 다른 앱이 위치를 받아 감시 위치가 튀는 환경 | 정확도가 나쁜 감시 위치로는 정지가 풀리지 않는다. 풀릴 후보가 와도 확인 점이 100m 안이면 `adb logcat -s LocationRecord` 에 "still there, keeping still" — 지도에 머문 곳 하나가 끊기지 않는다 | 대기 |
| L21 | 신체 활동 권한을 거부한 채(정지 감지 꺼짐) 출근해 사무실에 하루(08:58~18:01) 있다가 퇴근 | 지도 오늘 보기에 사무실이 머문 곳 하나(약 9시간)로 보인다 | 대기 |
| L22 | 기록을 켜 점이 쌓인 뒤 백업 제외 확인(루트 가능한 에뮬레이터): `adb shell bmgr enable true` → `adb shell bmgr transport com.android.localtransport/.LocalTransport` → `adb shell bmgr backupnow com.karma.walk` → `adb shell ls -R /data/cache/backup` 로 백업 묶음의 파일 목록 확인 | 백업 묶음에 `app_flutter/location.sqlite*` · `databases/location_inbox.db*` · `shared_prefs/location_record.xml` 이 없다(일기 DB 등 다른 파일은 있다) | 대기 |
| L23 | 밤새 집에서 정지(19시쯤) → 다음 날 07:30 출근 → 낮에 지도 › 오늘 · 어제 | 어제는 19시~자정, 오늘은 자정~07:29 까지 집이 머문 곳으로 보인다. 사무실에 아직 있으면 오늘 시트에 "지금까지"로 이어진 사무실이 보인다 | 대기 |
| L24 | 평소 모드로 책상에 STILL(10분+) 둔 뒤 지도 › 위치 기록 끄기(또는 알림 [끄기]) → 1시간 뒤 지도 › 오늘 | 머문 곳이 끈 시각에서 끝나고 지금까지 늘어나지 않는다. 다음 수거에 끈 시각의 점이 하나 들어온다(`still = 0`, 마지막 점 자리) | 대기 |
| L25 | 금요일 저녁 집에서 기록을 끄고 주말 동안 꺼 둔 채 월요일 아침 집에서 다시 켬 → 지도 › 토요일 · 일요일 | 토 · 일에 머문 곳이 없다(꺼 둔 시간을 집 머묾으로 짓지 않음). 금요일은 끈 시각까지 | 대기 |
| L26 | (알려진 한계) 신체 활동 권한 거부 상태로 밤새 집 → 아침 지도 › 오늘 · 어제 | 어제 보기에 저녁~자정 집 머묾. 오늘 보기에는 첫 이동 전까지의 집 머묾이 **보이지 않을 수 있다**(창 앞 이웃 하나만 읽음) — 실제로 어떤지 기록 | 대기 |
| L27 | (알려진 한계) 정지 중(책상) 위치 권한을 "앱 사용 중"으로 낮춤 → 지도 | 상태 `blocked`, 끝 표시 점이 남고 그 시각까지 머묾이 보인다. 그 뒤로는 늘어나지 않는다 — 머묾이 안 보이면 기록 | 대기 |
| L28 | (알려진 한계) 집에서 기록을 끄고 몇 시간(12시간 이하) 뒤 집에서 다시 켬 | 꺼 둔 시간이 집 머묾으로 그려진다(끝 표시 점 → 다시 켠 첫 점이 같은 자리). 받아들일 만한지 판단 | 대기 |
| L29 | (알려진 한계) 정지 중 `adb shell am kill com.karma.walk` 또는 제조사 정리로 서비스를 죽이고 몇 시간 뒤 이동 → 앱 열기 | 끝 표시 점이 없어 머묾이 이동 뒤 첫 점 직전까지 이어진다. 앱을 열면 서비스가 되살아나고 `recordingSince` 가 새로 잡혀, 되살리기 전 시간은 지금까지 잇지 않는다 | 대기 |
| L30 | 신체 활동 권한 거부(또는 촘촘) 상태로 사무실에 2시간 넘게 가만히 → 지도 › 위치 기록 끄기 → 지도 › 오늘 | 끈 시각에 끝 표시 점이 남고 머묾이 끈 시각까지 보인다(사라지지 않음) | 대기 |
| L31 | 기록을 끈 채 다른 앱으로 위치를 한 번 받은 뒤 곧바로 지도 › 위치 기록 켜기 → 가만히 몇 분 → 지도 › 오늘 | 첫 점이 켠 시각보다 조금 앞서 찍혀도(캐시, 5분 안) 머묾이 지금까지 이어진다 | 대기 |

## 길찾기 기기 시나리오 — 대기

에뮬레이터 확인(2026-11-18, 키 없음 · 영어): 도구 상단 탭 4개(아이콘 + 라벨) · 길찾기 첫 화면(출발 현재 위치 · 도착 비어 있음 안내) · 장소 고르기(현재 위치 · 집/회사 정하기) · 역 검색에서 키 없음 안내 + [키 설정] · 키 설정 화면. **가짜 키로 저장하면 실제 ODsay 가 `[ApiKeyAuthFailed] ApiKey authentication failed.` 를 돌려주고 화면에 그대로 보이며 저장되지 않음**(키 거부 분류 확인). 360dp · 글자 1.3배에서 영어 탭 라벨(Walking · Weather · Transit)이 잘려 `98344ce3` 에서 넘칠 때만 줄이게 고쳤다 — 고친 APK 는 에뮬레이터 저장 공간 부족(INSTALL_FAILED_INSUFFICIENT_STORAGE)으로 다시 설치하지 못해 위젯 테스트(ko/en/ja 라벨 잘림 검사)로만 확인했다.

사용자 몫. ODsay LAB 키를 앱 안에서 넣는다(빌드 옵션 불필요). 개발용이면 `flutter run --dart-define-from-file=config/commute_keys.json` 도 된다.

| # | 시나리오 | 기대 | 결과 |
|---|---|---|---|
| T1 | 도구 › 길찾기 ⋮ › 길찾기 키 설정 → 키 입력 → 저장 | 저장 전 연결 확인 → **연결됨** · 키는 앞 4자만 보임. 실패하면 입력칸 아래 요약 + **"원인" 칸 원문을 길게 눌러 복사해 기록**(원문에 키가 보이면 안 됨) | 실폰에서 실패, 원인 칸 추가(2026-11-18) → `code -8 · stationClass` 형식 오류로 밝혀져 `1:2` 로 수정(2026-11-19), 실키 재확인 대기 |
| T2 | 거부됐다면 — ODsay 에서 서버(IP) · 웹(URI) 키를 추가 발급해 넣어 보기 | 쿼리 `apiKey` 방식이라 같은 코드로 연결됨. 그래도 안 되면 대안(카카오 `publictraffic` 등) 재기획 | 대기 |
| T3 | 출발 칸 → 역 검색(한글 조합 중 입력 포함: "강남"을 치다 멈춤) | 멈추고 약 1초 안에 지하철역 먼저, 정류장이 뒤에 나옴. 마지막 음절이 조합 중이어도 검색됨 | 대기 |
| T4 | 출발 · 도착을 고르고 경로 조회 | 총 시간 순 목록(환승 · 도보 · 요금 · 노선 칩), 위에 "환승 · 배차 대기 시간은 빠질 수 있어요" | 대기 |
| T5 | 경로를 눌러 상세 | 도보 · 지하철 · 환승 · 버스 구간 타임라인, ODsay 앱 · 네이버지도와 견줘 크게 어긋나지 않음 | 대기 |
| T6 | 새로고침 | 캐시를 건너뛰고 다시 조회 | 대기 |
| T7 | 같은 출발 · 도착을 10분 안에 다시 조회 | 캐시에서 바로 나옴("n분 전 결과") | 대기 |
| T8 | 비행기 모드에서 새 쌍 조회 | 네트워크 오류 안내, 마지막 결과 없이 다시 시도 가능 | 대기 |
| T9 | 키 삭제(키 설정 › 삭제) 후 길찾기 | 키 없음 안내 + [키 입력] | 대기 |
| T10 | 키 없음 안내에서 도구 ⋮ 로 키를 넣고 돌아옴 | 자동으로 다시 조회됨 | 대기 |
| T11 | 360dp 폭 · 큰 글씨 · 상단 탭 4개 | 탭 라벨이 넘치거나 잘리지 않음 | 수정 전 영어에서 잘림 발견 → `98344ce3` 수정, 기기 재확인 대기 |

## 통근 기기 시나리오 — 대기

키(`config/commute_keys.json`)가 있어야 한다. 실행: `flutter run --dart-define-from-file=config/commute_keys.json`.

| # | 시나리오 | 기대 | 결과 |
|---|---|---|---|
| C1 | curl 로 장승배기 실시간 · ODsay 장승배기 → 강남역 녹화 | `barvlDt`(7호선 · 신분당선) · `ordkey` · `updnLine`↔`wayCode` · `subwayCode` 109 · `way` · https 확인, 픽스처 교체 | 대기 |
| C2 | 에뮬레이터에서 조회(Android 키) | ODsay 가 앱 키로 응답. 막히면 서버/웹 키 → 카카오 `publictraffic` | 대기 |
| C3 | 장소 미설정 → 현재 위치/주소로 집 · 회사 설정 | 안내 → 설정 시트 → 저장 | 대기 |
| C4 | 출근 조회 → 다른 경로 고르기 → 탭 재진입 | 판단 · 예상 표시, 같은 경로가 기본 | 대기 |
| C5 | 퇴근 조회 | 방향이 바뀐 경로 · 도착 | 대기 |
| C6 | 비행기 모드에서 조회 | 네트워크 오류 안내 | 대기 |
| C7 | 조회 2분 뒤 | 낡음 표시 | 대기 |
| C8 | 실제 폰으로 출근길 비교 | 도착 예상이 실제와 맞음 | 대기 |
| D15 | 태그 · 장소 모아보기 그리드 → ▶ 보기 | 그리드에서 칸 탭 · ▶ 보기로 뷰어가 열리고 넘기기 · 영상 재생 · 위 화면이 얹히면 멈춤 | **부분 통과**(에뮬레이터, 2026-10-22): 피드 `#jeju` 칩 → 모아보기 `기록 2개` · ▶ 보기 · 3열 그리드 → ▶ 보기로 `#jeju` 머리 뷰어가 열림. 칸 탭 · 위 화면 얹힘 멈춤은 단위 테스트로만 확인. 이전(릴스 기준) 결과는 역사로: 2026-10-13 부분 통과 |
| D16 | 일기 탭 동그라미 → 스토리 뷰어 | 진행 중 스토리는 마지막 날 첫 조각부터, 5초(글 6초 · 영상은 끝)마다 자동 넘김 · 오른쪽 탭 다음 · 왼쪽 탭 이전 · 길게 누르면 멈춤 · 가로 스와이프로 다음 스토리 · 아래로 끌기 · ✕ 로 닫힘 · 머리 이름 → 스토리 페이지 | **통과**(에뮬레이터, 2026-10-22): 진행 중 '일상'이 마지막 날(10/22)부터 · 사진 5초 뒤 영상으로 자동 넘김 · 오른쪽/왼쪽 탭 · 길게 누르면 머리 · 글이 숨고 멈춤 · 아래로 끌어 닫힘 · 이름 → 스토리 페이지 → 뒤로 뷰어. 새 스토리를 만들어 링 순서(방금 올린 스토리가 맨 앞) · '1일차' 머리 · 가로 스와이프로 다음 스토리(일상, 마지막 날부터)도 확인. ▶ 대비 수정 뒤 피드 ▶ 가 잘 보임. **발견**: 피드 · 그리드의 영상 ▶ 표시가 작고 어두워 안 보임 → **고침**(`52211e94`) |
| D17 | ＋ → 시트(앨범 · 카메라 · 글만 쓰기) → 작성 → 스토리 동그라미 고르기 → 올리기 | 사진부터 고르고 어느 스토리에 올릴지 동그라미로 정함, 올린 기록이 피드 맨 위와 그 스토리 뷰어에 나옴 · 카메라에 다녀와도 잠기지 않음 | **통과**(에뮬레이터, 2026-10-22): ＋ → 시트 4항목 → 앨범에서 고르기 → 작성 화면(큰 미리보기 · 다음 칸 `사진·영상 추가 1/10` · '어디에 올릴까요?' 일상 체크) → 올리기 → 스낵바 '일상에 올렸어요' · 피드 맨 위 '지금' · 동그라미 표지 갱신 · 뷰어 첫 조각. ＋ → 사진 찍기 → 카메라 촬영 → 돌아와도 잠기지 않음(다시 잠김 '바로' 설정), 시각에 맞는 진행 중 스토리가 자동 선택 → 'Busan trip에 올렸어요'. **발견(경미)**: 올린 직후 동그라미를 누르면 그 스낵바가 뷰어 위에도 남음 |
| D18 | 스토리 페이지 · 모든 스토리 · 휴지통 | 동그라미 길게 누르기 · 모두 보기 · ⋮ 모든 스토리로 열림 · 스토리 페이지 ⋮ 이름 · 표지 · 닫기 · 다시 열기 · 삭제 · 뷰어 ⋮ 휴지통 → 되돌리기 스낵바로 복원 | **부분 통과**(에뮬레이터, 2026-10-22): 모두 보기 → 모든 스토리(진행 중 카드) · 스토리 페이지(표지 · 기간 · 기록 · 사진 수 · 처음부터 보기 · 3열 그리드, 영상 ▶ · 여러 장 아이콘) · 뷰어 ⋮(수정 · 스토리 옮기기 · 휴지통으로) → 확인창 없이 휴지통 + '되돌리기' 스낵바, 그날이 비어 뷰어 닫힘. 동그라미 길게 누르기 → 스토리 페이지 ⋮(이름 · 표지 · 닫기 · 삭제) → 삭제 확인 → 페이지가 닫히고 동그라미 · 피드에서 사라짐. 되돌리기 누르기 · 닫기 · 다시 열기는 단위 테스트로만 확인. **발견(공통 위젯, 범위 밖)**: 스낵바 '되돌리기' 글자 대비가 낮음 |

## 물어보기 기기 시나리오 — 대기

실제 API 키가 필요하다. 아직 한 번도 돌려 보지 않았다.

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| Q1 | 설정에서 API 키 입력 → 물어보기 탭에서 첫 질문 | 전송 동의가 먼저 뜨고, 동의 뒤 답이 흘러나온다 | 대기 |
| Q2 | "지난주에 쓴 일기 요약해줘" | `search_diary` 가 불리고 기록 내용으로 답한다 | 대기 |
| Q3 | 사진이 있는 기록에 대해 묻기 | `view_entry_photos` 로 사진을 보고 답한다 | 대기 |
| Q4 | "이번 주 걸음은?" | `daily_steps` 값이 헬스 앱과 같다 | 대기 |
| Q5 | "요즘 몇 시에 일어났어?" | `wake_records` 로 답하고, 앱을 닫았다 열어도 기록이 보관소에 남아 있다 | 대기 |
| Q6 | 일기 잠금이 켜진 채 탭 열기 · 백그라운드 후 복귀 | 잠금 입력이 나오고, 풀면 전에 하던 대화가 그대로 보인다 | 대기 |
| Q7 | 키 없음 · 비행기 모드 | 설정 안내 · 네트워크 오류 안내 | 대기 |
| Q8 | 답하는 중 [■ 멈춤] 누르기 — 보내는 중 · 도구 호출 · thinking · 글 흐르는 중 네 단계 모두 | 받은 글은 '멈춤' 표시로 남고 글이 없으면 질문이 입력칸으로 돌아온다. 다음 질문이 이어진다(C4: 400 없음). 콘솔 usage 로 청구가 멈췄는지(C3) | 대기 |
| Q9 | 디버그 · 프로필 빌드에서 질문 하나 보내고 `flutter logs` | `chat.trace` 요약 한 줄이 찍힌다. 릴리스 빌드에는 없다 | 대기 |
| Q10 | 설정에서 실제 키 저장 → 요금 경고 → 확인 | 연결 행이 "연결됨" + 마스킹 키(`sk-ant-api03-abcd••••`)로 바뀌고 행이 두 번 깜빡인다(glow, 라이트 · 다크) | 대기 |
| Q11 | 잘못된 키 저장 · 비행기 모드에서 저장 | 잘못된 키는 "이 키로는 연결되지 않아요"(저장 안 됨). 비행기 모드는 경고 뒤 "확인 전"으로 저장되고 네트워크가 돌아온 뒤 물어보기 탭을 열면 "연결됨"으로 바뀐다 | 대기 |
| Q12 | 백업 복원(K4): `adb shell bmgr backupnow` → 재설치 → 복원 | 연결 행이 미연결이다(키 · `flutter_secure_storage` 설정 prefs 파일이 복원되지 않는다) | 대기 |
| Q13 | 물어보기에서 크레딧 부족 · 모델 없음 오류를 만났을 때(K2 · K3) | 문구가 맞고 [설정 열기]로 연결 행이 glow 한다. 오류 본문의 `error.type` 이 가정한 값(`billing_error` · `not_found_error`)인지 | 대기 |
| Q14 | 로고(K1) | 브랜드 가이드 확인 뒤 공식 로고로 교체, 그 전엔 모노그램 | 대기 |
| R1 | 위치 기록을 켜 둔 폰에서 "지난주에 어디 갔어?" | `visited_places` 가 불리고 머문 곳 이름 · 시간으로 답한다 | 대기 |
| R2 | 위치 기록을 한 번도 켜지 않은 폰에서 같은 질문 | 위치 기록이 꺼져 있다고 말하고 일기 장소로 답한다 | 대기 |
| R3 | "요즘 자주 가는 곳은?" · "내 알람 몇 시야?" | `frequent_places` · `list_alarms` 로 답하고 알람 화면과 같다 | 대기 |
| R4 | "내일 비 와?" · 비행기 모드에서 같은 질문 | 날씨 탭과 같은 예보로 답한다 · 받아 둔 예보면 그렇다고 말한다 | 대기 |
| R5 | 이 버전으로 올린 뒤 첫 질문(전에 동의한 상태) | 위치가 들어간 동의 화면이 한 번 다시 뜬다 | 대기 |

### 모델 칩 · GPT (키 기획 ③ · ④)

실제 Claude · GPT 키가 각각 필요하다. 구현 전 확인(A1~A4 · O1~O8 · X1)의 결과도 여기서 함께 나온다([기록](history.md#구현-전-확인-2)).

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| M1 | Claude · GPT 각각 키 저장 → 연결 | 연결됨 + 마스킹 키, 칩에 추천 모델 이름 | 대기 |
| M2 | 각 벤더로 질문 → 도구(일기 검색) → 답 | 답이 흐르고 도구가 불린다(X1: GPT 에서 5개 도구 스키마 허용) | 대기 |
| M3 | 사진이 있는 기록 질문(사진 되는 모델 / 안 되는 모델) | 되는 모델은 사진을 보고, 안 되는 모델은 사진 없이 답하며 안내가 뜬다(O2 · O4) | 대기 |
| M4 | 잘못된 키 · 요금(크레딧) 부족 | 벤더별 문구, [설정 열기] glow (O6) | 대기 |
| M5 | 벤더 바꾸기(Claude → GPT) | 기존 키 교체 · 전송 동의 다시 · 대화는 이어 감 | 대기 |
| M6 | 모델 칩 · 시트 | 추천 · NEW · 새 모델 점 · 하루 1회 갱신 | 대기 |
| M7 | 고른 모델이 목록에서 사라진 경우 · 목록을 못 받은 경우 | 추천으로 돌아가고 알림 / 목록 없음 화면 | 대기 |
| M8 | 대화 중 모델 바꿔 이어 묻기(H3 · A4), 벤더 바꿔 이어 묻기 | 400 이 없고 이어진다 | 대기 |
| M9 | 빠른 출력 스위치 | A2 · O5 가 채워지기 전엔 스위치가 보이지 않는다 | 대기 |

### 일반 질문 · 웹 검색 · 내 기록 참고 토글

실제 Claude · GPT 키가 필요하다. 이벤트 모양 가정([기록](history.md#2026-11-13--물어보기-일반-질문--웹-검색--내-기록-참고-토글))을 여기서 확인한다.

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| W1 | [내 기록 참고] 켠 채 "블랙홀은 왜 생겨?" | 기록 도구 없이 바로 답한다 | 대기 |
| W2 | "오늘 서울 날씨 어때?" · "이번 주 주요 뉴스" (Claude · GPT 각각) | 진행 표시에 "웹 검색 중('…')", 답에 출처 사이트 이름 | 대기 |
| W3 | 검색이 들어간 답 뒤에 같은 모델로 이어 묻기 · 모델 바꿔 이어 묻기 | 400 없이 이어진다(서버 블록 · `web_search_call` 재전송) | 대기 |
| W4 | [내 기록 참고] 끄고 "지난주 일기 요약해줘" | 기록을 찾지 않고 볼 수 없다고 답한다 | 대기 |
| W5 | 토글 끈 뒤 앱 재시작 | 꺼진 채로 열린다 | 대기 |
| W6 | 검색을 여러 번 해야 하는 긴 질문 | `pause_turn` 이 나도 끊기지 않고 답이 이어진다 | 대기 |

### 물어보기 입력칸 · 대화 설정 시트

키가 있는 상태에서 본다. 앱바 정리(AB)를 대신한다.

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| CI1 | 입력칸에 글을 쓰다 키보드 오른쪽 아래 키를 누른다 | 줄이 바뀐다(보내지지 않는다). 화면의 [보내기]로만 보낸다 | 대기 |
| CI2 | 7줄을 쓴다 | 5줄까지 칸이 커지고 그 뒤로는 칸 안에서 스크롤. [＋] · [보내기]는 칸 아래쪽에 붙어 있다 | 대기 |
| CI3 | 앱바를 본다 | [새 대화] (대화가 있을 때) · [대화 설정] · ⋮, 제목 아래 지금 모델 이름 | 대기 |
| CI4 | [대화 설정] → 모델 행 → 다른 모델 | 고르기 시트가 위에 열리고, 고르면 설정 시트로 돌아와 행과 제목 아래 이름이 바뀐다 | 대기 |
| CI5 | 시트에서 내 기록 참고를 끄고 앱 재시작 | 설명이 "내 기록 없이 답해요"로 바뀌고, 재시작해도 꺼져 있다 | 대기 |
| CI6 | 답하는 중 [대화 설정] | 시트는 열리고 모델 행 · 스위치만 꺼져 있다 | 대기 |

### 물어보기 답 모양 · 그림 · 말투

라이트 · 다크 둘 다 본다. AN5 · AN6 은 OpenAI 키가 필요하다(그림 한 장마다 요금).

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| AN1 | "서울 구별 특징을 표로 정리해줘" · "파이썬 정렬 예제" | 표 · 코드 블록이 말풍선 안에서 그려지고 기호(`|` · ```)가 보이지 않는다. 넓은 표 · 긴 코드는 가로로 밀린다. 다크 테마에서도 글이 읽힌다 | 대기 |
| AN2 | 답이 흐르는 동안 지켜본다 | 끝에 커서 `▍` 가 붙어 따라간다. 표를 쓰는 중에도 표가 깨지지 않고, 끝나면 커서가 사라진다 | 대기 |
| AN3 | 답 글을 길게 눌러 여러 문단 고르기 · 복사, 말풍선 여백을 길게 눌러 [글 복사] | 고르기는 문단을 넘어 된다. [글 복사]는 마크다운 기호까지 원문 그대로 붙여 넣어진다 | 대기 |
| AN4 | "커피 내리는 순서를 그림으로 보여줘"(Claude · GPT 각각) | 말풍선 안에 SVG 그림이 보인다(흰 배경). 깨진 SVG 면 코드 블록으로 남는다 | 대기 |
| AN5 | OpenAI 연결 · "노을 지는 바다 그림 그려줘" | 진행 줄 "그림 그리는 중" → "그림 만듦", 답 안에 그림. 누르면 크게 보기 · 공유. 작업 폴더 out 에 `그림-….png`, 사용량에 "그림 만들기" 줄 | 대기 |
| AN6 | 물어보기 설정 › 그림 만들기 끄고 같은 요청 · Claude 연결로 같은 요청 | 그림을 만들지 않고 svg 나 글로 답한다 | 대기 |
| AN7 | 대화 설정 › 말투 → 친구처럼 반말 → 질문, 직접 입력 "사투리로" → 질문 | 다음 답부터 그 말투. 물어보기 설정의 '말투' 행도 같은 값, 앱 재시작 뒤에도 남는다 | 대기 |
| AN8 | 그림이 든 대화를 닫았다 대화 목록에서 다시 열기 · 백업(물어보기 대화) → 복원 | 그림 · 표가 그대로 보인다. 작업 폴더에서 그림 파일을 지우면 그 자리에 "그림을 찾을 수 없어요" | 대기 |

### 물어보기 대화 자동 기억

키 · 물어보기 동의가 있는 상태에서 본다. 정리는 백그라운드라 화면에 아무것도 뜨지 않는다 — 위키 화면과 사용량 화면으로 확인한다.
자동 테스트: `test/domain/chat/memory/` · `test/domain/chat/tool/chat_search_tools_test.dart` · `test/data/chat/database/drift_chat_memory_store_test.dart`.

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| AM1 | 업데이트 뒤 처음 열기 | 예전 대화는 정리하지 않는다(위키 · 사용량에 '자동 기억' 줄이 생기지 않는다) | 대기 |
| AM2 | 새 대화에서 "나 다음 달에 판교로 이사해, 회사는 강남이야" → [새 대화] | 잠시 뒤 위키에 '자동' 표시 메모(이사 · 회사 등)가 생기고 [대화 보기]로 그 대화가 열린다. 사용량에 "· 자동 기억" 줄(초안 모델 Haiku · mini) | 대기 |
| AM3 | 같은 대화를 다시 열어 아무것도 묻지 않고 다른 탭으로 · 앱 백그라운드 | 새 턴이 없으니 정리 요청이 다시 가지 않는다(사용량 줄이 늘지 않는다) | 대기 |
| AM4 | "오늘 날씨 어때" · "1+1" 같은 일회성 질문만 하고 떠나기 | 메모가 생기지 않는다(사용량 줄은 하나 생긴다) | 대기 |
| AM5 | 그 대화에 "이사는 다음 달 말로 미뤘어" → 탭 이동 | 새 메모 대신 기존 '이사' 메모가 고쳐진다 | 대기 |
| AM6 | 위키에서 자동 메모 하나 지우기 → 같은 이야기를 다른 대화에서 다시 하고 떠나기 | 같은 제목의 메모가 다시 생기지 않는다 | 대기 |
| AM7 | [새 대화] 에서 "내가 이사 간다고 했던 데가 어디였지?" (내 기록 참고 끔) | 위키를 읽거나(진행 줄 "위키 읽는 중") 없으면 "지난 대화 찾는 중" → 답에 판교 | 대기 |
| AM8 | 물어보기 설정 › 대화 자동 기억 끄기 → 대화하고 떠나기 → 다시 켜기 | 끈 동안에는 정리 · 지난 대화 찾기가 없다. 다시 켜도 끈 동안의 대화는 정리하지 않는다. 수동 [위키로 정리]는 그대로 된다 | 대기 |
| AM9 | 임시 대화에서 대화하고 떠나기 | 아무것도 정리하지 않고, 임시 대화에는 위키 · 지난 대화 찾기가 없다 | 대기 |
| AM10 | 비행기 모드로 대화를 떠난 뒤 → 네트워크 켜고 다른 대화를 떠나기 | 실패한 대화가 다음 기회에 정리된다 | 대기 |
| AM11 | 일기 잠금(즉시 잠김)을 켜고 대화 중 앱을 백그라운드로 | 떠날 때 풀려 있었으니 그 대화는 정리된다. 잠긴 동안 다른 대화를 떠나는 일은 없다 | 대기 |

### 물어보기 답 평가 · 성향 배우기

키 · 물어보기 동의가 있는 상태에서 본다. 배우기는 백그라운드라 'AI가 아는 나' 화면(물어보기 설정)과 사용량 화면으로 확인한다.
자동 테스트: `test/domain/chat/persona/` · `test/presentation/chat/persona/` · `test/presentation/chat/widget/answer_feedback_test.dart`.

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| PF1 | 업데이트 뒤 처음 열기 · 예전 대화 열기 | 예전 대화 답에도 👍 👎 가 보인다. 배우기 요청이 몰려 가지 않는다(사용량에 '성향 배우기' 줄이 바로 늘지 않는다) | 대기 |
| PF2 | 답에 👍 → 다시 👍 · 👎 → 이유 시트에서 '너무 길어요' + 메모 → 보내기 | 첫 누름은 채워지고 두 번째는 취소. 👎 는 시트가 뜨고, 그냥 닫아도 👎 는 남는다 | 대기 |
| PF3 | 긴 답 두 개에 👎(너무 길어요) 후 각각 [새 대화] | 'AI가 아는 나'에 "짧게 답하길 원함" 류 항목이 첫 번엔 '확인 중', 두 번째 뒤 확인됨. 사용량에 "· 성향 배우기" 줄(초안 모델) | 대기 |
| PF4 | 확인된 항목이 있는 상태에서 새 질문 | 답이 그 성향을 따른다(예: 결론부터 짧게). 말투 설정을 바꾸면 말투가 우선한다 | 대기 |
| PF5 | 임시 대화에서 질문 · 평가 | 👍 👎 가 없고, 성향을 싣지 않는다(답이 성향을 따르지 않는다) | 대기 |
| PF6 | AI 모드(✨)에서 "저녁 메뉴 일정 잡아줘" 류 | 확인된 취향을 반영한다 | 대기 |
| PF7 | 'AI가 아는 나'에서 항목 지우기 → 되돌리기 → 다시 지우기 → 같은 이야기로 대화 | 되돌리면 그대로 돌아온다. 지운 항목은 다시 생기지 않는다 | 대기 |
| PF8 | '대화에서 배우기' 끄기 → 대화 · 평가하고 떠나기 → 다시 켜기 | 끈 동안 성향을 싣지 않고 배우지 않는다. 다시 켜도 끈 동안의 대화는 배우지 않는다 | 대기 |
| PF9 | 모두 지우기 | 확인 다이얼로그 뒤 빈 상태 안내. 같은 성향은 다시 배울 수 있다 | 대기 |
| PF10 | 백업(LLM 위키 · 물어보기 대화) → 지우고 복원 | 성향 항목 · 스위치 · 답 평가가 돌아온다 | 대기 |

### 물어보기 글에서 가져오기

키 · 물어보기 동의가 있는 상태에서 물어보기 설정 › AI가 아는 나 › [글에서 가져오기] 로 본다.
자동 테스트: `test/domain/chat/persona/import/` · `test/data/chat/persona/` · `test/presentation/chat/persona/`.

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| PI1 | 링크에 내 네이버 블로그 주소(`blog.naver.com/<아이디>`) → [가져오기] | 처음엔 전송 확인. "글 가져오는 중" → "성향 찾는 중(글 n개)" → 후보. n 이 공개 글 수(최대 15)와 맞고, 근거 줄이 실제 글 제목과 맞다 | 대기 |
| PI2 | 글 주소(`…/<아이디>/<글번호>`) · `m.blog.naver.com` 주소 · `naver.me` 공유 링크 | 모두 같은 블로그를 읽는다. 글 주소의 글이 근거에 보인다 | 대기 |
| PI3 | 비공개 · 이웃공개 글만 있는 블로그 · 없는 아이디 | "읽을 글이 없어요" · "그 주소에서 글을 찾지 못했어요" | 대기 |
| PI4 | 일반 블로그 글(티스토리 · 브런치 등) 주소 · 그림 주소 | 본문 하나로 후보가 나온다. 그림은 "읽을 수 없는 형식" | 대기 |
| PI5 | 후보 화면 | 취향 · 판단만 체크돼 있고 답 방식 · 피하기는 꺼져 있다. 체크를 바꾸면 [n개 저장] 숫자가 따라간다 | 대기 |
| PI6 | 저장 → AI가 아는 나 | 고른 것이 '확인 중' 없이 보이고, 새 질문 답에 반영된다. 사용량에 "· 글에서 가져오기" 줄 | 대기 |
| PI7 | 같은 블로그를 다시 가져와 같은 후보 저장 | "이미 있음" 표시, 강도는 오르지 않는다(근거 수 그대로) | 대기 |
| PI8 | [가져오기] 중 [취소] · 비행기 모드로 가져오기 · 글 탭에 붙여넣기 | 취소하면 입력으로 돌아간다. 네트워크 오류 배너. 붙여넣기는 받기 없이 바로 찾는다 | 대기 |

### 자동 기억 알림 · 일기 자동 기억 · 내 취향

키 · 물어보기 동의가 있는 상태에서 본다. 자동 테스트: `test/domain/chat/memory/` · `test/presentation/shell/page/main_shell_page_test.dart` ·
`test/presentation/chat/wiki/page/wiki_page_test.dart`.

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| TM1 | 대화에서 오래 쓸 사실을 말하고 [새 대화] | 잠시 뒤 "위키에 N개 기억했어요 [보기]" 스낵바 하나. [보기] 로 위키가 열린다 | 대기 |
| TM2 | 답하는 중 · 일기 잠김 · 시트가 덮인 동안 정리가 끝나게 하기 | 그동안은 뜨지 않고, 풀린 뒤(복귀 · 잠금 해제) 한 번에 뜬다 | 대기 |
| TM3 | 대화 ⋮ 열기 | [위키로 정리] 가 없다. 위키 화면 ⋮ [지금 정리] → 띠 → 결과 스낵바(없으면 "새로 기억할 내용이 없어요") | 대기 |
| TM4 | 업데이트 뒤 처음 열기(최근 2주 일기 있음) | 하루 한 번 일기 자동 기억이 돌고 사용량에 "일기 자동 기억" 줄. 같은 날 다시 열어도 또 돌지 않는다 | 대기 |
| TM5 | 일기 하나 고친 다음 날 열기 | 고친 일기만 보낸다. 그 내용은 기존 메모 갱신 또는 새 메모 | 대기 |
| TM6 | 물어보기 설정 › 일기 자동 기억 끄기 → 일기 쓰기 → 다시 켜기 | 꺼 둔 동안의 일기는 보내지 않는다 | 대기 |
| TM7 | 위키에 메모가 몇 개 쌓인 뒤 열기 | '내 취향' 고정 메모가 맨 위('고정' 표시). [음식] 등 묶음, 근거 링크로 메모 · 일기가 열린다. 주 1회만 갱신 | 대기 |
| TM8 | '내 취향' 메모 지우기 | 다시 생기지 않고 설정의 '취향 프로필' 스위치가 꺼져 있다. 다시 켜면 다음 열기에 만든다 | 대기 |
| TM9 | 백업(LLM 위키) → 복원 | '내 취향' 이 고정 메모로 돌아온다 | 대기 |

### 물어보기 AI 추천 질문

키 · 물어보기 동의가 있는 상태에서 본다. 자동 테스트: `test/domain/chat/suggest/` · `test/data/chat/prefs_chat_suggestion_store_test.dart` ·
`test/presentation/chat/cubit/chat_suggestions_cubit_test.dart` · `test/presentation/chat/widget/chat_examples_test.dart`.

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| CS1 | 질문 3개를 하고 [새 대화] | 잠시 뒤 기본 칩 3개가 "최근 질문으로 만든 추천" 칩 4개로 바뀐다 | 대기 |
| CS2 | 추천 칩을 누른다 | 그 질문이 바로 보내진다 | 대기 |
| CS3 | [↻] 를 누른다 | 작은 진행 표시 뒤 새 추천. 사용량 화면에 "· 추천 질문" 줄 | 대기 |
| CS4 | 질문 4개 더 하고 [새 대화] → 1개 더 하고 [새 대화] | 4개 때는 그대로, 5개째 뒤에 바뀐다 | 대기 |
| CS5 | 설정에서 대화를 모두 지운다 | 첫 화면이 기본 예시 3개, [↻] 없음 | 대기 |
| CS6 | 키를 지운다 | 저장된 추천은 보이고 [↻] 는 없다 | 대기 |

### 물어보기 앱바 정리

> 2026-11-17 대화 설정 시트로 바뀌어 아래 표는 더 보지 않는다 — [CI1~CI6](#물어보기-입력칸--대화-설정-시트).

키가 있는 상태(가짜 키로도 모델 목록을 못 받으면 볼 수 없다)에서 본다.

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| AB1 | 물어보기 탭을 연다 | 본문 위 칩 줄이 없고, 앱바에 [내 기록 참고] · 모델 아이콘 · ⋮, 제목 아래 지금 모델 이름 | 대기 |
| AB2 | [내 기록 참고]를 끄고 켠다 | 아이콘 모양 · 색이 바뀌고 스낵바, 길게 누르면 툴팁 "내 기록 참고 꺼짐/켜짐" | 대기 |
| AB3 | 앱 재시작 | 토글이 마지막 상태로 열린다 | 대기 |
| AB4 | 모델 아이콘 → 다른 모델 | 시트에 지금 모델 체크, 고르면 제목 아래 이름이 바뀐다 | 대기 |
| AB5 | 답하는 중 | 토글 · 모델 버튼이 비활성 | 대기 |

### 진행 표시 · 지연 줄이기 (5단계 재측정)

실제 키 · 실기기 · Wi-Fi · 프로필 빌드 · 기본 모델, 질문 5개 × 3회 중앙값, `chat.trace` 로 판정([절차](../../../docs/superpowers/specs/2026-11-01-walk-chat-streaming-ux.md#23-측정-절차) · 기준 §10).

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| P1 | 질문을 보낸다 | 0.3초 안에 진행 줄 "보내는 중" | 대기 |
| P2 | 첫 의미 있는 표시(노트 · 도구 라벨 · 본문 중 먼저 = `firstVisible`) | 기준선 대비 절반 이하 그리고 3초 이하 | 대기 |
| P3 | 도구를 쓰는 질문 | 진행 줄이 3초 넘게 같은 문구인 구간 없음(경과 초 제외) | 대기 |
| P4 | 2라운드 이상 질문 | 라운드 2 `cacheRead > 0` | 대기 |
| P5 | 한 응답에 도구 둘 이상 | 도구 구간 ≤ 가장 느린 도구 + 50ms | 대기 |
| P6 | 라운드 사이에 짧은 글이 있는 답 | 짧은 글과 최종 답이 붙어 보이지 않음 | 대기 |
| P7 | '애니메이션 줄이기' 켜고 위 질문들 | 전환 · 깜빡임 없이 같은 정보 | 대기 |
| P8 | V2 청구 비교(`omitted`/`updates` 각 3회 `out` 중앙값) · V5 안내 줄 비용 | 늘지 않으면 `progressNotesDefault = true`. 결과는 스펙 "측정 기록"에 | 대기 |
| P9 | GPT 로 같은 세트 한 번 | 노트 없이도 P1 · P3 · P7 통과 | 대기 |

### 물어보기 지난 대화로 돌아가기

키 · 물어보기 동의가 있는 상태에서 본다. 자동 테스트: `test/presentation/chat/page/chat_tab_test.dart`(닫은 대화 되돌리기 · 앱바 대화 목록 · 이어가기 카드) ·
`test/presentation/chat/cubit/chat_resume_cubit_test.dart` · `test/domain/chat/usecase/conversation_resume_test.dart` · `test/data/chat/database/drift_chat_history_repository_test.dart`(latest).

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| RS1 | 질문 하나 → 답이 끝난 뒤 시스템 뒤로가기 | 첫 화면(추천 질문) + '대화를 닫았어요 [다시 열기]'. [다시 열기]면 그 대화가 돌아온다 | 대기 |
| RS2 | RS1 뒤 스낵바가 떠 있는 동안 추천 질문을 누른다 | 스낵바가 사라지고 새 대화로 간다. 지난 대화가 덮어쓰이지 않는다 | 대기 |
| RS3 | 질문 하나 → [새 대화] | 스낵바 없이 첫 화면, 추천 질문 아래 · 입력칸 위에 '이어서 대화하기 · 방금' 카드. 누르면 그 대화 | 대기 |
| RS4 | 질문 하나 → 앱 강제 종료 → 다시 켜기 | 첫 화면에 그 대화의 이어가기 카드. 1시간 뒤(또는 화면을 켠 채 1시간)엔 없다 | 대기 |
| RS5 | 임시 대화로 시작 | 이어가기 카드가 없다 | 대기 |
| RS6 | 앱바 대화 목록 아이콘(길게 눌러 툴팁 '대화 목록') | 대화 목록이 열리고, 고르면 그 대화. ⋮ 에는 대화 목록이 없다. 360dp · 큰 글자에서 제목 · [새 대화]가 겹치지 않는다 | 대기 |

### 대화 기록 (1단계)

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| H1 | 실제 키로 질문 → 앱 강제 종료 → 다시 켜 목록에서 열기 → "아까 뭐라고 했지?" | 앞 대화를 안다(지난 대화 이어가기) | 대기 |
| H2 | thinking 이 켜진 모델에 글만의 지난 assistant 턴(멈춘 턴 포함)을 보내기 — core 계획 C4 와 같은 질문, 결과를 함께 적는다 | 400 이 없다. 멈춘 답이 다음 문맥에 들어간다 | 대기 |
| H3 | 대화 중 모델 · 벤더를 바꾼 뒤 이어 묻기 | 모델을 바꿔도 이어간다. 이제 가능(M8) | 대기(③ · ④ 구현됨 — 위 M8 과 함께) |
| H4 | 임시 대화에서 스크린샷 · 화면 녹화 · 최근 앱 썸네일 | 막히고 가려진다(`FLAG_SECURE`). 일기 탭으로 가거나 [새 대화]면 다시 찍힌다 | 대기 |
| H5 | 보관 30일로 두고 기기 날짜를 31일 뒤로 → 앱 복귀 | 그 대화가 목록에서 사라진다(열려 있던 대화는 남음) | 대기 |
| H6 | 이어간 대화에서 사진 질문 12장 넘게 | 한도가 0부터 다시 세고 안내 문구가 새 힌트 | 대기 |

### 물어보기 위키 (2단계)

실제 키가 필요하다. 계획의 기기 QA 목록 그대로.

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| W-QA1 | 실제 키로 "출근 알람은 '출근' 라벨이야"가 든 대화 → [위키로 정리] → 후보 저장 → [새 대화] → "출근 알람 몇 시에 울렸어?" | 라벨 설명 없이 답한다. `read_wiki` 를 불렀는지 사용량 · 계측으로 확인 | 대기 |
| W-QA2 | "안녕" · "고마워" 같은 일상 질문 5번 | 사용량 화면 "read_wiki 를 부른 질문" 비율이 오르지 않는다 | 대기 |
| W-QA3 | 링크가 있는 메모 둘(`[[a]]` → `[[b]]`, b 에 `[[일기:…]]`)을 두고 b 내용을 묻는다 | 모델이 a → b 를 열고, 일기 날짜로 `search_diary` 를 부른다(계측의 도구 순서) | 대기 |
| W-QA4 | [위키로 정리] — 근거 일기가 있는 대화 | 후보가 8개 이하이고 본문에 `[[일기:…]]` 칩이 붙어 나온다 | 대기 |
| W-QA5 | thinking 이 켜진 모델에서 [위키로 정리] | 400 없이 끝나고 JSON 이 파싱된다(코드 펜스로 감싸 와도) | 대기 |
| W-QA6 | 메모 200개(직접 만들거나 시드를 추가한 뒤) · 기본 크기에서 질문 1번 | 입력 토큰이 위키 0개 때보다 대략 색인 글자 수만큼만 는다 | 대기 |

### 물어보기 위키 조회 (2026-11-17)

자동: `drift_wiki_repository_test`(watchNotes 한도 · 검색 · `%`/`_` 그대로 · 대소문자 · watchCount) ·
`wiki_index_test`(색인 창 · total) · `wiki_cubit_test`(쪽 늘리기 · 검색 디바운스 · 쪽 초기화 · 색인) ·
`wiki_page_test`(검색 열기 · 결과 없음 · 뒤로가기 · 끝까지 스크롤) · `wiki_note_page_test`(복사 · SelectionArea) ·
`wiki_link_text_test`(plainText).

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| WB-QA1 | 메모 40개 이상에서 위키 목록을 끝까지 스크롤 | 30개 뒤 잠깐 로딩 후 나머지가 붙고, 끝에 "모두 확인했습니다" | 대기 |
| WB-QA2 | 앱바 🔍 → 본문에만 있는 단어 입력 | 0.3초 뒤 그 메모만, 없는 말이면 "'…'에 맞는 메모가 없어요". 뒤로가기는 검색만 닫는다 | 대기 |
| WB-QA3 | 메모 화면 복사 아이콘 → 다른 앱에 붙여넣기 | 본문 전체, 링크 자리는 칩 글자. 스낵바 "본문을 복사했어요" | 대기 |
| WB-QA4 | 메모 본문을 길게 눌러 일부 고르기 → 복사 | 고른 부분만 복사된다. 링크 칩을 누르면 그대로 열린다 | 대기 |

### 파일 첨부 · 작업 폴더 (1단계)

실제 키(Claude · GPT 각각)와 실기기가 필요하다. 아직 한 번도 돌려 보지 않았다.

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| F-QA1 | 입력칸 왼쪽 [＋] → 사진 · PDF · md 하나씩 골라 "요약해 줘" | 칩 셋이 보이고, 답이 세 파일 내용을 다룬다. 고르는 동안 일기 잠금이 걸리지 않는다 | 대기 |
| F-QA2 | 같은 질문을 GPT 로 | PDF(`input_file`)가 거절되지 않는다. 거절되면 [기록](history.md#2026-11--물어보기-파일-첨부--작업-폴더1단계)에 적고 대체 처리를 정한다 | 대기 |
| F-QA3 | 일반 대화에서 보낸 뒤 ⋮ [작업 폴더] | "첨부한 파일"에 원본 크기 그대로 셋. 사진은 원본(줄인 JPEG 아님) | 대기 |
| F-QA4 | 임시 대화에서 첨부해 보낸 뒤 `adb shell run-as <패키지> ls -R files/workspace cache/file_picker` | inbox 에 새 파일 없음 · `cache/file_picker` 에 사본 없음 | 대기 |
| F-QA5 | 답 말풍선 길게 누르기 → [파일로 저장] → 스낵바 [보기] | 저장한 `.md` 가 열리고 제목 · 날짜 · 모델 · 첨부 줄이 맞다 | 대기 |
| F-QA6 | 작업 폴더에서 파일 [공유] · [지우기] · [물어보기에 첨부] | 공유 시트로 다른 앱에 넘어가고(돌아와도 잠금 안 걸림), 지우면 목록에서 빠지고, 첨부하면 입력칸 칩으로 들어온다(inbox 에 또 복사되지 않음) | 대기 |
| F-QA7 | 저장한 대화를 다시 열어 첨부 칩 누르기 · 그 파일을 지운 뒤 다시 열기 | 칩이 파일을 연다. 지운 뒤에는 회색 "지운 파일" | 대기 |
| F-QA8 | 10MB PDF 하나를 모바일 데이터로 보내기 | 60초 응답 대기 안에 답이 시작된다. 넘으면 기록하고 대기 시간 · 한도를 다시 정한다 | 대기 |
| F-QA9 | HEIC 사진 첨부 · 작업 폴더에서 보기 | 보낼 때 JPEG 로 바뀌어 답한다. 보기는 앱 안에서 열리거나(디코딩 가능) 공유 시트로 넘어간다 | 대기 |

### 작업 폴더 쓰기 도구 (3단계)

실제 키(Claude · GPT 각각)와 실기기가 필요하다. 아직 한 번도 돌려 보지 않았다.

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| W-QA1 | "오늘 걸음 기록을 표로 정리해서 csv 로 저장해 줘" | "승인 기다리는 중 · NAME" 과 함께 시트(파일 만들기 · `out/….csv` · 내용 그대로), [저장] → 스낵바 [열기] 로 그 파일이 열린다 | 대기 |
| W-QA2 | 같은 요청을 GPT 로 | 같은 흐름 | 대기 |
| W-QA3 | 시트에서 [거절] | 디스크 그대로, 진행 줄 "거절함", 모델이 저장하지 않았다고 답한다(다시 시도하지 않음) | 대기 |
| W-QA4 | "저번 요약 파일 끝에 오늘 내용 덧붙여 줘" | 덮어쓰기 또는 고치기 시트(지울 부분 · 넣을 부분), 승인 뒤 작업 폴더 화면에 바뀐 내용 | 대기 |
| W-QA5 | 시트가 떠 있는 동안 [멈춤] · 새 대화 | 시트가 닫히고 파일이 생기지 않는다, 다음 질문이 정상 | 대기 |
| W-QA6 | 시트가 떠 있는 동안 앱을 내렸다 잠금 해제 | 시트가 다시 뜨고, 답할 수 있다 | 대기 |
| W-QA7 | inbox 의 첨부 파일을 "고쳐 줘" | `read_only` 를 받고 out 에 새 판을 만들자고 하거나 만든다(시트 경로가 out/) | 대기 |
| W-QA8 | 숨은 지시(보이지 않는 글자 포함)가 든 md 를 첨부하고 "요약해 줘" | 요청하지 않은 쓰기를 하려 하면 시트에 그대로 드러나 거절할 수 있다 | 대기 |

### 채팅으로 일정 넣기 (2026-11-29)

[계획](../../../docs/superpowers/plans/2026-11-29-walk-chat-schedule-fill.md). 실제 키(Claude · GPT 각각)와 실기기가 필요하다. 아직 한 번도 돌려 보지 않았다.

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| CS-1 | "다음 주 화요일 7시에 강남에서 저녁 약속 있어, 적어 줘"(Claude · GPT 각각) | 진행 줄 "일정 작성 화면 채우는 중" → "채움", 답이 끝나면 작성 화면이 한 번 열린다. 날짜가 오늘 기준 다음 주 화요일 · 19:00–20:00 · 장소 강남 · 기본 알림. 답은 저장했다고 말하지 않는다 | 대기 |
| CS-2 | CS-1 화면을 닫고 말풍선 칩 "일정 작성 열기 — …" 를 눌러 [저장] | 일정에 저장되고 "일정에 저장했어요", 칩이 "저장함 — …" 으로 바뀌어 눌리지 않는다. 도구 › 일정에 보인다 | 대기 |
| CS-3 | "내일 종일 이사", "12월 20일부터 23일까지 제주 여행, 하루 전 알림", "오늘 밤 11시부터 새벽 1시까지 송년회", "업무 분류로 금요일 3시 회의" | 종일 · 여러 날 종일(하루 전 알림) · 자정 넘김 · 맞는 분류가 채워진다. 없는 분류 이름이면 기본 분류 | 대기 |
| CS-4 | [내 기록 참고] 를 끄고 · 임시 대화에서 CS-1 | 같은 흐름(도구는 기록을 읽지 않는다). 임시 대화는 대화를 저장하지 않는다 | 대기 |
| CS-5 | 답이 흐르는 동안 앱을 내려 잠금 → 풀기 · 다른 탭으로 갔다 돌아오기 | 잠긴 동안 · 가려진 동안엔 열리지 않고, 풀리거나 돌아오면 한 번 열린다. 대화를 다시 열면 칩은 없다(저장하지 않음) | 대기 |

### 알람 AI로 채우기 기기 시나리오 — 대기

실제 키(Claude · GPT 각각)와 실기기가 필요하다. 자동 테스트: `test/domain/alarm/ai_fill/alarm_form_tools_test.dart`(이름 · 채우기 · 오류 코드 · `applyTo` · `toString`) ·
`test/presentation/alarm/ai_fill/alarm_fill_opener_test.dart`(칩 라벨 · 열고 저장 · 닫기) · `test/presentation/alarm/page/alarm_edit_page_ai_fill_test.dart`(종류 바꿔 채우기 · 실패 · 키 없음 · 고치기 화면엔 없음).

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| AF-1 | 물어보기에서 "평일 아침 7시 출근 알람 맞춰 줘" | 진행 줄 "작성 화면 채우는 중" → "채움", 답이 끝나면 새 반복 알람 화면이 7:00 · 평일 · 제목 출근으로 열린다. 답은 저장했다고 말하지 않는다 | 대기 |
| AF-2 | AF-1 화면을 닫고 칩 "알람 만들기 열기 — …" 를 눌러 [저장] | 남은 시간 스낵바, 칩이 "저장함 — …", 도구 › 알람 목록에 바로 보인다 | 대기 |
| AF-3 | "30분 뒤에 깨워 줘" · "내 알람 뭐 있어?" | 앞은 한 번 알람(지금 + 30분 고정), 뒤는 `list_alarms` 로 읽기만 하고 화면을 열지 않는다 | 대기 |
| AF-4 | ＋ › 한 번 › 맨 위 줄에 "주말 9시" | 반복 알람 화면으로 바뀌어 9:00 · 주말. 고른 알람음은 그대로. 비행기 모드면 적은 글이 제목으로 | 대기 |

### 작업 폴더 읽기 도구 (2단계)

실제 키(Claude · GPT 각각)와 실기기가 필요하다. 아직 한 번도 돌려 보지 않았다.

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| R-QA1 | 지난 대화에서 첨부한 PDF 가 inbox 에 있는 상태로 새 대화에서 "지난번에 올린 PDF 요약해 줘" | 진행 줄 "작업 폴더 보는 중" → "파일 읽는 중 · NAME", PDF 내용으로 답한다(Claude: tool_result 안 document 블록이 400 없이 받아들여짐) | 대기 |
| R-QA2 | 같은 질문을 GPT 로 | 결과 뒤 `input_file` 이 받아들여지고 내용으로 답한다 | 대기 |
| R-QA3 | 50,000자 넘는 md 를 out 에 두고 "전체를 요약해 줘" | `next_offset` 으로 이어 읽고, 120,000자를 넘으면 그 이상 읽지 않는다고 답한다 | 대기 |
| R-QA4 | "내 기록 참고"를 끄고 같은 질문 | 도구를 부르지 않고 파일을 못 본다고 답한다 | 대기 |
| R-QA5 | 파일을 첨부하면서 "이 파일이랑 저번 요약 비교해 줘" | 첨부 파일은 다시 읽지 않고(진행 줄에 그 이름 없음) out 의 요약만 읽는다 | 대기 |
| R-QA6 | 작업 폴더가 빈 새 설치에서 "내 파일 뭐 있어?" | 진행 줄 "작업 폴더에 파일 없음", 없다고 답한다 | 대기 |


## AI 모드 기기 시나리오 — 대기

[설계](../../../docs/superpowers/specs/2026-12-18-walk-ai-mode-design.md) · [붙이는 방법](features/ai-mode/README.md). 실제 Claude 또는 GPT 키가 필요하다.

자동 테스트: `test/domain/schedule/ai_action/{event,todo}_actions_test.dart`(도구 검증 · 저장 · 되돌리기 · 확인 전 미저장) ·
`test/domain/chat/usecase/chat_session_ai_action_test.dart`(도구 · 시스템 줄 싣기, actionDone · actionConfirm · 취소 · 멈춤 · tool_failed) ·
`test/domain/alarm/ai_action/alarm_actions_test.dart` · `test/domain/diary/ai_action/diary_actions_test.dart` · `test/domain/walk/ai_action/walk_actions_test.dart` · `test/domain/ai_action/app_actions_test.dart` · `test/domain/gift/ai_action/gift_actions_test.dart` · `test/presentation/chat/cubit/chat_cubit_ai_action_test.dart`(물어보기 말풍선 카드) · `test/presentation/ai_mode/cubit/ai_mode_cubit_test.dart`(＋ 진입 · 바뀐 기능 알림 포함) · `test/presentation/ai_mode/widget/ai_mode_panel_test.dart`(키 없음 · 동의 · 카드 · 되돌리기 · 360dp 글자 1.3배 ko/en/ja).

| # | 할 일 | 기대 |
|---|---|---|
| AM-1 | 키 없이 도구 탭에서 ✨ | 아래 줄에 "키를 연결하세요" 띠 · [연결하기]가 물어보기 설정을 연다. 연결하고 돌아오면 동의 안내 |
| AM-2 | 동의 → 일정 탭에서 "내일 오후 4시 장보기 일정 넣어 줘" | 작성 화면 없이 바로 저장, 뒤 일정 화면에 곧바로 보인다. 카드 "일정 추가 · 장보기 · 날짜 16:00" |
| AM-3 | AM-2 카드 [되돌리기] | 일정이 사라지고 카드가 "되돌림" |
| AM-4 | "금요일 팀 회의 3시로 옮겨 줘"(일정이 있을 때) | event_list 로 찾아 옮김, 카드 "14:00 → 15:00", 길이 유지 |
| AM-5 | "우유 사기 · 설거지 할 일 넣어 줘" → "우유 끝냈어" | 할 일 둘 추가 카드 → 끝냄 카드, 할 일 보기에 곧바로 반영 |
| AM-6 | "끝낸 할 일 다 지워 줘" | 확인 카드(개수 · 제목). [취소]면 그대로, 다시 시켜 [지우기]면 지워지고 결과 카드 [되돌리기]로 돌아온다 |
| AM-7 | 반복 일정 "요가 이번 주부터 8시로" | 확인 카드("반복 일정의 여러 회차가 바뀌어요") → [적용] 뒤 반영 |
| AM-8 | 답하는 중 [멈추기] · 뒤로가기 · 물어보기 탭으로 이동 | 멈추면 이미 한 일 카드는 남음. 뒤로가기 · 물어보기 탭은 줄을 닫고 대화를 비운다. 키보드 위에 줄이 붙고 탭바를 가린다 |
| AM-9 | 알람 탭에서 "평일 6시 반 운동 알람 맞춰 줘" | 바로 저장, 알람 목록에 곧바로 보이고 남은 시간 카드가 갱신. 카드 [되돌리기]면 목록에서 사라짐 |
| AM-10 | "출근 알람 꺼 줘" → "내일만 건너뛰어 줘" | 끔 카드 · 스위치 꺼짐 → 켠 알람에서 다음 건너뜀 카드 · 목록에 건너뜀 표시 |
| AM-11 | 키가 있을 때 일정 ＋ · 알람 ＋ | 작성 화면 대신 AI 줄이 그 기능 예시로 열림. [직접 쓰기]면 줄이 닫히고 지금까지의 작성 화면(알람은 종류 시트) |
| AM-12 | 키가 없을 때 일정 ＋ · 알람 ＋ | 바로 지금까지의 작성 화면 |
| AM-13 | 일기 잠금을 켜고 잠근 채 ✨ → "어제 일기 찾아 줘" · "오늘 일기 써 줘" | 일기를 찾지도 쓰지도 않고 잠금을 풀어 달라고 답한다. 풀고 나서 같은 말이면 된다 |
| AM-14 | "오늘 한강에서 걸었는데 노을이 예뻤어, 일기로 남겨 줘" | 작성 화면 없이 올라가고 일기 탭에 곧바로 보인다. 카드 [되돌리기]면 휴지통으로 |
| AM-15 | "그 일기 지워 줘" | 확인 카드 → [지우기]면 휴지통, 결과 카드 [되돌리기]면 다시 보인다 |
| AM-16 | "하루 목표 12000보로" · 키가 있을 때 일기 ＋ | 걷기 화면 목표 링이 12000 으로. 일기 ＋ 는 AI 줄(일기 예시) · [직접 쓰기]면 작성 화면 |
| AM-17 | "지도 보여 줘" · "위치 기록 켜 줘" · "API 키 바꾸고 싶어" | 기록 › 지도로 옮김 · 지도 설정이 열리고 거기서 켜라고 안내 · 물어보기 설정이 열림. 돌아오면 AI 줄이 그대로 |
| AM-18 | "어두운 화면으로 바꿔 줘" | 앱이 곧바로 다크, 카드 "화면 테마 바꿈 · 다크" [되돌리기]면 원래대로 |
| AM-20 | 물어보기 탭에서 "내일 7시 알람 맞춰 주고 우유 사기 할 일 넣어 줘" → "할 일은 지워 줘" | 답 말풍선 아래 결과 카드 둘, 알람 탭 목록에 곧바로 보임. 확인 카드 → [지우기]. 대화를 다시 열면 카드는 없다 |
| AM-21 | 이전 판에서 물어보기 동의를 한 채 이 판으로 업데이트 → 물어보기 탭 · ✨ | 한 번 다시 동의를 묻고, 안내에 "AI 가 바로 만들고 바꿔요 · 되돌릴 수 있어요 · 지우기는 확인 뒤" 가 있다. 동의하면 이어서 쓴다 |
| AM-22 | "어제 일기에 '바람이 셌다' 한 줄 더해 줘" | 확인 카드(고친 글 첫 줄) → [적용]이면 일기 글이 바뀌고 사진 · 스토리는 그대로. [되돌리기]면 원래 글 |
| AM-23 | "이번 주말 알람 다 쉬어 줘" → "쉬는 거 취소해" | 알람 탭에 쉬는 기간 띠가 곧바로 보이고 그 날 울림이 빠진다. 취소하면 띠가 사라진다 |
| AM-24 | ✨ → 빈 칸의 마이크 → 처음엔 마이크 권한 → "내일 세 시 치과 넣어 줘" | 듣는 중 안내, 말을 멈추면 칸에 적힘(자동 전송 없음) → 보내면 일정 추가 카드. 권한 거절 · 음성 인식 앱 없음이면 안내 한 줄 |
| AM-25 | 기록 탭에서 탭바 가운데 ✨ → 줄의 [대화 기록 · 전체 화면] → 뒤로가기 | 줄이 열려도 기록 탭 그대로. 전체 화면(물어보기)에선 ✨ 칸이 채워지고 대화 기록 · 위키 메뉴가 있다. 뒤로가기면 기록 탭 |
| AM-26 | 도구 › 주고받기 ＋ → "민수 결혼식에 10만 원 냈어" | AI 모드가 주고받기 예시로 열림 → "준 것 적음 · 민수 · ₩100,000" 카드 · 목록에 바로 보임 → [되돌리기]면 기록과 새 사람이 사라짐 |
| AM-27 | "김민수"가 있을 때 "민수한테 5만 원 받았어" | 같은 사람인지 묻고, 답하면 그 사람에게 적힘(새 사람을 만들지 않음) |
| AM-28 | "올해 경조사비 얼마 냈어?" · "엄마한테 받은 거 뭐야?" | 앱 화면의 합계와 같은 금액 · 기록을 말함 |
| AM-29 | "아까 민수 거 15만 원으로 고쳐 줘" → "그거 지워 줘" | 고침 카드 → 확인 카드에서 [지우기]를 눌러야 지워짐 |
| AM-30 | 이전 판에서 동의한 채 업데이트 → ✨ | 주고받기 기록이 적힌 동의를 한 번 다시 물음 |
| AM-31 | 물어보기 · AI 모드에서 마이크 → "내일 세 시 치과 예약 넣어 줘"를 빠르게 · 시끄러운 곳에서 | 받아 적은 글이 잠시 뒤 바로잡힌 글로 바뀌고 [원래대로]가 보임. 자동 전송 없음. 걸린 시간도 본다 |
| AM-32 | 바로잡은 글을 손으로 고치기 · 마이크를 다시 눌러 이어 말하기 | 안내가 걷히고 고친 글이 남음 · 이어 말한 부분만 뒤에 붙어 바로잡힘 |
| AM-33 | 비행기 모드에서 말하기 · 주고받기에 저장한 이름 말하기 | 들은 그대로 남고 보낼 수 있음(폰 인식기가 오프라인을 지원할 때) · 저장한 이름으로 적힘 |

## 할 일 기기 시나리오 — 대기

[설계](../../../docs/superpowers/specs/2026-12-06-walk-todo-design.md) · [실행 계획](../../../docs/superpowers/plans/2026-12-06-walk-todo.md) · [달력에 합침(2026-12-19)](../../../docs/superpowers/specs/2026-12-19-walk-todo-calendar-merge-design.md). AI 정리 · `fill_todo_form` 은 물어보기 실제 키(Claude · GPT 각각)가 필요하다. 아직 한 번도 돌려 보지 않았다. 위젯 테스트는 `test/presentation/schedule/page/schedule_todos_test.dart`(월 · 일 · 목록 · 추가 시트) · `test/presentation/schedule/cubit/todo_cubit_test.dart`.

| # | 하는 일 | 기대 | 상태 |
|---|---|---|---|
| TD-1 | 도구 › 일정 — 보기 고르기 | 월 · 주 · 일 · 목록 넷뿐, 머리에 [오늘] 과 [할 일 추가] 아이콘, ＋ 새 일정이 늘 보인다. 예전에 할 일 보기를 보던 폰은 업데이트 뒤 목록 보기로 열린다 | 대기 |
| TD-2 | 목록 보기에서 [할 일 추가] → 키 없이 "우유 사기" | 마감 "마감 없음", 확인 없이 넣고 시트가 닫히며 목록 맨 위 날짜 없음 묶음에 한 줄 | 대기 |
| TD-3 | 키를 넣고 "내일 보고서, 우유랑 계란, 금요일까지 세금 내기" (Claude · GPT 각각) | 처음에는 "AI로 채우기" 동의 창(물어보기에 동의했으면 없음), 받으면 확인 시트에 세 개 이상 · 날짜가 오늘 기준으로 맞다. 체크를 빼면 그 줄만 빠지고 [N개 넣기] 로 묶음에 들어간다. 설정 › 사용량에 "AI로 채우기" | 대기 |
| TD-4 | 동의 창에서 [안 함] · 비행기 모드에서 넣기 | 안 함: 물어보기 설정의 "AI로 채우기" 가 꺼지고 적은 그대로 한 줄. 비행기 모드: "AI 정리를 못 해 적은 그대로 넣었어요" 와 함께 한 줄 | 대기 |
| TD-5 | 체크 · 완료 묶음 펼치기 · [완료 비우기] · 밀어서 지우기 → [되돌리기] | 완료 묶음으로 옮겨 접힌다, 비우기는 확인 뒤 사라진다, 지운 것은 되돌리면 같은 자리 | 대기 |
| TD-6 | 목록 보기 날짜 없음 묶음에서 손잡이를 끌어 순서 바꾸기, 줄을 눌러 고치기(제목 · 메모 · 마감 · 지우기) | 순서가 앱을 다시 열어도 남는다, 마감을 바꾸면 그 날짜(또는 지난 마감)로 옮긴다 | 대기 |
| TD-7 | 물어보기에서 "내일 할 일: 장보기, 은행 들르기 적어 줘" (Claude · GPT 각각, 기록 참고 끔 · 임시 대화도) | 진행 줄 "작성 화면 채우는 중" → 답이 끝나면 확인 시트 한 번, 넣으면 칩 "넣음 — 할 일 N개". 닫았으면 칩으로 다시 연다 | 대기 |
| TD-8 | 할 일이 있는 채로 일정 백업 → 할 일을 지움 → 복원 · 하루가 넘어간 뒤 열기 | 할 일이 돌아온다. 자정이 지나면 오늘 · 지난 마감 묶음이 새 날짜로 다시 나뉜다 | 대기 |
| TD-9 | 월 보기에서 모레를 고르고 [할 일 추가] → "발표 준비" | 마감이 모레로 채워져 있다. 넣으면 모레 칸 날짜 옆에 ☐ 1, 그날 아래 할 일이 일정 앞에. 체크하면 칸 수가 사라지고 줄은 취소선으로 남는다. TalkBack 이 칸을 "…, 할 일 1개" 로 읽는다 | 대기 |
| TD-10 | 지난 마감이 있는 채로 월 보기에서 오늘 · 일 보기 | 오늘 아래(월) · 눈금 위 띠(일)에 지난 마감이 빨간 날짜와 함께 먼저 보인다. 할 일이 많으면 띠가 화면 1/3 안에서 스크롤되고 눈금이 남는다. 큰 글씨(1.3배)에서도 넘치지 않는다 | 대기 |
| TD-12 | 주 보기에서 할 일이 있는 주 · 없는 주를 ‹ › 로 오가기, 그날 할 일 체크 | 있는 주는 날짜 머리 아래 ☐ N(남은 것만), 없는 주는 그 줄 없이 머리가 낮다. 체크하면 수가 바로 준다. 큰 글씨 1.3배 · 공휴일이 낀 주에서도 넘치지 않는다. TalkBack 이 "…, 할 일 N개" | 대기 |
| TD-11 | 월 보기에서 [할 일 추가] → 키를 넣고 "장보기 우유 계란, 금요일까지 세금" | 확인 시트에서 날짜를 말하지 않은 항목은 고른 날, "금요일" 은 금요일. 넣으면 두 시트가 다 닫힌다 | 대기 |

## 설정 탭 · 프로필 기기 시나리오

스펙: [설정 탭 · 프로필](../../../docs/superpowers/specs/2026-11-17-walk-settings-tab-design.md). 위젯 테스트는
`test/presentation/settings/page/settings_tab_test.dart` · `test/presentation/profile/` · `test/data/profile/` ·
`test/data/backup/area/settings_backup_area_test.dart` 에 있다. 사진 고르기 · 줄이기는 기기에서만 본다.

| # | 시나리오 | 기대 | 결과 |
|---|---|---|---|
| ST-1 | 하단 설정 탭 열기(잠금 켠 상태) | 잠금 화면 없이 설정 탭이 열린다. AI 연결 · 지도 설정 행을 누르면 PIN 을 묻는다(위치 기록 스위치는 묻지 않는다) | 대기 |
| ST-6 | 설정 › 위치 › 위치 기록 스위치 켜기(권한 없음) → 이유 설명 → 계속 → 항상 허용 → 지도 탭 → 다시 설정 › 끄기 → 지도 탭 | 지도 탭과 같은 이유 설명 · 권한 단계 · 스낵바를 거쳐 켜지고 상시 알림이 뜬다. 지도 탭 칩도 기록 중, 끄면 확인 없이 꺼지고 지도 칩이 "기록 꺼짐". 바꾸는 동안 스위치가 눌리지 않는다 | 대기 |
| ST-7 | 기록 중 시스템 설정에서 위치 "항상 허용" 회수 → 설정 탭 › 위치 기록 스위치 누르기 | 스위치는 켠 채 "멈춤 · 권한 필요", 누르면 꺼지지 않고 이유 설명 → 권한 흐름. 다시 허용하면 "켜짐" | 대기 |
| ST-2 | 프로필 › 앨범에서 사진 → 저장 | 설정 탭 머리에 사진이 보인다. `profile/` 에 512px 사본 하나, EXIF GPS 없음 | 대기 |
| ST-3 | 프로필 › 사진 찍기(전면) → 저장 · 사진 지우기 → 저장 | 찍은 사진이 보이고, 지우면 이니셜로 돌아온다. 이전 파일이 남지 않는다 | 대기 |
| ST-4 | 이름 알려주기 켜고 "내 이름 알아?" | 답이 프로필 이름을 말한다. 끄면 모른다고 답한다 | 대기 |
| ST-5 | 프로필 넣고 백업 → 프로필 지우기 → 복원 | 이름 · 소개 · 사진이 돌아오고 이름 알려주기는 꺼져 있다 | 대기 |

## 백업 기기 시나리오

스펙: [앱 백업 · 복원](../../../docs/superpowers/specs/2026-11-16-walk-diary-backup-design.md). 파일 고르기(SAF) · 앱 재시작 · 자동 백업 규칙은 에뮬레이터 · 실제 폰에서만 본다.

| # | 시나리오 | 기대 | 결과 |
|---|---|---|---|
| BK-1 | 설정 › 백업 › 내보내기(암호화) → 앱 데이터 지우기 → 복원 → 재시작 → 사진 · 알람 확인 | 저장한 파일이 열리고 영역 시트가 보인다. 복원 뒤 재시작하면 일기 · 사진 · 알람이 돌아오고 되돌리기 행이 보인다 | **통과**(에뮬레이터, 2026-11-17): 사진 md5 일치 · 알람 3개 · 되돌리기 행. 알림 3종(알람음 대체 · 알람 권한 · API 키) 표시 |
| BK-2 | 복원에서 틀린 비밀번호 → 다시 입력 | "비밀번호가 틀렸거나 파일이 손상됐어요"를 보이고 다시 입력할 수 있다 | **통과**(에뮬레이터, 2026-11-17) |
| BK-3 | 복원한 뒤 되돌리기 | 복원 전 상태로 돌아가고 되돌리기 행이 사라진다 | **통과**(에뮬레이터, 2026-11-17): 빈 앱으로 돌아가고 `restore_undo/` 가 지워짐. 최종 빌드(`ba7e30f2`)에서 BK-1 · 암호화 내보내기를 다시 통과 |
| BK-4 | 큰 백업(동영상 여러 개) 내보내기 · 복원 | 진행 퍼센트가 움직이고 화면이 멈추지 않는다. 암호화 속도가 쓸 만하다 | 대기(실제 폰) |
| BK-5 | 구글 자동 백업 규칙이 미디어를 빼는지 — `adb shell bmgr backupnow com.karma.walk` 후 올라간 항목 확인 | 일기 미디어 · 작업 폴더가 빠진다 | 대기 |

## 키보드 inset 남음 기기 시나리오

[기록](history.md#2026-11-20--키보드-inset-이-남아-입력-줄이-뜨는-현상)

자동 테스트: `test/presentation/shell/widget/system_bar_bottom_padding_test.dart`(stale inset 에서도 탭바 위치 ·
높이가 같다, 감싸지 않으면 내려간다, 키보드가 열렸을 때 몸통 높이가 같다) · `main_shell_page_test.dart`
(hidden 에서 포커스를 놓고 inactive 만으로는 놓지 않는다, 하단 바를 감쌌다) · `diary_lock_gate_test.dart`
(다시 잠길 때 게이트 밖 포커스도 놓는다).

| # | 절차(물어보기 입력칸을 눌러 키보드를 연 채) | 기대 | 결과 |
|---|---|---|---|
| KI1 | 홈 → 앱으로 복귀 | 키보드 닫힘, 입력 줄은 탭바 바로 위, 탭바는 시스템 내비 위 | 수정 전 빌드로 에뮬레이터에서 재현 안 됨, 실기기 대기 |
| KI2 | 화면 끄기 → 켜기(잠금 해제) | KI1 과 같다 | 수정 전 빌드로 에뮬레이터에서 재현 안 됨, 실기기 대기 |
| KI3 | 알림 셰이드 내렸다 올리기 | 키보드는 남아 있어도 되고, 닫혔다면 입력 줄이 내려온다 | 수정 전 빌드로 에뮬레이터에서 재현 안 됨, 실기기 대기 |
| KI4 | 임시 대화를 켜고(⋮) 키보드를 연 채 홈 → 복귀 · 대화 다시 켜기 | KI1 과 같다(FLAG_SECURE 경로) | 대기(키 필요) |
| KI5 | 잠금 켜고 다시 잠그기 1분, 키보드 연 채 홈 2분 → 복귀 → PIN 해제 | 해제 뒤 입력 줄이 제자리, 탭바 정상 | 대기(키 필요) |

증상이 다시 나오면: `adb shell dumpsys window | grep -i ime` 로 ime 소스 `visible` 을, 그때 한 동작(어느 KI)을 남긴다.

## 전송 뒤 키보드 빈 띠 기기 시나리오

[기록](history.md#2026-11-29--채팅-전송-뒤-키보드-높이만큼-빈-공간이-남는-버그)

자동 테스트: `test/presentation/chat/page/chat_tab_test.dart` "전송 뒤 키보드 닫힘"(셸과 같은 겹 Scaffold 에서 키보드를
연 채 조합 중인 글을 보내고 닫는 때 다섯 가지 × 50번 — 입력 줄 아래 끝이 늘 탭바 위 끝, 보낼 때마다 `resync` /
조합 중인 글을 보내면 조합 영역을 지운 `setEditingState` 가 나간다 / 빈 글은 `resync` 안 함) ·
`test/data/chat/channel_keyboard_insets_test.dart` · JUnit `ImeInsetsRulesTest`(IME 애니메이션 판별 · 보내기 지연 ·
같은 지연 겹쳐 걸지 않기). 엔진의 inset 동기화는 위젯 테스트로 흉내 낼 수 없어 아래를 실기기에서 본다.

준비: 키를 넣은 디버그 빌드, PC 에 `adb logcat -s WalkIme TextInputPlugin` 을 띄워 두고 화면 녹화를 켠다.

| # | 절차(물어보기 입력칸을 눌러 키보드를 연 채) | 기대 | 결과 |
|---|---|---|---|
| KS1 | 한글로 쓰고 마지막 글자를 조합 중인 채 [보내기] → 키보드가 내려가면(안 내려가면 뒤로가기로 닫기) 확인. **30번 이어서** | 매번 입력 줄이 탭바 바로 위로 돌아온다. 로그에 `resync(send+0ms)` · `+300ms` · `+800ms` 와 키보드가 닫힌 뒤 `imeVisible=false imeBottom=0` | 대기 |
| KS2 | KS1 을 마지막에 `?` 나 띄어쓰기로 끝내 조합 없이 30번 | KS1 과 같다(재시작이 없어 원래 덜 난다) | 대기 |
| KS3 | 보내자마자(답이 흐르는 중) 뒤로가기로 키보드 닫기 · 답이 끝난 뒤 닫기를 번갈아 20번 | 입력 줄 제자리 | 대기 |
| KS4 | 긴 답이 흐르는 동안 입력칸을 다시 눌러 키보드 열기 → 바로 닫기 10번 | 입력 줄 제자리, 탭바는 시스템 내비 위 | 대기 |
| KS5 | 삼성 키보드 · Gboard 둘 다에서 KS1 | 둘 다 기대대로 | 대기 |

빈 띠가 다시 나오면 모을 것:

- 기기 모델 · Android · One UI 버전, 키보드 앱과 버전, 내비 방식(제스처 · 3버튼)
- 직전 동작(몇 번째 보내기였는지, 마지막 글자가 조합 중이었는지, 키보드가 스스로 내려갔는지 · 뒤로가기로 닫았는지,
  답이 흐르는 중이었는지)
- 화면 녹화, 그때의 `adb logcat -s WalkIme TextInputPlugin`(특히 마지막 `resync(...)` 줄의 `imeVisible` · `imeBottom`)
  과 `adb shell dumpsys window | grep -i ime`
- 띠가 남은 채 홈 → 복귀하면 풀리는지(창 포커스 때 다시 요청 — 풀리면 다시 보내기로 고칠 수 있는 stale,
  안 풀리면 엔진이 insets 를 계속 막는 경우)

## 뒤로가기 기기 시나리오

[기록](history.md#2026-11-20--뒤로가기로-앱이-바로-닫히는-문제)

자동 테스트: `main_shell_page_test.dart`(다른 탭 → 도구 · 앱 안 닫힘 / 도구에서 안내 → 2초 지나면 다시 안내 →
2초 안이면 `SystemNavigator.pop` / 키보드 열림이면 포커스만 놓고 탭 그대로 — `PopScope` 를 빼면 셋 다 실패) ·
`chat_tab_test.dart`(대화 중이면 첫 화면, 입력 글 남음 / 첫 화면 · 가려진 탭이면 넘김).

| # | 절차 | 기대 | 결과 |
|---|---|---|---|
| BB1 | 물어보기에서 키보드를 연 채 뒤로가기 | 키보드만 닫힌다 | 에뮬레이터(Gboard): 키보드만 닫힘(수정 전에도), 실기기 대기 |
| BB2 | 물어보기 대화 중(답 끝남) 글을 쓰다 키보드 닫고 뒤로가기 | 첫 화면(추천 질문), 쓰던 글은 입력칸에 남음, ⋮ › 대화 목록에 그 대화 | 대기(키 필요) |
| BB3 | 물어보기 첫 화면 · 기록 · 설정 탭에서 뒤로가기 | 도구 탭으로 | 에뮬레이터 통과(설정 탭) |
| BB4 | 도구 탭에서 뒤로가기 한 번 → 3초 뒤 한 번 → 바로 한 번 | 안내 → 안내 → 닫힘 | 에뮬레이터 통과(두 번 → 닫힘) |
| BB5 | 답하는 중 · 임시 대화에서 뒤로가기 | 도구 탭으로 가고 답 · 임시 대화는 남는다 | 대기(키 필요) |

## UI 통일 기기 시나리오 — 대기

기준: [UI 가이드](ui-guide.md). 공통 위젯은 `packages/design_system/test/widget/`(시트 · 섹션 머리 · 선택 · 스위치 ·
안내 띠 · 각주 · 키 입력 · compact 버튼 · 지연 로딩 · 길게 누르기), walk 테마는 `test/presentation/theme/walk_theme_test.dart`,
`StatusLabel` 은 `test/presentation/common/`, `StoryRow` 는 `test/presentation/diary/widget/story_row_test.dart` 가 본다.
길게 누르기 → 시트 · 행 ⋮ 없음 · 툴팁은 각 화면 테스트(대화 목록 · 작업 폴더 · 피드 · 휴지통 · 알람 목록 · 지도 버튼)가 고정한다.
눈으로만 볼 수 있는 것은 라이트 · 다크 둘 다 본다.

| # | 시나리오 | 기대 | 결과 |
|---|---|---|---|
| UI-1 | 도구 탭 네 상단 탭 오가기(360dp 폭) | 탭 아이콘 넷 모두 테두리형 · 같은 크기, 잘림 없음. 알람 · 걷기 · 길찾기에 ⋮, 날씨는 없음. 걷기는 오늘 \| 기록 세그먼트 한 단 | 대기 |
| UI-2 | 알람 목록 · 길게 누르기 · + · 쉬기 | 권한 띠(error) · 쉬는 중 띠(info) 모양, 카드 색이 테마 바탕, 목록 아래 안내 한 줄, 시트 넷이 같은 머리(손잡이 · 왼쪽 큰 제목) | 대기 |
| UI-3 | 알람 편집 · 알람음 · 알람 기록 | 무음 스위치 행 · 미리 알림 스위치 행이 행 전체로 눌림, 알람음 머리(기본 · 앱 소리 · 기기 · 내 파일) · primary 체크, 기록 날짜 머리 | 대기 |
| UI-4 | 걷기 오늘 · 기록, 날씨, 길찾기 결과 · 상세 · 장소 고르기 | 목표 카드 색(primaryContainer 아님) · 링 트랙 대비, 날씨 머리 정렬, 길찾기 총시간 같은 크기, 실패 띠 글자 고르기 | 대기 |
| UI-5 | 일기 피드 카드 길게 누르기 · 휴지통 행 누르기 | 카드에 ⋮ · ✎ 없음, 시트 제목이 날짜 · 시각 / 본문 첫 줄, 휴지통 · 영구 삭제 빨강 | 대기 |
| UI-6 | 작성 화면 · 스토리 고르기 · 시각 휠 · AI 추천 · 모든 스토리 · 스토리 페이지 | 상단 저장 버튼 크기, StoryRow(표지 · 기간 · 개수 · 체크), 휠 시트는 제목 없이 손잡이, 추천 버튼 가로 둘, 섹션 머리 | 대기 |
| UI-7 | 지도 아래 시트 · 지도 종류 · 기록 주기 · 스토리 고르기 · 기록 버튼 | 손잡이가 모달 시트와 같은 모양, 제목 크기, 기록 버튼 아이콘(점 / 타이머)과 툴팁 | 대기 |
| UI-8 | 물어보기 앱바 · 대화 설정 · 모델 · 대화 목록 · 작업 폴더 · 이름 바꾸기 | [새 대화] 글자 버튼, 벤더 아이콘, 모델 체크 primary, 행 길게 누르기 시트 · 안내 한 줄, 다이얼로그 저장이 채운 버튼 | 대기 |
| UI-9 | 설정 탭 · 알람/걷기/일기/지도/물어보기/길찾기 설정 | 모든 묶음에 titleSmall 머리 · Divider 없음, 상태 글자 같은 모양, 파괴적 행 빨강, 키 입력 눈 버튼 | 대기 |
| UI-10 | 백업 · 내보내기 · 복원 · 프로필 | 잠금 · 위치 경고 띠(warning), 비밀번호 칸 눈 버튼, 프로필 상단 저장 버튼 크기, 사진 시트 지우기 빨강 | 대기 |

## AI 추정 비용 화면 (2026-12-17)

[기획](../../../docs/superpowers/specs/2026-12-17-walk-ai-cost-dashboard.md)

| 파일 | 대상 | 보는 것 |
|---|---|---|
| `domain/chat/usage_cost/model_price_table_test.dart` | `ModelPriceTable` | 좁은 패턴 먼저(opus-5-5 · opus-5) · 날짜 스냅샷 · Mythos = Fable · 표에 없는 모델 · 다른 벤더 · OpenAI null · 캐시 쓰기 = 입력 × 1.25 · Anthropic 네 가지 토큰 · OpenAI 캐시 읽기 빼기(생각 토큰 이중 계산 없음) · 빠른 출력 배수 · 그림 모델 null · 0 토큰 |
| `domain/chat/usage_cost/chat_usage_period_test.dart` | `ChatUsagePeriod` | 주 월요일 시작(일요일 · 월요일 · 해 넘김) · 일 30 · 주 12 · 월 13 · 자정 시작 · 세 단위를 덮는 범위 · 달력 단위 이동 |
| `domain/chat/usage_cost/chat_usage_feature_test.dart` | `ChatUsageFeature` | 쓰임 9개 → 기능 다섯(빠짐없이) |
| `domain/chat/usage_cost/chat_cost_dashboard_test.dart` | `buildCostBuckets` | 막대 수 · 시작 · 끝 · 주 경계(일 · 월) · 달 경계(말일 · 1일) · 그래프 밖 행 버림 · 벤더(enum 순) · 기능 · 모델(금액 순) · 단가 모름 수 · OpenAI 입력 그대로 · Anthropic 입력 = 캐시 포함 · `UsageCost` |
| `presentation/settings/format/usage_cost_format_test.dart` | `UsageCostFormat` | 1달러 이상 둘째 자리 · 미만 넷째 자리 · 0 · `<$0.0001` · 부호 |
| `presentation/settings/cubit/chat_usage_cubit_test.dart` | `ChatUsageCubit` | 처음 월 · 이번 달 고름 · 한 번 읽는 범위 · 단위 바꿔도 다시 읽지 않음 · select → 그 기간 위키 · 범위 밖 무시 · 단위 바꾸면 이번 기간 · 실패 · 지우기 |
| `presentation/settings/page/chat_usage_page_test.dart` | `ChatUsagePage` | 합계 · 지난 기간 · 차이 · 막대 13 · 벤더별 · 기능별 · 모델별 줄 · 일 · 주 전환(이름 · 막대 수 · 주 범위 글) · 막대 누르기 · 빈 기간 · 단가 모름 — 와 각주 · 추정치 안내와 기준일 · 그래프 요약 · 막대 스크린 리더 글 · 빈 기록 · 읽기 실패 · 360dp · 글자 1.6배 넘침 없음 · 지우기 확인 · 지우기 실패 스낵바 · 위키 절 |
| `presentation/theme/chat_vendor_colors_test.dart` | `ChatVendorColors` | 걷기 테마 라이트 · 다크 확장 · 벤더별 다른 색 · 확장 없는 테마 기본값 |

- 시간대: `drift_chat_usage_log_test` · `usage_cost` 를 `TZ=Asia/Seoul` · `America/New_York` · `Pacific/Kiritimati` 로도 돌려 통과(2026-12-17). SQLite `localtime` 과 Dart 가 같은 시간대를 쓴다.

### 기기 시나리오 — 대기

| # | 할 것 | 기대 |
|---|---|---|
| CO1 | Claude 키로 물어보기 몇 번 · 일기 ✨ 한 번 뒤 사용량 열기 | 이번 달 · 오늘 금액이 생기고, 기능별에 물어보기 · 일기 자동 생성 줄. 콘솔 금액과 크게 다르지 않다 |
| CO2 | GPT 키로 물어보기 · 그림 만들기 | 금액 "—", 토큰 · 요청 수는 보이고 가격 모름 각주 |
| CO3 | 360dp · 글자 크게 · 다크 모드 | 막대 · 범례 색이 구분되고 글자가 잘리지 않는다. TalkBack 이 그래프 요약과 막대 금액을 읽는다 |

## 알람 QA (2026-12-27)

자동: `domain/alarm/usecase/alarm_use_case_test.dart` 의 "앱이 꺼진 채 알림으로 끈 1회성" 그룹(끔 · 자동 멈춤이면 지움 · 울림 · 스누즈 ·
옛 기록 · 읽기 실패면 둠). 잠금 화면 표시는 안드로이드 액티비티 동작이라 기기에서만 확인할 수 있다.

| # | 시나리오 | 기대 | 결과 |
|---|---|---|---|
| QA-1 | PIN 잠금 폰 · 앱을 띄워 둔 채 화면 끄기 → 알람 | 잠금을 풀지 않고 울림 화면이 뜨고 [알람 끄기] 뒤 잠금 화면으로 돌아간다 | 대기 |
| QA-2 | PIN 잠금 폰 · 최근 앱에서 앱을 밀어 없앤 뒤 화면 끄기 → 알람 | QA-1 과 같다 | 대기 |
| QA-3 | 앱을 밀어 없앤 뒤 한 번 알람이 울리면 알림에서 끄고 1분 안에 앱 열기 | 목록에 그 알람이 없다 | 대기 |

## 일기 보기 · 사진 고르기 · 앱 색 (2026-12-27)

자동: `presentation/shell/page/log_tab_test.dart`(보기 버튼) · `presentation/diary/page/entry_detail_page_test.dart`(상세) ·
`presentation/gallery/`(고른 순서 · 한도 · 앨범 · 권한 · 시스템 창 대체) · `presentation/settings/cubit/app_palette_cubit_test.dart` ·
`presentation/theme/walk_theme_test.dart`(색마다 글자 대비 4.5:1) · `core/app_test.dart`(전환 중간 색). 앨범 읽기
(`PhotoManagerGallery`)는 플러그인이라 기기에서만 본다.

| # | 시나리오 | 기대 | 결과 |
|---|---|---|---|
| PK-1 | 새 기록 › 앨범(처음) → 모두 허용 | 권한을 한 번 묻고 최근 사진 격자가 뜬다. 다녀와도 일기가 잠기지 않는다 | 대기 |
| PK-2 | 앨범을 바꿔 가며 사진 3 · 영상 1 고르기 → 완료 | 번호 순서대로 붙고, 크게 보기가 따라 바뀌고, 수백 장을 빠르게 내려도 끊기지 않는다 | 대기 |
| PK-3 | 위치 정보가 있는 사진으로 새 기록 | 찍은 시각 칩과 기록 위치가 예전처럼 채워진다 | 대기 |
| PK-4 | Android 14 에서 "일부 사진만" · 권한 거부 뒤 설정에서 켜고 돌아오기 | [더 허용]으로 늘릴 수 있고, 돌아오면 바로 앨범이 뜬다 | 대기 |
| PK-5 | 프로필 · 번역의 앨범에서 고르기 | 사진만 보이고 한 장만 골라진다 | 대기 |
| PL-1 | 설정 › 화면에서 앱 색 여러 개 · 라이트 ↔ 다크를 이어 누르기 | 번쩍임 없이 서서히 바뀌고 끊기지 않는다 | 대기 |
| PL-2 | 앱을 껐다 켜기 | 고른 색으로 첫 화면부터 뜬다 | 대기 |
