import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/domain/schedule/entity/event_exception.dart';
import 'package:walk/domain/schedule/entity/occurrence.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/entity/wall_clock.dart';
import 'package:walk/domain/schedule/usecase/schedule_use_case.dart';
import 'package:walk/domain/schedule/usecase/series_edit.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/schedule_fakes.dart';

void main() {
  final from = DateTime(2026, 11);
  final to = DateTime(2026, 12);
  late FakeScheduleRepository repo;
  late DefaultScheduleUseCase useCase;

  setUp(() {
    repo = FakeScheduleRepository();
    useCase = scheduleUseCase(repo);
  });
  tearDown(() => repo.close());

  List<String> titles(List<Occurrence> l) => [
    for (final o in l) o.content.title,
  ];

  group('occurrences', () {
    test('숨긴 분류의 회차를 뺀다', () async {
      repo
        ..storedCategories = [
          defaultCategory,
          eventCategory('work', visible: false),
        ]
        ..stored.addAll([
          scheduleEvent(
            eventContent(title: '보임', start: DateTime(2026, 11, 3, 9)),
            id: 'a',
          ),
          scheduleEvent(
            eventContent(
              title: '숨김',
              categoryId: 'work',
              start: DateTime(2026, 11, 3, 9),
            ),
            id: 'b',
          ),
        ]);

      expect(titles(await useCase.occurrences(from, to)), ['보임']);
    });

    test('따로 고친 회차는 그 회차의 분류로 거른다', () async {
      final day = DateTime(2026, 11, 3);
      repo
        ..storedCategories = [
          defaultCategory,
          eventCategory('work', visible: false),
        ]
        ..stored.add(scheduleEvent(eventContent(start: day)))
        ..storedExceptions['e'] = [
          EventException(
            eventId: 'e',
            occurrenceDay: day,
            cancelled: false,
            overrideContent: eventContent(categoryId: 'work', start: day),
            updatedAt: day,
          ),
        ];

      expect(await useCase.occurrences(from, to), isEmpty);
    });

    test('분류가 없어진 일정은 기본 분류를 따른다 — 기본을 숨기면 함께 숨는다', () async {
      repo.stored.add(
        scheduleEvent(
          eventContent(
            title: '떠돌이',
            categoryId: 'gone',
            start: DateTime(2026, 11, 3, 9),
          ),
        ),
      );
      expect(titles(await useCase.occurrences(from, to)), ['떠돌이']);

      repo.storedCategories = [defaultCategory.copyWith(visible: false)];
      expect(await useCase.occurrences(from, to), isEmpty);
    });

    test('휴지통 일정은 없고, 범위 밖도 없다', () async {
      repo.stored.addAll([
        scheduleEvent(
          eventContent(start: DateTime(2026, 11, 3, 9)),
          id: 'trashed',
          deletedAt: DateTime(2026, 11, 4),
        ),
        scheduleEvent(
          eventContent(start: DateTime(2026, 12, 1, 9)),
          id: 'later',
        ),
      ]);

      expect(await useCase.occurrences(from, to), isEmpty);
    });

    test('저장소가 못 읽으면 예외를 그대로 올린다', () {
      repo.failure = const FormatException('wall clock');
      expect(useCase.occurrences(from, to), throwsFormatException);
    });
  });

  group('hasAnyEvent', () {
    test('일정이 하나도 없으면 false, 휴지통만 있어도 false', () async {
      expect(await useCase.hasAnyEvent(), isFalse);
      repo.stored.add(
        scheduleEvent(
          eventContent(start: DateTime(2020)),
          deletedAt: DateTime(2026),
        ),
      );
      expect(await useCase.hasAnyEvent(), isFalse);
    });

    test('끝난 반복 일정도 있는 것이다', () async {
      repo.stored.add(
        scheduleEvent(
          eventContent(start: DateTime(2020)),
          rule: const Recurrence(freq: RecurFreq.daily, count: 1),
        ),
      );
      expect(await useCase.hasAnyEvent(), isTrue);
    });

    test('범위 밖 · 숨긴 분류 일정도 있는 것으로 친다', () async {
      repo
        ..storedCategories = [defaultCategory.copyWith(visible: false)]
        ..stored.add(scheduleEvent(eventContent(start: DateTime(2020))));
      expect(await useCase.hasAnyEvent(), isTrue);
    });
  });

  group('overlapping', () {
    Future<List<String>> overlap(
      DateTime start,
      DateTime end, {
      bool allDay = false,
      String? exceptId,
    }) async => titles(
      await useCase.overlapping(
        eventContent(start: start, end: end, allDay: allDay),
        exceptId: exceptId,
      ),
    );
    DateTime at(int h, [int m = 0]) => DateTime(2026, 11, 25, h, m);

    setUp(() {
      repo.stored.addAll([
        scheduleEvent(
          eventContent(title: '회의', start: at(10), end: at(11)),
          id: 'm',
        ),
        scheduleEvent(
          eventContent(title: '밤샘', start: at(23), end: at(26)),
          id: 'n',
        ),
        scheduleEvent(
          eventContent(title: '생일', allDay: true, start: at(0)),
          id: 'b',
        ),
        scheduleEvent(
          eventContent(title: '점', start: at(15), end: at(15)),
          id: 'p',
        ),
      ]);
    });

    test('시간이 겹치는 것만 — 맞닿은 것은 겹침이 아니다', () async {
      expect(await overlap(at(10, 30), at(12)), ['회의']);
      expect(await overlap(at(11), at(12)), isEmpty);
      expect(await overlap(at(9), at(10)), isEmpty);
    });

    test('전날부터 걸친 일정도 본다', () async {
      expect(await overlap(at(25), at(27)), ['밤샘']);
    });

    test('시작 = 끝인 일정은 그 시각에 걸친 것과 겹친다', () async {
      expect(await overlap(at(10), at(10)), ['회의']);
      expect(await overlap(at(11), at(11)), isEmpty);
      expect(await overlap(at(15), at(15)), ['점']);
      expect(await overlap(at(14), at(16)), ['점']);
      expect(await overlap(at(15), at(16)), ['점']);
    });

    test('종일 일정은 겹침으로 치지 않는다', () async {
      expect(await overlap(at(0), at(0), allDay: true), isEmpty);
      expect(await overlap(at(1), at(2)), isEmpty);
    });

    test('자기 자신은 뺀다', () async {
      expect(await overlap(at(10), at(11), exceptId: 'm'), isEmpty);
    });

    test('다른 반복 일정의 회차와 겹친다 — 반복 초안은 제 시간만 본다', () async {
      repo.stored
        ..clear()
        ..add(
          scheduleEvent(
            eventContent(title: '스터디', start: DateTime(2020, 1, 1, 10)),
            id: 's',
            rule: const Recurrence(freq: RecurFreq.weekly), // 수요일
          ),
        );
      expect(await overlap(at(10, 30), at(12)), ['스터디']);
      expect(await overlap(at(34, 30), at(36)), isEmpty); // 목요일
      expect(await overlap(at(10, 30), at(12), exceptId: 's'), isEmpty);
    });

    test('400일보다 긴 일정도 던지지 않는다', () async {
      expect(await overlap(at(9), DateTime(2028, 11, 25)), ['회의', '점', '밤샘']);
    });
  });

  test('저장 · 휴지통 · 되살리기 · 한 건 · 분류 · 변경 알림은 저장소로', () async {
    var changes = 0;
    final sub = useCase.changes.listen((_) => changes++);
    addTearDown(sub.cancel);

    await useCase.saveEvent(
      scheduleEvent(eventContent(start: DateTime(2026, 11, 3))),
    );
    expect((await useCase.event('e'))?.deletedAt, isNull);
    await useCase.trashEvent('e');
    expect((await useCase.event('e'))?.deletedAt, isNotNull);
    await useCase.restoreEvent('e');
    expect((await useCase.event('e'))?.deletedAt, isNull);
    expect(changes, 3);
    expect(await useCase.categories(), [defaultCategory]);
    await useCase.syncReminders();
  });

  test('저장할 때 반복 일정의 시작을 규칙에 맞는 첫 날로 — 길이는 그대로', () async {
    Future<EventContent> saved(Recurrence? rule, {String? rawRule}) async {
      await useCase.saveEvent(
        scheduleEvent(
          eventContent(
            start: DateTime(2026, 11, 25, 22), // 수요일
            end: DateTime(2026, 11, 26, 1),
          ),
          rule: rule,
          rawRule: rawRule,
        ),
      );
      return repo.stored.single.content;
    }

    final moved = await saved(
      const Recurrence(freq: RecurFreq.weekly, weekdays: {DateTime.friday}),
    );
    expect(moved.start, DateTime(2026, 11, 27, 22));
    expect(moved.end, DateTime(2026, 11, 28, 1));
    for (final kept in [
      await saved(null),
      await saved(null, rawRule: 'FREQ=WEEKLY;BYDAY=FR;BYSETPOS=1'),
      await saved(const Recurrence(freq: RecurFreq.weekly)),
    ]) {
      expect(kept.start, DateTime(2026, 11, 25, 22));
      expect(kept.end, DateTime(2026, 11, 26, 1));
    }
  });

  test('저장된 규칙 · 시작 날이 그대로면 규칙에 안 맞는 시작(복원 자료)도 옮기지 않는다', () async {
    const friday = Recurrence(
      freq: RecurFreq.weekly,
      interval: 2,
      weekdays: {DateTime.friday},
    );
    final odd = scheduleEvent(
      eventContent(start: DateTime(2026, 11, 25, 22)),
      rule: friday,
    );
    repo.stored.add(odd);
    Future<DateTime> saved(ScheduleEvent e) async {
      await useCase.saveEvent(e);
      return repo.stored.single.content.start;
    }

    expect(
      await saved(odd.copyWith(content: odd.content.copyWith(title: '새 제목'))),
      DateTime(2026, 11, 25, 22),
    );
    expect(
      await saved(
        odd.copyWith(
          content: odd.content.copyWith(
            start: DateTime(2026, 11, 25, 9),
            end: DateTime(2026, 11, 25, 10),
          ),
        ),
      ),
      DateTime(2026, 11, 25, 9),
    );
    expect(
      await saved(odd.copyWith(rule: friday.copyWith(interval: 1))),
      DateTime(2026, 11, 27, 22),
    );
    expect(
      await saved(odd.copyWith(content: shiftDays(odd.content, 7))),
      DateTime(2026, 12, 4, 22),
    );
  });

  test('저장할 때 알림을 정리한다 — 오름차순 · 중복 없음 · 최대 5개', () async {
    await useCase.saveEvent(
      scheduleEvent(
        eventContent(
          start: DateTime(2026, 11, 3, 9),
        ).copyWith(reminders: [60, 10, 10, 5, 1440, 30, 0]),
      ),
    );
    expect(repo.stored.single.content.reminders, [0, 5, 10, 30, 60]);
  });

  group('휴지통', () {
    ScheduleEvent trashed(String id, DateTime? at) => scheduleEvent(
      eventContent(title: id, start: DateTime(2026, 11, 3, 9)),
      id: id,
      deletedAt: at,
    );

    test('최근에 지운 것부터, 휴지통 밖은 없다', () async {
      repo.stored.addAll([
        trashed('old', DateTime(2026, 11, 1)),
        trashed('live', null),
        trashed('new', DateTime(2026, 11, 9)),
      ]);
      expect([for (final e in await useCase.trashed()) e.id], ['new', 'old']);
    });

    test('영구 삭제는 휴지통의 그 일정만', () async {
      repo.stored.addAll([
        trashed('a', DateTime(2026, 11, 1)),
        trashed('b', DateTime(2026, 11, 1)),
      ]);
      await useCase.deletePermanently('a');
      expect(repo.stored.single.id, 'b');
    });

    test('purgeTrash — 지금부터 30일이 지난 것만', () async {
      final now = DateTime(2026, 12, 31, 12);
      useCase = scheduleUseCase(repo, clock: MutableClock(now));
      repo.stored.addAll([
        trashed('old', DateTime(2026, 11, 30, 12)),
        trashed('keep', DateTime(2026, 12, 2, 12)),
        trashed('live', null),
      ]);
      expect(await useCase.purgeTrash(), 1);
      expect([for (final e in repo.stored) e.id], ['keep', 'live']);
    });
  });

  group('hiddenCategoriesInUse', () {
    final start = DateTime(2026, 11, 25, 9);
    ScheduleEvent event(String id, String categoryId, {DateTime? deletedAt}) =>
        scheduleEvent(
          eventContent(start: start, categoryId: categoryId),
          id: id,
          deletedAt: deletedAt,
        );
    setUp(
      () => repo.storedCategories = [
        defaultCategory,
        eventCategory('work', visible: false),
        eventCategory('gym', visible: false),
      ],
    );

    test('일정이 든 숨긴 분류의 수 — 비었거나 휴지통 일정뿐이면 세지 않는다', () async {
      expect(await useCase.hiddenCategoriesInUse(), 0);
      repo.stored.addAll([
        event('a', kDefaultCategoryId),
        event('b', 'gym', deletedAt: start),
      ]);
      expect(await useCase.hiddenCategoriesInUse(), 0);
      repo.stored.addAll([event('c', 'work'), event('d', 'work')]);
      expect(await useCase.hiddenCategoriesInUse(), 1);
      repo.stored.add(event('e', 'gym'));
      expect(await useCase.hiddenCategoriesInUse(), 2);
    });

    test('없어진 분류의 일정은 기본 분류로 본다', () async {
      repo.stored.add(event('a', 'gone'));
      expect(await useCase.hiddenCategoriesInUse(), 0);
      repo.storedCategories.first = defaultCategory.copyWith(visible: false);
      expect(await useCase.hiddenCategoriesInUse(), 1);
    });

    test('숨긴 분류로 따로 옮긴 회차도 — 지운 회차 · 휴지통 시리즈의 것은 아니다', () async {
      EventException moved(String id, {bool cancelled = false}) =>
          EventException(
            eventId: id,
            occurrenceDay: dayOf(start),
            cancelled: cancelled,
            overrideContent: eventContent(start: start, categoryId: 'work'),
            updatedAt: start,
          );
      repo.storedExceptions.addAll({
        'a': [moved('a', cancelled: true)],
        'b': [moved('b')],
      });
      repo.stored.addAll([
        event('a', kDefaultCategoryId),
        event('b', kDefaultCategoryId, deletedAt: start),
      ]);
      expect(await useCase.hiddenCategoriesInUse(), 0);
      repo.storedExceptions['a'] = [moved('a')];
      expect(await useCase.hiddenCategoriesInUse(), 1);
    });
  });

  group('분류를 바꾸면 미리 알림을 다시 맞춘다', () {
    late SpyScheduleUseCase spy;
    setUp(() => spy = SpyScheduleUseCase(repo));

    test('저장', () async {
      await spy.saveCategory(eventCategory('work'));
      expect(
        [for (final c in repo.storedCategories) c.id],
        [kDefaultCategoryId, 'work'],
      );
      expect(spy.syncs, 1);
    });

    test('지우기', () async {
      repo.storedCategories.add(eventCategory('work'));
      await spy.deleteCategory('work');
      expect(repo.storedCategories, [defaultCategory]);
      expect(spy.syncs, 1);
    });

    test('저장에 실패하면 던지고 맞추지 않는다', () async {
      repo.writeFailure = Exception('io');
      await expectLater(
        spy.saveCategory(eventCategory('work')),
        throwsException,
      );
      await expectLater(spy.deleteCategory('work'), throwsException);
      expect(spy.syncs, 0);
    });

    test('맞추기에 실패해도 저장은 된 것이다', () async {
      spy.syncFailure = Exception('channel');
      await spy.saveCategory(eventCategory('work'));
      await spy.deleteCategory('work');
      expect(spy.syncs, 2);
    });
  });

  group('미리 알림 맞추기', () {
    final now = DateTime(2026, 11, 25, 10);
    late FakeEventReminderScheduler reminders;
    late FakeSchedulePreferences prefs;

    ScheduleEvent event(
      String id, {
      DateTime? start,
      bool allDay = false,
      List<int> before = const [10],
      DateTime? deletedAt,
    }) => scheduleEvent(
      eventContent(
        title: id,
        start: start ?? DateTime(2026, 11, 26, 9),
        allDay: allDay,
      ).copyWith(reminders: before),
      id: id,
      deletedAt: deletedAt,
    );
    List<String> keys(int index) => [
      for (final r in reminders.plans[index].future) r.key,
    ];

    setUp(() {
      reminders = FakeEventReminderScheduler();
      prefs = FakeSchedulePreferences();
      useCase = scheduleUseCase(
        repo,
        clock: MutableClock(now),
        prefs: prefs,
        reminders: reminders,
      );
    });

    test('지금 일정 · 설정으로 계획을 세워 건다 — 휴지통은 빼고 숨긴 분류는 넣는다', () async {
      prefs.allDayReminderMinuteOfDay = 8 * 60;
      repo
        ..storedCategories = [defaultCategory.copyWith(visible: false)]
        ..stored.addAll([
          event('a'),
          event(
            'b',
            start: DateTime(2026, 11, 27),
            allDay: true,
            before: const [1440],
          ),
          event('trashed', deletedAt: now),
          event('now', start: DateTime(2026, 11, 25, 10, 5)),
        ]);
      await useCase.syncReminders();
      expect(keys(0), ['b|2026-11-27|1440', 'a|2026-11-26|10']);
      expect(reminders.plans.single.future.first.at, DateTime(2026, 11, 26, 8));
      expect([for (final r in reminders.plans.single.due) r.eventId], ['now']);
    });

    test('저장 · 지우기 · 되살리기 · 완전히 지우기 뒤 한 번씩, 바뀐 일정으로', () async {
      await useCase.saveEvent(event('a'));
      await pumpEventQueue();
      expect(reminders.plans, hasLength(1));
      expect(keys(0), ['a|2026-11-26|10']);
      await useCase.trashEvent('a');
      await pumpEventQueue();
      expect(reminders.plans, hasLength(2));
      expect(keys(1), isEmpty);
      await useCase.restoreEvent('a');
      await pumpEventQueue();
      expect(reminders.plans, hasLength(3));
      expect(keys(2), ['a|2026-11-26|10']);
      await useCase.trashEvent('a');
      await useCase.deletePermanently('a');
      await pumpEventQueue();
      expect(reminders.plans, hasLength(5));
    });

    test('쓰기는 맞추기를 기다리지 않는다 — 네이티브가 멈춰도', () async {
      reminders.gate = Completer<void>();
      final rule = Recurrence.tryParse('FREQ=DAILY')!;
      await useCase.saveEvent(event('a').copyWith(rule: rule));
      expect(repo.stored.single.id, 'a');
      final deleted = await useCase.deleteOccurrence(
        'a',
        DateTime(2026, 11, 27),
        EditScope.thisOne,
      );
      expect(await useCase.undo(deleted!), isTrue);
      await useCase.trashEvent('a');
      await useCase.restoreEvent('a');
      await useCase.trashEvent('a');
      await useCase.deletePermanently('a');
      await useCase.saveCategory(eventCategory('work'));
      await useCase.deleteCategory('work');
      expect(repo.stored, isEmpty);
      // 멈춘 것이 풀리면 마지막 일정으로 한 번만 더 돈다.
      await pumpEventQueue();
      expect(reminders.plans, hasLength(1));
      reminders.gate!.complete();
      await pumpEventQueue();
      expect(reminders.plans, hasLength(2));
      expect(keys(1), isEmpty);
    });

    test('저장에 실패하면 맞추지 않는다', () async {
      repo.writeFailure = Exception('io');
      await expectLater(useCase.saveEvent(event('a')), throwsException);
      await expectLater(useCase.trashEvent('a'), throwsException);
      await pumpEventQueue();
      expect(reminders.plans, isEmpty);
    });

    test('맞추지 못해도 쓰기는 된다 — 실패를 알리고 다음에 되면 거둔다', () async {
      final failed = <bool>[];
      final sub = useCase.remindersFailedChanges.listen(failed.add);
      addTearDown(sub.cancel);
      expect(useCase.remindersFailed, isFalse);

      reminders.failure = Exception('not_armed');
      await useCase.saveEvent(event('a'));
      await useCase.trashEvent('a');
      await useCase.restoreEvent('a');
      expect(repo.stored.single.deletedAt, isNull);
      await pumpEventQueue();
      expect(useCase.remindersFailed, isTrue);
      await expectLater(useCase.syncReminders(), throwsException);

      reminders.failure = null;
      await useCase.syncReminders();
      expect(useCase.remindersFailed, isFalse);
      await pumpEventQueue();
      expect(failed, [true, false]);
    });

    test('일정을 읽지 못해도 걸지 못한 것이다', () async {
      repo.failure = Exception('db');
      await expectLater(useCase.syncReminders(), throwsException);
      expect(useCase.remindersFailed, isTrue);
      expect(reminders.plans, isEmpty);
    });

    test('도는 동안 여러 번 불러도 한 번만 더 돌고, 그때의 일정으로 건다', () async {
      final gate = reminders.gate = Completer<void>();
      final first = useCase.syncReminders();
      await pumpEventQueue();
      expect(reminders.plans, hasLength(1));

      final done = <int>[];
      repo.stored.add(event('a'));
      final second = useCase.syncReminders().then((_) => done.add(2));
      await pumpEventQueue();
      repo.stored.add(event('b', start: DateTime(2026, 11, 28, 9)));
      final third = useCase.syncReminders().then((_) => done.add(3));
      await pumpEventQueue();
      expect(reminders.plans, hasLength(1));
      expect(done, isEmpty);

      gate.complete();
      await Future.wait([first, second, third]);
      expect(reminders.plans, hasLength(2));
      expect(keys(0), isEmpty);
      expect(keys(1), ['a|2026-11-26|10', 'b|2026-11-28|10']);
      expect(done, [2, 3]);
    });

    test('앞의 것이 끝나도 자기 것이 돌 때까지 기다린다', () async {
      final gate = reminders.gate = Completer<void>();
      final first = useCase.syncReminders();
      await pumpEventQueue();
      var done = false;
      final second = useCase.syncReminders().then((_) => done = true);
      final next = reminders.gate = Completer<void>();
      gate.complete();
      await first;
      await pumpEventQueue();
      expect(reminders.plans, hasLength(2));
      expect(done, isFalse);
      next.complete();
      await second;
    });

    test('앞의 것이 실패해도 기다리던 것은 돈다', () async {
      final gate = reminders.gate = Completer<void>();
      final first = useCase.syncReminders();
      await pumpEventQueue();
      final second = useCase.syncReminders();
      gate.completeError(Exception('not_armed'));
      reminders.gate = null;
      await expectLater(first, throwsException);
      await second;
      expect(useCase.remindersFailed, isFalse);
      // 끝나면 다시 새로 돈다.
      await useCase.syncReminders();
      expect(reminders.plans, hasLength(3));
    });

    group('hasUpcomingReminders', () {
      Future<bool> has(List<ScheduleEvent> events) {
        repo.stored
          ..clear()
          ..addAll(events);
        return useCase.hasUpcomingReminders();
      }

      test('알림이 있고 안 끝난 일정이 있으면', () async {
        expect(await has([]), isFalse);
        expect(await has([event('a')]), isTrue);
        expect(await has([event('a', before: const [])]), isFalse);
        // 30일 계획보다 먼 것도.
        expect(await has([event('a', start: DateTime(2028))]), isTrue);
        expect(await has([event('a', deletedAt: now)]), isFalse);
      });

      test('끝난 홑 일정은 아니다', () async {
        expect(
          await has([event('a', start: DateTime(2026, 11, 25, 9))]),
          isFalse,
        );
        expect(
          await has([event('a', start: DateTime(2026, 11, 25), allDay: true)]),
          isTrue,
        );
      });

      test('반복은 끝나는 날까지', () async {
        final old = event('a', start: DateTime(2026, 1, 1, 9));
        const daily = Recurrence(freq: RecurFreq.daily);
        expect(await has([old.copyWith(rule: daily)]), isTrue);
        expect(
          await has([
            old.copyWith(rule: daily.copyWith(until: DateTime(2026, 11, 24))),
          ]),
          isFalse,
        );
        expect(
          await has([
            old.copyWith(rule: daily.copyWith(until: DateTime(2026, 11, 25))),
          ]),
          isTrue,
        );
      });

      test('따로 고친 회차의 알림도 본다', () async {
        final day = DateTime(2026, 11, 26);
        repo.storedExceptions['a'] = [
          EventException(
            eventId: 'a',
            occurrenceDay: day,
            cancelled: false,
            overrideContent: event('x').content,
            updatedAt: day,
          ),
        ];
        final series = event(
          'a',
          before: const [],
        ).copyWith(rule: const Recurrence(freq: RecurFreq.daily));
        expect(await has([series]), isTrue);
        expect(await has([series.copyWith(id: 'other')]), isFalse);
      });
    });
  });

  group('시리즈 고치기 · 지우기', () {
    final day = DateTime(2026, 11, 24); // 화요일
    const weekly = Recurrence(
      freq: RecurFreq.weekly,
      weekdays: {DateTime.tuesday},
    );
    final series = scheduleEvent(
      eventContent(start: DateTime(2026, 11, 3, 9)),
      rule: weekly,
    );
    final opened = eventContent(start: DateTime(2026, 11, 24, 9));
    EventException exception(DateTime day, [EventContent? c]) => EventException(
      eventId: 'e',
      occurrenceDay: day,
      cancelled: c == null,
      overrideContent: c,
      updatedAt: DateTime(2026),
    );
    final now = DateTime(2026, 11, 20, 8);
    late FakeEventReminderScheduler reminders;
    late int changes;

    setUp(() {
      reminders = FakeEventReminderScheduler();
      useCase = scheduleUseCase(
        repo,
        clock: MutableClock(now),
        reminders: reminders,
      );
      repo.stored.add(series);
      repo.storedExceptions['e'] = [
        exception(DateTime(2026, 12)),
        exception(
          DateTime(2026, 12, 8),
          eventContent(title: '따로', start: DateTime(2026, 12, 9, 9)),
        ),
      ];
      changes = 0;
      final sub = useCase.changes.listen((_) => changes++);
      addTearDown(sub.cancel);
    });

    OccurrenceEdit edit(
      EditScope scope, {
      EventContent? to,
      Recurrence? rule = weekly,
      DateTime? on,
    }) => OccurrenceEdit(
      eventId: 'e',
      occurrenceDay: on ?? day,
      opened: opened,
      edited: to ?? opened.copyWith(title: '새 제목'),
      openedRule: weekly,
      editedRule: rule,
      scope: scope,
      newId: 'new',
    );

    Future<Map<DateTime, String>> days() async => {
      for (final o in await useCase.occurrences(
        DateTime(2026, 11),
        DateTime(2027),
      ))
        dayOf(o.content.start): o.content.title,
    };

    test('고치면 한 번에 쓰고 한 번 알리고 미리 알림을 맞춘다', () async {
      final r = await useCase.editOccurrence(edit(EditScope.following));
      expect(r!.applied.upsertEvents.map((e) => e.id), ['e', 'new']);
      expect(r.applied.upsertEvents.last.createdAt, now);
      expect(changes, 1);
      await pumpEventQueue();
      expect(reminders.plans, hasLength(1));
      expect(await days(), {
        DateTime(2026, 11, 3): '회의',
        DateTime(2026, 11, 10): '회의',
        DateTime(2026, 11, 17): '회의',
        DateTime(2026, 11, 24): '새 제목',
        DateTime(2026, 12, 9): '따로',
        DateTime(2026, 12, 15): '새 제목',
        DateTime(2026, 12, 22): '새 제목',
        DateTime(2026, 12, 29): '새 제목',
      });
    });

    test('미리 보기는 쓰지 않는다 — 버릴 것의 수', () async {
      final r = await useCase.previewEdit(edit(EditScope.all, rule: null));
      expect((r!.droppedOverrides, r.droppedCancelled), (1, 1));
      expect(changes, 0);
      await pumpEventQueue();
      expect(reminders.plans, isEmpty);
      expect(repo.stored, [series]);
    });

    test('undo 를 쓰면 고치기 전으로', () async {
      final before = await days();
      final r = await useCase.editOccurrence(
        edit(EditScope.following, to: shiftDays(opened, 2)),
        confirmed: (overrides: 1, cancelled: 0),
      );
      expect(r!.applied.droppedOverrides, 1);
      expect(await days(), isNot(before));
      changes = 0;
      await pumpEventQueue();
      reminders.plans.clear();
      expect(await useCase.undo(r), isTrue);
      expect(changes, 1);
      await pumpEventQueue();
      expect(reminders.plans, hasLength(1));
      expect(await days(), before);
      expect(repo.stored, [series]);
      expect(repo.storedExceptions['new'] ?? const [], isEmpty);
    });

    test('그사이 바뀌었으면 되돌리지 않는다 — 새 것을 덮지 않게', () async {
      final r = await useCase.editOccurrence(edit(EditScope.thisOne));
      final later = await useCase.editOccurrence(
        edit(EditScope.thisOne, to: opened.copyWith(title: '더 새 제목')),
      );
      final stored = [...repo.storedExceptions['e']!];
      changes = 0;
      await pumpEventQueue();
      reminders.plans.clear();
      expect(await useCase.undo(r!), isFalse);
      expect(repo.storedExceptions['e'], stored);
      expect(changes, 0);
      await pumpEventQueue();
      expect(reminders.plans, isEmpty);
      // 마지막 것은 된다.
      expect(await useCase.undo(later!), isTrue);
    });

    test('확인받은 것보다 많이 버리면 쓰지 않고 수를 알린다', () async {
      final move = edit(EditScope.all, rule: null);
      for (final confirmed in [
        (overrides: 0, cancelled: 1),
        (overrides: 1, cancelled: 0),
        (overrides: 9, cancelled: 0),
      ]) {
        final r = await useCase.editOccurrence(move, confirmed: confirmed);
        expect(r!.applied.unconfirmed, isTrue);
        expect(
          (r.applied.droppedOverrides, r.applied.droppedCancelled),
          (1, 1),
        );
        expect(r.undo.isEmpty, isTrue);
      }
      expect((await useCase.editOccurrence(move))!.applied.unconfirmed, isTrue);
      expect(changes, 0);
      await pumpEventQueue();
      expect(reminders.plans, isEmpty);
      expect(repo.stored, [series]);

      // 확인받은 것보다 적으면 그대로 쓴다.
      final r = await useCase.editOccurrence(
        move,
        confirmed: (overrides: 2, cancelled: 1),
      );
      expect(r!.applied.unconfirmed, isFalse);
      expect(changes, 1);
    });

    test('고친 뒤의 모습 — 보이는 첫 날과 보던 날, 쓰지 않는다', () async {
      final twice = weekly.copyWith(interval: 2);
      final all = edit(EditScope.all, rule: twice);
      expect(await useCase.previewSeries(all), (
        firstDay: DateTime(2026, 11, 3),
        rule: twice,
        ruleStart: DateTime(2026, 11, 3, 9),
        viewedDay: day,
        viewedStays: false,
      ));
      // 12월 1일은 지운 날이었고, 첫 날도 지우면 다음 것이 첫 날이다.
      repo.storedExceptions['e']!.add(exception(DateTime(2026, 11, 3)));
      expect(
        (await useCase.previewSeries(all))!.firstDay,
        DateTime(2026, 11, 17),
      );
      final one = await useCase.previewSeries(edit(EditScope.all, rule: null));
      expect(
        (one!.firstDay, one.rule, one.viewedStays),
        (DateTime(2026, 11, 10), null, false),
      );
      expect(
        (await useCase.previewSeries(
          edit(
            EditScope.all,
            rule: weekly.copyWith(
              weekdays: {DateTime.monday, DateTime.tuesday},
            ),
          ),
        ))!.viewedStays,
        isTrue,
      );
      expect(
        (await useCase.previewSeries(
          edit(EditScope.following, rule: twice),
        ))!.firstDay,
        day,
      );
      expect(changes, 0);
      expect(repo.stored, [series]);

      await repo.trash('e');
      expect(await useCase.previewSeries(all), isNull);
    });

    test('가까운 보이는 회차의 날', () async {
      final on = DateTime(2026, 12);
      expect(
        await useCase.nearestOccurrenceDay('e', on),
        DateTime(2026, 12, 8),
      );
      expect(await useCase.nearestOccurrenceDay('none', on), isNull);
      await repo.trash('e');
      expect(await useCase.nearestOccurrenceDay('e', on), isNull);
    });

    test('되돌리지 못하면 던진다', () async {
      final r = await useCase.editOccurrence(edit(EditScope.thisOne));
      repo.writeFailure = StateError('disk');
      await expectLater(useCase.undo(r!), throwsStateError);
    });

    test('바꾼 것이 없으면 쓰지 않는다', () async {
      final r = await useCase.editOccurrence(edit(EditScope.all, to: opened));
      expect(r!.applied.isEmpty, isTrue);
      expect(changes, 0);
      await pumpEventQueue();
      expect(reminders.plans, isEmpty);
    });

    /// [on] 회차의 고치기 · 미리 보기 · 지우기가 모든 범위에서 null 이고 쓰지 않는다.
    Future<void> expectGone(DateTime on) async {
      changes = 0;
      await pumpEventQueue();
      reminders.plans.clear();
      for (final scope in EditScope.values) {
        final e = edit(scope, on: on);
        expect(await useCase.editOccurrence(e), isNull);
        expect(await useCase.previewEdit(e), isNull);
        expect(await useCase.deleteOccurrence('e', on, scope), isNull);
        expect(await useCase.deleteOccurrence('none', on, scope), isNull);
      }
      expect(changes, 0);
      await pumpEventQueue();
      expect(reminders.plans, isEmpty);
    }

    test('지운 회차 · 회차가 아닌 날은 null', () async {
      await expectGone(DateTime(2026, 12));
      await expectGone(DateTime(2026, 11, 25));
      expect(repo.stored, [series]);
    });

    test('그사이 홑 일정이 되어 그날 회차가 없으면 null', () async {
      repo.stored[0] = series.copyWith(rule: null);
      await expectGone(day);
    });

    test('그사이 휴지통에 들어갔으면 null — 되살리지 않는다', () async {
      await repo.trash('e');
      await expectGone(day);
      expect(repo.stored.single.deletedAt, isNotNull);
    });

    test('미리 본 뒤 휴지통에 들어가도 되살리지 않는다', () async {
      expect(await useCase.previewEdit(edit(EditScope.all)), isNotNull);
      await repo.trash('e');
      expect(await useCase.editOccurrence(edit(EditScope.all)), isNull);
      expect(repo.stored.single.deletedAt, isNotNull);
    });

    /// [e] 가 그 범위로는 이제 안 된다고 답하고 쓰지 않는다.
    Future<void> expectScopeUnavailable(OccurrenceEdit e) async {
      changes = 0;
      await pumpEventQueue();
      reminders.plans.clear();
      expect((await useCase.previewEdit(e))!.scopeUnavailable, isTrue);
      final r = await useCase.editOccurrence(e);
      expect(r!.applied.scopeUnavailable, isTrue);
      expect(r.undo.isEmpty, isTrue);
      expect(changes, 0);
      await pumpEventQueue();
      expect(reminders.plans, isEmpty);
    }

    test('그사이 따로 고친 회차가 되어 시각을 모두 바꿀 수 없으면', () async {
      repo.storedExceptions['e']!.add(
        exception(day, eventContent(title: '따로', start: day)),
      );
      for (final scope in [EditScope.following, EditScope.all]) {
        await expectScopeUnavailable(edit(scope, to: shiftDays(opened, 1)));
      }
      // 내용만이면 된다.
      final r = await useCase.editOccurrence(edit(EditScope.all));
      expect(r!.applied.scopeUnavailable, isFalse);
    });

    test('그사이 첫 회차가 되어 이후 모두가 없으면 — 지우기도', () async {
      repo.stored[0] = series.copyWith(content: opened);
      await expectScopeUnavailable(edit(EditScope.following));
      final r = await useCase.deleteOccurrence('e', day, EditScope.following);
      expect(r!.applied.scopeUnavailable, isTrue);
      expect(changes, 0);
    });

    test('그사이 규칙을 읽을 수 없게 됐거나 홑 일정이 되면', () async {
      for (final e in [
        series.copyWith(content: opened, rule: null, rawRule: 'FREQ=BOGUS'),
        series.copyWith(content: opened, rule: null),
      ]) {
        repo.stored[0] = e;
        await expectScopeUnavailable(edit(EditScope.thisOne));
        for (final scope in [EditScope.thisOne, EditScope.following]) {
          final r = await useCase.deleteOccurrence('e', day, scope);
          expect(r!.applied.scopeUnavailable, isTrue);
        }
        expect(repo.stored, [e]);
        if (e.rawRule != null) {
          await expectScopeUnavailable(
            edit(EditScope.all, to: shiftDays(opened, 1)),
          );
        }
        final r = await useCase.editOccurrence(edit(EditScope.all));
        expect(r!.applied.scopeUnavailable, isFalse);
      }
    });

    test('앞이 모두 지운 날인 이후 모두 고치기를 되돌리면 원래 일정 · 예외가 그대로', () async {
      final xs = repo.storedExceptions['e']!
        ..insertAll(0, [
          for (final d in [3, 10, 17]) exception(DateTime(2026, 11, d)),
        ]);
      final stored = {for (final x in xs) x.occurrenceDay: x};
      final r = await useCase.editOccurrence(edit(EditScope.following));
      expect(repo.stored.map((e) => e.id), ['new']);
      expect(await useCase.trashed(), isEmpty);
      expect(repo.storedExceptions['e'], isNull);
      await repo.applySeriesEdit(r!.undo);
      expect(repo.stored, [series]);
      expect({
        for (final x in repo.storedExceptions['e']!) x.occurrenceDay: x,
      }, stored);
      expect(repo.storedExceptions['new'] ?? const [], isEmpty);
    });

    test('마지막 남은 회차를 지우면 휴지통 — 되살리면 · 되돌리면 지우기 전', () async {
      repo.stored[0] = series.copyWith(rule: weekly.copyWith(count: 2));
      repo.storedExceptions['e'] = [exception(DateTime(2026, 11, 3))];
      final before = await days();
      final stored = repo.stored.single;
      for (final scope in [EditScope.thisOne, EditScope.following]) {
        final r = await useCase.deleteOccurrence(
          'e',
          DateTime(2026, 11, 10),
          scope,
        );
        expect((await useCase.trashed()).map((e) => e.id), ['e']);
        expect(await days(), isEmpty);
        await useCase.restoreEvent('e');
        expect(await days(), before);
        expect(repo.storedExceptions['e'], hasLength(1));
        await repo.trash('e');
        await repo.applySeriesEdit(r!.undo);
        expect(repo.stored, [stored]);
        expect(await days(), before);
      }
    });

    test('이 일정만 · 이후 모두 지우기, 되돌리기', () async {
      final before = await days();
      for (final scope in [EditScope.thisOne, EditScope.following]) {
        changes = 0;
        await pumpEventQueue();
        reminders.plans.clear();
        final r = await useCase.deleteOccurrence('e', day, scope);
        expect(changes, 1);
        await pumpEventQueue();
        expect(reminders.plans, hasLength(1));
        expect(await days(), {
          for (final MapEntry(:key, :value) in before.entries)
            if (scope == EditScope.thisOne ? key != day : key.isBefore(day))
              key: value,
        });
        await repo.applySeriesEdit(r!.undo);
        expect(await days(), before);
      }
    });

    test('모두 지우기는 휴지통 — 되살리면 예외까지 그대로', () async {
      final before = await days();
      final r = await useCase.deleteOccurrence('e', day, EditScope.all);
      expect(changes, 1);
      expect((await useCase.trashed()).map((e) => e.id), ['e']);
      await pumpEventQueue();
      expect(reminders.plans, hasLength(1));
      await useCase.restoreEvent('e');
      expect(await days(), before);
      await repo.trash('e');
      await repo.applySeriesEdit(r!.undo);
      expect(repo.stored, [series]);
      expect(await days(), before);
    });

    test('쓰지 못하면 던지고 맞추지 않는다', () async {
      repo.writeFailure = StateError('disk');
      await expectLater(
        useCase.editOccurrence(edit(EditScope.all)),
        throwsStateError,
      );
      await pumpEventQueue();
      expect(reminders.plans, isEmpty);
    });

    test('맞추지 못해도 고친 것은 된 것이다', () async {
      reminders.failure = StateError('channel');
      expect(await useCase.editOccurrence(edit(EditScope.all)), isNotNull);
      await pumpEventQueue();
      expect(useCase.remindersFailed, isTrue);
    });
  });

  group('occurrence', () {
    final day = DateTime(2026, 11, 3);
    final event = scheduleEvent(eventContent(start: DateTime(2026, 11, 3, 9)));

    test('홑 일정은 날짜가 옮겨졌어도 그 일정', () async {
      repo.stored.add(event);
      final o = await useCase.occurrence('e', DateTime(2026, 10));
      expect(o?.occurrenceDay, day);
      expect(o?.repeats, isFalse);
    });

    test('없거나 휴지통이면 null', () async {
      expect(await useCase.occurrence('e', day), isNull);
      repo.stored.add(event.copyWith(deletedAt: day));
      expect(await useCase.occurrence('e', day), isNull);
    });

    group('반복', () {
      final series = event.copyWith(
        rule: const Recurrence(freq: RecurFreq.daily),
      );
      EventException ex({EventContent? content, DateTime? on}) =>
          EventException(
            eventId: 'e',
            occurrenceDay: on ?? day,
            cancelled: content == null,
            overrideContent: content,
            updatedAt: day,
          );

      test('그날의 회차', () async {
        repo.stored.add(series);
        final o = await useCase.occurrence('e', day);
        expect(o?.occurrenceDay, day);
        expect(o?.repeats, isTrue);
        expect(o?.overridden, isFalse);
        expect(await useCase.occurrence('e', DateTime(2026, 11, 1)), isNull);

        final later = await useCase.occurrence('e', DateTime(2027, 11, 3));
        expect(later?.occurrenceDay, DateTime(2027, 11, 3));
        expect(later?.content.start, DateTime(2027, 11, 3, 9));
      });

      test('지운 회차는 null — 다른 회차의 예외는 상관없다', () async {
        repo
          ..stored.add(series)
          ..storedExceptions['e'] = [ex(on: DateTime(2026, 11, 9))];
        expect(await useCase.occurrence('e', day), isNotNull);
        repo.storedExceptions['e'] = [ex()];
        expect(await useCase.occurrence('e', day), isNull);
      });

      test('다른 날로 옮긴 회차도 원래 날짜로 찾는다', () async {
        final moved = eventContent(
          title: '옮김',
          start: DateTime(2026, 12, 20, 9),
        );
        repo
          ..stored.add(series)
          ..storedExceptions['e'] = [ex(content: moved)];
        final o = await useCase.occurrence('e', day);
        expect(o?.content, moved);
        expect(o?.occurrenceDay, day);
        expect(o?.overridden, isTrue);
      });
    });
  });

  group('search', () {
    test('숨긴 분류도 찾고 휴지통은 뺀다', () async {
      final at = DateTime(2030, 1, 3, 9);
      repo
        ..storedCategories = [
          defaultCategory,
          eventCategory('work', visible: false),
        ]
        ..stored.addAll([
          scheduleEvent(
            eventContent(title: '치과', categoryId: 'work', start: at),
            id: 'hidden',
          ),
          scheduleEvent(
            eventContent(title: '치과', start: at),
            id: 'trashed',
            deletedAt: DateTime(2026, 11, 1),
          ),
        ]);
      final r = await useCase.search(' 치과 ');
      expect([for (final o in r) o.eventId], ['hidden']);
      expect(await useCase.search(''), isEmpty);
    });
  });
}
