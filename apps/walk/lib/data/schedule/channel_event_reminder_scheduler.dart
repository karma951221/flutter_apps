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
///   모두 "걸지 못했다"로 올린다([PlatformException])
/// - `takeOpen` → `{eventId, day: yyyy-MM-dd}` 또는 null
///
/// 채널이 없으면(테스트 · 네이티브 미연결) 알림 없이 지낸다.
@LazySingleton(as: EventReminderScheduler)
class ChannelEventReminderScheduler implements EventReminderScheduler {
  ChannelEventReminderScheduler(this._clock, this._texts);

  static const channelName = 'walk/event_reminders';
  static const _channel = MethodChannel(channelName);

  final Clock _clock;
  final EventReminderTexts _texts;

  @override
  Future<void> replaceAll(ReminderPlan plan) async {
    await _texts.prepare();
    final now = _clock.now();
    List<Map<String, Object>> entries(List<PlannedReminder> reminders) => [
      for (final r in reminders) _entry(r, now),
    ];
    try {
      await _channel.invokeMethod<void>('replaceAll', {
        'future': entries(plan.future),
        'due': entries(plan.due),
      });
    } on MissingPluginException {
      // 네이티브가 없으면 알림 없이 지낸다.
    }
  }

  /// `replaceAll` 의 항목. 시각은 epoch millis 와 벽시계 글(종일도 `T00:00` 까지)을 함께 보낸다.
  Map<String, Object> _entry(PlannedReminder r, DateTime now) => {
    'key': r.key,
    'at': r.at.millisecondsSinceEpoch,
    'start': r.start.millisecondsSinceEpoch,
    'end': r.end.millisecondsSinceEpoch,
    'atWall': formatWallClock(r.at),
    'startWall': formatWallClock(r.start),
    'title': _texts.title(r),
    'body': _texts.body(r, now),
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
