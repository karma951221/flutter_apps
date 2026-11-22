import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:l10n/l10n.dart';

/// 실패 문구는 `Failure.code` → l10n `failure_localizations` 로만 만든다(design.md §3).
/// 화면은 오류 문자열을 직접 쓰지 않고 이 두 함수를 쓴다.
String failureMessage(BuildContext context, Failure failure) =>
    failure.localizedMessage(context);

/// 실패를 오류 스낵바로 알린다.
void showFailureSnackBar(BuildContext context, Failure failure) =>
    AppSnackBar.error(context, message: failureMessage(context, failure));

/// 동작 결과를 알린다 — 실패면 오류 스낵바, 성공이고 [success] 가 있으면 완료 스낵바.
/// 성공했는지를 돌려준다(성공한 뒤 화면을 닫는 곳이 이어서 쓴다).
bool showActionResult(
  BuildContext context,
  Failure? failure, {
  String? success,
}) {
  if (failure != null) {
    showFailureSnackBar(context, failure);
    return false;
  }
  if (success != null) AppSnackBar.success(context, message: success);
  return true;
}
