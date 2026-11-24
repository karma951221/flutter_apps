import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/core/background/background_task.dart';

void main() {
  late List<String> calls;

  setUp(() => calls = []);

  Future<void> Function() record(String name, {bool fail = false}) => () async {
    calls.add(name);
    if (fail) throw StateError('$name 실패');
  };

  Future<void> Function(bool ok) recordDone({bool fail = false}) => (ok) async {
    calls.add('done($ok)');
    if (fail) throw StateError('done 실패');
  };

  group('runBackgroundTask', () {
    test('init → task → done(true) 순서로 부른다', () async {
      await runBackgroundTask(
        init: record('init'),
        task: record('task'),
        done: recordDone(),
      );

      expect(calls, ['init', 'task', 'done(true)']);
    });

    test('init 이 실패하면 task 를 건너뛰고 done(false) 를 부른다', () async {
      await runBackgroundTask(
        init: record('init', fail: true),
        task: record('task'),
        done: recordDone(),
      );

      expect(calls, ['init', 'done(false)']);
    });

    test('task 가 실패하면 done(false) 를 부르고 예외를 올리지 않는다', () async {
      await runBackgroundTask(
        init: record('init'),
        task: record('task', fail: true),
        done: recordDone(),
      );

      expect(calls, ['init', 'task', 'done(false)']);
    });

    test('done 이 실패해도 예외를 올리지 않고 다시 부르지 않는다', () async {
      await runBackgroundTask(
        init: record('init'),
        task: record('task'),
        done: recordDone(fail: true),
      );

      expect(calls, ['init', 'task', 'done(true)']);
    });
  });

  group('resyncTask (하루 sync · 시간대)', () {
    test('공휴일 캐시를 갱신한 뒤 sync 한다', () async {
      await resyncTask(
        refreshHolidays: record('holidays'),
        sync: record('sync'),
      )();

      expect(calls, ['holidays', 'sync']);
    });

    test('공휴일 갱신이 실패해도 sync 한다', () async {
      await resyncTask(
        refreshHolidays: record('holidays', fail: true),
        sync: record('sync'),
      )();

      expect(calls, ['holidays', 'sync']);
    });

    test('sync 가 실패하면 실패로 끝난다(done(false))', () async {
      await runBackgroundTask(
        init: record('init'),
        task: resyncTask(
          refreshHolidays: record('holidays'),
          sync: record('sync', fail: true),
        ),
        done: recordDone(),
      );

      expect(calls, ['init', 'holidays', 'sync', 'done(false)']);
    });
  });

  group('resyncTask 의 일정 알림', () {
    Future<void> run({
      bool alarmFails = false,
      Future<void> Function()? init,
      Future<void> Function()? alarms,
      Future<void> Function()? schedule,
      Duration Function()? elapsed,
    }) => runBackgroundTask(
      init: init ?? record('init'),
      task: resyncTask(
        refreshHolidays: record('holidays'),
        sync: alarms ?? record('alarms', fail: alarmFails),
        syncSchedule: schedule ?? record('schedule'),
        elapsed: elapsed ?? () => Duration.zero,
      ),
      done: recordDone(),
    );

    Future<void> Function() slow(String name, Duration by) => () async {
      await Future<void>.delayed(by);
      calls.add(name);
    };

    /// 가짜 시계로 [run] 을 돌리고 `done` 이 온 때(진입점부터).
    Duration doneAt(
      Future<void> Function(Duration Function() elapsed) run,
    ) => fakeAsync((async) {
      unawaited(run(() => async.elapsed));
      while (!calls.any((c) => c.startsWith('done'))) {
        async.elapse(const Duration(milliseconds: 100));
        if (async.elapsed > const Duration(minutes: 1)) fail('done 이 없다');
      }
      return async.elapsed;
    });

    test('timeZoneChanged resyncs schedule after alarms', () async {
      await run();
      expect(calls, ['init', 'holidays', 'alarms', 'schedule', 'done(true)']);
    });

    test('일정이 실패해도 알람 결과는 그대로다(done(true))', () async {
      await run(schedule: record('schedule', fail: true));
      expect(calls, ['init', 'holidays', 'alarms', 'schedule', 'done(true)']);
    });

    test('알람이 실패해도 일정은 맞춘다 — 결과는 알람의 실패', () async {
      await run(alarmFails: true);
      expect(calls, ['init', 'holidays', 'alarms', 'schedule', 'done(false)']);
    });

    test('지난 시간을 주지 않아도 알람 결과를 가리지 않는다 — 이 일이 시작된 때부터 잰다', () async {
      for (final alarmFails in [false, true]) {
        calls = [];
        await runBackgroundTask(
          init: record('init'),
          task: resyncTask(
            refreshHolidays: record('holidays'),
            sync: record('alarms', fail: alarmFails),
            syncSchedule: record('schedule'),
          ),
          done: recordDone(),
        );
        expect(calls, [
          'init',
          'holidays',
          'alarms',
          'schedule',
          'done(${!alarmFails})',
        ]);
      }
    });

    test('알람이 빨리 끝나면 일정을 맞춘다', () {
      final at = doneAt(
        (elapsed) => run(
          alarms: slow('alarms', const Duration(seconds: 1)),
          schedule: slow('schedule', const Duration(milliseconds: 500)),
          elapsed: elapsed,
        ),
      );
      expect(calls, ['init', 'holidays', 'alarms', 'schedule', 'done(true)']);
      expect(at, lessThan(const Duration(seconds: 2)));
    });

    test('준비와 알람에 시간을 다 썼으면 일정은 건너뛰고 바로 done', () {
      final at = doneAt(
        (elapsed) => run(
          init: slow('init', const Duration(seconds: 3)),
          alarms: slow('alarms', const Duration(milliseconds: 2500)),
          elapsed: elapsed,
        ),
      );
      expect(calls, ['init', 'holidays', 'alarms', 'done(true)']);
      expect(at, lessThanOrEqualTo(const Duration(milliseconds: 5600)));
    });

    test('알람이 실패하고 시간도 없으면 건너뛰고 알람의 실패로 끝난다', () {
      doneAt(
        (elapsed) => run(
          alarms: () async {
            await Future<void>.delayed(const Duration(seconds: 7));
            throw StateError('scheduler');
          },
          elapsed: elapsed,
        ),
      );
      expect(calls, ['init', 'holidays', 'done(false)']);
    });

    test('일정이 멈춰도 남은 시간까지만 — 네이티브 한도보다 먼저 done', () {
      for (final alarmTime in [
        Duration.zero,
        const Duration(seconds: 2),
        const Duration(milliseconds: 4900),
      ]) {
        calls = [];
        final at = doneAt(
          (elapsed) => run(
            alarms: slow('alarms', alarmTime),
            schedule: () => Completer<void>().future,
            elapsed: elapsed,
          ),
        );
        expect(calls.last, 'done(true)');
        expect(at - alarmTime, lessThanOrEqualTo(scheduleSyncLimit));
        expect(at, lessThanOrEqualTo(backgroundRunBudget));
      }
      expect(
        backgroundRunBudget,
        lessThan(nativeRunLimit - const Duration(seconds: 2)),
      );
    });
  });

  group('reminderActionPackageId (헤드리스 진입점 인자)', () {
    test('["skip", "<packageId>"] 에서 packageId 를 읽는다', () {
      expect(reminderActionPackageId(['skip', '1203']), 1203);
    });

    test('모르는 동작 · 빠진 인자 · 숫자 아님은 FormatException', () {
      for (final args in [
        <String>[],
        ['skip'],
        ['dismiss', '1203'],
        ['skip', 'abc'],
      ]) {
        expect(
          () => reminderActionPackageId(args),
          throwsFormatException,
          reason: '$args',
        );
      }
    });
  });

  group('awaitBackgroundIdle', () {
    final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    late List<String> methods;

    void answer(Future<Object?> Function() reply) {
      methods = [];
      messenger.setMockMethodCallHandler(backgroundChannel, (call) {
        methods.add(call.method);
        return reply();
      });
    }

    tearDown(() => messenger.setMockMethodCallHandler(backgroundChannel, null));

    test('시간 한도는 10초', () {
      expect(backgroundIdleTimeout, const Duration(seconds: 10));
    });

    test('walk/background 의 awaitIdle 을 부르고 응답할 때까지 기다린다', () async {
      final idle = Completer<Object?>();
      answer(() => idle.future);

      var done = false;
      final waiting = awaitBackgroundIdle().then((_) => done = true);
      await pumpEventQueue();
      expect(methods, ['awaitIdle']);
      expect(done, isFalse);

      idle.complete(null);
      await waiting;
      expect(done, isTrue);
    });

    test('응답이 없으면 시간 한도 뒤 그냥 끝난다', () async {
      answer(() => Completer<Object?>().future);
      await awaitBackgroundIdle(timeout: const Duration(milliseconds: 20));
      expect(methods, ['awaitIdle']);
    });

    test('채널이 없거나 오류면 바로 끝난다(던지지 않는다)', () async {
      await awaitBackgroundIdle();
      answer(() async => throw PlatformException(code: 'boom'));
      await awaitBackgroundIdle();
      expect(methods, ['awaitIdle']);
    });
  });
}
