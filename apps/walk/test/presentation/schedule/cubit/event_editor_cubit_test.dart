import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission/permission.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/domain/schedule/entity/event_exception.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/entity/wall_clock.dart';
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
  Future<bool> save() => cubit.save(untitled: '(제목 없음)');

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

    test('반복 규칙은 건드리지 않는다', () async {
      const rule = Recurrence(freq: RecurFreq.weekly, count: 5);
      repo.stored.addAll([
        scheduleEvent(eventContent(start: at(9)), rule: rule),
        scheduleEvent(
          eventContent(start: at(9)),
          id: 'raw',
          rawRule: 'FREQ=HOURLY',
        ),
      ]);
      await cubit.startEdit('e');
      expect(cubit.state.openedRule, rule);
      cubit.setTitle('새 제목');
      await save();
      final saved = repo.stored.firstWhere((e) => e.id == 'e');
      expect(saved.content.title, '새 제목');
      expect(saved.rule, rule);

      final other = EventEditorCubit(
        scheduleUseCase(repo),
        prefs,
        clock,
        SeqIds(),
        fakeAlarmPermissions(),
      );
      addTearDown(other.close);
      await other.startEdit('raw');
      other.setTitle('새 제목');
      await other.save(untitled: '');
      final raw = repo.stored.firstWhere((e) => e.id == 'raw');
      expect(raw.content.title, '새 제목');
      expect((raw.rule, raw.rawRule), (null, 'FREQ=HOURLY'));
    });

    for (final (name, rule, rawRule) in [
      ('rule', const Recurrence(freq: RecurFreq.weekly), null),
      ('rawRule', null, 'FREQ=HOURLY'),
    ]) {
      test('반복 일정($name)은 날짜 · 시각 · 종일이 바뀌지 않는다', () async {
        final content = eventContent(start: at(14));
        repo.stored.add(scheduleEvent(content, rule: rule, rawRule: rawRule));
        await cubit.startEdit('e');
        expect(cubit.state.timeLocked, isTrue);
        cubit
          ..setStart(DateTime(2026, 12, 1, 9))
          ..setEnd(DateTime(2026, 12, 1, 10))
          ..setAllDay(true);
        expect(draft(), content);

        cubit
          ..setTitle('새 제목')
          ..setCategory('work')
          ..setPlace('회사')
          ..setNote('자료');
        expect(await save(), isTrue);
        final saved = repo.stored.single;
        expect(
          saved.content,
          content.copyWith(
            title: '새 제목',
            categoryId: 'work',
            place: '회사',
            note: '자료',
          ),
        );
        expect((saved.rule, saved.rawRule), (rule, rawRule));
      });
    }

    test('예외가 있는 시리즈 — 고쳐도 지운 회차는 지운 채, 다른 회차는 그대로', () async {
      final series = scheduleEvent(
        eventContent(start: at(14)),
        rule: const Recurrence(freq: RecurFreq.weekly),
      );
      repo
        ..stored.add(series)
        ..storedExceptions['e'] = [
          EventException(
            eventId: 'e',
            occurrenceDay: day(25),
            cancelled: true,
            updatedAt: now,
          ),
        ];
      await cubit.startEdit('e');
      cubit
        ..setStart(DateTime(2026, 11, 26, 14))
        ..setTitle('새 제목');
      expect(await save(), isTrue);
      final useCase = scheduleUseCase(repo);
      expect(await useCase.occurrence('e', day(25)), isNull);
      expect(await useCase.occurrences(day(1), DateTime(2026, 12)), isEmpty);
    });

    test('홑 일정은 잠기지 않는다', () async {
      await edit(eventContent(start: at(14)));
      expect(cubit.state.timeLocked, isFalse);
    });

    test('고치는 사이 반복이 되었으면 시각은 저장된 것을 지킨다', () async {
      final content = eventContent(start: at(14));
      await edit(content);
      cubit
        ..setTitle('새 제목')
        ..setStart(DateTime(2026, 12, 1, 9));
      repo.stored[0] = scheduleEvent(
        content,
        rule: const Recurrence(freq: RecurFreq.daily),
      );
      expect(await save(), isTrue);
      expect(repo.stored.single.content, content.copyWith(title: '새 제목'));
    });

    test('고치는 사이 휴지통에 갔으면 되살리지 않고 알린다', () async {
      await edit(eventContent(start: at(9)));
      cubit.setTitle('쓴 것');
      await repo.trash('e');
      expect(await save(), isFalse);
      expect(cubit.state.failure, const Failure.notFound());
      expect(cubit.state.saving, isFalse);
      expect(draft().title, '쓴 것');
      expect(repo.saves, 0);
      expect(repo.stored.single.deletedAt, isNotNull);
    });

    test('고치는 사이 영구히 지워졌으면 다시 만들지 않는다', () async {
      await edit(eventContent(start: at(9)));
      repo.stored.clear();
      expect(await save(), isFalse);
      expect(cubit.state.failure, const Failure.notFound());
      expect(repo.stored, isEmpty);
    });
  });

  group('저장', () {
    test('실패하면 쓴 것이 남고, 다시 저장하면 한 건', () async {
      await cubit.startNew();
      cubit.setTitle('회의');
      repo.writeFailure = Exception('disk');
      expect(await save(), isFalse);
      expect(cubit.state.failure, const Failure.unknown());
      expect(cubit.state.saving, isFalse);
      expect(draft().title, '회의');

      repo.writeFailure = null;
      expect(await save(), isTrue);
      expect(cubit.state.failure, isNull);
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
      expect(cubit.state.timeLocked, isTrue);
      cubit.addReminder(30);
      expect(await save(), isTrue);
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
        expect(await c.save(untitled: ''), isTrue);
      }
      expect(notification.requests, 1);
      expect(repo.stored, isNotEmpty);
    });

    test('묻다 실패해도 저장된 것이다', () async {
      notification.failure = Exception('plugin');
      cubit.addReminder(10);
      expect(await save(), isTrue);
      expect(cubit.state.failure, isNull);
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
