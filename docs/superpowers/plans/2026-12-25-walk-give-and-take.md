# walk 주고받기 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** walk 도구 탭의 "선물"을 행사별 나감 · 들어옴과 사람별 비교가 보이는 "주고받기"로 바꾼다.

**Architecture:** 행사 · 기록 · 사람 · 유형을 한 번에 읽은 `Ledger` 스냅샷에서 합계와 비교를 순수 함수로 계산하고, 모든 화면이 같은 `Ledger` 흐름을 본다.
쓰기는 시나리오가 "무엇을 쓸지"를 정하고 저장소가 한 트랜잭션으로 쓴다. 새 코드를 옛 선물 코드 옆에 만들고 Task 8 에서 갈아 끼운다. 그때까지 앱에는 옛 화면이 보인다.

**Tech Stack:** Flutter 3.41.7 · drift · flutter_bloc · freezed · injectable · flutter_contacts · share_plus (모두 지금 의존성. 새로 넣지 않는다)

**Spec:** [주고받기 스펙](../specs/2026-12-25-walk-give-and-take-design.md). 부딪히면 스펙이 이긴다.

## Global Constraints

- 경로는 따로 적지 않으면 `apps/walk/` 기준. 명령은 `apps/walk` 에서 실행한다
- 새 의존성 · 외부 서비스 · 네트워크 호출 없음
- 화면 이름: 주고받기 · Give & Take · やりとり. 문구는 ko/en/ja 셋 다 넣고 `packages/l10n` 에서 `flutter gen-l10n`. 새 키는 `walkGive*`
- 차액 · "손해" · 갚으라는 말을 넣지 않는다. 준 것과 받은 것을 빨강 · 초록으로 가르지 않는다. 부의금에 축하 연출을 넣지 않는다
- 금액은 1원 이상 정수 원, 최대 12자리. 물건 200자, 메모 500자, 유형 이름 1~12자, 행사 이름 1~50자
- 시각은 `Clock`, id 는 `IdGenerator` 로만 얻는다. 날짜는 `CalendarDate`, DB 에서 `yyyy-MM-dd`
- UI 는 `design_system` 위젯 · 토큰과 [walk UI 가이드](../../../apps/walk/docs/ui-guide.md). Freezed 는 루트 CLAUDE.md 의 두 패턴만
- 생성 파일은 `dart run build_runner build --delete-conflicting-outputs` 로만 바꾼다
- drift 트랜잭션을 되돌리려면 클로저 안에서 throw 한다. `Err` 를 돌려주면 커밋된다
- 작업마다 `flutter analyze` 0 · 관련 테스트 통과 뒤 커밋. 전체 `flutter test` 는 Task 3 · 8 · 10 에서. 푸시하지 않는다

## Review Focus

1. 12월 결혼식의 축의금을 1월에 적음 → 자동으로는 새 행사가 되지만, 시트에서 지난해 행사를 골라 붙일 수 있다 (Task 5)
2. 저장을 두 번 빠르게 누름 → 사람 · 행사 · 기록이 하나씩만 생긴다 (Task 5)
3. 고르는 사이 같은 번호가 이미 등록됨 → 오류 대신 그 사람에게 기록된다 (Task 2)
4. 이름이 아주 길거나 금액이 12자리인 행 → 360dp · 1.3배에서도 넘치지 않는다 (Task 6 · 7)
5. 주인의 이름을 고침 → 자동 이름 행사는 새 이름으로 보이고, 직접 적은 이름은 그대로다 (Task 6)

## 파일 구조

| 파일 | 맡은 일 |
|---|---|
| `lib/domain/gift/ledger/entity/{event_type,gift_event,gift_entry,ledger}.dart` | 값과 스냅샷 |
| `lib/domain/gift/ledger/entity/{event_choice,person_ref,entry_draft,event_draft}.dart` | 화면이 넘기는 입력 |
| `lib/domain/gift/ledger/policy/{event_matching,tally,comparison,ledger_validator}.dart` | 순수 규칙 |
| `lib/domain/gift/ledger/repository/ledger_repository.dart` · `lib/data/gift/ledger/drift_ledger_repository.dart` | 읽기 흐름과 트랜잭션 쓰기 |
| `lib/domain/gift/ledger/usecase/ledger_use_case.dart` + `scenario/{save_entry,save_event,delete_person,manage_event_types}_scenario.dart` | 화면이 주입받는 파사드 |
| `lib/domain/gift/ledger/export/ledger_csv.dart` · `lib/data/gift/ledger/ledger_exporter.dart` | CSV |
| `lib/presentation/gift/{home,event,entry,person}/` | 화면 |

---

### Task 1: 규칙 — 행사 연결 · 합계 · 비교

**Files:**
- Create: 위 표의 `entity/` 전부, `policy/{event_matching,tally,comparison}.dart`
- Modify: `lib/domain/gift/common/calendar_date.dart`
- Test: `test/domain/gift/ledger/policy/{event_matching,tally,comparison}_test.dart`, `test/domain/gift/common/calendar_date_test.dart`

