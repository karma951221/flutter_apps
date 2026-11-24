# walk 일정(캘린더) 0 · 1a~1d Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Life Log(walk) 도구 탭에 폰 캘린더를 대신하는 일정(월 · 주 · 일 · 목록, 종일 · 여러 날 · 반복, 일정별 알림, 휴지통, 백업)을 넣고, 걷기를 기록 탭으로 옮긴다. AI(스펙 §8)는 이번 범위가 아니다.

**Architecture:** 새 drift DB `schedule` 에 일정 · 예외 · 분류를 두고, 회차는 저장하지 않고 순수 함수로 펼친다(`occurrencesOf`). 시리즈 편집 · 알림 계획도 순수 함수다. 알림은 알람 미리 알림과 **완전히 분리된** 네이티브 경로(채널 `walk/event_reminders` · 저장 `walk_event_reminders` · 알림 채널 `walk_schedule` · tag `schedule`)로 `replaceAll` 한다.

**Tech Stack:** Flutter · drift(+drift_flutter) · freezed 3 · injectable/get_it · flutter_bloc · shared_preferences · Kotlin(AlarmManager · NotificationManager) · JUnit.

**Spec:** `docs/superpowers/specs/2026-11-24-walk-schedule-design.md` — 모든 태스크는 해당 § 를 먼저 읽는다. 이 계획은 스펙을 되풀이하지 않고 결정만 적는다.

## Global Constraints

- 경로는 따로 적지 않으면 `apps/walk/` 기준. 테스트는 `lib/` 와 1:1(`test/<같은 경로>_test.dart`).
- 계층: `domain/schedule` · `data/schedule` · `presentation/schedule`. 이름은 `schedule`(bloc event · `HolidayCalendar` 와 헷갈리지 않게).
- Freezed 는 Primary Constructor(단일) · `sealed` + named factory(union)만. 분기는 `switch` 패턴.
- 생성 파일(`.g.dart` · `.freezed.dart` · `injection.config.dart`)은 `dart run build_runner build --delete-conflicting-outputs` 로만.
- UI 는 루트 `CLAUDE.md` 공통 위젯 · [walk UI 가이드](../../../apps/walk/docs/ui-guide.md)를 따른다: 시트 `showAppSheet`+`AppSheetScaffold`, 행 동작 `AppListTile(onLongPress:)`+`showRowActions`(행 끝 ⋮ 금지), 탭 안 전환 `SegmentedButton`, 빈 상태 `AppPlaceholder`, 띠 `AppBanner`, 확인 `AppConfirmDialog.show`, 스낵바 `AppSnackBar.*`. `Colors.*` · 숫자 여백 · `BorderRadius.circular(n)` 하드코딩 금지.
- 문자열은 `packages/l10n/lib/l10n/app_{ko,en,ja}.arb` 에 `walkSchedule*` 키로 셋 다(키 집합 일치, `@key` description). ko 가 템플릿.
- 시각은 **벽시계**(스펙 §6.2): DB 에 시간대 없는 `yyyy-MM-ddTHH:mm` 글, Dart 에서는 `DateTime(y,m,d,h,mi)`(로컬, 초 0). 종일은 `DateTime(y,m,d)`, 종일 `end` 는 **마지막 날 포함**, 시각 있는 `end` 는 **포함하지 않는 끝**.
- 알람 쪽 코드(`ReminderAlarms.kt` · `ReminderStore.kt` · `ReminderChannel.kt` · `DefaultAlarmUseCase._syncReminders`)는 고치지 않는다. 일정이 같은 채널을 쓰면 알람 sync 가 일정 예약을 지운다.
- 상수: 알림 최대 5개/일정 · 계획 30일 · 최대 100개 · 펼치기 최대 400일 · 휴지통 30일 · 제목 60자 · 장소 50자 · 메모 1,000자 · 분류 이름 20자 · 색 8개(0~7) · 반복 간격 1~99 · 되돌리기 스낵바 5초 · 스누즈 10분.
- 기본값(스펙 §14 승인): 주 시작 일요일 · 시각 있는 일정 10분 전 · 종일 일정 당일 오전 9시 · 일정은 일기 잠금 밖.
- 커밋 메시지 `feat(walk): …` / `test(walk): …` / `docs(walk): …`, 끝에 `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. **자정 · 여러 날 걸침** — 23:00–01:00 일정은 두 날의 월 칸 · 목록 · 일 보기에 다 보이고, 종일 3일 일정은 셋째 날까지(포함) 보인다. → Task 2 테스트 `crosses midnight` · `multi-day all-day inclusive end`.
2. **알람과 일정 알림이 서로 지우지 않음** — 알람 sync 뒤에도 일정 예약이 남고, 일정 `replaceAll` 이 `walk_reminders` 를 건드리지 않는다. → Task 10 JUnit `store is separate from alarm reminders`.
3. **이미 지난 알림 시각으로 저장** — 저장 즉시 울리지 않는다(`due` 로 보내도 네이티브에 기록이 없으면 무시). → Task 9 `past reminder at save goes to due` + Task 10 `due without record is ignored`.
4. **오래전에 시작한 반복 + COUNT** — 2년 전 시작 매주 COUNT 200 이 이번 달 회차를 정확히(횟수 포함) 내고 느리지 않다. → Task 12 `count measured from series start, not range`.
5. **기기 시간대 변경** — 저녁 7시 일정 알림이 새 시간대의 저녁 7시에 다시 걸린다(`TIMEZONE_CHANGED` → resync → epoch 재계산). → Task 11 `timeZoneChanged resyncs schedule after alarms` + 기기 시나리오 SC-6.

---

## 파일 지도

```
lib/domain/schedule/
  entity/        schedule_event.dart(ScheduleEvent · EventContent) · event_category.dart · event_exception.dart
                 occurrence.dart · recurrence.dart(+RRULE 글 왕복) · wall_clock.dart(글 ↔ DateTime)
  usecase/       occurrences.dart · series_edit.dart · reminder_plan.dart · schedule_search.dart · schedule_use_case.dart
  repository/    schedule_repository.dart · schedule_preferences.dart
  reminder/      event_reminder_scheduler.dart
lib/data/schedule/
  database/      schedule_database.dart · tables.dart · schedule_mapper.dart
  drift_schedule_repository.dart · prefs_schedule_preferences.dart · channel_event_reminder_scheduler.dart
lib/data/backup/area/schedule_backup_area.dart
lib/presentation/schedule/
  cubit/  schedule_cubit.dart · event_editor_cubit.dart · categories_cubit.dart · schedule_trash_cubit.dart · schedule_search_cubit.dart
  page/   schedule_page.dart · event_detail_page.dart · event_editor_page.dart · categories_page.dart · schedule_trash_page.dart
          schedule_settings_page.dart · schedule_search_page.dart
  widget/ month_grid.dart · agenda_list.dart · time_grid.dart · recurrence_sheet.dart · reminders_field.dart
          edit_scope_dialog.dart · category_dot.dart
  format/ schedule_format.dart
