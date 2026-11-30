import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/app_status_colors.dart';

/// 스낵바 유형 — [AppStatus] 와 같다(info · success · warning · error).
typedef AppSnackBarType = AppStatus;

/// 공통 Snackbar 표시 도우미.
///
/// 유형마다 아이콘과 색([AppStatusColors])이 다르다. 오른쪽 끝의 X 로 닫거나
/// 좌우로 밀어서 닫는다. 유형을 안 주면 info 다.
///
/// - 실패 · 오류 안내 → [error]
/// - 완료 · 저장 → [success]
/// - 되돌릴 수 없거나 조심해야 할 것 → [warning]
/// - 그 밖 → [info]
class AppSnackBar {
  const AppSnackBar._();

  /// 동작 버튼이 있으면 저절로 닫히지 않는다(Flutter 기본값). 되돌리기처럼 잠깐만 두려면
  /// [persist] 를 false 로 준다. 닫힌 때를 알려면 돌려준 것의 `closed` 를 본다.
  ///
  /// [detail] 은 [message] 아래 작은 글씨의 보조 줄(오류 진단 등).
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> show(
    BuildContext context, {
    required String message,
    String? detail,
    AppSnackBarType type = AppSnackBarType.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
    bool? persist,
  }) {
    final colors = AppStatusColors.of(context).forStatus(type);

    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    return messenger.showSnackBar(
      SnackBar(
        persist: persist,
        // 안내가 유효한 시간이 정해져 있으면(예: '한 번 더 누르면 종료') 그만큼만 보인다.
        duration: duration ?? const Duration(milliseconds: 4000),
        backgroundColor: colors.background,
        dismissDirection: DismissDirection.horizontal,
        showCloseIcon: true,
        closeIconColor: colors.foreground,
        content: Row(
          children: [
            Icon(_icon(type), color: colors.foreground),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: detail == null
                  ? Text(message, style: TextStyle(color: colors.foreground))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          message,
                          style: TextStyle(color: colors.foreground),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          detail,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.foreground),
                        ),
                      ],
                    ),
            ),
          ],
        ),
        action: actionLabel == null || onAction == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                textColor: colors.foreground,
                onPressed: onAction,
              ),
      ),
    );
  }

  static void info(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
  }) => show(
    context,
    message: message,
    actionLabel: actionLabel,
    onAction: onAction,
    duration: duration,
  );

  static void success(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) => show(
    context,
    message: message,
    type: AppSnackBarType.success,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  static void warning(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) => show(
    context,
    message: message,
    type: AppSnackBarType.warning,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  static void error(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) => show(
    context,
    message: message,
    type: AppSnackBarType.error,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  static IconData _icon(AppSnackBarType type) => switch (type) {
    AppSnackBarType.info => Icons.info_outline,
    AppSnackBarType.success => Icons.check_circle_outline,
    AppSnackBarType.warning => Icons.warning_amber_rounded,
    AppSnackBarType.error => Icons.error_outline,
  };
}
