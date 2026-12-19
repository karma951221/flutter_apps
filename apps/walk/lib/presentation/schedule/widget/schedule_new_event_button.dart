import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/repository/schedule_preferences.dart';
import '../../../domain/schedule/usecase/new_event_start.dart';
import '../../ai_mode/ai_first.dart';
import '../../ai_mode/cubit/ai_mode_state.dart';
import '../cubit/schedule_cubit.dart';
import '../page/event_editor_page.dart';

/// 새 일정 ＋ — 키가 있으면 AI 모드를 먼저 열고([openAiFirst]), [직접 쓰기] · 키 없음이면 고른 날로 작성 화면을 연다.
///
/// 일기 ＋ 처럼 탭이 아니라 셸 `Scaffold` 에 둔다 — 스낵바(지우기 되돌리기)가 뜨는 곳이라야 위로 비킨다.
class ScheduleNewEventButton extends StatelessWidget {
  const ScheduleNewEventButton({super.key});

  /// 목록 끝의 아래 여백 — 마지막 행이 ＋ 에 가리지 않게.
  static const clearance = AppSpacing.xl * 2.5;

  @override
  Widget build(BuildContext context) {
    // 할 일 보기는 아래 입력창으로 넣는다 — ＋ 가 입력창을 가리지 않게 그리지 않는다.
    final todo = context.select<ScheduleCubit, bool>(
      (c) => c.state.view == ScheduleView.todo,
    );
    if (todo) return const SizedBox.shrink();
    return FloatingActionButton(
      // 셸의 IndexedStack 에 도구 › 알람의 ＋ 도 있다 — 기본 Hero 태그가 겹치지 않게 끈다.
      heroTag: null,
      tooltip: AppLocalizations.of(context).walkScheduleNewEvent,
      onPressed: () => unawaited(
        openAiFirst(context, AiModeEntry.event, () => _open(context)),
      ),
      child: const Icon(Icons.add),
    );
  }

  static Future<void> _open(BuildContext context) => EventEditorPage.open(
    context,
    initial: newEventContent(
      newEventStart(
        context.read<ScheduleCubit>().state.selectedDay,
        getIt<Clock>().now(),
      ),
      reminder: getIt<SchedulePreferences>().defaultTimedReminder,
    ),
  );
}