lib/presentation/theme/schedule_colors.dart          # 분류 8색 ThemeExtension(라이트 · 다크)
android/app/src/main/kotlin/com/karma/walk/
  EventReminderChannel.kt · EventReminderStore.kt · EventReminderRules.kt · EventReminderAlarms.kt
  EventReminderReceiver.kt · EventReminderSystemReceiver.kt
android/app/src/test/kotlin/com/karma/walk/EventReminderRulesTest.kt
```

---

## 0 자리

### Task 0: 걷기를 기록 탭으로, 도구 둘째 칸을 일정으로

스펙 §4. 일정 칸은 이 태스크에서 빈 `SchedulePage`(placeholder 본문)로 두고 Task 6 이 채운다 — 브랜치는 1a 와 함께 main 에 간다.

**Files:**
- Modify: `lib/presentation/shell/page/tools_tab.dart` · `log_tab.dart` · `main_shell_page.dart`
- Create: `lib/presentation/schedule/page/schedule_page.dart`(임시 본문)
- Test: `test/presentation/shell/page/tools_tab_test.dart` · `log_tab_test.dart` · `main_shell_page_test.dart`

**Interfaces:**
- Produces: `enum ToolsSection { alarm, schedule, weather, transit }` · `enum LogSection { diary, map, walk }` · `LogTab({required bool selected, required bool covered, ...})` · `class SchedulePage extends StatelessWidget { const SchedulePage({super.key, required this.active}); final bool active; }`

- [ ] **Step 1: 실패하는 테스트**
  - `tools_tab_test`: 탭 라벨 순서 알람 · 일정 · 날씨 · 길찾기(ko/en/ja, 360dp · 글자 1.3배 넘침 없음 — 기존 넘침 테스트를 새 라벨로) · 일정 칸이면 `SchedulePage` 가 보임 · 걷기 칸이 없음.
  - `log_tab_test`: 상단 탭 일기 · 지도 · 걷기 · 걷기 칸은 `DiaryLockGate` 밖(잠겨 있어도 `WalkHomePage` 보임) · 걷기 칸에서 🔍 없음 · ⋮ 에 걷기 설정.
  - `main_shell_page_test`: `WalkHomePage.active` 는 하단=기록 · 상단=걷기 · 덮인 라우트 없음일 때만 true(셋 중 하나라도 아니면 false) · 일기 FAB(`DiaryNewEntryButton`)는 기록›일기에서만 · 앱 시작은 도구›알람 · 홈 위젯 열기는 여전히 도구›알람.
- [ ] **Step 2: 실패 확인** — `cd apps/walk && flutter test test/presentation/shell` → 새 테스트 FAIL.
- [ ] **Step 3: 구현** — `ToolsSection.walk` 를 쓰던 곳을 전부 찾아(`grep -rn "ToolsSection.walk\|LogSection" lib test`) 옮긴다. `LogTab` 은 `covered` 를 받아 `WalkHomePage(active: selected && !covered && section == LogSection.walk)` 로 넘긴다. 셸은 `covered: _covered` 를 넘긴다. 걷기 ⋮ 는 기존 `FeatureMenu(settings: SettingsTarget.walk)` 그대로.
- [ ] **Step 4: 통과 확인** — `flutter test test/presentation/shell test/presentation/walk` PASS, `flutter analyze` 0.
- [ ] **Step 5: 커밋** — `feat(walk): 걷기를 기록 탭으로, 도구 둘째 칸에 일정 자리`

---

## 1a 기본

### Task 1: 도메인 엔티티 · 벽시계 · 반복 규칙 글

스펙 §6.1 · §6.2 · §5.2(반복 종류).

**Files:**
- Create: `lib/domain/schedule/entity/*.dart`(파일 지도)
- Test: `test/domain/schedule/entity/wall_clock_test.dart` · `recurrence_test.dart` · `schedule_event_test.dart`

**Interfaces — Produces:**
```dart
// wall_clock.dart
String formatWallClock(DateTime t);          // '2026-11-24T19:00'
String formatWallDate(DateTime d);           // '2026-11-24'
DateTime parseWallClock(String s);           // 둘 다 받는다. 로컬 DateTime, 초 0
DateTime dayOf(DateTime t);                  // DateTime(y,m,d)

// event_category.dart
@freezed class EventCategory { id, name, int color /*0..7*/, bool visible, int sort, bool isDefault }
const kDefaultCategoryId = 'default';

// schedule_event.dart
@freezed class EventContent { String categoryId; String title; String note; String place; double? lat; double? lng;
  bool allDay; DateTime start; DateTime end; List<int> reminders; }
  // reminders: 시각 있는 일정은 '몇 분 전', 종일은 '며칠 전 × 1440'(0 = 당일). 오름차순 · 중복 없음 · 최대 5개
@freezed class ScheduleEvent { String id; EventContent content; Recurrence? rule; String? rawRule;
  DateTime createdAt; DateTime updatedAt; DateTime? deletedAt; }
  // rawRule: 읽을 수 없는 규칙 원문(스펙 §11) — rule == null && rawRule != null 이면 첫 회차만
enum EventField { category, title, note, place, allDay, start, end, reminders }  // place 는 place+lat+lng 를 함께
Set<EventField> changedFields(EventContent a, EventContent b);

// event_exception.dart
@freezed class EventException { String eventId; DateTime occurrenceDay; bool cancelled; EventContent? override; DateTime updatedAt; }

// occurrence.dart
@freezed class Occurrence { String eventId; DateTime occurrenceDay; EventContent content; bool repeats; bool overridden; }

// recurrence.dart
enum RecurFreq { daily, weekly, monthly, yearly }
sealed MonthlyBy: MonthlyBy.day(int day) | .nthWeekday(int nth /*1..4,-1*/, int weekday) | .lastDay()
@freezed class Recurrence { RecurFreq freq; int interval; Set<int> weekdays /*DateTime.monday..sunday*/;
  MonthlyBy? monthly; int weekStart /*DateTime.sunday|monday*/; DateTime? until /*날짜, 포함*/; int? count; }
  String toRRule();                     // 'FREQ=WEEKLY;INTERVAL=2;BYDAY=TU,TH;WKST=SU;UNTIL=20261230'
  static Recurrence? tryParse(String s); // 스펙 부분집합 밖이면 null
