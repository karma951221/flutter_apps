import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/chat/tool/event_form_tools.dart';
import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import '../../../domain/schedule/usecase/schedule_use_case.dart';
import '../../ai_fill/ai_fill_opener.dart';
import '../cubit/event_editor_state.dart';
import '../format/schedule_format.dart';
import '../page/event_editor_page.dart';

/// 일정의 "AI로 채우기" opener — 칩 "일정 작성 열기 — 제목 · 날짜 시각", 누르면 일정 작성 화면.
class EventFillOpener extends AiFillOpener<EventFillDraft> {
  const EventFillOpener();

  @override
  String get formName => EventFormTools.toolName;

  @override
  IconData get icon => Icons.edit_calendar_outlined;

  @override
  IconData get idleIcon => Icons.event_outlined;

  @override
  IconData get savedIcon => Icons.event_available_outlined;

  @override
  String chipLabel(
    BuildContext context,
    EventFillDraft draft,
    DateTime now, {
    required bool saved,
  }) {
    final l10n = AppLocalizations.of(context);
    final content = draft.content;
    final when = ScheduleFormat.whenLine(
      context,
      Occurrence(
        eventId: 'ai-fill',
        occurrenceDay: dayOf(content.start),
        content: content,
        repeats: false,
        overridden: false,
      ),
      now,
    );
    return saved
        ? l10n.walkChatEventFormSaved(content.title, when)
        : l10n.walkChatEventFormOpen(content.title, when);
  }

  /// 저장하면 성공 스낵바 — 숨긴 분류에 저장했으면 작성 화면이 띄운 안내를 덮지 않는다.
  @override
  Future<bool> open(BuildContext context, EventFillDraft draft) async {
    final SavedEvent? saved = await EventEditorPage.open(
      context,
      initial: draft.content,
    );
    if (saved == null) return false;
    if (!context.mounted || await _savedHidden(saved.eventId)) return true;
    if (context.mounted) {
      AppSnackBar.success(
        context,
        message: AppLocalizations.of(context).walkChatEventSaved,
      );
    }
    return true;
  }

  /// 저장한 일정이 숨긴 분류에 있나. 읽지 못하면 아니라고 본다.
  static Future<bool> _savedHidden(String eventId) async {
    try {
      final schedule = getIt<ScheduleUseCase>();
      final event = await schedule.event(eventId);
      if (event == null) return false;
      final categories = {for (final c in await schedule.categories()) c.id: c};
      return !categories.of(event.content.categoryId).visible;
    } on Object {
      return false;
    }
  }
}
