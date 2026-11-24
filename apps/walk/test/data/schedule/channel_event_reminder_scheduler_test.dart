import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/schedule/channel_event_reminder_scheduler.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/usecase/reminder_plan.dart';

import '../../support/diary_fixtures.dart';
import '../../support/schedule_fakes.dart';

/// 날짜 기호를 아무도 올리지 않은 채 시작한다(헤드리스 엔진 — `MaterialApp` 이 없다).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(ChannelEventReminderScheduler.channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<MethodCall> calls;

  final clock = MutableClock(DateTime(2026, 11, 25, 10));
  final scheduler = ChannelEventReminderScheduler(clock);

  void answer(Object? Function(MethodCall call) reply) {
    calls = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return reply(call);
    });
  }

  setUp(() {
    clock.value = DateTime(2026, 11, 25, 10);
    TestWidgetsFlutterBinding.instance.platformDispatcher.localesTestValue =
        const [Locale('ko', 'KR')];
  });
  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearLocalesTestValue();
  });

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
        'title': '저녁',
        'body': '오늘 오후 7:00–오후 9:00 · 강남역',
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
        containsPair('body', '내일 종일'),
      ),
    );
  });

  test('제목이 비면 (제목 없음), 장소가 비면 시각만', () async {
    final e = await entry(
      eventContent(title: '', place: ' ', start: at(26, 19), end: at(26, 19)),
    );
    expect(e['title'], '(제목 없음)');
    expect(e['body'], '오늘 오후 7:00');
  });

  test('오늘 · 내일은 알림이 뜨는 날 기준', () async {
    final e = await entry(
      eventContent(start: at(30, 19)),
      reminders: const [1440],
    );
    expect(e['body'], startsWith('내일 '));
  });

  test('이미 지난 알림은 지금 기준 — 어제 놓친 하루 전 알림을 오늘 띄워도 오늘', () async {
    final e = await entry(
      eventContent(start: at(25, 19)),
      reminders: const [1440],
    );
    expect(e['body'], startsWith('오늘 '));
  });

  test('기기 언어로 만든다', () async {
    TestWidgetsFlutterBinding.instance.platformDispatcher.localesTestValue =
        const [Locale('en', 'US')];
    final e = await entry(eventContent(title: '', start: at(26, 19)));
    expect(e['title'], '(No title)');
    expect(e['body'], matches(r'^Today 7:00.PM'));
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
