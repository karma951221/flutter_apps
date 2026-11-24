import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/schedule/channel_event_reminder_scheduler.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/reminder/event_reminder_texts.dart';
import 'package:walk/domain/schedule/usecase/reminder_plan.dart';

import '../../support/diary_fixtures.dart';
import '../../support/schedule_fakes.dart';

/// 부른 순서를 적는 글.
class _FakeTexts implements EventReminderTexts {
  final log = <String>[];

  @override
  Future<void> prepare() async => log.add('prepare');

  @override
  String title(PlannedReminder r) {
    log.add('title');
    return '제목 ${r.content.title}';
  }

  @override
  String body(PlannedReminder r, DateTime now) {
    log.add('body $now');
    return '본문 ${r.content.place}';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(ChannelEventReminderScheduler.channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<MethodCall> calls;

  final clock = MutableClock(DateTime(2026, 11, 25, 10));
  late _FakeTexts texts;
  late ChannelEventReminderScheduler scheduler;

  void answer(Object? Function(MethodCall call) reply) {
    calls = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return reply(call);
    });
  }

  setUp(() {
    clock.value = DateTime(2026, 11, 25, 10);
    scheduler = ChannelEventReminderScheduler(clock, texts = _FakeTexts());
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  /// [content] 하나를 계획한 것.
  ReminderPlan planOf(EventContent content, List<int> reminders) =>
      planReminders(
        events: [scheduleEvent(content.copyWith(reminders: reminders))],
        exceptions: const {},
        now: clock.value,
        allDayMinuteOfDay: 540,
      );

  /// [plan] 을 걸고 네이티브가 받은 항목들.
  Future<({List<Object?> future, List<Object?> due})> send(
    ReminderPlan plan,
  ) async {
    answer((_) => null);
    await scheduler.replaceAll(plan);
    expect(calls.single.method, 'replaceAll');
    final args = calls.single.arguments as Map<Object?, Object?>;
    expect(args.keys, {'future', 'due'});
    return (
      future: args['future']! as List<Object?>,
      due: args['due']! as List<Object?>,
    );
  }

  Future<Map<Object?, Object?>> entry(
    EventContent content, {
    List<int> reminders = const [10],
  }) async {
    final sent = await send(planOf(content, reminders));
    return [...sent.future, ...sent.due].single! as Map<Object?, Object?>;
  }

  DateTime at(int day, int hour, [int minute = 0]) =>
      DateTime(2026, 11, day, hour, minute);
  int ms(DateTime t) => t.millisecondsSinceEpoch;

  test('채널 이름은 walk/event_reminders', () {
    expect(ChannelEventReminderScheduler.channelName, 'walk/event_reminders');
  });

  test('시각 있는 일정 — epoch 과 벽시계를 함께', () async {
    expect(
      await entry(
        eventContent(
          title: '저녁',
          place: '강남역',
          start: at(26, 19),
          end: at(26, 21),
        ),
      ),
      {
        'key': 'e|2026-11-26|10',
        'at': ms(at(26, 18, 50)),
        'start': ms(at(26, 19)),
        'end': ms(at(26, 21)),
        'atWall': '2026-11-26T18:50',
        'startWall': '2026-11-26T19:00',
        'title': '제목 저녁',
        'body': '본문 강남역',
      },
    );
  });

  test('종일 일정 — 벽시계는 T00:00 까지', () async {
    expect(
      await entry(
        eventContent(title: '생일', allDay: true, start: at(26, 0)),
        reminders: const [1440],
      ),
      // 하루 전 오전 9시는 지났지만 일정은 안 끝났다.
      allOf(
        containsPair('key', 'e|2026-11-26|1440'),
        containsPair('atWall', '2026-11-25T09:00'),
        containsPair('startWall', '2026-11-26T00:00'),
        containsPair('end', ms(at(27, 0))),
      ),
    );
  });

  test('글을 만들기 전에 준비를 기다리고, 지금 시각을 넘긴다', () async {
    await send(planOf(eventContent(start: at(26, 19)), const [10]));
    expect(texts.log, ['prepare', 'title', 'body 2026-11-25 10:00:00.000']);
  });

  test('future 와 due 를 나눠 보낸다', () async {
    final sent = await send(
      planOf(eventContent(start: at(25, 10, 30)), const [5, 60]),
    );
    String key(Object? e) => (e! as Map<Object?, Object?>)['key']! as String;
    expect([for (final e in sent.future) key(e)], ['e|2026-11-25|5']);
    expect([for (final e in sent.due) key(e)], ['e|2026-11-25|60']);
  });

  test('빈 계획도 보낸다 — 걸린 것을 걷는다', () async {
    final sent = await send(const ReminderPlan(future: [], due: []));
    expect(sent.future, isEmpty);
    expect(sent.due, isEmpty);
  });

  test('오류는 그대로 올린다', () async {
    for (final code in ['bad_args', 'not_armed', 'failed']) {
      answer((_) => throw PlatformException(code: code));
      await expectLater(
        scheduler.replaceAll(const ReminderPlan(future: [], due: [])),
        throwsA(isA<PlatformException>()),
      );
    }
  });

  test('채널이 없으면 알림 없이 지낸다', () async {
    await scheduler.replaceAll(const ReminderPlan(future: [], due: []));
    expect(await scheduler.takeOpen(), isNull);
  });

  group('takeOpen', () {
    test('회차', () async {
      answer((_) => {'eventId': 'e', 'day': '2026-11-26'});
      expect(await scheduler.takeOpen(), (
        eventId: 'e',
        day: DateTime(2026, 11, 26),
      ));
      expect(calls.single.method, 'takeOpen');
    });

    test('없거나 모양이 틀리면 null', () async {
      for (final reply in [
        null,
        <String, Object?>{'eventId': 'e'},
        {'eventId': 'e', 'day': '2026-13-45'},
        {'eventId': 1, 'day': '2026-11-26'},
      ]) {
        answer((_) => reply);
        expect(await scheduler.takeOpen(), isNull, reason: '$reply');
      }
    });
  });
}
