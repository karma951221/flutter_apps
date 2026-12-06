import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/chat/chat_vendor.dart';
import '../../../domain/schedule/entity/todo_item.dart';
import '../../../domain/schedule/usecase/todo_use_case.dart';
import '../../chat/widget/chat_vendor_icon.dart';
import '../cubit/todo_cubit.dart';
import '../cubit/todo_state.dart';
import 'todo_confirm_sheet.dart';
import 'todo_edit_sheet.dart';
import 'todo_input_bar.dart';
import 'todo_tile.dart';

/// 일정 › 할 일 보기(스펙 2026-12-06 §4) — 묶음별 목록과 아래 입력창.
///
/// [TodoCubit] 은 여기서 만든다(이 보기에서만 쓴다). [active] 가 켜질 때와 보이는 동안 앱이 돌아올 때
/// 오늘을 다시 보고 읽는다.
class TodoView extends StatelessWidget {
  const TodoView({required this.active, super.key});

  final bool active;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<TodoCubit>(),
    child: _TodoBody(active: active),
  );
}

class _TodoBody extends StatefulWidget {
  const _TodoBody({required this.active});

  final bool active;

  @override
  State<_TodoBody> createState() => _TodoBodyState();
}

class _TodoBodyState extends State<_TodoBody> {
  late final AppLifecycleListener _lifecycle;

  TodoCubit get _cubit => context.read<TodoCubit>();

  /// 묶음 이름. 완료는 개수가 붙어 따로 만든다.
  static String _groupName(AppLocalizations l10n, TodoGroup g) => switch (g) {
    TodoGroup.overdue => l10n.walkTodoGroupOverdue,
    TodoGroup.today => l10n.walkTodoGroupToday,
    TodoGroup.upcoming => l10n.walkTodoGroupUpcoming,
    TodoGroup.someday => l10n.walkTodoGroupSomeday,
    TodoGroup.done => '',
  };

