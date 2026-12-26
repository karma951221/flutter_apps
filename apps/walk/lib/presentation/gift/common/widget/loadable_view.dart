import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../loadable.dart';

/// 읽는 중 · 실패(다시 시도) · 읽음을 나눠 그린다.
class LoadableView<T> extends StatelessWidget {
  const LoadableView({
    required this.value,
    required this.onRetry,
    required this.builder,
    super.key,
  });

  final Loadable<T> value;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, T value) builder;

  @override
  Widget build(BuildContext context) => switch (value) {
    Loading() => const AppLoading(delayed: true),
    LoadFailed(:final failure) => Center(
      child: AppPlaceholder(
        icon: Icons.error_outline,
        message: failure.localizedMessage(context),
        actionLabel: AppLocalizations.of(context).commonRetry,
        onAction: onRetry,
      ),
    ),
    Loaded(:final value) => builder(context, value),
  };
}