```
- [ ] **Step 1: 실패하는 테스트** — `formatWallClock(DateTime(2026,11,24,19))=='2026-11-24T19:00'` · 왕복 · `toRRule` ↔ `tryParse` 왕복(매일 · 격주 화목 WKST=SU · 매월 15일 · 매월 2번째 화 `BYDAY=2TU` · 마지막 금 `BYDAY=-1FR` · 마지막 날 `BYMONTHDAY=-1` · 매년 · `UNTIL` · `COUNT`) · `tryParse('FREQ=HOURLY')==null` · `tryParse('FREQ=WEEKLY;BYSETPOS=1')==null` · `changedFields` 가 장소 글만 바뀌어도 `{place}`.
- [ ] **Step 2: 실패 확인** — `flutter test test/domain/schedule/entity` FAIL.
- [ ] **Step 3: 구현** — 위 시그니처. 매년은 `start` 의 월일을 쓰고 `BYMONTH` 는 만들지 않는다.
- [ ] **Step 4: build_runner · 통과 확인** — PASS.
- [ ] **Step 5: 커밋** — `feat(walk): 일정 도메인 엔티티 · 벽시계 · 반복 규칙 글`

### Task 2: 회차 펼치기 — 홑 일정 · 예외

스펙 §6.1(펼치기 · 400일) · §6.2(자정 걸침). 반복 펼치기는 Task 12 가 같은 함수에 더한다.

**Files:** Create `lib/domain/schedule/usecase/occurrences.dart` · Test `test/domain/schedule/usecase/occurrences_test.dart`

**Interfaces — Produces:**
```dart
/// [from, to) 날짜 범위와 겹치는 회차, 시작 순. to - from ≤ 400일(넘으면 ArgumentError).
List<Occurrence> occurrencesOf(ScheduleEvent e, List<EventException> exceptions, DateTime from, DateTime to);
/// 여러 일정 합치기 + 숨긴 분류 거르기는 호출자 몫. 정렬: start, 종일 먼저, 제목.
List<Occurrence> occurrencesIn(Iterable<ScheduleEvent> events, Map<String, List<EventException>> ex, DateTime from, DateTime to);
/// 회차가 걸치는 날들(달력 칸 배치용). 시각 있는 일정에서 end 가 자정 정각이면 그날은 빼고, end == start 면 그날 하나.
List<DateTime> daysCovered(EventContent c);
```
- [ ] **Step 1: 실패하는 테스트** — `crosses midnight`(11/24 23:00–11/25 01:00 → `daysCovered` 이틀, 범위 [11/25,11/26) 에도 나옴) · `ends exactly at midnight stays one day`(22:00–24:00) · `multi-day all-day inclusive end`(종일 11/24~11/26 → 3일) · `zero-length timed event`(19:00–19:00 하루) · 삭제된(`deletedAt`) 일정은 빈 목록 · 범위 밖 빈 목록 · 401일 범위 `throwsArgumentError` · `rawRule` 만 있는 일정은 첫 회차만.
- [ ] **Step 2: 실패 확인** · **Step 3: 구현** · **Step 4: 통과 확인**
- [ ] **Step 5: 커밋** — `feat(walk): 일정 회차 펼치기 — 홑 일정 · 자정 걸침`

### Task 3: drift DB `schedule` · 저장소 · 설정

스펙 §6.1 · §5.4(분류 · 휴지통 30일).

**Files:**
- Create: `lib/data/schedule/database/{schedule_database,tables,schedule_mapper}.dart` · `lib/data/schedule/drift_schedule_repository.dart` · `lib/data/schedule/prefs_schedule_preferences.dart` · `lib/domain/schedule/repository/{schedule_repository,schedule_preferences}.dart`
- Modify: `lib/core/di/register_module.dart`(`@LazySingleton(dispose:) ScheduleDatabase scheduleDatabase() => ScheduleDatabase(driftDatabase(name: 'schedule'))`)
- Test: `test/data/schedule/database/schedule_database_test.dart` · `test/data/schedule/drift_schedule_repository_test.dart` · `test/data/schedule/prefs_schedule_preferences_test.dart`

패턴은 `lib/data/location/database/location_database.dart`(storeDateTimeAsText · `schemaVersion 1`)와 `DriftDiaryRepository`(IdGenerator · Clock · `.watch()`)를 따른다. 테이블 `categories` · `events` · `exceptions`(PK `event_id`+`occurrence_day`), `start_at`/`end_at`/`occurrence_day` 는 **TEXT 벽시계**(Task 1 의 format/parse, drift `TypeConverter`), `rule` TEXT nullable, `reminders` TEXT(JSON). `beforeOpen` 에서 기본 분류 "내 일정"(`kDefaultCategoryId`, color 0, `isDefault`)이 없으면 만든다(이름은 l10n 이 아니라 표시 때 `isDefault` 면 l10n 문구로 — DB 값은 빈 문자열).

**Interfaces — Produces:**
```dart
abstract interface class ScheduleRepository {
  Stream<void> get changes;                                   // 쓰기마다 한 번
  Future<List<ScheduleEvent>> events({bool deleted = false});  // deleted=true 면 휴지통만
  Future<ScheduleEvent?> event(String id);
  Future<Map<String, List<EventException>>> exceptions();
  Future<void> save(ScheduleEvent e);                          // upsert, updatedAt 은 호출자
  Future<void> putException(EventException x);
  Future<void> removeException(String eventId, DateTime occurrenceDay);
  Future<void> trash(String id);  Future<void> restore(String id);
  Future<int> purgeTrash(DateTime now);                        // deletedAt < now-30일 영구 삭제(예외 포함), 지운 수
  Future<List<EventCategory>> categories();
  Future<void> saveCategory(EventCategory c);
  Future<void> deleteCategory(String id);                      // 기본 분류는 StateError, 그 분류 일정은 kDefaultCategoryId 로
}
abstract interface class SchedulePreferences {
  int get weekStart; Future<void> setWeekStart(int v);                 // DateTime.sunday 기본
  int? get defaultTimedReminder; Future<void> setDefaultTimedReminder(int? minutes);  // 10, null=없음
  int? get defaultAllDayReminder; Future<void> setDefaultAllDayReminder(int? minutes); // 0
  int get allDayReminderMinuteOfDay; Future<void> setAllDayReminderMinuteOfDay(int v); // 540
  ScheduleView get lastView; Future<void> setLastView(ScheduleView v); // month
}
enum ScheduleView { month, week, day, list }
```

- [ ] **Step 1: 실패하는 테스트**(`NativeDatabase.memory()`, `driftRuntimeOptions.dontWarnAboutMultipleDatabases = true`) — 새 DB 에 기본 분류 하나 · 저장 · 읽기 왕복(벽시계 글이 DB 에 `'2026-11-24T19:00'` 로 들어감을 `customSelect` 로 확인) · `trash` 뒤 `events()` 에 없고 `events(deleted:true)` 에 있음 · `restore` · `purgeTrash` 29일 남김 · 31일 지움(예외 행도) · `deleteCategory(default)` StateError · 분류 지우면 일정이 기본으로 · `changes` 가 쓰기마다 · 설정 기본값(일요일 · 10 · 0 · 540 · month).
- [ ] **Step 2~4** — 실패 확인 → 구현 → build_runner → 통과.
- [ ] **Step 5: 커밋** — `feat(walk): 일정 DB · 저장소 · 설정`

### Task 4: 백업 영역 `schedule` · 자동 백업 제외

스펙 §9 · §14.1 의 4.

**Files:**
- Modify: `lib/domain/backup/backup_area_id.dart`(`schedule` 을 **맨 끝**에, `defaultSelected` true) · `lib/core/di/register_module.dart`(`backupAreas` 목록 끝에) · `lib/presentation/backup/widget/backup_area_labels.dart` · `lib/domain/backup/restore_notice.dart`(`scheduleReminderResyncFailed`) · ARB 셋
- Modify: `android/app/src/main/res/xml/backup_rules.xml` · `data_extraction_rules.xml`(cloud-backup · device-transfer) — `sharedpref` `walk_event_reminders.xml` 과 `walk_reminders.xml` 을 세 목록 모두에서 제외(주석 한 줄: 다른 기기에서 옛 예약이 살아나지 않게)
- Create: `lib/data/backup/area/schedule_backup_area.dart` — `location_backup_area.dart` 를 본뜬다. `schema {'schedule': db.schemaVersion}`, `counts {'events','categories'}`, 설정 키(SchedulePreferences 의 다섯)도 `schedule/settings.json` 으로. `afterRestore()` 는 `ScheduleUseCase.syncReminders()`(Task 11 전에는 주입만 하고 no-op 가능하도록 `Future<void> Function()` 콜백으로 받는다) 실패 시 `scheduleReminderResyncFailed`.
- Test: `test/data/backup/area/schedule_backup_area_test.dart` · `default_backup_service_test.dart`(영역 수) · `test/core/di/register_module_test.dart`

- [ ] **Step 1: 실패하는 테스트** — export → 새 메모리 DB 에 replace → 일정 · 예외 · 분류 · 설정 같음 · `validate` 가 깨진 JSON 거부 · 영역 없는 옛 백업 복원 성공(일정 그대로) · `afterRestore` 가 콜백을 한 번 부르고 실패면 notice · 라벨 switch 망라.
- [ ] **Step 2~4** · **Step 5: 커밋** — `feat(walk): 일정 백업 영역 · 미리 알림 예약은 자동 백업에서 뺀다`

### Task 5: 분류 색 · 포맷 · 문자열 바닥

**Files:** Create `lib/presentation/theme/schedule_colors.dart`(`ThemeExtension<ScheduleColors>`, `Color of(int index)`, 라이트/다크 8색 — 기존 `AppColors` 계열에서 고르고 배경 대비 3:1 이상) · `lib/presentation/schedule/format/schedule_format.dart` · ARB 셋 · walk 테마에 extension 등록
Test: `test/presentation/schedule/format/schedule_format_test.dart` · `test/presentation/theme/schedule_colors_test.dart`

**Interfaces — Produces:**
```dart
class ScheduleFormat {
  static String timeRange(BuildContext c, Occurrence o, DateTime day); // '10:00–11:00' · '종일' · '(2/3일)' 꼬리는 dayIndex 로
  static String whenLine(BuildContext c, Occurrence o, DateTime now); // 알림 · 상세용 '오늘 19:00–21:00'
  static String recurrence(AppLocalizations l, Recurrence r);           // '매주 화 · 12월 30일까지'
  static String reminder(AppLocalizations l, int minutes, {required bool allDay});
  static String monthTitle(AppLocalizations l, DateTime month);         // yMMMM
}
```
- [ ] **Step 1: 실패하는 테스트** — ko: `recurrence(매주 화목, until 12/30)=='매주 화, 목 · 12월 30일까지'`(문구는 구현이 ARB 로 정하되 테스트에 고정) · 격주 · 매월 2번째 화 · 마지막 날 · n회 · reminder(0,timed)='정각' · (60)='1시간 전' · (1440,allDay)='1일 전' · (0,allDay)='당일' · 8색 라이트/다크 대비 ≥3.0.
- [ ] **Step 2~4** · **Step 5: 커밋** — `feat(walk): 일정 표기 · 분류 색`

### Task 6: 일정 화면 — 월 · 목록 보기

스펙 §5.1(월 · 목록 · 행 · ＋ · 빈 상태). 주 · 일 보기 세그먼트는 Task 15 전까지 비활성으로 두지 말고 **넷 다 보이되 주 · 일은 Task 15 가 채운다** — 이 태스크에서는 `ScheduleView.week/day` 를 고르면 `AppPlaceholder` 임시.

**Files:** Create `cubit/schedule_cubit.dart` · `page/schedule_page.dart`(Task 0 임시 본문 대체) · `widget/{month_grid,agenda_list,category_dot}.dart` · `lib/domain/schedule/usecase/schedule_use_case.dart`(1차) · Modify `tools_tab.dart`(일정 칸 ⋮ `FeatureMenu(settings: SettingsTarget.schedule, entries:[휴지통, 분류 관리])` · 🔍 자리는 Task 16) · Test 각 1:1 + `tools_tab_test`

**Interfaces:**
- Consumes: Task 1~5.
- Produces:
```dart
abstract interface class ScheduleUseCase {  // @LazySingleton(as:) DefaultScheduleUseCase
  Stream<void> get changes;
  Future<List<Occurrence>> occurrences(DateTime from, DateTime to);   // 숨긴 분류 제외
  Future<List<EventCategory>> categories();
  Future<ScheduleEvent?> event(String id);
  Future<void> saveEvent(ScheduleEvent e);        // 새/홑 일정. Task 11 이 끝에 syncReminders 를 더한다
  Future<void> trashEvent(String id); Future<void> restoreEvent(String id);
  Future<List<Occurrence>> overlapping(EventContent c, {String? exceptId}); // 저장 전 겹침 안내
  Future<void> syncReminders();                   // 1a 는 no-op, Task 11 이 채운다
  // Task 8 이 purgeTrash(), Task 13 이 applySeriesEdit · deleteOccurrence, Task 14 가 undo 를 더한다
}
@freezed class ScheduleState { ScheduleView view; DateTime anchor /*보이는 달/주/일의 기준일*/; DateTime selectedDay;
  List<Occurrence> occurrences; Map<String, EventCategory> categories; bool loading; Failure? failure; }
