import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/ai_action/ai_action.dart';
import 'package:walk/domain/alarm/ai_action/alarm_actions.dart';
import 'package:walk/domain/alarm/ai_fill/alarm_form_tools.dart';
import 'package:walk/domain/alarm/entity/alarm.dart';
import 'package:walk/domain/alarm/entity/alarm_pause.dart';
import 'package:walk/domain/alarm/usecase/alarm_use_case.dart';
import 'package:walk/domain/chat/tool/tool_summary.dart';

import '../../../support/diary_fixtures.dart' show MutableClock;

/// 메모리 알람. 저장은 늘 켜고(진짜 유스케이스와 같다) 새 id 를 준다.
class _Alarms implements AlarmUseCase {
  final stored = <int, Alarm>{};
  var _nextId = 1;
  final now = DateTime(2026, 12, 18, 9);

  @override
  Future<List<Alarm>> list() async => stored.values.toList();

  @override
  Future<Alarm?> find(int alarmId) async => stored[alarmId];

  @override
  Future<Alarm> save(Alarm alarm) async {
    final id = alarm.id == Alarm.unsavedId ? _nextId++ : alarm.id;
    return stored[id] = alarm.copyWith(id: id, enabled: true);
  }

  @override
  Future<DeletedAlarm?> delete(int alarmId) async {
    final a = stored.remove(alarmId);
    return a == null ? null : (alarm: a, snoozed: const <SnoozedRing>[]);
  }

  @override
  Future<RestoredAlarm> restore(DeletedAlarm deleted) async {
    stored[deleted.alarm.id] = deleted.alarm;
    return (alarm: deleted.alarm, scheduled: true);
  }

  @override
  Future<Alarm?> toggle(int alarmId, {required bool enabled}) async {
    final a = stored[alarmId];
    if (a == null) return null;
    return stored[alarmId] = a.copyWith(enabled: enabled);
  }

  @override
  Future<Alarm?> skipNext(int alarmId) async {
    final a = stored[alarmId];
    if (a == null) return null;
    return stored[alarmId] = a.copyWith(skippedAt: DateTime(2026, 12, 19, 7));
  }

  @override
  Future<Alarm?> unskip(int alarmId) async {
    final a = stored[alarmId];
    if (a == null) return null;
    return stored[alarmId] = a.copyWith(skippedAt: null);
  }

  @override
  Future<Map<int, DateTime>> nextRings() async => {
    for (final a in stored.values)
      if (a.enabled) a.id: DateTime(2026, 12, 19, a.hour, a.minute),
  };

  AlarmPause? paused;

  @override
  Future<AlarmPause?> pause() async => paused;

  @override
  Future<void> setPause(AlarmPause? pause) async => paused = pause;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late _Alarms alarms;
  late AlarmActions actions;

  setUp(() {
    alarms = _Alarms();
    actions = AlarmActions(
      alarms,
      const AlarmFormTools(),
      MutableClock(DateTime(2026, 12, 18, 9)),
    );
  });

  Future<AiActionOutcome> run(String name, Map<String, Object?> input) =>
      actions.actions.firstWhere((a) => a.name == name).perform(input);

  void seedWeekday() => alarms.stored[5] = const Alarm(
    id: 5,
    hour: 7,
    minute: 0,
    repeat: {Weekday.mon, Weekday.tue, Weekday.wed, Weekday.thu, Weekday.fri},
    label: '출근',
  );

  test('도구 이름은 alarm_ 접두사 · 진행 줄 종류는 appAction', () {
    expect(actions.actions.map((a) => a.name), [
      'alarm_list',
      'alarm_create',
      'alarm_update',
      'alarm_delete',
      'alarm_pause',
    ]);
    for (final a in actions.actions) {
      expect(chatToolKindOf(a.name), ChatToolKind.appAction);
    }
  });

  test('alarm_list 는 alarm_id · 시각 · 요일 · 다음 울림', () async {
    seedWeekday();
    final out = (await run('alarm_list', {})) as AiActionDone;
    final alarm = (out.echo['alarms']! as List).single as Map;
    expect(alarm['alarm_id'], 5);
    expect(alarm['time'], '07:00');
    expect(alarm['days'], ['mon', 'tue', 'wed', 'thu', 'fri']);
    expect(alarm['label'], '출근');
    expect(alarm['next'], '2026-12-19T07:00');
  });

  test('alarm_create 는 새 알람 기본값 위에 바로 저장하고, 되돌리면 지운다', () async {
    final out = await run('alarm_create', {
      'time': '06:30',
      'days': ['sat', 'sun'],
      'label': '운동',
    });
    final receipt = (out as AiActionDone).receipt!;
    final saved = alarms.stored.values.single;
    expect(saved.hour, 6);
    expect(saved.repeat, {Weekday.sat, Weekday.sun});
    expect(saved.sound, Alarm.draft().sound);
    expect(receipt.area, AiActionArea.alarm);
    expect(receipt.verb, AiActionVerb.created);
    expect(receipt.when, DateTime(2026, 12, 19, 6, 30));

    expect(await receipt.undo!(), isTrue);
    expect(alarms.stored, isEmpty);
  });

  test('alarm_create 는 fill_alarm_form 검증 — 시각이 없으면 거절', () async {
    expect(
      await run('alarm_create', {'label': 'x'}),
      const AiActionOutcome.rejected('invalid_time'),
    );
  });