**Interfaces — Produces:**

```dart
int CalendarDate.daysTo(CalendarDate other); // UTC 로 계산(서머타임에 하루가 밀리지 않게)

class EventType { String id; String name; bool isBuiltin; int sortOrder; }
abstract final class BuiltinEventTypes {
  // builtin.wedding 결혼 · builtin.funeral 장례 · builtin.birthday 생일
  // builtin.first_birthday 돌잔치 · builtin.holiday 명절 · builtin.other 기타 (이 순서가 seeds 순서)
  static const seeds = [(id: ..., name: ...)];
  static bool isYearly(String typeId);    // 생일 · 명절
  static bool isOwnerless(String typeId); // 명절
}
enum EventOwner { me, person, none }
class GiftEvent { String id; String typeId; EventOwner owner; String? ownerPersonId; String? title;
                  CalendarDate occurredOn; DateTime createdAt; DateTime updatedAt; }
class GiftEntry { String id; String eventId; String personId; Direction direction; int? amount;
                  String? item; String? memo; DateTime createdAt; DateTime updatedAt; }
class Ledger {
  List<Person> people; List<EventType> types; List<GiftEvent> events; List<GiftEntry> entries;
  Person personOf(GiftEntry e); GiftEvent eventOf(GiftEntry e); EventType typeOf(GiftEvent e);
  Person? ownerOf(GiftEvent e); List<GiftEntry> entriesOf(String eventId);
}

sealed class EventChoice { auto(CalendarDate date) = AutoEvent; existing(String eventId) = ExistingEvent;
                           create({CalendarDate date, String title}) = NewEvent; }
sealed class PersonRef { existing(Person person) = ExistingPerson;
                         contact({String name, String? phone, String? fillPersonId}) = ContactPerson;
                         named(String name) = NamedPerson; }
class EntryDraft { String? id; PersonRef? person; Direction direction; String typeId; int? amount;
                   String item; String memo; EventChoice event; }
class EventDraft { String? id; String typeId; EventOwner owner; PersonRef? ownerPerson; String title; CalendarDate date; }

EventOwner ownerFor(Direction direction, String typeId);
GiftEvent? findMatchingEvent(List<GiftEvent> events, {required Direction direction,
    required String? personId, required String typeId, required CalendarDate date});
/// 유형 · 방향 · 사람을 바꾼 뒤의 선택. 풀리면 지금 행사의 날짜로 AutoEvent.
EventChoice choiceAfterChange(EventChoice current, {required GiftEvent? currentEvent,
    required bool typeOrDirectionChanged, required String? previousPersonId, required String? personId});

class Side { int amount; int items; int entries; int people; String? singleItem; bool get isEmpty; }
class Tally { Side given; Side received; }
Tally tallyOf(Iterable<GiftEntry> entries);

class ComparisonRow { EventType type; int? year; List<GiftEntry> given; List<GiftEntry> received; }
List<ComparisonRow> compareWith(Ledger ledger, String personId);
class Counterpart { List<GiftEntry> recent; int more; }
Counterpart counterpartOf(Ledger ledger, {required String personId, required Direction direction,
    required String typeId, String? excludeEntryId}); // direction 의 반대쪽을 찾는다
```

- [ ] **Step 1: 실패하는 테스트** — 아래 표를 그대로 테스트로 옮긴다

`findMatchingEvent`(민수 = `m`, 지연 = `j`):

| 이름 | 있는 행사 | 찾기 | 결과 |
|---|---|---|---|
| 결혼은 같은 해 | 민수 결혼 2026-01-02 | 줌 · m · 결혼 · 2026-12-30 | 그 행사 |
| 해가 다르면 아님 | 민수 결혼 2025-12-31 | 줌 · m · 결혼 · 2026-01-01 | null |
| 남의 행사는 아님 | 민수 결혼 2026-01-02 | 줌 · j · 결혼 · 2026-01-02 | null |
| 받은 것은 내 행사 | 내 생일 2026-05-01 | 받음 · m · 생일 · 2026-05-03 | 그 행사 |
| 장례 31일 | 민수 장례 2026-01-01 | 줌 · m · 장례 · 2026-02-01 / 02-02 | 그 행사 / null |
| 명절은 방향 · 사람 무관 | 주인 없는 명절 2026-02-17 | 받음 · j · 명절 · 2026-02-20 | 그 행사 |
| 기타는 같은 날 | 민수 기타 2026-03-01 | 줌 · m · 기타 · 03-01 / 03-02 | 그 행사 / null |
| 사용자 유형은 같은 날 | `type-1` 2026-03-01 | 줌 · m · type-1 · 03-02 | null |
| 가까운 것 먼저, 같으면 나중에 만든 것 | 장례 01-01 · 01-20 | 01-15 | 01-20 것 |
| 사람을 안 골랐으면 | 민수 결혼 | 줌 · null | null |

