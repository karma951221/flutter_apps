import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/ai_action/ai_action.dart';
import 'package:walk/domain/chat/tool/event_form_tools.dart';
import 'package:walk/domain/chat/tool/tool_summary.dart';
import 'package:walk/domain/schedule/ai_action/event_actions.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';

import '../../../support/diary_fixtures.dart' show MutableClock;
import '../../../support/schedule_fakes.dart';

void main() {
  late FakeScheduleRepository repo;
  late EventActions actions;
  final now = DateTime(2026, 12, 18, 9);

  setUp(() {
    repo = FakeScheduleRepository();
    final useCase = scheduleUseCase(repo, clock: MutableClock(now));
    actions = EventActions(
      useCase,
      EventFormTools(useCase, FakeSchedulePreferences()),
      MutableClock(now),
      SeqIds(),
    );
  });

  AiAction action(String name) =>
      actions.actions.firstWhere((a) => a.name == name);

  Future<AiActionOutcome> run(String name, Map<String, Object?> input) =>
      action(name).perform(input);

  ScheduleEvent stored(String id) => repo.stored.firstWhere((e) => e.id == id);

  /// 팀 회의 12/19 14:00–15:00.
  void seedMeeting() => repo.stored.add(
    scheduleEvent(
      eventContent(title: '팀 회의', start: DateTime(2026, 12, 19, 14)),
      id: 'm',
    ),
  );

  test('도구 이름은 event_ 접두사 · 진행 줄 종류는 appAction', () {
    expect(actions.actions.map((a) => a.name), [
      'event_list',
      'event_create',
      'event_update',
      'event_delete',
    ]);
    for (final a in actions.actions) {
      expect(a.spec.name, a.name);
      expect(chatToolKindOf(a.name), ChatToolKind.appAction);
    }
    expect(action('event_list').readOnly, isTrue);
    expect(action('event_create').readOnly, isFalse);
  });

  group('event_list', () {
    test('기간 안 회차를 시작 순으로, event_id · date 와 함께', () async {
      seedMeeting();
      repo.stored.add(
        scheduleEvent(
          eventContent(title: '스탠드업', start: DateTime(2026, 12, 19, 9, 30)),
          id: 's',
        ),
      );
      repo.stored.add(
        scheduleEvent(
          eventContent(title: '다음 달', start: DateTime(2027, 1, 19, 9)),
          id: 'later',
        ),
      );
      final out = await run('event_list', {
        'from': '2026-12-19',
        'to': '2026-12-19',
      });
      final events = (out as AiActionDone).echo['events']! as List;
      expect(events.map((e) => (e as Map)['title']), ['스탠드업', '팀 회의']);
      expect(events.last, containsPair('event_id', 'm'));
      expect(events.last, containsPair('date', '2026-12-19'));
      expect(events.last, containsPair('start', '2026-12-19 14:00'));
      expect(out.receipt, isNull);
    });

    test('기간이 틀리면 invalid_range', () async {
      final out = await run('event_list', {
        'from': '2026-12-20',
        'to': '2026-12-19',
      });
      expect(out, const AiActionOutcome.rejected('invalid_range'));
    });
  });

  group('event_create', () {
    test('바로 저장하고, 되돌리면 지운다', () async {
      final out = await run('event_create', {
        'title': '장보기',
        'date': '2026-12-19',
        'start': '16:00',
      });
      final done = out as AiActionDone;
      final receipt = done.receipt!;
      expect(receipt.area, AiActionArea.event);
      expect(receipt.verb, AiActionVerb.created);
      expect(receipt.title, '장보기');
      expect(receipt.when, DateTime(2026, 12, 19, 16));
      expect(repo.stored.single.content.end, DateTime(2026, 12, 19, 17));

      expect(await receipt.undo!(), isTrue);
      expect(repo.stored, isEmpty);
    });

    test('fill_event_form 과 같은 검증 — 제목이 없으면 거절', () async {
      final out = await run('event_create', {'date': '2026-12-19'});
      expect(out, const AiActionOutcome.rejected('invalid_title'));
      expect(repo.stored, isEmpty);
    });
  });

  group('event_update', () {
    test('시작만 주면 길이를 유지해 옮기고, 카드는 전후 시각을 갖는다', () async {
      seedMeeting();
      final out = await run('event_update', {
        'event_id': 'm',
        'start': '15:00',
      });
      final receipt = (out as AiActionDone).receipt!;
      expect(receipt.verb, AiActionVerb.moved);
      expect(receipt.previousWhen, DateTime(2026, 12, 19, 14));
      expect(receipt.when, DateTime(2026, 12, 19, 15));
      expect(stored('m').content.end, DateTime(2026, 12, 19, 16));

      expect(await receipt.undo!(), isTrue);
      expect(stored('m').content.start, DateTime(2026, 12, 19, 14));
    });

    test('그사이 다른 곳에서 고쳤으면 되돌리지 않는다', () async {
      seedMeeting();
      final out = await run('event_update', {
        'event_id': 'm',
        'title': '주간 회의',
      });
      final receipt = (out as AiActionDone).receipt!;
      expect(receipt.verb, AiActionVerb.updated);
      await repo.save(
        stored(
          'm',
        ).copyWith(content: stored('m').content.copyWith(title: '사람이 고침')),
      );
      expect(await receipt.undo!(), isFalse);
      expect(stored('m').content.title, '사람이 고침');
    });

    test('없는 일정 · 바뀐 것 없음 · 틀린 시각은 거절', () async {
      seedMeeting();
      expect(
        await run('event_update', {'event_id': 'x', 'title': 'a'}),
        const AiActionOutcome.rejected('not_found'),
      );
      expect(
        await run('event_update', {'event_id': 'm', 'start': '14:00'}),
        const AiActionOutcome.rejected('no_change'),
      );
      expect(
        await run('event_update', {'event_id': 'm', 'start': '25:00'}),
        const AiActionOutcome.rejected('invalid_time'),
      );
    });

    test('반복 일정의 이후 모두는 확인을 먼저 받는다', () async {
      repo.stored.add(
        scheduleEvent(
          eventContent(title: '요가', start: DateTime(2026, 12, 14, 7)),
          id: 'y',
          rule: const Recurrence(freq: RecurFreq.daily),
        ),
      );
      final out = await run('event_update', {
        'event_id': 'y',
        'date': '2026-12-19',
        'start': '08:00',
        'scope': 'following',
      });
      final confirm = out as AiActionNeedsConfirm;
      expect(confirm.preview.series, isTrue);
      expect(confirm.preview.titles, ['요가']);
      // 확인 전에는 쓰지 않는다.
      expect(repo.stored.single.content.start, DateTime(2026, 12, 14, 7));

      final applied = await confirm.apply();
      expect((applied as AiActionDone).receipt!.verb, AiActionVerb.moved);
      expect(repo.stored, hasLength(2));
    });

    test('반복 일정은 date 가 없으면 회차를 못 찾는다', () async {
      repo.stored.add(
        scheduleEvent(
          eventContent(title: '요가', start: DateTime(2026, 12, 14, 7)),
          id: 'y',
          rule: const Recurrence(freq: RecurFreq.daily),
        ),
      );
      expect(
        await run('event_update', {'event_id': 'y', 'start': '08:00'}),
        const AiActionOutcome.rejected('not_found'),
      );
    });
  });

  group('event_delete', () {
    test('늘 확인을 먼저 받고, 확인하면 휴지통으로 · 되돌리면 꺼낸다', () async {
      seedMeeting();
      final out = await run('event_delete', {'event_id': 'm'});
      final confirm = out as AiActionNeedsConfirm;
      expect(confirm.preview.verb, AiActionVerb.deleted);
      expect(stored('m').deletedAt, isNull);

      final receipt = ((await confirm.apply()) as AiActionDone).receipt!;
      expect(stored('m').deletedAt, isNotNull);
      expect(await receipt.undo!(), isTrue);
      expect(stored('m').deletedAt, isNull);
    });
  });

  group('patchEventContent', () {
    final base = eventContent(title: '회의', start: DateTime(2026, 12, 19, 14));

    test('new_date 만 주면 같은 시각 · 길이로 옮긴다', () {
      final c =
          patchEventContent(base, {'new_date': '2026-12-22'}) as EventContent;
      expect(c.start, DateTime(2026, 12, 22, 14));
      expect(c.end, DateTime(2026, 12, 22, 15));
    });

    test('끝이 시작보다 이르면 자정을 넘긴 것이다', () {
      final c =
          patchEventContent(base, {'start': '23:00', 'end': '01:00'})
              as EventContent;
      expect(c.end, DateTime(2026, 12, 20, 1));
    });

    test('종일로 바꾸면 그날 하루, 종일에서 시각으로는 start 가 있어야 한다', () {
      final allDay = patchEventContent(base, {'all_day': true}) as EventContent;
      expect(allDay.allDay, isTrue);
      expect(allDay.start, DateTime(2026, 12, 19));
      expect(patchEventContent(allDay, {'all_day': false}), 'start_required');
    });

    test('장소를 바꾸면 좌표를 버리고, 빈 제목은 무시한다', () {
      final placed = base.copyWith(place: '회의실', lat: 1, lng: 2);
      final c =
          patchEventContent(placed, {'place': '카페', 'title': '  '})
              as EventContent;
      expect(c.place, '카페');
      expect(c.lat, isNull);
      expect(c.title, '회의');
    });
  });
}
