import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/reminder/event_reminder_texts.dart';
import '../../../domain/schedule/usecase/reminder_plan.dart';
import 'schedule_format.dart';

/// [ScheduleFormat] 으로 만드는 일정 알림 글. 시각 모양은 `ChannelReminderScheduler` 처럼 기기 언어를 따른다.
@LazySingleton(as: EventReminderTexts)
class L10nEventReminderTexts implements EventReminderTexts {
  const L10nEventReminderTexts();

  /// 헤드리스 엔진에는 날짜 기호를 올려 줄 `MaterialApp` 이 없다.
  @override
  Future<void> prepare() => initializeDateFormatting(_l10n().localeName);

  @override
  String title(PlannedReminder r) => r.content.title.trim().isEmpty
      ? _l10n().walkScheduleUntitled
      : r.content.title;

  @override
  String body(PlannedReminder r, DateTime now) {
    final when = ScheduleFormat.whenLineFor(
      _l10n(),
      Occurrence(
        eventId: r.eventId,
        occurrenceDay: r.occurrenceDay,
        content: r.content,
        repeats: false,
        overridden: false,
      ),
      r.at.isAfter(now) ? r.at : now,
      is24Hour: false,
    );
    final place = r.content.place.trim();
    return place.isEmpty ? when : '$when · $place';
  }

  static AppLocalizations _l10n() => lookupAppLocalizations(
    basicLocaleListResolution(
      WidgetsBinding.instance.platformDispatcher.locales,
      AppLocalizations.supportedLocales,
    ),
  );
}
