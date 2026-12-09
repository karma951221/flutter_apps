import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../cubit/alarm_save_result.dart';
import '../format/alarm_format.dart';

/// 알람 저장 · 켜기 뒤 스낵바 — 남은 시간, 또는 쉬는 기간이라 울리지 않는다는 안내.
/// 알람 목록과 물어보기에서 연 새 알람 화면이 같이 쓴다.
void showAlarmSavedSnackBar(BuildContext context, AlarmSaveResult result) {
  final l10n = AppLocalizations.of(context);
  AppSnackBar.show(
    context,
    message: switch (result) {
      AlarmRingsIn(:final untilRing) => l10n.walkAlarmRingsIn(
        AlarmFormat.duration(l10n, untilRing),
      ),
      AlarmPausedOut() => l10n.walkAlarmSavedPausedOut,
    },
    type: result is AlarmPausedOut ? AppSnackBarType.warning : AppSnackBarType.success,
  );
}