`choiceAfterChange`: 유형이나 방향을 바꾸면 `ExistingEvent` · `NewEvent` 모두 그 날짜의 `AutoEvent`. 사람을 m → j 로 바꿀 때 주인이 m 인 행사와
줌의 `NewEvent` 는 풀리고, 내 행사(`owner: me`)와 받음의 `NewEvent` 는 그대로다. 사람이 null → m 이면 그대로다. `AutoEvent` 는 늘 그대로다.

```dart
test('금액 없는 물건은 개수로만 세고 합계에 넣지 않는다', () {
  final t = tallyOf([given(amount: 100000), given(item: '핸드크림'), given(amount: 50000, item: '와인'), received(item: '커피')]);
  expect((t.given.amount, t.given.items, t.given.entries), (150000, 1, 3));
  expect(t.given.singleItem, isNull);
  expect((t.received.amount, t.received.items, t.received.singleItem), (0, 1, '커피'));
});
test('민수에게 결혼 10만을 주고 내 결혼식에서 8만을 받으면 한 줄이다', () {
  final row = compareWith(ledger, 'm').single;
  expect((row.type.id, row.year, row.given.single.amount, row.received.single.amount),
      (BuiltinEventTypes.wedding, null, 100000, 80000));
});
test('생일은 해마다 한 줄, 새 해가 위. 한쪽만 있으면 다른 쪽은 빈 목록이다', () {
  final rows = compareWith(birthdays, 'm'); // 2026 줌+받음, 2025 줌
  expect([for (final r in rows) r.year], [2026, 2025]);
  expect(rows.last.received, isEmpty);
});
test('반대쪽은 최근 두 건과 나머지 수다', () {
  final c = counterpartOf(threeReceivedBirthdays, personId: 'm', direction: Direction.given, typeId: BuiltinEventTypes.birthday);
  expect((c.recent.length, c.more), (2, 1));
  expect(c.recent.first.id, 'latest');
});
```

`daysTo`: `2026-02-28 → 2026-03-01` 은 1, 거꾸로는 -1.

- [ ] **Step 2:** `flutter test test/domain/gift/ledger` → 컴파일 실패
- [ ] **Step 3: 구현.** 비교 줄은 유형의 `sortOrder` 순, 유형 안에서 해 내림차순. 칸 안의 기록은 행사 날짜 · `createdAt` 내림차순. `Side.people` 은 서로 다른 사람 수
- [ ] **Step 4:** build_runner 뒤 같은 테스트 통과
- [ ] **Step 5:** 커밋 `feat(walk): 주고받기 규칙 — 행사 연결 · 합계 · 사람 비교`

### Task 2: 저장 — 표 · 저장소 · 시나리오

**Files:**
- Modify: `lib/data/gift/database/{tables,gift_database,mappers}.dart`, `packages/core/lib/src/error/failure_code.dart`, `packages/l10n/lib/src/failure_localizations.dart`, ARB 셋
- Create: `ledger_repository.dart`, `drift_ledger_repository.dart`, `ledger_validator.dart`, `ledger_use_case.dart`, 시나리오 넷
- Test: `test/data/gift/database/gift_database_test.dart`, `test/domain/gift/ledger/usecase/ledger_use_case_test.dart`; Modify: `test/support/gift_fakes.dart`(`TestApp.ledger` 추가)

**Interfaces:**
- Consumes: Task 1 의 모든 형
- Produces:

```dart
typedef EntryWrite = ({Person? newPerson, Person? updatedPerson, GiftEvent? newEvent, GiftEntry entry});
typedef EventWrite = ({Person? newPerson, Person? updatedPerson, GiftEvent event});

@lazySingleton
class LedgerUseCase {
  LedgerUseCase(LedgerRepository repository, IdGenerator ids, Clock clock);
  Stream<Result<Ledger>> watch();
  Future<Result<Ledger>> get();
  Future<Result<GiftEntry>> saveEntry(EntryDraft draft);
  Future<Result<void>> deleteEntry(String id);
  Future<Result<GiftEvent>> saveEvent(EventDraft draft);
  Future<Result<void>> deleteEvent(String id); // 기록도 함께
  Future<Result<void>> deletePerson(String id, {required String Function(GiftEvent event) titleOf});
  Future<Result<EventType>> addType(String name, {required List<String> shownNames});
  Future<Result<void>> renameType(String id, String name, {required List<String> shownNames});
  Future<Result<void>> deleteType(String id);
}
```

`shownNames` 는 기본 유형의 지금 언어 이름이다. DB 의 한국어 이름과 함께 겹침을 막는다.

