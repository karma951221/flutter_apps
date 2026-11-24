import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import '../../domain/schedule/entity/wall_clock.dart';
import '../../domain/schedule/reminder/event_reminder_scheduler.dart';
import '../../domain/schedule/reminder/event_reminder_texts.dart';
import '../../domain/schedule/usecase/reminder_plan.dart';

/// 네이티브 일정 알림(`walk/event_reminders`)으로 건다. 문구는 예약할 때 만든다([EventReminderTexts]).
///
/// 채널 약속:
/// - `replaceAll` ← `{future, due}`, 항목은 [_entry]. 오류 `bad_args` · `not_armed` · `failed` 는
///   모두 "걸지 못했다"로 올린다([PlatformException]). [timeout] 안에 답이 없는 것도 그렇다([TimeoutException])
/// - `is24Hour` → 기기의 24시간제 설정
/// - `takeOpen` → `{eventId, day: yyyy-MM-dd}` 또는 null
///
/// 채널이 없으면(테스트 · 네이티브 미연결) 알림 없이 지낸다.
@LazySingleton(as: EventReminderScheduler)
class ChannelEventReminderScheduler implements EventReminderScheduler {
  ChannelEventReminderScheduler(this._clock, this._texts);

  static const channelName = 'walk/event_reminders';
  static const _channel = MethodChannel(channelName);

  /// 네이티브 호출 하나를 기다리는 한도 — 답이 없는 호출이 뒤에 줄 선 맞추기를 막지 않게.
  static const timeout = Duration(seconds: 10);

  final Clock _clock;
  final EventReminderTexts _texts;

  @override
  Future<void> replaceAll(ReminderPlan plan) async {
    await _texts.prepare();
    final is24Hour = await _is24Hour();
    final now = _clock.now();
    List<Map<String, Object>> entries(List<PlannedReminder> reminders) => [
      for (final r in reminders) _entry(r, now, is24Hour: is24Hour),
    ];
    try {
      await _channel
          .invokeMethod<void>('replaceAll', {
            'future': entries(plan.future),
            'due': entries(plan.due),
          })
          .timeout(timeout);
    } on MissingPluginException {
      // 네이티브가 없으면 알림 없이 지낸다.
    }
  }

  /// 기기가 24시간제인지. 엔진이 아는 값은 화면(FlutterView)이 붙을 때만 와서 헤드리스에서는 늘 false 고
  /// 앱이 뜬 채 설정을 바꿔도 옛 값이다 — 네이티브에 묻고, 물을 수 없을 때만 그 값을 쓴다.
  Future<bool> _is24Hour() async {
    bool? answer;
    try {
      answer = await _channel.invokeMethod<bool>('is24Hour').timeout(timeout);
    } on MissingPluginException {
      answer = null;
    } on PlatformException {
      answer = null;
    }
    return answer ??
        ServicesBinding.instance.platformDispatcher.alwaysUse24HourFormat;
  }

  /// `replaceAll` 의 항목. 시각은 epoch millis 와 벽시계 글(종일도 `T00:00` 까지)을 함께 보낸다.
  Map<String, Object> _entry(
    PlannedReminder r,
    DateTime now, {
    required bool is24Hour,
  }) => {
    'key': r.key,
    'at': r.at.millisecondsSinceEpoch,
    'start': r.start.millisecondsSinceEpoch,
    'end': r.end.millisecondsSinceEpoch,
    'atWall': formatWallClock(r.at),
    'startWall': formatWallClock(r.start),
    'title': _texts.title(r),
    'body': _texts.body(r, now, is24Hour: is24Hour),
  };

  @override
  Future<({String eventId, DateTime day})?> takeOpen() async {
    final Object? open;
    try {
      open = await _channel.invokeMethod<Object?>('takeOpen');
    } on MissingPluginException {
      return null;
    }
    if (open case {'eventId': final String eventId, 'day': final String day}) {
      try {
        return (eventId: eventId, day: parseWallClock(day));
      } on FormatException {
        return null;
      }
    }
    return null;
  }
}