class ScheduleCubit extends Cubit<ScheduleState> { load(); setView(v); next(); previous(); today(); selectDay(d); }
```
- 월 칸: 일정 막대 두 줄 + `+n`, 공휴일은 날짜 `colorScheme.error` · 이름 작게(`HolidayCalendar.nameOf`), 주 시작은 설정, 좌우로 밀어 달 넘김(`PageView`), 날짜 누르면 아래 `AgendaList` 에 그날. 펼치기 범위는 보이는 달 앞뒤 한 달.
- 목록: 오늘부터, 날짜 머리 + 행, 위로 올리면 한 달씩 지난 것.
- 행: 분류 색 띠 · 시각 · 제목 · 장소 · 반복이면 ⟳. `AgendaList({required void Function(Occurrence) onOpen, required void Function(Occurrence) onLongPress})` 로 콜백만 받고, 이 태스크에서는 `onOpen` 을 빈 동작으로 둔다 — 상세 열기와 길게 눌러 `showRowActions`(고치기 · 복제 · 지우기)는 Task 7 이 연결한다.
- ＋(FAB, 셸에서 도구›일정일 때만): 고른 날 다음 정각 1시간, 오늘이 아니면 9시 → 작성.
- 첫 사용 빈 상태 `AppPlaceholder`("일정을 적어 두면 제때 알려 줘요" + ＋ 안내). 마지막 보기를 `SchedulePreferences.lastView` 로 기억.
- `changes` 구독으로 다른 화면 저장 뒤 다시 읽는다.

- [ ] **Step 1: 실패하는 테스트** — cubit: 달 넘김 범위 · 숨긴 분류 제외 · 보기 기억 / 위젯: 한 칸 일정 3개면 막대 2 + `+1` · 공휴일 이름 · 주 시작 월요일이면 첫 열 월 · 자정 걸친 일정 두 칸 · 목록 날짜 머리 · 빈 상태 · 360dp 글자 1.3배 넘침 없음 · 다크.
- [ ] **Step 2~4** · **Step 5: 커밋** — `feat(walk): 일정 화면 — 월 · 목록 보기`

### Task 7: 상세 · 작성(홑 일정)

스펙 §5.2(반복 · 알림 필드 제외 — 알림 칸은 Task 11, 반복 칸은 Task 14 가 더한다. 단 `reminders` 는 기본값으로 채워 저장한다).

**Files:** Create `page/event_detail_page.dart` · `page/event_editor_page.dart` · `cubit/event_editor_cubit.dart` · 라우트(기존 walk 라우터/`Navigator.push` 방식을 따른다 — `grep -rn "pushDiaryRoute\|MaterialPageRoute" lib/presentation | head` 로 확인) · Test 1:1

**Interfaces — Produces:**
```dart
class EventDetailPage { static Future<void> open(BuildContext c, {required String eventId, required DateTime occurrenceDay}); }
class EventEditorPage { static Future<bool?> open(BuildContext c, {String? eventId, DateTime? occurrenceDay, EventContent? initial}); } // true=저장됨
@freezed class EventEditorState { EventContent opened; EventContent draft; Recurrence? openedRule; Recurrence? draftRule;
  List<Occurrence> overlaps; bool endBeforeStart; bool saving; Failure? failure; }
