import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import '../../../domain/schedule/usecase/schedule_use_case.dart';
import '../../schedule/cubit/event_editor_state.dart';
import '../../schedule/format/schedule_format.dart';
import '../../schedule/page/event_editor_page.dart';
import '../cubit/chat_state.dart';

/// 답이 채운 일정 작성 내용 하나: "일정 작성 열기 — 제목 · 날짜 시각". 누르면 작성 화면을 연다.
/// 저장했으면 "저장함 — …" 으로 누를 수 없다(다시 열어 두 번 저장하지 않게).
class EventFormChip extends StatelessWidget {
  const EventFormChip({required this.form, required this.onOpen, super.key});

  final ChatEventForm form;

  /// null 이면 누를 수 없는 칩 — 모양은 그대로다.
  final VoidCallback? onOpen;

  /// 칩 라벨. [now] 는 "오늘 · 내일" 을 가리는 기준.
  static String label(BuildContext context, ChatEventForm form, DateTime now) {
    final l10n = AppLocalizations.of(context);
    final content = form.content;
    final when = ScheduleFormat.whenLine(
      context,
      Occurrence(
        eventId: form.callId,
        occurrenceDay: dayOf(content.start),
        content: content,
        repeats: false,
        overridden: false,
      ),
      now,
    );
    return form.saved
        ? l10n.walkChatEventFormSaved(content.title, when)
        : l10n.walkChatEventFormOpen(content.title, when);
  }

  @override
  Widget build(BuildContext context) {
    final text = Text(label(context, form, getIt<Clock>().now()));
    final open = onOpen;
    if (form.saved || open == null) {
      return Chip(
        avatar: Icon(
          form.saved ? Icons.event_available_outlined : Icons.event_outlined,
        ),
        label: text,
      );
    }
    return ActionChip(
      avatar: const Icon(Icons.edit_calendar_outlined),
      label: text,
      onPressed: open,
    );
  }
}

/// 지금 일정 작성 화면을 띄운 Navigator. 칩과 [EventFormHost] 가 함께 본다.
final _editorOpen = Expando<bool>('chatEventEditorOpen');

/// [form] 으로 일정 작성 화면을 연다. 저장하면 [onSaved] 에 callId 를 넘기고 성공 스낵바를 띄운다 —
/// 숨긴 분류에 저장했으면 작성 화면이 띄운 안내를 덮지 않는다. 닫으면 아무것도 하지 않는다.
///
/// 이미 이 Navigator 에 작성 화면이 열려 있으면 아무것도 하지 않는다 — 답하는 중 칩으로 연 화면
/// 위에 답이 끝나 또 열리거나, 칩을 거듭 눌러 겹쳐 열려 두 번 저장하지 않게.
Future<void> openChatEventForm(
  BuildContext context,
  ChatEventForm form, {
  required ValueChanged<String> onSaved,
}) async {
  final navigator = Navigator.of(context);
  if (_editorOpen[navigator] ?? false) return;
  _editorOpen[navigator] = true;
  final SavedEvent? saved;
  try {
    saved = await EventEditorPage.open(context, initial: form.content);
  } finally {
    _editorOpen[navigator] = null;
  }
  if (saved == null || !context.mounted) return;
  onSaved(form.callId);
  if (await _savedHidden(saved.eventId) || !context.mounted) return;
  AppSnackBar.success(
    context,
    message: AppLocalizations.of(context).walkChatEventSaved,
  );
}

/// 저장한 일정이 숨긴 분류에 있나. 읽지 못하면 아니라고 본다.
Future<bool> _savedHidden(String eventId) async {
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
