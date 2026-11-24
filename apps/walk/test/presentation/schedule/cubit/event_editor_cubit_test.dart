import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:permission/permission.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/domain/schedule/entity/event_exception.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/entity/wall_clock.dart';
import 'package:walk/domain/schedule/usecase/schedule_use_case.dart';
import 'package:walk/domain/schedule/usecase/series_edit.dart';
import 'package:walk/presentation/schedule/cubit/event_editor_cubit.dart';
import 'package:walk/presentation/schedule/cubit/event_editor_state.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/schedule_fakes.dart';

void main() {
  late FakeScheduleRepository repo;
  late FakeSchedulePreferences prefs;
  late MutableClock clock;
  late EventEditorCubit cubit;
  late FakePermissionSource notification;

  final now = DateTime(2026, 11, 25, 10, 20);
  DateTime at(int h, [int m = 0]) => DateTime(2026, 11, 25, h, m);
  DateTime day(int d) => DateTime(2026, 11, d);

  setUp(() {
    repo = FakeScheduleRepository();
    prefs = FakeSchedulePreferences();
    clock = MutableClock(now);
    notification = FakePermissionSource();
    cubit = EventEditorCubit(
      scheduleUseCase(repo),
      prefs,
      clock,
      SeqIds(),
      fakeAlarmPermissions(notification),
    );
  });
  tearDown(() async {
    await cubit.close();
    await repo.close();
  });

  EventContent draft() => cubit.state.draft;
  Future<void> settle() => Future<void>.delayed(Duration.zero);
  Future<EventSaveOutcome> saveAs([
    EditScope? scope,
    SaveConsequence? confirmed,
  ]) => cubit.save(untitled: '(제목 없음)', scope: scope, confirmed: confirmed);
  Future<bool> save([EditScope? scope]) async =>
      await saveAs(scope) is EventSaved;
  Set<EditScope> scopes() => cubit.state.scopes(untitled: '(제목 없음)');

  Future<void> edit(EventContent content, {String id = 'e'}) async {
    repo.stored.add(scheduleEvent(content, id: id));
    await cubit.startEdit(id);
  }

  group('새 일정', () {
    test('내용을 안 주면 다음 정각 1시간 · 기본 알림', () async {
      await cubit.startNew();
      expect(cubit.state.status, EventEditorStatus.ready);
      expect(cubit.state.isNew, isTrue);
      expect(draft().start, at(11));
      expect(draft().end, at(12));
      expect(draft().reminders, [10]);
      expect(cubit.state.hasChanges, isFalse);
      expect(cubit.state.categories, {kDefaultCategoryId: defaultCategory});
    });

    test('준 내용으로 시작한다 — 복제도 바꾼 것이 없는 채로', () async {
      final content = eventContent(title: '회의', start: at(14));
      await cubit.startNew(content);
      expect(draft(), content);
      expect(cubit.state.hasChanges, isFalse);
    });

    test('저장 — 새 id · 지금 시각', () async {
      await cubit.startNew();
      cubit.setTitle(' 회의 ');
      expect(await save(), isTrue);
      final saved = repo.stored.single;
      expect(saved.id, 'id-1');
      expect(saved.content.title, '회의');
      expect(saved.createdAt, now);
      expect(saved.updatedAt, now);
      expect(saved.rule, isNull);
      expect(saved.deletedAt, isNull);
    });

    test('빈 제목은 (제목 없음)', () async {
      await cubit.startNew();
      cubit.setTitle('   ');
      expect(await save(), isTrue);
      expect(repo.stored.single.content.title, '(제목 없음)');
    });

    test('알림이 흐트러져 있어도 저장할 때 맞춘다', () async {
      await cubit.startNew(
        eventContent(
          start: at(14),
        ).copyWith(reminders: [60, 10, 10, 5, 1440, 30, 0]),
      );
      await save();
      expect(repo.stored.single.content.reminders, [0, 5, 10, 30, 60]);
    });

    test('분류를 못 읽어도 쓸 수 있다', () async {
      repo.failure = const FormatException('x');
      await cubit.startNew();
      expect(cubit.state.status, EventEditorStatus.ready);
      repo.failure = null;
      expect(await save(), isTrue);
    });
  });

  group('시각', () {
    test('시작을 옮기면 길이를 지키며 끝도 옮긴다', () async {
      await cubit.startNew(eventContent(start: at(9), end: at(10, 30)));
      cubit.setStart(DateTime(2026, 12, 31, 23));
      expect(draft().start, DateTime(2026, 12, 31, 23));
      expect(draft().end, DateTime(2027, 1, 1, 0, 30));
    });

    test('종일도 날수를 지킨다', () async {
      await cubit.startNew(
        eventContent(allDay: true, start: day(25), end: day(27)),
      );
      cubit.setStart(DateTime(2026, 11, 29));
      expect(draft().end, DateTime(2026, 12));
    });

    test('끝이 시작보다 앞이면 저장을 막는다', () async {
      await cubit.startNew(eventContent(start: at(9)));
      cubit.setEnd(at(8, 59));
      expect(cubit.state.endBeforeStart, isTrue);
      expect(await save(), isFalse);
      expect(repo.saves, 0);
    });

    test('끝이 앞선 채로 시작을 당기면 끝은 그대로라 풀린다', () async {
      await cubit.startNew(eventContent(start: at(9)));
      cubit.setEnd(at(8));
      cubit.setStart(at(7));
      expect(draft().end, at(8));
      expect(cubit.state.endBeforeStart, isFalse);
    });

    test('시작 = 끝은 저장된다', () async {
      await cubit.startNew(eventContent(start: at(9)));
      cubit.setEnd(at(9));
      expect(cubit.state.endBeforeStart, isFalse);
      expect(await save(), isTrue);
    });
  });

  group('종일', () {
    test('켜면 날짜만 — 자정에 끝나는 일정은 그 전날까지', () async {
      await cubit.startNew(eventContent(start: at(22), end: day(26)));
      cubit.setAllDay(true);
      expect(draft().allDay, isTrue);
      expect(draft().start, day(25));
      expect(draft().end, day(25));
    });

    test('다시 끄면 시각이 돌아온다', () async {
      final content = eventContent(
        start: at(22, 10),
        end: DateTime(2026, 11, 26),
      );
      await cubit.startNew(content);
      cubit
        ..setAllDay(true)
        ..setAllDay(false);
      expect(draft(), content);
      expect(cubit.state.hasChanges, isFalse);
    });

    test('종일인 동안 옮긴 날짜는 남는다', () async {
      await cubit.startNew(eventContent(start: at(14), end: at(15)));
      cubit
        ..setAllDay(true)
        ..setStart(day(27))
        ..setEnd(day(28))
        ..setAllDay(false);
      expect(draft().start, DateTime(2026, 11, 27, 14));
      expect(draft().end, DateTime(2026, 11, 28, 15));
    });

    test('처음부터 종일이던 일정을 끄면 기본 시작부터 1시간', () async {
      await cubit.startNew(eventContent(allDay: true, start: day(27)));
      cubit.setAllDay(false);
      expect(draft().start, DateTime(2026, 11, 27, 9));
      expect(draft().end, DateTime(2026, 11, 27, 10));
    });

    test('며칠짜리 종일을 끄면 마지막 날에 끝난다', () async {
      await cubit.startNew(
        eventContent(allDay: true, start: day(27), end: day(29)),
      );
      cubit.setAllDay(false);
      expect(draft().start, DateTime(2026, 11, 27, 9));
      expect(draft().end, DateTime(2026, 11, 29, 10));
    });

    test('밤 11시가 지나 오늘 종일을 꺼도 오늘에 남는다 — 다시 켜도', () async {
      clock.value = at(23, 30);
      final content = eventContent(allDay: true, start: day(25));
      await cubit.startNew(content);
      cubit.setAllDay(false);
      expect(draft().start, at(23));
      expect(draft().end, day(26));
      cubit.setAllDay(true);
      expect((draft().start, draft().end), (day(25), day(25)));
    });

    test('밤 11시가 지나 오늘부터의 며칠짜리 종일도 날짜가 그대로', () async {
      clock.value = at(23, 30);
      await cubit.startNew(
        eventContent(allDay: true, start: day(25), end: day(27)),
      );
      cubit.setAllDay(false);
      expect(draft().start, at(23));
      expect(draft().end, day(28));
      cubit.setAllDay(true);
      expect((draft().start, draft().end), (day(25), day(27)));
    });

    test('켰다 끄기 · 껐다 켜기는 어느 시각에든 시작 날짜를 지킨다', () async {
      for (var hour = 0; hour < 24; hour++) {
        clock.value = at(hour, 59);
        for (final content in [
          eventContent(allDay: true, start: day(25)),
          eventContent(start: at(hour, 30)),
          eventContent(start: at(hour), end: at(hour)),
        ]) {
          final c = EventEditorCubit(
            scheduleUseCase(repo),
            prefs,
            clock,
            SeqIds(),
            fakeAlarmPermissions(),
          );
          addTearDown(c.close);
          await c.startNew(content);
          for (var i = 0; i < 2; i++) {
            c.setAllDay(!content.allDay);
            expect(dayOf(c.state.draft.start), day(25), reason: '$hour시');
            c.setAllDay(content.allDay);
            expect(c.state.draft.start, content.start, reason: '$hour시');
            expect(c.state.draft.end, content.end, reason: '$hour시');
          }
        }
      }
    });
  });

  group('종일과 알림', () {
    test('새 일정의 알림이 기본 그대로면 다른 쪽 기본으로', () async {
      prefs.defaultAllDayReminder = 1440;
      await cubit.startNew();
      cubit.setAllDay(true);
      expect(draft().reminders, [1440]);
      cubit.setAllDay(false);
      expect(draft().reminders, [10]);
    });

    test('기본이 없음이면 비운다', () async {
      prefs.defaultAllDayReminder = null;
      await cubit.startNew();
      cubit.setAllDay(true);
      expect(draft().reminders, isEmpty);
    });

    test('고친 알림은 날 단위로 내리고(종일은 1440 의 배수), 되돌리면 그대로', () async {
      await edit(
        eventContent(start: at(14)).copyWith(reminders: [10, 60, 1500]),
      );
      cubit.setAllDay(true);
      expect(draft().reminders, [0, 1440]);
      cubit.setAllDay(false);
      expect(draft().reminders, [10, 60, 1500]);
      expect(cubit.state.hasChanges, isFalse);
    });
  });

  group('장소', () {
    test('고르면 좌표까지, 글자를 다시 고치면 좌표를 버린다', () async {
      await cubit.startNew();
      cubit.pickPlace('강남역', lat: 37.5, lng: 127);
      expect((draft().place, draft().lat, draft().lng), ('강남역', 37.5, 127.0));
      cubit.setPlace('강남역 2번 출구');
      expect(draft().place, '강남역 2번 출구');
      expect(draft().lat, isNull);
      expect(draft().lng, isNull);
    });

    test('글자가 그대로면 좌표도 그대로', () async {
      await cubit.startNew();
      cubit
        ..pickPlace('강남역', lat: 37.5, lng: 127)
        ..setPlace('강남역');
      expect(draft().lat, 37.5);
    });
  });

  group('겹침', () {
    test('같은 시간의 다른 일정 — 시각을 옮기면 다시 본다, 자신은 뺀다', () async {
      repo.stored.add(
        scheduleEvent(
          eventContent(title: '회의', start: at(14)),
          id: 'm',
        ),
      );
      await edit(eventContent(title: '나', start: at(14, 30)));
      await settle();
      expect([for (final o in cubit.state.overlaps) o.content.title], ['회의']);

      cubit.setStart(at(16));
      await settle();
      expect(cubit.state.overlaps, isEmpty);

      cubit.setStart(at(14));
      await settle();
      expect(cubit.state.overlaps, hasLength(1));
      cubit.setAllDay(true);
      await settle();
      expect(cubit.state.overlaps, isEmpty);
    });

    test('끝이 시작보다 앞이면 보지 않는다', () async {
      repo.stored.add(
        scheduleEvent(
          eventContent(title: '회의', start: at(14)),
          id: 'm',
        ),
      );
      await cubit.startNew(eventContent(start: at(14)));
      await settle();
      expect(cubit.state.overlaps, hasLength(1));
      cubit.setEnd(at(13));
      await settle();
      expect(cubit.state.overlaps, isEmpty);
    });

    test('겹침을 못 읽어도 저장은 된다', () async {
      await cubit.startNew();
      repo.failure = const FormatException('x');
      cubit.setStart(at(15));
      await settle();
      expect(cubit.state.overlaps, isEmpty);
      repo.failure = null;
      expect(await save(), isTrue);
    });
  });

  group('고치기', () {
    test('읽어서 채우고, 저장하면 같은 id · 만든 시각 그대로', () async {
      final content = eventContent(title: '회의', start: at(14));
      await edit(content);
      expect(cubit.state.status, EventEditorStatus.ready);
      expect(cubit.state.isNew, isFalse);
      expect(cubit.state.opened, content);
      expect(cubit.state.hasChanges, isFalse);

      cubit
        ..setTitle('팀 회의')
        ..setNote('자료')
        ..setCategory('work');
      expect(cubit.state.hasChanges, isTrue);
      expect(await save(), isTrue);
      final saved = repo.stored.single;
      expect(saved.id, 'e');
      expect(saved.createdAt, DateTime(2026));
      expect(saved.updatedAt, now);
      expect(saved.content.title, '팀 회의');
      expect(saved.content.note, '자료');
      expect(saved.content.categoryId, 'work');
    });

    test('없거나 휴지통이면 gone', () async {
      await cubit.startEdit('x');
      expect(cubit.state.status, EventEditorStatus.gone);
    });

    test('휴지통이면 gone', () async {
      repo.stored.add(
        scheduleEvent(eventContent(start: at(9)), deletedAt: now),
      );
      await cubit.startEdit('e');
      expect(cubit.state.status, EventEditorStatus.gone);
    });

    test('못 읽으면 failed, 다시 읽을 수 있다', () async {
      repo
        ..stored.add(scheduleEvent(eventContent(start: at(9))))
        ..failure = const FormatException('x');
      await cubit.startEdit('e');
      expect(cubit.state.status, EventEditorStatus.failed);
      repo.failure = null;
      await cubit.startEdit('e');
      expect(cubit.state.status, EventEditorStatus.ready);
    });

    test('고치는 사이 반복이 되었으면 덮지 않고 알린다 — 다시 저장하면 범위를 고른다', () async {
      final content = eventContent(start: at(14));
      await edit(content);
      cubit.setTitle('새 제목');
      const daily = Recurrence(freq: RecurFreq.daily);
      repo.stored[0] = scheduleEvent(content, rule: daily);
      expect(scopes(), isEmpty);
      expect(await saveAs(), const EventSaveOutcome.changed());
      expect(repo.saves, 0);
      expect(draft().title, '새 제목');
      expect(cubit.state.saving, isFalse);

      expect(scopes(), {EditScope.thisOne, EditScope.all});
      expect(await save(EditScope.all), isTrue);
      expect(repo.stored.single.content.title, '새 제목');
      expect(repo.stored.single.rule, daily);
    });

    test('바꾼 것이 없으면 쓰지 않고 닫는다', () async {
      await edit(eventContent(start: at(14)));
      expect(await save(), isTrue);
      expect(repo.saves, 0);
    });

    test('고치는 사이 휴지통에 갔으면 되살리지 않고 알린다', () async {
      await edit(eventContent(start: at(9)));
      cubit.setTitle('쓴 것');
      await repo.trash('e');
      expect(await saveAs(), const EventSaveOutcome.gone());
      expect(cubit.state.saving, isFalse);
      expect(draft().title, '쓴 것');
      expect(repo.saves, 0);
      expect(repo.stored.single.deletedAt, isNotNull);
    });

    test('고치는 사이 영구히 지워졌으면 다시 만들지 않는다', () async {
      await edit(eventContent(start: at(9)));
      repo.stored.clear();
      cubit.setTitle('쓴 것');
      expect(await saveAs(), const EventSaveOutcome.gone());
      expect(repo.stored, isEmpty);
    });
  });

  group('반복 칸', () {
    const weekly = Recurrence(
      freq: RecurFreq.weekly,
      weekdays: {DateTime.wednesday},
    );

    test('새 일정에 걸면 규칙이 저장된다 — 안 함으로 되돌리면 바꾼 것이 없다', () async {
      await cubit.startNew(eventContent(start: at(14)));
      cubit.setRule(weekly);
      expect(cubit.state.rule, weekly);
      expect(cubit.state.hasChanges, isTrue);
      cubit.setRule(null);
      expect(cubit.state.hasChanges, isFalse);
      cubit.setRule(weekly);
      expect(await save(), isTrue);
      expect(repo.stored.single.rule, weekly);
      expect(repo.stored.single.content.start, at(14));
    });

    test('시작이 규칙에 안 맞으면 옮길 날을 알리고 그날로 저장한다', () async {
      await cubit.startNew(eventContent(start: at(14)));
      const friday = Recurrence(
        freq: RecurFreq.weekly,
        weekdays: {DateTime.friday},
      );
      cubit.setRule(friday);
      expect(cubit.state.movedStart, DateTime(2026, 11, 27, 14));
      expect(cubit.state.normalizedDraft.end, DateTime(2026, 11, 27, 15));
      expect(draft().start, at(14));
      final outcome = await saveAs() as EventSaved;
      expect(repo.stored.single.content.start, DateTime(2026, 11, 27, 14));
      expect(outcome.saved, (eventId: 'id-1', day: day(27)));
      expect(outcome.undo, isNull);
    });

    test('겹침은 옮긴 날로 본다', () async {
      repo.stored.add(
        scheduleEvent(
          eventContent(title: '금요일', start: DateTime(2026, 11, 27, 14)),
          id: 'm',
        ),
      );
      await cubit.startNew(eventContent(start: at(14)));
      await settle();
      expect(cubit.state.overlaps, isEmpty);
      cubit.setRule(
        const Recurrence(freq: RecurFreq.weekly, weekdays: {DateTime.friday}),
      );
      await settle();
      expect([for (final o in cubit.state.overlaps) o.content.title], ['금요일']);
    });

    test('첫 일정이 끝나는 날 뒤면 저장을 막는다', () async {
      await cubit.startNew(eventContent(start: at(14)));
      // 11월 25일은 들지만 첫 금요일(27일)은 넘는다.
      cubit.setRule(
        Recurrence(
          freq: RecurFreq.weekly,
          weekdays: const {DateTime.friday},
          until: day(26),
        ),
      );
      expect(cubit.state.untilBeforeStart, isTrue);
      expect(await saveAs(), const EventSaveOutcome.blocked());
      expect(repo.stored, isEmpty);

      cubit.setRule(cubit.state.rule!.copyWith(until: day(27)));
      expect(cubit.state.untilBeforeStart, isFalse);
      // 시작을 끝나는 날 뒤로 옮겨도 막는다.
      cubit.setStart(DateTime(2026, 11, 28, 14));
      expect(cubit.state.canSave, isFalse);
    });

    test('홑 일정에 걸기 — 저장하면 시리즈', () async {
      await edit(eventContent(start: at(14)));
      cubit.setRule(weekly);
      expect(scopes(), isEmpty);
      expect(await save(), isTrue);
      expect(repo.stored.single.id, 'e');
      expect(repo.stored.single.rule, weekly);
      expect(repo.stored.single.createdAt, DateTime(2026));
    });
  });

  group('반복 일정', () {
    // 매주 수요일, 11월 4일부터.
    const weekly = Recurrence(
      freq: RecurFreq.weekly,
      weekdays: {DateTime.wednesday},
    );
    final series = scheduleEvent(
      eventContent(title: '회의', start: DateTime(2026, 11, 4, 14)),
      rule: weekly,
    );
    EventException exception(DateTime day, [EventContent? c]) => EventException(
      eventId: 'e',
      occurrenceDay: day,
      cancelled: c == null,
      overrideContent: c,
      updatedAt: now,
    );
    final useCase = <DefaultScheduleUseCase>[];
    setUp(() => useCase.add(scheduleUseCase(repo)));
    Future<Map<DateTime, String>> days() async => {
      for (final o in await useCase.last.occurrences(
        DateTime(2026, 11),
        DateTime(2026, 12, 12),
      ))
        o.content.start: o.content.title,
    };
    Future<void> open([DateTime? on, ScheduleEvent? event]) async {
      repo.stored.add(event ?? series);
      await cubit.startEdit('e', on ?? day(25));
    }

    test('연 회차의 내용을 고친다 — 따로 고친 회차면 그 회차의 것', () async {
      await open();
      expect(draft(), eventContent(title: '회의', start: at(14)));
      expect(cubit.state.hasChanges, isFalse);
      expect(cubit.state.rule, weekly);

      final own = eventContent(title: '따로', start: DateTime(2026, 11, 12, 9));
      repo.storedExceptions['e'] = [exception(day(11), own)];
      await cubit.startEdit('e', day(11));
      expect(draft(), own);
      expect(cubit.state.overridden, isTrue);
      expect(cubit.state.ruleLocked, isTrue);
    });

    test('지운 회차 · 회차가 아닌 날은 gone', () async {
      repo.storedExceptions['e'] = [exception(day(25))];
      await open();
      expect(cubit.state.status, EventEditorStatus.gone);
      await cubit.startEdit('e', day(26));
      expect(cubit.state.status, EventEditorStatus.gone);
    });

    test('범위 — 바꾼 것에 따라 고를 수 있는 것만', () async {
      await open();
      expect(scopes(), isEmpty);
      cubit.setTitle('새 제목');
      expect(scopes(), EditScope.values.toSet());
      cubit.setRule(const Recurrence(freq: RecurFreq.daily));
      expect(scopes(), {EditScope.following, EditScope.all});

      await cubit.startEdit('e', day(4));
      cubit
        ..setRule(weekly)
        ..setTitle('새 제목');
      expect(scopes(), {EditScope.thisOne, EditScope.all});
      cubit.setRule(null);
      expect(scopes(), {EditScope.all});
    });

    test('바꾼 것이 없으면 묻지 않고 쓰지 않는다', () async {
      await open();
      cubit
        ..setTitle('x')
        ..setTitle('회의');
      final outcome = await saveAs() as EventSaved;
      expect(outcome.undo, isNull);
      expect(repo.stored, [series]);
    });

    test('이 일정만 — 그 회차만 바뀌고 되돌릴 수 있다', () async {
      await open();
      final before = await days();
      cubit
        ..setTitle('새 제목')
        ..setStart(at(16));
      final outcome = await saveAs(EditScope.thisOne) as EventSaved;
      expect(outcome.saved, (eventId: 'e', day: day(25)));
      expect(await days(), {
        for (final MapEntry(:key, :value) in before.entries)
          if (key == at(14)) at(16): '새 제목' else key: value,
      });
      expect(await useCase.last.undo(outcome.undo!), isTrue);
      expect(await days(), before);
    });

    test('이후 모두 — 새 시리즈의 회차를 돌려준다', () async {
      await open();
      cubit.setTitle('새 제목');
      final outcome = await saveAs(EditScope.following) as EventSaved;
      expect(outcome.saved, (eventId: 'id-1', day: day(25)));
      expect(outcome.undo, isNotNull);
      expect(repo.stored.last.id, 'id-1');
      expect(repo.stored.last.rule, weekly);
      expect((await days()).values, ['회의', '회의', '회의', '새 제목', '새 제목', '새 제목']);
    });

    test('모두 — 되돌리기는 없다', () async {
      await open();
      cubit.setTitle('새 제목');
      final outcome = await saveAs(EditScope.all) as EventSaved;
      expect(outcome.saved, (eventId: 'e', day: day(25)));
      expect(outcome.undo, isNull);
      expect(repo.stored.single.content.title, '새 제목');
      expect(repo.stored.single.content.start, DateTime(2026, 11, 4, 14));
    });

    test('날짜만 옮기면 규칙을 바꾼 것이 아니고, 보이는 규칙은 옮긴 것', () async {
      await open();
      cubit.setStart(DateTime(2026, 11, 26, 14));
      expect(cubit.state.ruleChanged, isFalse);
      expect(cubit.state.rule!.weekdays, {DateTime.thursday});
      expect(cubit.state.movedStart, isNull);
      expect(scopes(), EditScope.values.toSet());
      final outcome = await saveAs(EditScope.all) as EventSaved;
      expect(outcome.saved, (eventId: 'e', day: day(26)));
      expect(repo.stored.single.rule, cubit.state.rule);
      expect(repo.stored.single.content.start, DateTime(2026, 11, 5, 14));
    });

    test('옮긴 규칙을 그대로 다시 골라도 바꾼 것이 아니다', () async {
      await open();
      cubit
        ..setStart(DateTime(2026, 11, 26, 14))
        ..setRule(
          const Recurrence(
            freq: RecurFreq.weekly,
            weekdays: {DateTime.thursday},
          ),
        );
      expect(cubit.state.ruleChanged, isFalse);
    });

    test('날짜를 옮긴 뒤 옛 규칙을 고르면 그 규칙으로', () async {
      final until = weekly.copyWith(
        freq: RecurFreq.daily,
        weekdays: const {},
        until: day(30),
      );
      await open(null, series.copyWith(rule: until));
      cubit.setStart(DateTime(2026, 11, 26, 14));
      expect(cubit.state.rule!.until, DateTime(2026, 12));
      cubit.setRule(until);
      expect(cubit.state.ruleChanged, isTrue);
      expect(await save(EditScope.following), isTrue);
      expect(repo.stored.last.rule, until);
    });

    test('반복을 바꿨다 되돌린 뒤 날짜를 옮기면 날짜만 바꾼 것이다', () async {
      await open();
      cubit
        ..setRule(const Recurrence(freq: RecurFreq.daily))
        ..setRule(weekly)
        ..setStart(DateTime(2026, 11, 26, 14));
      expect(cubit.state.ruleChanged, isFalse);
      expect(cubit.state.movedStart, isNull);
      expect(scopes(), EditScope.values.toSet());
      expect(cubit.state.rule!.weekdays, {DateTime.thursday});
    });

    test('그사이 홑 일정이 되었으면 그 날짜 · 손대지 않은 칸을 덮지 않는다', () async {
      await open();
      cubit.setTitle('쓴 것');
      final single = series.copyWith(
        content: series.content.copyWith(note: '그사이', place: '강남'),
        rule: null,
      );
      repo.stored[0] = single.copyWith(
        content: single.content.copyWith(start: at(9), end: at(10)),
      );
      expect(await saveAs(EditScope.thisOne), const EventSaveOutcome.changed());
      expect(repo.saves, 0);
      expect((draft().title, draft().note), ('쓴 것', '그사이'));
      expect((draft().start, draft().end), (at(9), at(10)));
      expect(await save(), isTrue);
      expect(
        repo.stored.single.content,
        single.content.copyWith(title: '쓴 것', start: at(9), end: at(10)),
      );
      expect(repo.stored.single.rule, isNull);
    });

    test('그사이 홑 일정이 되었으면 — 바꾼 날짜만 그 일정에서 옮긴다', () async {
      await open();
      cubit.setStart(DateTime(2026, 11, 26, 14));
      repo.stored[0] = series.copyWith(
        content: eventContent(title: '회의', start: at(9)),
        rule: null,
      );
      expect(await saveAs(EditScope.thisOne), const EventSaveOutcome.changed());
      // 시각은 손대지 않았다.
      expect(draft().start, DateTime(2026, 11, 26, 9));
      expect(draft().end, DateTime(2026, 11, 26, 10));
      expect(scopes(), isEmpty);
    });

    test('모두 고친 뒤 가장 가까운 날이 지운 날이면 그다음 회차를 돌려준다', () async {
      // 수요일 시리즈를 금요일로 — 11월 20일 · 27일은 지운 날이 된다.
      repo.storedExceptions['e'] = [
        for (final d in [13, 20]) exception(day(d)),
      ];
      await open(
        day(25),
        series.copyWith(
          rule: const Recurrence(
            freq: RecurFreq.weekly,
            weekdays: {DateTime.wednesday, DateTime.friday},
          ),
        ),
      );
      repo.storedExceptions['e']!.add(exception(day(27)));
      cubit.setRule(
        const Recurrence(freq: RecurFreq.weekly, weekdays: {DateTime.friday}),
      );
      var outcome = await saveAs(EditScope.all);
      if (outcome case EventSaveNeedsConfirm()) {
        outcome = await cubit.save(
          untitled: '',
          scope: EditScope.all,
          confirmed: outcome.consequence,
        );
      }
      expect((outcome as EventSaved).saved.day, DateTime(2026, 12, 4));
      expect(outcome.undo, isNotNull);
      expect(await useCase.last.occurrence('e', outcome.saved.day), isNotNull);
    });

    test('따로 고친 회차 — 반복을 바꿀 수 없고, 옮긴 날짜가 규칙을 건드리지 않는다', () async {
      repo.storedExceptions['e'] = [
        exception(day(25), eventContent(title: '따로', start: at(9))),
      ];
      await open();
      cubit
        ..setRule(null)
        ..setStart(DateTime(2026, 11, 27, 9));
      expect(cubit.state.rule, weekly);
      expect(scopes(), {EditScope.thisOne});
      expect(await save(EditScope.thisOne), isTrue);
      expect(repo.stored, [series]);
      expect(
        repo.storedExceptions['e']!.single.overrideContent!.start,
        DateTime(2026, 11, 27, 9),
      );
    });

    test('사라질 것이 있으면 쓰지 않고 수를 알린다 — 확인받으면 쓴다', () async {
      repo.storedExceptions['e'] = [
        exception(day(11)),
        exception(
          DateTime(2026, 12, 2),
          eventContent(start: DateTime(2026, 12, 3, 9)),
        ),
      ];
      await open();
      cubit.setRule(
        const Recurrence(freq: RecurFreq.weekly, weekdays: {DateTime.friday}),
      );
      final outlook = (
        firstDay: day(6),
        rule: cubit.state.rule,
        ruleStart: DateTime(2026, 11, 6, 14),
        viewedDay: day(25),
        viewedStays: false,
      );
      final dropped = (dropped: (overrides: 1, cancelled: 1), outlook: outlook);
      expect(
        await saveAs(EditScope.all),
        EventSaveOutcome.needsConfirm(dropped),
      );
      expect(cubit.state.saving, isFalse);
      expect(repo.stored, [series]);
      expect(await saveAs(EditScope.all, dropped), isA<EventSaved>());
      expect(repo.stored.single.rule, cubit.state.rule);
    });

    test('확인받는 사이 더 사라지게 됐으면 다시 확인받는다', () async {
      repo.storedExceptions['e'] = [exception(day(11))];
      await open();
      cubit.setRule(
        const Recurrence(freq: RecurFreq.weekly, weekdays: {DateTime.friday}),
      );
      final first =
          (await saveAs(EditScope.all) as EventSaveNeedsConfirm).consequence;
      expect(first.dropped, (overrides: 0, cancelled: 1));
      repo.storedExceptions['e']!.add(exception(day(18)));
      final again = await saveAs(EditScope.all, first) as EventSaveNeedsConfirm;
      expect(again.consequence.dropped, (overrides: 0, cancelled: 2));
      expect(repo.stored, [series]);
    });

    test('고치는 사이 지워졌으면 되살리지 않고 알린다', () async {
      await open();
      cubit.setTitle('쓴 것');
      await repo.trash('e');
      expect(await saveAs(EditScope.all), const EventSaveOutcome.gone());
      expect(draft().title, '쓴 것');
      expect(cubit.state.saving, isFalse);
      expect(repo.stored.single.deletedAt, isNotNull);
    });

    test('그사이 따로 고친 회차가 되었으면 — 쓴 것은 남고 범위가 다시 정해진다', () async {
      await open();
      cubit
        ..setStart(at(16))
        ..setTitle('쓴 것');
      expect(scopes(), EditScope.values.toSet());
      repo.storedExceptions['e'] = [
        exception(day(25), eventContent(title: '따로', start: at(9))),
      ];
      expect(await saveAs(EditScope.all), const EventSaveOutcome.changed());
      expect(repo.stored, [series]);
      expect(cubit.state.saving, isFalse);
      expect((draft().title, draft().start), ('쓴 것', at(16)));
      expect(scopes(), {EditScope.thisOne});
      expect(await save(EditScope.thisOne), isTrue);
      expect(repo.storedExceptions['e']!.single.overrideContent!.title, '쓴 것');
    });

    test('그사이 따로 고친 회차가 되면 바꾼 반복은 물린다 — 조용히 버리지 않게', () async {
      await open();
      cubit.setRule(const Recurrence(freq: RecurFreq.daily));
      repo.storedExceptions['e'] = [
        exception(day(25), eventContent(title: '따로', start: at(9))),
      ];
      expect(
        await saveAs(EditScope.following),
        const EventSaveOutcome.changed(),
      );
      expect(cubit.state.ruleLocked, isTrue);
      expect(cubit.state.rule, weekly);
    });

    test('그사이 첫 회차가 되었으면 이후 모두가 없어진다', () async {
      await open();
      cubit.setTitle('쓴 것');
      repo.stored[0] = series.copyWith(
        content: eventContent(title: '회의', start: at(14)),
      );
      expect(
        await saveAs(EditScope.following),
        const EventSaveOutcome.changed(),
      );
      expect(scopes(), {EditScope.thisOne, EditScope.all});
    });

    test('쓰지 못하면 머문다', () async {
      await open();
      cubit.setTitle('쓴 것');
      repo.writeFailure = Exception('disk');
      expect(await saveAs(EditScope.thisOne), const EventSaveOutcome.failed());
      expect(cubit.state.saving, isFalse);
      repo.writeFailure = null;
      expect(await save(EditScope.thisOne), isTrue);
    });

    test('읽을 수 없는 규칙 — 날짜 · 시각 · 종일 · 반복은 잠기고 내용은 모두에', () async {
      final raw = series.copyWith(rule: null, rawRule: 'FREQ=HOURLY');
      await open(day(4), raw);
      cubit
        ..setStart(at(9))
        ..setEnd(at(20))
        ..setAllDay(true)
        ..setRule(weekly);
      expect(draft(), raw.content);
      expect(cubit.state.rule, isNull);
      cubit
        ..setTitle('새 제목')
        ..setPlace('회사');
      expect(scopes(), {EditScope.all});
      final outcome = await saveAs(EditScope.all) as EventSaved;
      expect(outcome.undo, isNull);
      expect(
        repo.stored.single.content,
        raw.content.copyWith(title: '새 제목', place: '회사'),
      );
      expect(repo.stored.single.rawRule, 'FREQ=HOURLY');
    });

    test('그사이 규칙을 읽을 수 없게 됐으면 날짜는 되돌리고 내용은 남긴다', () async {
      await open(day(4));
      cubit
        ..setTitle('쓴 것')
        ..setStart(DateTime(2026, 11, 5, 14));
      repo.stored[0] = series.copyWith(rule: null, rawRule: 'FREQ=HOURLY');
      expect(await saveAs(EditScope.all), const EventSaveOutcome.changed());
      expect(draft().start, DateTime(2026, 11, 4, 14));
      expect(draft().title, '쓴 것');
      expect(await save(EditScope.all), isTrue);
    });
  });

  group('저장', () {
    test('실패하면 쓴 것이 남고, 다시 저장하면 한 건', () async {
      await cubit.startNew();
      cubit.setTitle('회의');
      repo.writeFailure = Exception('disk');
      expect(await saveAs(), const EventSaveOutcome.failed());
      expect(cubit.state.saving, isFalse);
      expect(draft().title, '회의');

      repo.writeFailure = null;
      expect(await save(), isTrue);
      expect(repo.stored, hasLength(1));
    });

    test('두 번 눌러도 한 번만 저장한다 — 저장된 뒤에도', () async {
      await cubit.startNew();
      final gate = repo.saveGate = Completer<void>();
      final first = save();
      expect(cubit.state.saving, isTrue);
      expect(await save(), isFalse);
      gate.complete();
      expect(await first, isTrue);
      expect(await save(), isFalse);
      expect(repo.saves, 1);
      expect(repo.stored, hasLength(1));
    });

    test('닫힌 뒤에 끝나도 던지지 않는다', () async {
      await cubit.startNew();
      final gate = repo.saveGate = Completer<void>();
      final saving = save();
      await cubit.close();
      gate.complete();
      expect(await saving, isTrue);
    });
  });

  group('알림', () {
    setUp(() => cubit.startNew(eventContent(start: at(14))));

    test('더하면 가까운 것부터, 있는 것은 그대로', () {
      cubit
        ..addReminder(60)
        ..addReminder(0)
        ..addReminder(10)
        ..addReminder(60);
      expect(draft().reminders, [0, 10, 60]);
      expect(cubit.state.hasChanges, isTrue);
    });

    test('다섯이 차면 더 들어가지 않는다 — 더 가까운 것이어도', () {
      for (final m in [10, 20, 30, 40, 50, 5]) {
        cubit.addReminder(m);
      }
      expect(draft().reminders, [10, 20, 30, 40, 50]);
    });

    test('한도 밖은 들어가지 않는다', () {
      cubit
        ..addReminder(-1)
        ..addReminder(kMaxReminderMinutes + 1)
        ..addReminder(kMaxReminderMinutes);
      expect(draft().reminders, [kMaxReminderMinutes]);
    });

    test('뺀다', () {
      cubit
        ..addReminder(10)
        ..addReminder(60)
        ..removeReminder(10);
      expect(draft().reminders, [60]);
    });

    test('반복 일정도 알림은 고칠 수 있다', () async {
      repo.stored.add(
        scheduleEvent(
          eventContent(start: at(14)),
          rule: const Recurrence(freq: RecurFreq.daily),
        ),
      );
      await cubit.startEdit('e');
      cubit.addReminder(30);
      expect(await save(EditScope.all), isTrue);
      expect(repo.stored.single.content.reminders, [30]);
    });
  });

  group('알림 권한', () {
    setUp(() {
      notification.status = PermissionStatus.denied;
      return cubit.startNew(eventContent(start: at(14)));
    });

    test('알림이 있는 일정을 저장한 뒤 묻는다', () async {
      cubit.addReminder(10);
      expect(await save(), isTrue);
      expect(notification.requests, 1);
      expect(repo.stored, hasLength(1));
    });

    test('알림이 없거나 이미 허용이면 묻지 않는다', () async {
      expect(await save(), isTrue);
      expect(notification.requests, 0);

      notification.status = PermissionStatus.granted;
      await cubit.startNew(eventContent(start: at(14)));
      cubit.addReminder(10);
      await save();
      expect(notification.requests, 0);
    });

    test('거부해도 저장된다 — 이번 세션에는 다시 묻지 않는다', () async {
      notification.answer = PermissionStatus.denied;
      final permissions = fakeAlarmPermissions(notification);
      for (var i = 0; i < 2; i++) {
        final c = EventEditorCubit(
          scheduleUseCase(repo),
          prefs,
          clock,
          SeqIds(),
          permissions,
        );
        addTearDown(c.close);
        await c.startNew(eventContent(start: at(14)));
        c.addReminder(10);
        expect(await c.save(untitled: ''), isA<EventSaved>());
      }
      expect(notification.requests, 1);
      expect(repo.stored, isNotEmpty);
    });

    test('묻다 실패해도 저장된 것이다', () async {
      notification.failure = Exception('plugin');
      cubit.addReminder(10);
      expect(await save(), isTrue);
      expect(repo.stored, hasLength(1));
    });

    test('저장에 실패하면 묻지 않는다', () async {
      repo.writeFailure = Exception('io');
      cubit.addReminder(10);
      expect(await save(), isFalse);
      expect(notification.requests, 0);
    });
  });
}