표는 스펙 §6 그대로다(`EventTypes` · `GiftEvents`(SQL 이름 `events`) · `GiftEntries`(SQL 이름 `entries`)). `entries` 에
`CHECK (amount IS NOT NULL OR item IS NOT NULL)`. 옛 표는 Task 8 까지 함께 둔다. `People.relation` 에 기본값 `other` 를 준다.
`schemaVersion = 2`, `onUpgrade` 는 모든 표를 지우고 `onCreate` 와 같은 길로 다시 만든다.

새 `FailureCode`: `giveEntryEmpty`("금액이나 물건 이름을 적어 주세요") · `giveEventTitleLength`("행사 이름을 1~50자로 적어 주세요"). 사람 없음과 유형 이름 오류는
있는 코드(`recordPersonRequired` · `recordTypeName*` · `recordTypeInUse` · `recordTypeBuiltin`)를 쓴다.

- [ ] **Step 1: 실패하는 테스트.** DB: 버전 1 파일(옛 표와 사람 한 명)을 열면 사람 0명 · 기본 유형 여섯. 금액과 물건이 모두 null 인 행은 거부. 행사가 있는 유형은 지워지지 않는다.

```dart
test('새 연락처 · 새 행사 · 기록이 함께 저장된다', () async {
  final e = okOf(await app.ledger.saveEntry(draft(person: contact('민수', '01012345678'), amount: 100000)));
  final l = okOf(await app.ledger.get());
  expect((l.people.length, l.events.length, l.entries.length), (1, 1, 1));
  expect((l.eventOf(e).owner, l.eventOf(e).ownerPersonId, l.eventOf(e).title), (EventOwner.person, l.people.single.id, null));
});
test('기록 쓰기가 실패하면 사람도 행사도 남지 않는다', ...);   // 없는 유형 id → Err, 셋 다 0
test('그사이 등록된 번호면 그 사람에게 적는다', ...);            // 사람 1명, entry.personId 는 원래 사람
test('같은 사람이라고 답하면 번호를 채운다', ...);               // fillPersonId → 사람 1명, phone 채워짐
test('금액도 물건도 없으면 giveEntryEmpty', ...);              // 공백만 적은 물건도 같다. 0원도 같다
test('사람을 바꾸면 빈 자동 행사는 지워진다', ...);              // 민수 결혼 → 지연 결혼, 행사 1개
test('이름을 붙인 행사는 비어도 남는다', ...);
test('주인을 지우면 다른 기록이 있는 행사는 이름을 굳혀 남긴다', ...); // title '민수 결혼', owner person, ownerPersonId null
test('주인을 지우면 다른 기록이 없는 행사는 이름이 있어도 지운다', ...);
test('지운 사람만 있던 내 자동 행사도 지운다', ...);
test('영어 화면에서 Wedding 은 겹치는 유형 이름이다', ...);        // shownNames: ['Wedding'] → recordTypeNameTaken, 대소문자 무시
```

- [ ] **Step 2:** `flutter test test/data/gift test/domain/gift/ledger` → 실패
- [ ] **Step 3: 구현.** `watch()` 는 네 표 가운데 하나라도 바뀌면 한 트랜잭션에서 네 표를 읽어 `Ledger` 를 낸다(표마다 따로 구독하면 기록만 있고 행사가 없는 순간이 생긴다).
      `saveEntry` 는 `get()` 으로 사람과 행사를 정한 뒤 `EntryWrite` 하나를 쓴다. 쓰기 순서는 사람 → 행사 → 기록 → `title` 이 null 이고 기록이 없는 행사 지우기.
      `saveEvent` 는 새 행사일 때 이름이 필수, 고칠 때는 빈 이름이면 null(자동 이름)로 둔다. 기록 없는 행사의 이름은 비울 수 없다(`giveEventTitleLength`)
- [ ] **Step 4:** 테스트 통과, `flutter analyze` 0
- [ ] **Step 5:** 커밋 `feat(walk): 주고받기 저장 — 행사 표와 한 트랜잭션 쓰기`

### Task 3: 옛 백업 — 선물 영역만 건너뛰기

**Files:**
- Modify: `lib/data/backup/default_backup_service.dart`, `lib/domain/backup/backup_service.dart`, `lib/domain/backup/backup_failure.dart`, `lib/presentation/backup/widget/{restore_areas_sheet,backup_area_labels}.dart`, ARB 셋
- Test: `test/data/backup/default_backup_service_test.dart`, `test/presentation/backup/widget/restore_areas_sheet_test.dart`

**Interfaces — Produces:** `AreaAvailability.olderSchema`, `BackupFailure.olderAreaSchema`,
`DefaultBackupService({Map<BackupAreaId, int> oldestReadable = const {BackupAreaId.gift: 2}})`