  /// 끌어 순서를 바꾸는 묶음 — 같은 날(또는 날짜 없음)끼리라 순서값이 곧 보이는 순서다.
  static const _reorderable = {TodoGroup.today, TodoGroup.someday};

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (widget.active) unawaited(_cubit.shown());
      },
    );
    unawaited(_cubit.shown());
  }

  @override
  void didUpdateWidget(_TodoBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.active && widget.active) unawaited(_cubit.shown());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<bool> _submit(String text) async {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    var outcome = await _cubit.submit(text, locale: locale);
    if (outcome case TodoSubmitConsent(:final vendor)) {
      if (!mounted) return false;
      final ok = await _askConsent(vendor);
      if (!mounted) return false;
      await (ok ? _cubit.consent(vendor) : _cubit.decline());
      outcome = await _cubit.submit(text, locale: locale);
    }
    if (!mounted) return false;
    switch (outcome) {
      case null || TodoSubmitConsent():
        return false;
      case TodoSubmitAdded():
        return true;
      case TodoSubmitFallback():
        AppSnackBar.info(context, message: l10n.walkTodoAiFailed);
        return true;
      case TodoSubmitSaveFailed():
        AppSnackBar.error(context, message: l10n.walkTodoSaveFailed);
        return false;
      case TodoSubmitDrafts(:final drafts):
        final picked = await showTodoConfirmSheet(context, drafts);
        if (picked == null || !mounted) return false;
        final added = await _cubit.addDrafts(picked);
        if (!mounted) return added != null;
        if (added == null) {
          AppSnackBar.error(context, message: l10n.walkTodoSaveFailed);
          return false;
        }
        return true;
    }
  }

  Future<bool> _askConsent(ChatVendor vendor) {
    final l10n = AppLocalizations.of(context);
    return AppConfirmDialog.show(
      context,
      title: l10n.walkTodoAiConsentTitle,
      content: l10n.walkTodoAiConsentNotice(chatVendorName(l10n, vendor)),
      confirmLabel: l10n.walkTodoAiConsentAccept,
      cancelLabel: l10n.walkTodoAiConsentDecline,
      isDestructive: false,
      scrollable: true,
    );
  }

  Future<void> _open(TodoItem item) async {
    final result = await showTodoEditSheet(context, item);
    if (!mounted) return;
    switch (result) {
      case null:
        return;
      case TodoEditSaved(:final item):
        if (!await _cubit.update(item) && mounted) {
          AppSnackBar.error(
            context,
            message: AppLocalizations.of(context).walkTodoSaveFailed,
          );
        }
      case TodoEditDeleted():
        await _delete(item);
    }
  }

  Future<void> _delete(TodoItem item) async {
    final l10n = AppLocalizations.of(context);
    final removed = await _cubit.delete(item.id);
    if (!mounted) return;
    if (removed == null) {
      AppSnackBar.error(context, message: l10n.walkTodoSaveFailed);
      return;
    }
    AppSnackBar.show(
      context,
      message: l10n.walkTodoDeleted,
      type: AppSnackBarType.success,
      actionLabel: l10n.walkTodoUndo,
      onAction: () => unawaited(_cubit.restore(removed)),
      duration: const Duration(seconds: 5),
      persist: false,
    );
  }

  Future<void> _toggle(TodoItem item, bool done) async {
    if (!await _cubit.setDone(item.id, done) && mounted) {
      AppSnackBar.error(
        context,
        message: AppLocalizations.of(context).walkTodoSaveFailed,
      );
    }
  }

  Future<void> _clearDone(int count) async {
    final l10n = AppLocalizations.of(context);
    final ok = await AppConfirmDialog.show(
      context,
      title: l10n.walkTodoClearDoneTitle(count),
      content: l10n.walkTodoClearDoneBody,
      confirmLabel: l10n.commonDelete,
    );
    if (!ok || !mounted) return;
    if (await _cubit.clearDone() == null && mounted) {
      AppSnackBar.error(context, message: l10n.walkTodoSaveFailed);
    }
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<TodoCubit, TodoState>(
    builder: (context, state) => Column(
      children: [
        Expanded(child: _list(context, state)),
        TodoInputBar(onSubmit: _submit, busy: state.submitting),
      ],
    ),
  );

  Widget _list(BuildContext context, TodoState state) {
    final l10n = AppLocalizations.of(context);
    if (state.failed && !state.loaded) {
      return Center(
        child: SingleChildScrollView(
          child: AppPlaceholder(
            icon: Icons.error_outline,
            message: l10n.walkTodoLoadFailed,
            actionLabel: l10n.commonRetry,
            onAction: () => unawaited(_cubit.load()),
          ),
        ),
      );
    }
    if (!state.loaded) return const AppLoading(delayed: true);
    if (state.items.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: AppPlaceholder(
            icon: Icons.checklist_outlined,
            message: l10n.walkTodoEmpty,
          ),
        ),
      );
    }
    final groups = state.groups;
    return CustomScrollView(
      key: const Key('todo-list'),
      slivers: [
        for (final g in TodoGroup.values.where((g) => g != TodoGroup.done))
          if (groups[g]!.isNotEmpty) ...[
            SliverToBoxAdapter(child: AppSectionHeader(_groupName(l10n, g))),
            if (_reorderable.contains(g))
              _reorderList(state, groups[g]!)
            else
              SliverList.list(
                children: [for (final t in groups[g]!) _tile(state, t)],
              ),
          ],
        if (groups[TodoGroup.done]!.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _doneHeader(state, groups[TodoGroup.done]!),
          ),
          if (state.doneExpanded)
            SliverList.list(
              children: [
                for (final t in groups[TodoGroup.done]!) _tile(state, t),
              ],
            ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
      ],
    );
  }

  Widget _reorderList(TodoState state, List<TodoItem> items) =>
      SliverReorderableList(
        itemCount: items.length,
        itemBuilder: (_, i) => _tile(state, items[i], dragIndex: i),
        onReorder: (from, to) {
          final ids = [for (final t in items) t.id];
          final id = ids.removeAt(from);
          ids.insert(to > from ? to - 1 : to, id);
          unawaited(_cubit.reorder(ids));
        },
      );

  Widget _tile(TodoState state, TodoItem t, {int? dragIndex}) => TodoTile(
    key: ValueKey(t.id),
    item: t,
    today: state.today,
    dragIndex: dragIndex,
    onToggle: (done) => unawaited(_toggle(t, done)),
    onOpen: () => unawaited(_open(t)),
    onDelete: () => unawaited(_delete(t)),
  );

  Widget _doneHeader(TodoState state, List<TodoItem> done) {
    final l10n = AppLocalizations.of(context);
    final expanded = state.doneExpanded;
    return InkWell(
      key: const Key('todo-done-header'),
      onTap: () => _cubit.setDoneExpanded(!expanded),
      child: AppSectionHeader(
        l10n.walkTodoGroupDone(done.length),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (expanded)
              AppButton.text(
                key: const Key('todo-clear-done'),
                label: l10n.walkTodoClearDone,
                compact: true,
                onPressed: () => unawaited(_clearDone(done.length)),
              ),
            Icon(expanded ? Icons.expand_less : Icons.expand_more),
          ],
        ),
      ),
    );
  }
}
