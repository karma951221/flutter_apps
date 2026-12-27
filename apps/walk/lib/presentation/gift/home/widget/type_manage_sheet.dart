import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/ledger/entity/event_type.dart';
import '../../../../domain/gift/ledger/entity/ledger.dart';
import '../../common/event_label.dart';
import '../../common/loadable.dart';
import '../../entry/widget/event_type_sheet.dart';
import '../cubit/ledger_cubit.dart';
import 'type_icon.dart';

/// 유형을 더하고 · 이름을 바꾸고 · 지우는 시트. 바꾸면 바로 저장된다.
Future<void> showTypeManageSheet(BuildContext context) => showAppSheet<void>(
  context: context,
  useRootNavigator: true,
  builder: (_) => BlocProvider(
    create: (_) => LedgerCubit(getIt()),
    child: const _TypeManageSheet(),
  ),
);

class _TypeManageSheet extends StatefulWidget {
  const _TypeManageSheet();

  @override
  State<_TypeManageSheet> createState() => _TypeManageSheetState();
}

class _TypeManageSheetState extends State<_TypeManageSheet> {
  /// 지우지 못한 까닭. 스낵바는 시트에 가려 시트 안에 보인다.
  Failure? _failure;

  LedgerCubit get _cubit => context.read<LedgerCubit>();

  Future<void> _add() async {
    setState(() => _failure = null);
    final names = shownBuiltinTypeNames(AppLocalizations.of(context));
    await showEventTypeSheet(
      context,
      onSubmit: (name) => _cubit.addType(name, shownNames: names),
    );
  }

  Future<void> _rename(EventType type) async {
    setState(() => _failure = null);
    final names = shownBuiltinTypeNames(AppLocalizations.of(context));
    await showEventTypeSheet(
      context,
      name: type.name,
      onSubmit: (name) => _cubit.renameType(type.id, name, shownNames: names),
    );
  }

  Future<void> _delete(EventType type) async {
    setState(() => _failure = null);
    final l10n = AppLocalizations.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.walkGiveTypeDeleteTitle(type.label(l10n)),
      content: l10n.walkGiveTypeDeleteBody,
      confirmLabel: l10n.walkGiftDelete,
    );
    if (!confirmed || !mounted) return;
    final result = await _cubit.deleteType(type.id);
    if (!mounted) return;
    if (result case Err(:final failure)) setState(() => _failure = failure);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<LedgerCubit, Loadable<Ledger>>(
      builder: (context, state) => AppSheetScaffold(
        title: l10n.walkGiveTypeManage,
        description: l10n.failureRecordTypeInUse,
        primaryAction: AppButton.primary(
          label: l10n.walkGiftNewType,
          onPressed: () => unawaited(_add()),
        ),
        children: [
          if (_failure case final failure?)
            AppBanner(
              tone: AppBannerTone.error,
              message: failure.localizedMessage(context),
            ),
          ...switch (state) {
            Loading() => const [
              SizedBox(height: 72, child: AppLoading(delayed: true)),
            ],
            LoadFailed(:final failure) => [
              AppBanner(
                tone: AppBannerTone.error,
                message: failure.localizedMessage(context),
                actionLabel: l10n.commonRetry,
                onAction: _cubit.retry,
              ),
            ],
            Loaded(value: final ledger) => [
              for (final type in ledger.types) _row(l10n, ledger, type),
            ],
          },
        ],
      ),
    );
  }

  Widget _row(AppLocalizations l10n, Ledger ledger, EventType type) {
    final events = ledger.events.where((e) => e.typeId == type.id).length;
    final isLast = ledger.types.length == 1;
    return AppListTile(
      key: ValueKey(type.id),
      leading: Icon(eventTypeIcon(type)),
      title: Text(
        type.label(l10n),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: events > 0
          ? Text(l10n.walkGiveTypeInUse(events))
          : isLast
          ? Text(l10n.failureRecordTypeLast)
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!type.isBuiltin)
            IconButton(
              tooltip: l10n.walkGiveTypeRename,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => unawaited(_rename(type)),
            ),
          IconButton(
            tooltip: l10n.walkGiftDelete,
            icon: const Icon(Icons.delete_outline),
            onPressed: events > 0 || isLast
                ? null
                : () => unawaited(_delete(type)),
          ),
        ],
      ),
    );
  }
}
