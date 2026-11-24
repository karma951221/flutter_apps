import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/recurrence.dart';
import '../../../domain/schedule/usecase/series_edit.dart';
import '../../diary/format/diary_format.dart';
import '../cubit/event_editor_state.dart';
import '../format/schedule_format.dart';
import 'recurrence_sheet.dart';

/// 일정 작성 화면의 반복 한 줄과 그 안내. 저장할 규칙을 보인다.
class RecurrenceField extends StatelessWidget {
  const RecurrenceField({
    required this.state,
    required this.now,
    required this.onChanged,
    super.key,
  });

  final EventEditorState state;
  final DateTime now;

  /// null 은 안 함.
  final ValueChanged<Recurrence?> onChanged;

  Future<void> _pick(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final choice = await RecurrenceSheet.show(
      context,
      start: state.draft.start,
      current: state.rule,
      opened: state.movedRule,
      weekStart: state.weekStart,
      now: now,
    );
    if (choice != null) onChanged(choice.rule);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rule = state.rule;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppListTile(
          key: const Key('event-repeat'),
          leading: const Icon(Icons.repeat),
          title: Text(l10n.walkScheduleRepeats),
          subtitle: Text(
            state.ruleUnreadable
                ? l10n.walkScheduleRepeatUnreadable
                : rule == null
                ? l10n.walkScheduleRepeatNone
                : ScheduleFormat.recurrence(
                    l10n,
                    rule,
                    start: state.ruleStart,
                    weekStart: state.weekStart,
                  ),
          ),
          trailing: state.ruleLocked ? null : const Icon(Icons.chevron_right),
          enabled: !state.ruleLocked,
          onTap: state.ruleLocked ? null : () => unawaited(_pick(context)),
        ),
        if (state.untilBeforeStart)
          Semantics(
            liveRegion: true,
            child: AppBanner(
              tone: AppBannerTone.error,
              message: l10n.walkScheduleRepeatUntilBeforeStart,
            ),
          )
        else
          for (final note in _notes(l10n))
            Semantics(liveRegion: true, child: AppFootnote(note)),
      ],
    );
  }

  List<String> _notes(AppLocalizations l10n) {
    final scopes = state.scopes(untitled: l10n.walkScheduleUntitled);
    return [
      if (state.overridden) l10n.walkScheduleRepeatOverridden,
      if (!state.ruleChanged && state.rule != state.openedRule)
        l10n.walkScheduleRepeatShifted,
      if (state.movedStart case final start?)
        (state.laterRuleChange
            ? l10n.walkScheduleRepeatMovedFollowing
            : l10n.walkScheduleRepeatMovedStart)(
          DiaryFormat.dateWithWeekday(l10n, start, now),
        ),
      // 읽을 수 없는 규칙은 위의 띠가 말한다.
      if (!state.ruleUnreadable &&
          scopes.length == 1 &&
          scopes.single == EditScope.all)
        l10n.walkScheduleRepeatAllOnly,
    ];
  }
}
