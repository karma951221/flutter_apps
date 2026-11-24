import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/domain/schedule/entity/event_exception.dart';
import 'package:walk/domain/schedule/entity/occurrence.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/usecase/schedule_use_case.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/schedule_fakes.dart';

void main() {
  final from = DateTime(2026, 11);
  final to = DateTime(2026, 12);
  late FakeScheduleRepository repo;
  late DefaultScheduleUseCase useCase;

  setUp(() {
    repo = FakeScheduleRepository();
    useCase = DefaultScheduleUseCase(repo, const Clock());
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
      useCase = DefaultScheduleUseCase(repo, MutableClock(now));
      repo.stored.addAll([
        trashed('old', DateTime(2026, 11, 30, 12)),
        trashed('keep', DateTime(2026, 12, 2, 12)),
        trashed('live', null),
      ]);
      expect(await useCase.purgeTrash(), 1);
      expect([for (final e in repo.stored) e.id], ['keep', 'live']);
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
}
