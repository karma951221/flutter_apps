import 'package:flutter/material.dart';

import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_status_colors.dart';
import 'app_snack_bar_area.dart';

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
///
/// ## 자리
///
/// 스낵바는 언제나 화면 내용의 **맨 아래**(하단 탭 · 키보드 바로 위)에 앉고, 그 `Scaffold` 의
/// FAB 은 스낵바 위로 **비킨다**. Flutter 의 floating 스낵바는 FAB 이 있으면 FAB 위 허공에 떠
/// 화면마다 높이가 달랐다(walk 실기기 QA, 2026-12). 그래서 `SnackBarBehavior.fixed` 로 띄우고
/// (fixed 는 Scaffold 가 FAB 을 스낵바 높이만큼 올린다) 겉모양은 여백 · 둥근 모서리의
/// 카드([AppSnackBarCard])로 그린다 — 바깥 스낵바 판은 투명하다.
///
/// 입력 줄처럼 화면 맨 아래 붙은 바가 있으면 그 위 영역을 [AppSnackBarArea] 로 감싼다 — 같은
/// 라우트에서 띄운 스낵바가 바를 가리지 않고 그 위에 앉는다.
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
    final hasAction = actionLabel != null && onAction != null;
    final messenger = AppSnackBarArea.messengerFor(context);
    // 앞 스낵바는 어느 메신저(영역 · 가장 가까운 것)에 떠 있든 걷는다 — 한 번에 하나만.
    AppSnackBarArea.hideCurrentInAreas();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    messenger.hideCurrentSnackBar();
    return messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.fixed,
        // 겉 판은 투명 — 보이는 것은 안쪽 카드다.
        backgroundColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(),
        padding: EdgeInsets.zero,
        // 동작 버튼은 카드 안에 있다 — 스낵바의 `action` 이 비어도 Flutter 기본값처럼 남긴다.
        persist: persist ?? hasAction,
        // 안내가 유효한 시간이 정해져 있으면(예: '한 번 더 누르면 종료') 그만큼만 보인다.
        duration: duration ?? const Duration(milliseconds: 4000),
        dismissDirection: DismissDirection.horizontal,
        content: AppSnackBarCard(
          // 스낵바 Hero 태그가 내용(content)의 이름으로 정해진다 — 영역과 앱 메신저의 것이 한 화면에서
          // 겹쳐도 태그가 같지 않게 띄울 때마다 새 키.
          key: UniqueKey(),
          type: type,
          message: message,
          detail: detail,
          actionLabel: hasAction ? actionLabel : null,
          onAction: hasAction ? onAction : null,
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
}

/// [AppSnackBar] 가 그리는 카드 — 유형 아이콘 · 메시지(· 보조 줄) · 동작 버튼 · X.
///
/// 바깥 여백은 테마의 `snackBarTheme.insetPadding`, 모서리는 `snackBarTheme.shape` 를 따른다
/// (앱마다 floating 스낵바와 같은 모양). 화면에서 직접 쓰지 않는다 — [AppSnackBar.show] 를 쓴다.
class AppSnackBarCard extends StatelessWidget {
  const AppSnackBarCard({
    required this.type,
    required this.message,
    this.detail,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final AppSnackBarType type;
  final String message;
  final String? detail;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// 테마에 `insetPadding` 이 없을 때의 바깥 여백.
  static const defaultMargin = EdgeInsets.fromLTRB(
    AppSpacing.md,
    AppSpacing.xs,
    AppSpacing.md,
    AppSpacing.sm,
  );

  /// 이 카드의 바탕 · 글자색.
  AppStatusColorPair colorsOf(BuildContext context) =>
      AppStatusColors.of(context).forStatus(type);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final snackTheme = theme.snackBarTheme;
    final colors = colorsOf(context);
    final textStyle = theme.textTheme.bodyMedium?.copyWith(
      color: colors.foreground,
    );
    final label = actionLabel;
    final action = onAction;
    return Padding(
      padding: snackTheme.insetPadding ?? defaultMargin,
      child: Material(
        color: colors.background,
        elevation: snackTheme.elevation ?? 6,
        shape:
            snackTheme.shape ??
            const RoundedRectangleBorder(borderRadius: AppRadius.smAll),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
          child: Row(
            children: [
              Icon(_icon(type), color: colors.foreground),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.md - AppSpacing.xs / 2,
                  ),
                  child: detail == null
                      ? Text(message, style: textStyle)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(message, style: textStyle),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              detail!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.foreground,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              if (label != null && action != null)
                // 앱 테마의 TextButton(폭 꽉 채움 등)을 물려받지 않게 스낵바와 같은 모양으로 덮는다.
                TextButtonTheme(
                  data: TextButtonThemeData(
                    style: TextButton.styleFrom(
                      foregroundColor: colors.foreground,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                    ),
                  ),
                  child: SnackBarAction(
                    label: label,
                    textColor: colors.foreground,
                    onPressed: action,
                  ),
                ),
              IconButton(
                key: StandardComponentType.closeButton.key,
                icon: const Icon(Icons.close),
                color: colors.foreground,
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => ScaffoldMessenger.of(
                  context,
                ).hideCurrentSnackBar(reason: SnackBarClosedReason.dismiss),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _icon(AppSnackBarType type) => switch (type) {
    AppSnackBarType.info => Icons.info_outline,
    AppSnackBarType.success => Icons.check_circle_outline,
    AppSnackBarType.warning => Icons.warning_amber_rounded,
    AppSnackBarType.error => Icons.error_outline,
  };
}
