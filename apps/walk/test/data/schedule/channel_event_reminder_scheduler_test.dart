import 'dart:async';

import 'package:fake_async/fake_async.dart';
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
  String body(PlannedReminder r, DateTime now, {required bool is24Hour}) {
    log.add('body $now ${is24Hour ? '24h' : '12h'}');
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

  /// 기기의 24시간제가 [hour24] 이고 걸기는 된다.
  Object? Function(MethodCall call) device({Object? hour24 = false}) =>
      (call) => call.method == 'is24Hour' ? hour24 : null;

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
    answer(device());
    await scheduler.replaceAll(plan);
    expect([for (final c in calls) c.method], ['is24Hour', 'replaceAll']);
    final args = calls.last.arguments as Map<Object?, Object?>;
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
    expect(texts.log, ['prepare', 'title', 'body 2026-11-25 10:00:00.000 12h']);
  });

  group('24시간제', () {
    final binding = TestWidgetsFlutterBinding.instance;
    final plan = planOf(eventContent(start: at(26, 19)), const [10]);
    void engine(bool hour24) {
      binding.platformDispatcher.alwaysUse24HourFormatTestValue = hour24;
      addTearDown(binding.platformDispatcher.clearAlwaysUse24HourTestValue);
    }

    test('기기 설정을 네이티브에 묻는다 — 엔진이 아는 값(헤드리스는 늘 12시간제)이 아니라', () async {
      for (final (hour24, word) in [(true, '24h'), (false, '12h')]) {
        engine(!hour24);
        texts.log.clear();
        answer(device(hour24: hour24));
        await scheduler.replaceAll(plan);
        expect(texts.log.last, endsWith(word));
      }
    });

    test('물을 수 없으면 엔진이 아는 값', () async {
      engine(true);
      for (final reply in <Object? Function(MethodCall)>[
        device(hour24: null),
        (call) => call.method == 'is24Hour'
            ? throw PlatformException(code: 'failed')
            : null,
        (call) =>
            call.method == 'is24Hour' ? throw MissingPluginException() : null,
      ]) {
        texts.log.clear();
        answer(reply);
        await scheduler.replaceAll(plan);
        expect(texts.log.last, endsWith('24h'));
        expect(calls.last.method, 'replaceAll');
      }
    });
  });

  group('네이티브가 답하지 않으면 10초 뒤 걸지 못한 것으로 친다', () {
    for (final hung in ['is24Hour', 'replaceAll']) {
      test(hung, () {
        fakeAsync((async) {
          answer(
            (call) => call.method == hung ? Completer<Object?>().future : null,
          );
          Object? error;
          unawaited(
            scheduler
                .replaceAll(const ReminderPlan(future: [], due: []))
                .then((_) {}, onError: (Object e) => error = e),
          );
          async.elapse(const Duration(milliseconds: 9900));
          expect(error, isNull);
          async.elapse(const Duration(milliseconds: 200));
          expect(error, isA<TimeoutException>());
          // 늦게 답해도 옛 계획을 뒤늦게 걸지 않는다.
          expect(calls.last.method, hung);
        });
      });
    }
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
      answer(
        (call) => call.method == 'is24Hour'
            ? false
            : throw PlatformException(code: code),
      );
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