- [ ] **Step 1: 실패하는 테스트**
  - `옛 스키마 영역은 olderSchema 이고 나머지는 복원된다`: 기존 `newer area schema…` 테스트와 같은 틀에서 chat 을 schema 1 로 내보내고, chat 의 schema 2 ·
    `oldestReadable: {chat: 2}` 인 서비스로 검사한다. `{diary: ok, chat: olderSchema}` 이고 chat 의 `validate` 는 불리지 않는다. diary 만 복원하면 성공, chat 을 고르면 `olderAreaSchema`
  - `되돌리기에서 읽을 수 없는 옛 영역은 건너뛰고 나머지는 되돌린다`: `oldestReadable` 에 든 영역의 `validate` 가 던져도 `undo()` 는 Ok 이고 diary 는 되돌아온다
  - `그 밖의 영역이 깨졌으면 되돌리기는 지금처럼 실패한다`
  - 시트: olderSchema 행은 꺼져 있고 "예전 형식이라 복원할 수 없어요"를 보인다
- [ ] **Step 2:** `flutter test test/data/backup test/presentation/backup` → 실패
- [ ] **Step 3: 구현.** `inspect` 의 판정은 새것 → 옛것 → ok 순. `_replayUndo` 는 `skipUnreadable || oldestReadable.containsKey(area.id)` 일 때 건너뛴다
- [ ] **Step 4:** 같은 테스트와 `flutter test` 전체 통과
- [ ] **Step 5:** 커밋 `fix(walk): 옛 형식 백업 영역만 건너뛰고 나머지는 복원`

### Task 4: 사람 고르기

**Files:**
- Create: `lib/presentation/gift/person/widget/person_ref_picker.dart`, `lib/presentation/gift/person/cubit/person_ref_picker_cubit.dart`
- Modify: `lib/domain/gift/person/policy/contact_matching.dart`, `lib/domain/gift/person/entity/contact_candidate.dart`, ARB 셋
- Test: `test/domain/gift/person/policy/contact_matching_test.dart`, `test/presentation/gift/person/person_ref_picker_test.dart`

**Interfaces — Produces:**
- `ContactCandidate` 에 `String? registeredPersonId`(번호가 같은 사람, 번호 없는 연락처는 번호 없는 같은 이름)와
  `String? sameNamePersonId`(연락처에 번호가 있고, 같은 이름의 사람이 번호 없이 하나만 있을 때). `isRegistered` 는 `registeredPersonId != null` 인 getter
- `Future<PersonRef?> showPersonRefPicker(BuildContext context, {String? notice})`

- [ ] **Step 1: 실패하는 테스트.** 위 두 값의 규칙. 화면:
  - 이미 주고받은 사람이 먼저, 전화번호부가 아래. 등록된 연락처는 아래에 되풀이하지 않는다
  - 권한을 묻기 전에는 [전화번호부에서 찾기]만 있고, 시트를 여는 것만으로 `requests == 0`. 누르면 1
  - 이미 허용됐으면 버튼 없이 연락처가 보인다. 영구 거부면 [설정에서 허용하기]가 보이고 이름 추가는 된다
  - 연락처를 고르면 `ContactPerson`, 닫아도 DB 의 사람은 0명
  - 이름만 있는 민수가 있을 때 번호 있는 민수를 고르면 "이미 있는 민수와 같은 사람인가요?". [같은 사람] → `fillPersonId` 가 채워짐, [다른 사람] → null, 바깥을 눌러 닫음 → 시트에 남는다
  - "민수"를 적으면 같은 이름이 있어도 맨 끝에 "'민수' 새로 추가" → `NamedPerson('민수')`. 30자가 넘으면 30자까지
- [ ] **Step 2:** 두 테스트 파일 → 실패
- [ ] **Step 3: 구현.** 지금 `person_picker_sheet.dart` 의 `AppSheetScaffold.draggable` 틀과 `contact_import_cubit.dart` 의 권한 처리를 따른다
- [ ] **Step 4:** 통과
- [ ] **Step 5:** 커밋 `feat(walk): 사람 고르기에서 전화번호부까지 한 번에 찾기`

### Task 5: 기록 적기

**Files:**
- Create: `lib/presentation/gift/entry/{cubit/entry_edit_cubit,page/entry_edit_page,widget/event_choice_sheet,widget/counterpart_banner,widget/event_type_sheet}.dart`, `lib/presentation/gift/common/event_label.dart`
- Modify: ARB 셋, `test/support/pump_gift.dart`(`LedgerUseCase` 등록)
- Test: `test/presentation/gift/entry/entry_flow_test.dart`, `test/presentation/gift/common/event_label_test.dart`

**Interfaces — Produces:**

```dart
static Future<void> EntryEditPage.open(BuildContext context, {String? entryId, String? personId, String? eventId});
extension EventTypeLabel on EventType { String label(AppLocalizations l10n); } // 기본 유형은 화면 언어로
String eventLabel(AppLocalizations l10n, GiftEvent event, EventType type, String? ownerName);
String sideLabel(AppLocalizations l10n, Side side); // '10만' 이 아니라 '100,000원 · 물건 1개', 비면 '–'
```

