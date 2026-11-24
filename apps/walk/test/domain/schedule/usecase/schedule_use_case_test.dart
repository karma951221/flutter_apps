import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_exception.dart';
import 'package:walk/domain/schedule/entity/occurrence.dart';
import 'package:walk/domain/schedule/usecase/schedule_use_case.dart';

import '../../../support/schedule_fakes.dart';

void main() {
  final from = DateTime(2026, 11);
  final to = DateTime(2026, 12);
  late FakeScheduleRepository repo;
  late DefaultScheduleUseCase useCase;

  setUp(() {
    repo = FakeScheduleRepository();
    useCase = DefaultScheduleUseCase(repo);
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
}
