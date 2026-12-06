import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/alarm/ai_fill/alarm_form_tools.dart';
import '../../../domain/alarm/entity/alarm.dart';
import '../../ai_fill/ai_fill_opener.dart';
import '../cubit/alarm_edit_result.dart';
import '../cubit/alarm_list_cubit.dart';
import '../format/alarm_format.dart';
import '../page/alarm_edit_page.dart';
import '../widget/alarm_saved_snack_bar.dart';

/// 알람의 "AI로 채우기" opener — 칩 "알람 만들기 열기 — 출근 · 오전 7:00 · 평일", 누르면 새 알람 화면.
class AlarmFillOpener extends AiFillOpener<AlarmFillDraft> {
  const AlarmFillOpener();

  @override
  String get formName => AlarmFormTools.toolName;

  @override
  IconData get icon => Icons.alarm_add_outlined;

  @override
  IconData get idleIcon => Icons.alarm_outlined;

  @override
  IconData get savedIcon => Icons.alarm_on_outlined;

  @override
  String chipLabel(
    BuildContext context,
    AlarmFillDraft draft,
    DateTime now, {
    required bool saved,
  }) {
    final l10n = AppLocalizations.of(context);
    final summary = [
      if (draft.label.isNotEmpty) draft.label,
      ...switch (draft.afterMinutes) {
        final after? => [AlarmFormat.remaining(l10n, Duration(minutes: after))],
        null => [
          AlarmFormat.time(context, draft.hour ?? 0, draft.minute ?? 0),
          AlarmFormat.repeat(l10n, draft.repeat),
        ],
      },
    ].join(' · ');
    return saved ? l10n.walkChatAlarmFormSaved(summary) : l10n.walkChatAlarmFormOpen(summary);
  }

  /// 새 알람 화면을 초안으로 연다. 저장하면 남은 시간 스낵바를 띄우고, 셸의 알람 목록이 있으면 다시
  /// 읽게 한다(목록은 저장소를 지켜보지 않는다).
  @override
  Future<bool> open(BuildContext context, AlarmFillDraft draft) async {
    final initial = draft.applyTo(Alarm.draft(), getIt<Clock>().now());
    final result = await Navigator.of(
      context,
    ).push<AlarmEditResult>(MaterialPageRoute(builder: (_) => AlarmEditPage(initial: initial)));
    if (result is! AlarmEditSaved || !context.mounted) return result is AlarmEditSaved;
    showAlarmSavedSnackBar(context, result.result);
    final list = _listOf(context);
    if (list != null) await list.load();
    return true;
  }

  static AlarmListCubit? _listOf(BuildContext context) {
    try {
      return context.read<AlarmListCubit>();
    } on ProviderNotFoundException {
      return null;
    }
  }
}