`eventLabel`: 이름이 있으면 그대로, 없으면 "민수 결혼" · "내 결혼" · "2026년 2월 명절". 스펙 그림의 "45만"은 자리를 보인 것이고 화면은 `formatWon` 을 쓴다.

- [ ] **Step 1: 실패하는 테스트**
  - `사람 · 유형 · 금액만으로 저장된다`: 민수 · 결혼 · 100000 → "민수 결혼", 오늘 날짜, 화면이 닫힌다
  - `물건만 적어도 저장되고 둘 다 비면 까닭을 보이고 남는다`
  - `[10만]을 누르면 100,000`
  - `찾은 행사가 있으면 그 이름과 날짜, 없으면 "새 행사 · 오늘"이 보인다`
  - `지난해 12월 결혼식을 시트에서 골라 붙인다`(Review Focus 1): 저장 뒤 행사 수는 그대로다
  - `"새 행사로 만들기"를 고르면 같은 해 행사가 있어도 따로 만든다`
  - `기준 날짜를 지난해로 바꾸면 지난해 행사를 찾는다`
  - `고른 행사는 유형을 바꾸면 풀린다`
  - `민수 결혼을 고르면 받은 8만과 내 결혼 이름이 띠로 보이고, 없으면 띠가 없다`
  - `고칠 때 자기 자신은 띠에 나오지 않는다`
  - `저장을 두 번 눌러도 기록은 하나다`(Review Focus 2)
  - `eventId 로 열면 유형 · 행사가 고정이고 [저장하고 계속 추가]가 있다`: 세 번 저장하면 사람 고르기에 "이번에 3명", 기록 3건, 행사 1개. 이 버튼은 다른 길로 열면 없다
  - `적은 뒤 닫으면 버리기를 확인하고, 안 적었으면 바로 닫는다`
  - `유형은 마지막에 쓴 것으로 시작한다`: `SharedPreferences` 키 `gift_last_event_type`. 지워진 유형이면 결혼
  - `360×640 · 1.3배 · ko/en/ja 에서 넘치지 않고 저장이 보인다`
- [ ] **Step 2:** `flutter test test/presentation/gift/entry test/presentation/gift/common` → 실패
- [ ] **Step 3: 구현.** 고르는 값은 cubit, 글은 화면이 갖는다(지금 `record_edit_cubit` 과 같게). 틀은 `FormScaffold`, 띠는 `AppBanner(tone: info)`. 닫기 확인은 `PopScope` + `AppConfirmDialog`
- [ ] **Step 4:** 통과
- [ ] **Step 5:** 커밋 `feat(walk): 기록 적기 — 행사 자동 연결과 지난 기록 띠`

### Task 6: 첫 화면 — 행사 · 사람 · 유형

**Files:**
- Create: `lib/presentation/gift/home/{cubit/ledger_cubit,page/give_and_take_page,widget/events_view,widget/people_ledger_view,widget/types_view,widget/tally_line}.dart`, `lib/presentation/gift/event/page/type_events_page.dart`
- Modify: ARB 셋
- Test: `test/presentation/gift/home/give_and_take_page_test.dart`

**Interfaces:**
- Consumes: `LedgerUseCase` · `tallyOf` · `eventLabel` · `sideLabel` · `EntryEditPage.open`
- Produces: `GiveAndTakePage`, `LedgerCubit extends Cubit<Loadable<Ledger>>`(`retry()`), `TypeEventsPage.open(context, typeId)`,
  `EventsView({required Ledger ledger, required List<GiftEvent> events, bool showTotal})`

- [ ] **Step 1: 실패하는 테스트**
  - `열면 행사가 먼저, 새 날짜순 · 연도별`
  - `맨 위 합계는 모든 기록의 나감 · 들어옴`이고 사람 · 유형에는 없다
  - `나감과 들어옴이 섞인 명절은 둘 다 보인다`, `물건 한 건이면 이름을 보인다`, `기록 없는 행사도 보인다`
  - `사람: 이름순, 준 것 · 받은 것, 번호 일부로 찾기`
  - `유형: 합계, 누르면 그 유형의 행사만`
  - `사용자 유형을 길게 누르면 이름 바꾸기 · 지우기, 기본 유형은 아무 일도 없다`. 행사가 있으면 지울 수 없다고 알린다
  - `비었으면 "주고받은 것을 적어 보세요"와 [기록 적기]`
  - `민수를 민석으로 고치면 자동 행사는 "민석 결혼", 이름을 붙인 행사는 그대로`(Review Focus 5)
  - `30자 이름 · 999,999,999,999원 · 360dp · 1.3배 · ko/en/ja 에서 넘치지 않는다`(Review Focus 4)
- [ ] **Step 2:** `flutter test test/presentation/gift/home` → 실패
- [ ] **Step 3: 구현.** 묶음 머리는 `AppSectionHeader`, 행은 `AppListTile`. 이름은 한 줄 말줄임, 합계는 다음 줄로 내려가도 된다. 행을 누르는 콜백의 상세 화면은 Task 7 에서 잇는다
- [ ] **Step 4:** 통과
- [ ] **Step 5:** 커밋 `feat(walk): 주고받기 첫 화면 — 행사 · 사람 · 유형`

