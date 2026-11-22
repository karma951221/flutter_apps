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
