import 'dart:io';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/core/di/injection.dart';
import 'package:walk/data/backup/area/schedule_backup_area.dart';
import 'package:walk/data/schedule/channel_event_reminder_scheduler.dart';
import 'package:walk/domain/schedule/reminder/event_reminder_scheduler.dart';
import 'package:walk/domain/schedule/reminder/event_reminder_texts.dart';
import 'package:walk/domain/schedule/usecase/reminder_plan.dart';
import 'package:walk/domain/schedule/usecase/schedule_use_case.dart';

import '../../support/schedule_fakes.dart';

/// 일정 알림이 실제 DI 그래프에서 풀리는지 — 헤드리스 엔진처럼 `MaterialApp` 도 날짜 기호도 없이.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
  const channel = MethodChannel(ChannelEventReminderScheduler.channelName);
  final binding = TestWidgetsFlutterBinding.instance;
  final messenger = binding.defaultBinaryMessenger;

  setUp(() async {
    final tmp = Directory.systemTemp.createTempSync('schedule_di_test');
    addTearDown(() => tmp.deleteSync(recursive: true));
    SharedPreferences.setMockInitialValues({});
    messenger.setMockMethodCallHandler(pathChannel, (_) async => tmp.path);
    addTearDown(() => messenger.setMockMethodCallHandler(pathChannel, null));
    binding.platformDispatcher.localesTestValue = const [Locale('ko', 'KR')];
    addTearDown(binding.platformDispatcher.clearLocalesTestValue);
    await getIt.reset();
    addTearDown(getIt.reset);
    await configureDependencies();
  });

  test('유스케이스 · 백업 영역 · 알림 글이 순환 없이 풀린다', () {
    expect(getIt<ScheduleUseCase>(), isA<DefaultScheduleUseCase>());
    expect(getIt<ScheduleBackupArea>(), isA<ScheduleBackupArea>());
    expect(getIt<EventReminderTexts>(), isA<EventReminderTexts>());
  });

  test('화면 없이도 기기 언어 글로 건다', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return call.method == 'is24Hour' ? true : null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day + 2, 19);
    await getIt<EventReminderScheduler>().replaceAll(
      planReminders(
        events: [
          scheduleEvent(
            eventContent(title: '', start: start).copyWith(reminders: [10]),
          ),
        ],
        exceptions: const {},
        now: now,
        allDayMinuteOfDay: 540,
      ),
    );
    final args = calls.last.arguments as Map<Object?, Object?>;
    final entry =
        (args['future']! as List<Object?>).single! as Map<Object?, Object?>;
    expect(entry['title'], '(제목 없음)');
    expect(entry['body'], '오늘 19:00–20:00');
  });
}