  test('alarm_update 시각만 주면 요일 · 이름은 그대로 · 되돌리면 원래대로', () async {
    seedWeekday();
    final out = await run('alarm_update', {'alarm_id': 5, 'time': '06:40'});
    final receipt = (out as AiActionDone).receipt!;
    expect(receipt.verb, AiActionVerb.updated);
    expect(alarms.stored[5]!.minute, 40);
    expect(alarms.stored[5]!.repeat, hasLength(5));
    expect(alarms.stored[5]!.label, '출근');

    expect(await receipt.undo!(), isTrue);
    expect(alarms.stored[5]!.hour, 7);
    expect(alarms.stored[5]!.minute, 0);
  });

  test('alarm_update enabled 거짓이면 끔 카드 · 되돌리면 다시 켬', () async {
    seedWeekday();
    final out = await run('alarm_update', {'alarm_id': 5, 'enabled': false});
    final receipt = (out as AiActionDone).receipt!;
    expect(receipt.verb, AiActionVerb.turnedOff);
    expect(alarms.stored[5]!.enabled, isFalse);
    expect(receipt.when, isNull);

    expect(await receipt.undo!(), isTrue);
    expect(alarms.stored[5]!.enabled, isTrue);
  });

  test('꺼진 알람을 고치고 되돌리면 다시 꺼진다', () async {
    seedWeekday();
    alarms.stored[5] = alarms.stored[5]!.copyWith(enabled: false);
    final out = await run('alarm_update', {'alarm_id': 5, 'label': '늦잠'});
    final receipt = (out as AiActionDone).receipt!;
    expect(await receipt.undo!(), isTrue);
    expect(alarms.stored[5]!.enabled, isFalse);
    expect(alarms.stored[5]!.label, '출근');
  });

  test('alarm_update skip_next 는 반복 알람만 · 건너뜀 카드', () async {
    seedWeekday();
    final out = await run('alarm_update', {'alarm_id': 5, 'skip_next': true});
    expect((out as AiActionDone).receipt!.verb, AiActionVerb.skipped);
    expect(alarms.stored[5]!.skippedAt, isNotNull);

    alarms.stored[6] = const Alarm(id: 6, hour: 8, minute: 0);
    expect(
      await run('alarm_update', {'alarm_id': 6, 'skip_next': true}),
      const AiActionOutcome.rejected('skip_needs_repeat'),
    );
  });

  test('그사이 사람이 고쳤으면 되돌리지 않는다', () async {
    seedWeekday();
    final out = await run('alarm_update', {'alarm_id': 5, 'time': '06:40'});
    final receipt = (out as AiActionDone).receipt!;
    alarms.stored[5] = alarms.stored[5]!.copyWith(hour: 9);
    expect(await receipt.undo!(), isFalse);
    expect(alarms.stored[5]!.hour, 9);
  });

  test('없는 알람 · 바뀐 것 없음은 거절', () async {
    seedWeekday();
    expect(
      await run('alarm_update', {'alarm_id': 99, 'enabled': false}),
      const AiActionOutcome.rejected('not_found'),
    );
    expect(
      await run('alarm_update', {'alarm_id': 5, 'time': '07:00'}),
      const AiActionOutcome.rejected('no_change'),
    );
  });

  test('alarm_delete 는 확인을 먼저 받고, 확인하면 지우고 되돌리면 살린다', () async {
    seedWeekday();
    final confirm =
        (await run('alarm_delete', {'alarm_id': 5})) as AiActionNeedsConfirm;
    expect(confirm.preview.titles, ['07:00 출근']);
    expect(alarms.stored, hasLength(1));

    final receipt = ((await confirm.apply()) as AiActionDone).receipt!;
    expect(alarms.stored, isEmpty);
    expect(await receipt.undo!(), isTrue);
    expect(alarms.stored[5]!.label, '출근');
  });

  test('alarm_pause 는 기간을 저장하고, 지난 시작 날은 오늘로 · 되돌리면 원래대로', () async {
    final out = await run('alarm_pause', {
      'from': '2026-12-17',
      'to': '2026-12-20',
    });
    final receipt = (out as AiActionDone).receipt!;
    expect(
      alarms.paused,
      AlarmPause(from: DateTime(2026, 12, 18), until: DateTime(2026, 12, 20)),
    );
    expect(receipt.verb, AiActionVerb.paused);
    expect(receipt.title, '2026-12-18 ~ 2026-12-20');

    expect(await receipt.undo!(), isTrue);
    expect(alarms.paused, isNull);
  });

  test('alarm_pause clear 는 쉬는 기간을 끝낸다 · 지난 기간 · 없는 기간은 거절', () async {
    alarms.paused = AlarmPause(
      from: DateTime(2026, 12, 18),
      until: DateTime(2026, 12, 19),
    );
    final out = await run('alarm_pause', {'clear': true});
    expect((out as AiActionDone).receipt!.verb, AiActionVerb.resumed);
    expect(alarms.paused, isNull);
    expect(
      await run('alarm_pause', {'clear': true}),
      const AiActionOutcome.rejected('no_change'),
    );
    expect(
      await run('alarm_pause', {'from': '2026-12-01', 'to': '2026-12-02'}),
      const AiActionOutcome.rejected('past_range'),
    );
  });
}