```
- 시작을 옮기면 길이 유지하며 끝도 옮김 · 끝<시작이면 저장 막고 끝 칸 표시 · 시작=끝 허용 · 빈 제목은 "(제목 없음)" · 바꾼 것 있으면 나갈 때 `AppConfirmDialog`(버리기) · 겹치는 일정 `AppBanner(info)` 한 줄(막지 않음) · 글자 제한 60/50/1,000.
- 장소: 글자 칸 + [장소 찾기] → `PointPickerPage.open`(`lib/presentation/transit/page/point_picker_page.dart`)으로 `TransitPoint` 받아 `place=label, lat, lng`. 글자를 다시 고치면 lat/lng 버림.
- 상세: 제목 · 날짜와 시각 · 반복 말 · 알림 · 장소 · 메모 · 분류, 앱바 [고치기] · ⋮ 복제 · 지우기(휴지통, 스낵바). 월 · 목록 행의 `onOpen` → 상세, `onLongPress` → `showRowActions`(고치기 · 복제 · 지우기)를 여기서 연결한다. 복제 = 같은 내용으로 작성 화면(`initial:`), 제목 그대로. 일정이 없으면 "지워진 일정이에요" `AppPlaceholder`.
- 저장 실패: 화면에 머물고 `AppSnackBar.error`, 쓴 것 유지.

- [ ] **Step 1: 실패하는 테스트** — 시작 옮기면 끝 따라감 · 끝<시작 저장 막음 · 빈 제목 저장값 · 나가기 확인 · 겹침 띠 · 장소 고른 뒤 글자 고치면 좌표 null · 종일 스위치가 시각을 숨기고 날짜만 · 저장 실패 시 머묾 · 상세에서 없는 일정.
- [ ] **Step 2~4** · **Step 5: 커밋** — `feat(walk): 일정 상세 · 작성`

### Task 8: 분류 관리 · 휴지통 · 일정 설정 · 설정 바로가기

스펙 §5.4.

**Files:** Create `page/{categories_page,schedule_trash_page,schedule_settings_page}.dart` · `cubit/{categories_cubit,schedule_trash_cubit}.dart` · Modify `lib/presentation/settings/open_settings.dart`(`SettingsTarget.schedule`) · `settings_tab.dart`(기능별 설정에 일정 바로가기) · `feature_menu.dart`(라벨 switch) · Test 1:1 + `settings_tab_test` · `feature_menu_test`

- 분류: 이름(20자) · 8색 · 보이기 스위치(`AppSwitchTile`), 기본 분류 지우기 없음, 지우면 확인 후 그 일정은 기본으로.
- 휴지통: 목록 · 되살리기 · 영구 삭제(`AppConfirmDialog`, destructive). 앱 시작 때 `purgeTrash` (Task 11 의 시작 훅과 같은 자리 — 이 태스크에서는 `ScheduleUseCase.purgeTrash()` 를 만들고 셸 `_refresh` 에서 부른다).
- 일정 설정: 주 시작 · 기본 알림 둘 · 종일 알림 시각 · 알림 권한 행(알람 설정의 권한 행 위젯을 재사용 — `grep -rn "SettingsPermissionsCubit" lib/presentation`). 주 시작은 일정에만.

- [ ] **Step 1: 실패하는 테스트** — 분류 숨기면 월 화면에서 빠짐(cubit) · 기본 분류 삭제 메뉴 없음 · 휴지통 되살리기 · 31일 지난 것 시작 때 정리 · 설정 바꾸면 월 첫 열 바뀜 · 설정 탭 바로가기 · ⋮ 라벨.
- [ ] **Step 2~4** · **Step 5: 커밋** — `feat(walk): 일정 분류 · 휴지통 · 설정`

---

## 1b 알림

### Task 9: 알림 계획(순수 함수)

스펙 §7(무엇을 거나 · `future`/`due` · 종일 시각).

**Files:** Create `lib/domain/schedule/usecase/reminder_plan.dart` · Test 1:1

**Interfaces — Produces:**
```dart
@freezed class PlannedReminder { String key /*'$eventId|${formatWallDate(day)}|$minutes'*/; String eventId; DateTime occurrenceDay;
  DateTime at; DateTime start; DateTime end /*자동 닫힘 시각*/; EventContent content; }
