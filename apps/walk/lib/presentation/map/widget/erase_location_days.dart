import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/location/usecase/location_eraser.dart';

/// [first] ~ [last] 날(현지, 양 끝 포함)의 위치 기록을 확인받고 지운다. 결과는 스낵바로 알리고, 지도 ⋮ 와
/// 지도 설정이 함께 쓴다. 지웠으면 true — 화면을 다시 읽는 것은 부르는 쪽이 한다.
Future<bool> eraseLocationDays(
  BuildContext context,
  DateTime first,
  DateTime last,
) async {
  final l10n = AppLocalizations.of(context);
  final date = _dateLabel(l10n, first, last);
  final confirmed = await AppConfirmDialog.show(
    context,
    title: l10n.walkMapEraseTitle(date),
    content: l10n.walkMapEraseBody,
    confirmLabel: l10n.commonDelete,
  );
  if (!confirmed) return false;
  final bool erased;
  try {
    erased = await getIt<LocationEraser>().eraseDays(first, last);
  } catch (e, s) {
    debugPrint('erase location days failed: $e\n$s');
    if (context.mounted) {
      AppSnackBar.show(
        context,
        message: l10n.walkMapEraseFailed,
        type: AppSnackBarType.error,
      );
    }
    return false;
  }
  if (!context.mounted) return true;
  AppSnackBar.show(
    context,
    message: erased ? l10n.walkMapErased(date) : l10n.walkMapEraseNone,
    type: erased ? AppSnackBarType.success : AppSnackBarType.info,
  );
  return true;
}

String _dateLabel(AppLocalizations l10n, DateTime first, DateTime last) {
  final format = DateFormat.yMMMd(l10n.localeName);
  final from = format.format(first);
  final until = format.format(last);
  return from == until ? from : l10n.walkMapTimeRange(from, until);
}