### Task 7: 행사 상세 · 사람 비교

**Files:**
- Create: `lib/presentation/gift/event/{page/event_detail_page,page/event_edit_page}.dart`, `lib/presentation/gift/person/{page/person_compare_page,widget/comparison_table}.dart`
- Modify: Task 6 의 세 view(누르면 열기), ARB 셋
- Test: `test/presentation/gift/event/event_flow_test.dart`, `test/presentation/gift/person/person_compare_test.dart`

**Interfaces — Produces:** `EventDetailPage.open(context, eventId)`, `EventEditPage.open(context, {String? eventId})`, `PersonComparePage.open(context, personId)`

- [ ] **Step 1: 실패하는 테스트**
  - 행사: `민수 80,000원 아래 "내가 준 것(결혼) 100,000원"`, 반대쪽이 없으면 "–", 생일은 "2025 스타벅스 쿠폰", 세 건이면 두 건과 "외 1건"
  - `[사람 추가]는 내 행사면 받았어요, 남의 행사면 줬어요로 연다`
  - `행사 만들기는 이름이 "내 결혼"으로 채워지고, 비우면 저장되지 않는다`
  - `행사 고치기: 날짜 · 유형 · 이름 · 주인을 바꾸면 상세에 보인다`
  - `행사 지우기는 "기록 3개도 함께 지워져요"를 확인한다`
  - 비교: `결혼 줄에 왼쪽 100,000원, 오른쪽 80,000원`(왼쪽의 x 좌표가 더 작다), `생일은 2026 · 2025 두 줄`, `돌잔치의 준 것은 "–"`
  - `화면 어디에도 "20,000원"과 "차이"가 없다`(차액을 보이지 않는다)
  - `칸을 누르면 고치기, ＋ 는 민수가 골라진 기록 적기`
  - `사람 지우기는 기록 수를 알리고, 지우면 앞 화면으로 돌아간다`
  - `보고 있는 행사나 사람이 지워지면 안내를 보인다`
  - `1.3배 · 360dp 에서 유형 이름이 두 칸 위로 올라가고, 12자리 금액도 넘치지 않는다`(Review Focus 4)
- [ ] **Step 2:** 두 파일 → 실패
- [ ] **Step 3: 구현.** `ComparisonTable` 은 `MediaQuery.textScalerOf(context).scale(1) >= 1.3` 이거나 폭이 360dp 보다 좁으면 머리를 위로 올린다. `titleOf` 에는 `eventLabel` 을 넘긴다
- [ ] **Step 4:** 통과
- [ ] **Step 5:** 커밋 `feat(walk): 행사 상세와 사람 비교`

### Task 8: 갈아 끼우기

**Files:**
- Modify: `lib/presentation/shell/page/{tools_tab,main_shell_page}.dart`, `lib/presentation/gift/home/widget/{gift_menu,gift_new_record_button}.dart`, `lib/data/gift/database/*`, `lib/data/backup/area/gift_backup_area.dart`, `lib/presentation/backup/widget/backup_area_labels.dart`, 사람 `entity` · 편집 화면 · 시나리오, `format.dart`, ARB 셋, `failure_code.dart`
- Delete: `lib/{domain,data}/gift/{note,occasion,record}/`(`Direction` 은 `ledger/entity/` 로 옮긴다), `lib/presentation/gift/record/`, 옛 `gift_page` · `people_view` · `person_detail*` · `note_sheet` · `contact_import*` · `import_contacts_scenario` · `import_result` · `relation`, 그 테스트
- Test: `test/data/backup/area/gift_backup_area_test.dart`, `test/presentation/shell/page/{tools_tab,main_shell_page}_test.dart`, `test/presentation/gift/person/person_edit_test.dart`

- [ ] **Step 1: 테스트를 새 기준으로 고친다**
  - 도구 탭 라벨이 세 언어에서 주고받기 · Give & Take · やりとり 이고 기존 `expectTopTabsFit` 이 하한 0.65 로 통과한다
  - ＋ 는 기록 적기, ⋮ 는 행사 만들기(내보내기는 Task 9). `_aiScreen` 은 `'주고받기'`
  - 백업: 네 표를 내보내고 되돌리면 같다. 없는 사람 · 없는 행사를 가리키는 행, 금액과 물건이 둘 다 빈 기록 · 모르는 `owner` 는 `integrity`. 개수 문구는 "사람 {people}명 · 기록 {records}개"
  - 사람 편집은 이름과 번호만 있다. 번호가 겹치면 그 사람으로 가는 길을 준다(지금 동작 유지)