@freezed class ReminderPlan { List<PlannedReminder> future; List<PlannedReminder> due; }
ReminderPlan planReminders({required Iterable<ScheduleEvent> events, required Map<String, List<EventException>> exceptions,
  required DateTime now, required int allDayMinuteOfDay, int horizonDays = 30, int max = 100});
```
- `at`: 시각 있는 일정 `start - minutes`, 종일 `day - (minutes/1440)일` 의 `allDayMinuteOfDay`.
- `end`(자동 닫힘): 시각 있는 일정 `end`, 단 `end == start` 면 `start + 1시간`; 종일은 마지막 날 다음 자정.
- `future`: `now < at ≤ now+30일`, `at` 오름차순, 최대 100. `due`: `at ≤ now < end`(100 에 세지 않음). 숨긴 분류도 포함. 삭제된 일정 · 취소된 회차 제외.

- [ ] **Step 1: 실패하는 테스트** — `past reminder at save goes to due`(now 18:55, 일정 19:00 10분 전 → due) · 끝난 일정은 어디에도 없음 · 종일 1일 전 9시 · 30일 밖 제외 · 101개면 100 · 정렬 · 숨긴 분류 포함 · 반복은 Task 12 뒤에 회차마다(이 태스크에서는 `occurrencesIn` 을 써서 자동으로 따라오게 한다 — 반복 테스트는 Task 12 에 추가).
- [ ] **Step 2~4** · **Step 5: 커밋** — `feat(walk): 일정 알림 계획`

### Task 10: 네이티브 일정 알림

스펙 §7 전부(표 · 재부팅 · 놓친 알림 · 스누즈 · 닫힘 · 잠금 화면 · 탭으로 열기). 알람 쪽 Kotlin 은 읽기만 하고 고치지 않는다(`ReminderAlarms.kt` 의 `arm` · `show` 를 본뜬다).

**Files:**
- Create: `android/app/src/main/kotlin/com/karma/walk/EventReminder{Channel,Store,Rules,Alarms,Receiver,SystemReceiver}.kt` · `android/app/src/test/kotlin/com/karma/walk/EventReminderRulesTest.kt` · `res/values{,-ko,-ja}/strings.xml` 에 채널 이름("일정 알림") · 버튼("10분 뒤 다시" · "닫기") · 비공개 대체 글("일정 알림")
- Modify: `AndroidManifest.xml`(두 리시버 — `EventReminderReceiver` exported=false, `EventReminderSystemReceiver` exported=true + `BOOT_COMPLETED` · `MY_PACKAGE_REPLACED` · `TIMEZONE_CHANGED` · `TIME_SET`) · `MainActivity.kt`(채널 attach + 알림 탭 인텐트를 `noteWidgetLaunch` 처럼 받아 `pendingOpen` 에 둠) · `BackgroundDispatcher.kt`(헤드리스 엔진에도 attach)

**계약(채널 `walk/event_reminders`):**
- `replaceAll({future: [Entry], due: [Entry]})` → `null`. `Entry = {key, at, start, end, title, body}`(epoch ms, 글은 Dart 가 만든 것).
- `scheduled()` → `[{key, at, state}]`(디버그 · 테스트용).
- `takeOpen()` → `{eventId, day}` 또는 `null`(한 번 읽으면 비움). key 에서 나눈다.
- 저장: SharedPreferences `walk_event_reminders`, 항목 `{key, notifId, at, start, end, title, body, state: armed|shown|snoozed, snoozeAt?}`. `notifId` 는 저장소가 늘려 가며 준다(알림 `notify("schedule", notifId)`, PendingIntent requestCode 도 notifId, 인텐트 액션 `com.karma.walk.EVENT_REMINDER_*`).
- 규칙은 스펙 §7 표 그대로 `EventReminderRules.reconcile(book, future, due, now): Plan(arm, cancel, showNow, update, dismiss)` 순수 함수로.
- 알림: 채널 `walk_schedule` IMPORTANCE_HIGH · `VISIBILITY_PRIVATE` + `setPublicVersion("일정 알림")` · `setTimeoutAfter(end - now)` · 버튼 스누즈(10분, `end` 를 넘으면 `end` 까지만 — `end` 이후면 스누즈 버튼 없음) · 닫기. 탭 → `MainActivity` + extra `event_key`.
- 재부팅 · 업데이트 · `TIME_SET`: 저장소에서 다시 건다(`onBoot`: `at` 이 지났고 `now < end` 이며 state=armed 면 바로 띄움, `end` 지났으면 버림). `TIMEZONE_CHANGED`: 다시 걸고, 기존 `BackgroundJob.resync` 가 Dart 에서 새 epoch 로 `replaceAll` 한다(Task 11).

- [ ] **Step 1: 실패하는 JUnit** — §7 표의 12칸 각각 한 테스트(`missing+future→arm`, `missing+due→ignore`(= Review Focus 3 `due without record is ignored`), `armed+due same at→showNow`, `armed+due different at→drop`, `armed+none→cancel`, `shown+future→dismiss and arm`, `shown+due title changed→update silently`, `shown+due start changed→dismiss`, `shown+none→dismiss`, `snoozed+future→drop snooze and arm`, `snoozed+due same start→keep`, `snoozed+none→cancel`) · `onBoot` 셋(지난·안 끝남→show, 끝남→drop, 미래→arm) · `snooze past end clamps to end` · `store is separate from alarm reminders`(두 스토어 이름이 다르고 `ReminderStore` 의 키를 읽지 않음).
- [ ] **Step 2: 실패 확인** — `cd apps/walk/android && ./gradlew :app:testDebugUnitTest --tests '*EventReminderRulesTest*'`(JAVA_HOME 은 `apps/walk/docs/testing.md` 대로) FAIL.
- [ ] **Step 3: 구현** · **Step 4: 통과 확인** — 위 명령 PASS, 기존 JUnit 전체 PASS, `flutter build apk --debug` 성공.
- [ ] **Step 5: 커밋** — `feat(walk): 일정 알림 네이티브 — replaceAll · 재부팅 · 스누즈 · 탭으로 열기`

### Task 11: Dart 쪽 알림 맞추기 · 권한 · 알림으로 열기 · 백그라운드

스펙 §7(언제 다시 맞추나 · 권한 · 문구) · §11.

**Files:**
- Create: `lib/domain/schedule/reminder/event_reminder_scheduler.dart` · `lib/data/schedule/channel_event_reminder_scheduler.dart`(문구는 `ChannelReminderScheduler` 처럼 `lookupAppLocalizations` 기기 언어, `MissingPluginException` 삼킴) · `widget/reminders_field.dart`(작성 화면 알림 칸: 프리셋 + 직접, 최대 5)
- Modify: `schedule_use_case.dart`(`syncReminders` 채움 · 저장 · 삭제 · 복원 · 분류 · 설정 변경 뒤 호출 · 줄 세우기) · `lib/core/background/background_task.dart`(`resyncTask({refreshHolidays, sync, syncSchedule})` — 알람 `sync` 먼저, `syncSchedule` 예외는 잡아 로그만) · `lib/main.dart`(헤드리스에 `syncSchedule: () => getIt<ScheduleUseCase>().syncReminders()`) · `main_shell_page.dart`(`_refresh` · `_onResume` · 배경 `resync` 에서 알람 다음 `syncReminders`, 알림 탭 `takeOpen` → 도구›일정 + `EventDetailPage.open`, 콜드 스타트 포함) · `event_editor_page.dart`(알림 칸) · `schedule_page.dart`(권한 막힘 `AppBanner(warning)` + [설정 열기]) · `ScheduleBackupArea` 콜백 연결
- Test: 1:1 + `test/core/background/background_task_test.dart` · `main_shell_page_test.dart`

**Interfaces — Produces:**
```dart
abstract interface class EventReminderScheduler {
  Future<void> replaceAll(ReminderPlan plan);
  Future<({String eventId, DateTime day})?> takeOpen();
}
```
- 헤드리스는 일정 DB 를 **읽기만** 한다(`syncReminders` 는 쓰지 않음, `purgeTrash` 는 메인 엔진의 `_refresh` 만).
- 줄 세우기: 실행 중에 또 불리면 하나만 예약해 끝난 뒤 한 번 더 돈다(뒤의 것이 이김).
- 첫 알림 있는 일정 저장 때 알림 권한을 묻는다(walk 의 기존 `permission` 사용 방식 따름). 거부여도 저장.
- 알림 예약 실패: 일정은 남기고 일정 화면 `AppBanner(warning)` "알림을 걸지 못했어요".

- [ ] **Step 1: 실패하는 테스트** — 저장 · 지우기 · 되살리기 · 분류 숨김 · 설정 변경 뒤 `replaceAll` 이 한 번씩 · 동시 두 번이면 마지막 계획으로 끝남 · `timeZoneChanged resyncs schedule after alarms`(배경 resync 에서 알람 sync 다음 schedule, schedule 이 throw 해도 알람 결과 그대로) · 헤드리스 `resyncTask` 순서 · 알림 탭(`takeOpen` 값) → 도구›일정 + 상세 · 없는 일정이면 "지워진 일정이에요" · 알림 칸 최대 5 · 종일이면 프리셋이 당일/1일/2일/1주 전.
- [ ] **Step 2~4** · **Step 5: 커밋** — `feat(walk): 일정 알림 맞추기 · 권한 · 알림으로 열기`

---

## 1c 반복

### Task 12: 반복 펼치기

스펙 §6.1(부분집합 · WKST · 없는 날 건너뜀 · 첫 회차 · COUNT 에 취소 포함 · 400일).

**Files:** Modify `occurrences.dart` · Create 저장 시 정규화 `Recurrence.normalizeStart(DateTime start)`(규칙에 맞는 첫 날로) in `recurrence.dart` · Test `occurrences_test.dart`(반복 그룹) · `reminder_plan_test.dart`(반복 회차 알림)

- 알고리즘: 시리즈 시작부터 규칙대로 날짜를 늘려 가되 `from` 앞의 회차는 **세기만** 한다(COUNT 정확성). 매주 격주 이상은 `weekStart` 로 주 번호를 센다. 예외(`occurrenceDay` 열쇠)로 취소 · 덮어쓰기 적용, 덮어쓴 회차는 옮긴 날짜로 범위 판정.
- [ ] **Step 1: 실패하는 테스트** — 매일 간격 3 · 매주 화목 · 격주 WKST=SU vs MO 에서 일요일 시작 차이 · 매월 31일은 30일 달 건너뜀 · 2월 29일 매년은 평년 건너뜀 · 매월 2번째 화 · 마지막 금 · 마지막 날(2월 28/29) · `UNTIL` 포함 · `COUNT` · `count measured from series start, not range`(2년 전 시작 매주 COUNT 200, 범위 이번 달 → 회차 번호가 맞고 100ms 안) · 취소 회차도 COUNT 에 셈 · 덮어써 범위 밖으로 옮긴 회차는 원래 날에 안 보임 · 범위 안으로 옮겨 온 회차는 보임 · 규칙에 안 맞는 시작 정규화 · 반복 회차마다 알림 계획.
- [ ] **Step 2~4** · **Step 5: 커밋** — `feat(walk): 일정 반복 펼치기`

### Task 13: 시리즈 편집(순수 함수 + 저장)

스펙 §5.3 전부(표 · 바꾼 칸만 · 따로 고친 회차 · 지운 회차 · 날짜 옮김 규칙 다시 쓰기 · 나누기 COUNT).

**Files:** Create `lib/domain/schedule/usecase/series_edit.dart` · Modify `schedule_repository.dart`(`Future<void> applySeriesEdit(SeriesEditResult r);` 추가) · `drift_schedule_repository.dart`(한 트랜잭션) · `schedule_use_case.dart` · Test `series_edit_test.dart`(표 테스트) · 저장소 테스트

**Interfaces — Produces:**
```dart
enum EditScope { thisOne, following, all }
Set<EditScope> allowedScopes({required ScheduleEvent series, required DateTime occurrenceDay, required bool isOverridden,
  required Set<EventField> changed, required bool ruleChanged});
