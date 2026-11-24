import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:l10n/l10n.dart';

import '../../domain/schedule/entity/occurrence.dart';
import '../../domain/schedule/entity/wall_clock.dart';
import '../../domain/schedule/reminder/event_reminder_scheduler.dart';
import '../../domain/schedule/usecase/reminder_plan.dart';
import '../../presentation/schedule/format/schedule_format.dart';

/// 네이티브 일정 알림(`walk/event_reminders`)으로 건다.
///
/// 채널 약속:
/// - `replaceAll` ← `{future, due}`, 항목은 [entryFor]. 오류 `bad_args` · `not_armed` · `failed` 는
///   모두 "걸지 못했다"로 올린다([PlatformException])
/// - `takeOpen` → `{eventId, day: yyyy-MM-dd}` 또는 null
///
/// 문구는 `ChannelReminderScheduler` 처럼 기기 언어로 Dart 가 만든다(시각 모양도 그 언어를 따른다).
/// 채널이 없으면(테스트 · 네이티브 미연결) 알림 없이 지낸다.
@LazySingleton(as: EventReminderScheduler)
class ChannelEventReminderScheduler implements EventReminderScheduler {
  ChannelEventReminderScheduler(this._clock);

  static const channelName = 'walk/event_reminders';
  static const _channel = MethodChannel(channelName);

  final Clock _clock;

  @override
  Future<void> replaceAll(ReminderPlan plan) async {
    final l10n = _l10n();
    // 헤드리스 엔진에는 날짜 기호를 올려 줄 MaterialApp 이 없다.
    await initializeDateFormatting(l10n.localeName);
    final now = _clock.now();
    List<Map<String, Object>> entries(List<PlannedReminder> reminders) => [
      for (final r in reminders) entryFor(r, now, l10n),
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
  static Map<String, Object> entryFor(
    PlannedReminder r,
    DateTime now,
    AppLocalizations l10n,
  ) {
    final content = r.content;
    // '오늘 · 내일'은 알림이 보일 때 기준 — 앞으로 뜰 것은 뜨는 날, 지난 것은 지금.
    final shownAt = r.at.isAfter(now) ? r.at : now;
    final when = ScheduleFormat.whenLineFor(
      l10n,
      Occurrence(
        eventId: r.eventId,
        occurrenceDay: r.occurrenceDay,
        content: content,
        repeats: false,
        overridden: false,
      ),
      shownAt,
      is24Hour: false,
    );
    final place = content.place.trim();
    return {
      'key': r.key,
      'at': r.at.millisecondsSinceEpoch,
      'start': r.start.millisecondsSinceEpoch,
      'end': r.end.millisecondsSinceEpoch,
      'atWall': formatWallClock(r.at),
      'startWall': formatWallClock(r.start),
      'title': content.title.trim().isEmpty
          ? l10n.walkScheduleUntitled
          : content.title,
      'body': place.isEmpty ? when : '$when · $place',
    };
  }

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

  static AppLocalizations _l10n() => lookupAppLocalizations(
    basicLocaleListResolution(
      WidgetsBinding.instance.platformDispatcher.locales,
      AppLocalizations.supportedLocales,
    ),
  );
}