- [ ] **Step 2:** 바꾼 테스트 → 실패
- [ ] **Step 3: 구현.** 화면을 바꾼 뒤 옛 코드를 지운다. `People` 에서 `relation` · `memo` 를 뺀다. `schemaVersion` 은 2 그대로 둔다(아직 나간 적이 없다).
      `FailureCode` 에서 안 쓰는 `recordTitleLength` · `recordAmountRequired` · `recordTypeLastVisible` 과 안 쓰는 `walkGift*` 키를 세 언어에서 지운다
- [ ] **Step 4:** `grep -rn 'NoteUseCase\|RecordUseCase\|ImportContacts\|OccasionKind\|Relation\.' lib/domain/gift lib/data/gift lib/presentation/gift lib/data/backup` 결과 없음,
      `flutter analyze` 0, `flutter test` 전체 통과. 공유 패키지를 고쳤으니 다른 앱도 `flutter analyze` 를 돌린다
- [ ] **Step 5:** 커밋 `feat(walk): 선물을 주고받기로 — 옛 화면과 표 정리`

### Task 9: CSV 내보내기

**Files:**
- Create: `lib/domain/gift/ledger/export/ledger_csv.dart`, `lib/data/gift/ledger/ledger_exporter.dart`
- Modify: `gift_menu.dart`, ARB 셋
- Test: `test/domain/gift/ledger/export/ledger_csv_test.dart`, `test/presentation/gift/home/export_test.dart`

**Interfaces — Produces:**

```dart
typedef CsvLabels = ({List<String> headers, String given, String received,
    String Function(GiftEvent) eventTitle, String Function(EventType) typeName});
String buildLedgerCsv(Ledger ledger, CsvLabels labels);
abstract interface class LedgerExporter { Future<Result<void>> share(String csv, String fileName); }
```

- [ ] **Step 1: 실패하는 테스트**

```dart
test('BOM · CRLF · 열 순서', () {
  expect(csv, startsWith('\uFEFF날짜,행사,유형,사람,전화번호,방향,금액,물건,메모\r\n'));
  expect(csv, contains('2026-06-13,민수 결혼,결혼,민수,010-1234-5678,줬어요,100000,,\r\n'));
});
test('쉼표 · 따옴표 · 줄바꿈은 감싼다', () => expect(csvOf(memo: 'a,"b"\nc'), contains('"a,""b""\nc"')));
for (final s in ['=1+1', '+1', '-1', '@a', '\ta']) test('수식 막기 $s', () => expect(csvOf(item: s), contains("'$s")));
```

  화면: 기록이 없으면 [내보내기]가 없다. 누르면 이름 · 전화번호 · 금액이 담긴다고 알린 뒤 `주고받기_20261225.csv` 로 넘긴다. 실패하면 오류 스낵바
- [ ] **Step 2:** 두 파일 → 실패
- [ ] **Step 3: 구현.** 날짜 오름차순. `+82` 가 아닌 해외 번호는 `+` 로 시작하므로 앞에 `'` 가 붙는다. 공유는 `workspace_share.dart` 처럼 `MediaPickGuard.run` 안에서 한다.
      임시 파일은 캐시의 `gift_export/` 에 두고 내보낼 때마다 폴더를 비운다
- [ ] **Step 4:** 통과
- [ ] **Step 5:** 커밋 `feat(walk): 주고받기 CSV 내보내기`

### Task 10: 문서 · 기기 확인

**Files:**
- Create: `apps/walk/docs/features/give-and-take/{plan,history,testing}.md`
- Modify: `apps/walk/docs/{README,status}.md`, `docs/{README,status}.md`, `CLAUDE.md`, 스펙과 `2026-12-25-gift-mvp.md` 의 `apps/gift/docs` 링크
- Delete: `apps/gift/docs/`(남는 파일이 없으면 `apps/gift/` 도)

- [ ] **Step 1:** 문서를 옮기고 `cd apps/trader && flutter test test/convention` 통과
- [ ] **Step 2:** `flutter analyze` 0, `flutter test` 전체 통과, `flutter build apk --release` 성공
- [ ] **Step 3:** 에뮬레이터에서 확인하고 화면을 남긴다
  - 연락처 거부 → 이름으로 저장, 허용 → 연락처에서 골라 저장
  - 민수 결혼 10만 → 내 결혼식 만들기 → 민수 8만 · 두 명 더 이어 적기 → 민수 비교에 10만과 8만이 나란히
  - 옛 APK 의 선물 데이터가 있는 상태에서 덮어 깔기 → 선물만 비고 일기 · 알람은 그대로
  - 옛 APK 로 만든 백업 → 선물은 꺼져 있고 일기는 복원된다
  - CSV 공유 시트가 뜬다
- [ ] **Step 4:** 엑셀에서 열기와 실기기 연락처는 사용자 확인 항목으로 `status.md` 에 적는다
- [ ] **Step 5:** 커밋 `docs(walk): 주고받기 문서와 확인 결과`