@freezed class SeriesEditResult { List<ScheduleEvent> upsertEvents; List<EventException> upsertExceptions;
  List<(String, DateTime)> removeExceptions; int droppedOverrides; int droppedCancelled; }
SeriesEditResult planSeriesEdit({required ScheduleEvent series, required List<EventException> exceptions,
  required DateTime occurrenceDay, required EventContent opened, required EventContent edited,
  Recurrence? openedRule, Recurrence? editedRule, required EditScope scope, required String newId, required DateTime now});
SeriesEditResult planSeriesDelete({required ScheduleEvent series, required List<EventException> exceptions,
  required DateTime occurrenceDay, required EditScope scope, required DateTime now}); // all 은 trash 로 따로
Recurrence shiftRule(Recurrence r, {required DateTime oldDay, required DateTime newDay}); // §5.3 날짜 옮김 표
```
- `droppedOverrides` · `droppedCancelled` 가 0 보다 크면 UI 가 개수를 말하고 확인받는다(Task 14).
- [ ] **Step 1: 실패하는 테스트** — §5.3 표 9칸 · `allowedScopes`(규칙 바꾸면 thisOne 없음, 첫 회차면 following 없음, 따로 고친 회차에서 날짜·시각·종일·반복 바꾸면 thisOne 만) · 바꾼 칸만(시리즈 제목만 바꾼 all 은 시리즈 제목만 바꾸고, 따로 고친 회차는 제목 · 장소 모두 그대로 — "따로 고친 값이 이긴다". 따로 고친 회차에서 열어 제목을 바꾼 all 은 시리즈와 그 회차 둘 다 제목이 바뀌고 그 회차의 장소는 시리즈로 번지지 않음) · 시각만 바꾼 all 은 따로 고친 회차 버림+개수 · 지운 회차: 시각만 → 유지, 날짜 +2일 → 같이 옮김, 새 규칙에 없는 날 → 버림+개수 · `shiftRule` 표 6행(매주 요일 이동, 매월 n일, n번째 x요일, 5번째→마지막, 마지막 날 유지/아니면 n일) · UNTIL 이동 · COUNT 나누기(남은 횟수).
- [ ] **Step 2~4** · **Step 5: 커밋** — `feat(walk): 일정 시리즈 편집 — 이 일정만 · 이후 · 모두`

### Task 14: 반복 UI · 범위 고르기 · 되돌리기

스펙 §5.2(반복 칸) · §5.3(되돌리기 5초).

**Files:** Create `widget/recurrence_sheet.dart`(안 함 · 매일 · 매주 · 매월 · 매년 · 직접: 간격 1~99, 요일 여러 개, 매월 4종, 끝: 없음/날짜까지/n회) · `widget/edit_scope_dialog.dart` · Modify editor · detail · 행 동작 · Test 1:1

- 저장/지우기 때 반복 일정이면 `allowedScopes` 결과만 보이는 범위 고르기 → 버릴 것이 있으면 `AppConfirmDialog`("따로 고친 날 n개 · 지운 날 n개가 사라져요") → 적용. 회차 고치기 · 지우기 · "이후 모두"는 `AppSnackBar` [되돌리기] 5초(되돌리기 = 적용 전 스냅숏 행을 되써 넣음 — `ScheduleUseCase.undo(UndoToken)`), 시리즈 · 홑 일정 지우기는 휴지통.
- [ ] **Step 1: 실패하는 테스트** — 시트 각 모드가 맞는 `Recurrence` · 매월 시작일이 5번째 x요일이면 "마지막 x요일" 제안 · 범위 대화상자 항목 숨김 · 되돌리기 후 원래 회차 · 상세에 반복 말 · 행 ⟳.
- [ ] **Step 2~4** · **Step 5: 커밋** — `feat(walk): 일정 반복 칸 · 범위 고르기 · 되돌리기`

---

## 1d 주 · 일 · 검색

### Task 15: 주 · 일 보기(시간 눈금)

스펙 §5.1(주 · 일).

**Files:** Create `widget/time_grid.dart` · Modify `schedule_page.dart` · `schedule_cubit.dart` · Test 1:1

- 세로 24시간 + 위 종일 칸, 겹치면 나란히(같은 묶음의 열 수로 나눔), 열면 지금 시각(오늘 아니면 8시)이 보이게 스크롤, 빈 칸 길게 누르면 그 시각(30분 단위)으로 작성, 좌우 밀어 주/일 넘김, 자정 걸친 일정은 두 날에 잘려 보임.
- [ ] **Step 1: 실패하는 테스트** — 겹친 둘이 반반 폭 · 종일 칸 · 처음 스크롤 위치 · 길게 누른 14:40 → 14:30 시작 · 자정 걸침 · 주 시작 설정 · 360dp.
- [ ] **Step 2~4** · **Step 5: 커밋** — `feat(walk): 일정 주 · 일 보기`

### Task 16: 검색

스펙 §5.1(🔍: 제목 · 메모 · 장소 포함 일치, 지난 것 포함, 반복은 시리즈 하나로).

**Files:** Create `lib/domain/schedule/usecase/schedule_search.dart`(`List<ScheduleEvent> searchEvents(Iterable<ScheduleEvent>, String query)` 대소문자 무시 · 공백 다듬기 · 덮어쓴 회차의 글도 대상이면 그 시리즈) · `page/schedule_search_page.dart` · `cubit/schedule_search_cubit.dart` · Modify `tools_tab.dart`(일정 칸 🔍, tooltip) · Test 1:1

- 결과 행: 시리즈면 다음 회차(없으면 마지막 회차) 날짜 + ⟳. 누르면 그 회차 상세.
- [ ] **Step 1: 실패하는 테스트** — 메모 일치 · 반복 시리즈 한 줄 · 휴지통 제외 · 빈 검색어 빈 결과 · 덮어쓴 회차 제목 일치.
- [ ] **Step 2~4** · **Step 5: 커밋** — `feat(walk): 일정 검색`

---

### Task 17: 문서 · 전체 검증

**Files:** `apps/walk/docs/{plan,history,testing,status}.md` · `docs/status.md`(walk 줄 최신화) · 스펙 머리 상태

- [ ] `apps/walk/docs/plan.md` "## 화면" 에 `### 일정`(설계 링크 · 결정 요약), "## 완료 조건" 에 일정 묶음.
- [ ] `history.md` `## 2026-11-25 — 일정(캘린더) 1단계` — 알람 채널과 분리한 이유 · 벽시계 · 회차 계산 · 시리즈 편집 결정 · 리뷰에서 고친 것.
- [ ] `testing.md` 표에 새 테스트 파일들 + "### 포크 · 네이티브(JUnit)" 에 `EventReminderRulesTest` + `## 일정 기기 시나리오 — 대기` SC-1~SC-10: SC-1 앱 종료 상태 알림 · SC-2 재부팅 뒤 알림 · SC-3 꺼진 사이 놓친 알림(끝나기 전) · SC-4 스누즈 · SC-5 알림 눌러 상세(콜드) · SC-6 시간대 변경 · SC-7 절전(Doze) · SC-8 알람 울림과 겹침 · SC-9 백업 복원 뒤 알림 · SC-10 잠금 화면 민감한 내용 숨기기.
- [ ] `status.md` 단계 요약에 "일정" 행(**코드 완료 · 실제 폰 대기**) + `## 일정` 절(커밋 · 검증 숫자) + "다음 할 일" 한 줄. 전체 `docs/status.md` 의 walk 줄 갱신.
- [ ] 검증: `cd apps/walk && flutter analyze`(0) · `flutter test`(전부 통과, 숫자 기록) · JUnit 전체 · `cd packages/l10n && flutter test` · `cd apps/trader && flutter test test/convention` · `cd apps/walk && flutter build apk --debug`.
- [ ] 커밋 — `docs(walk): 일정 1단계 — 계획 · 기록 · 테스트 · 현황`
