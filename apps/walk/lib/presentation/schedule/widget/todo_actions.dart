import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/chat/chat_vendor.dart';
import '../../../domain/schedule/entity/todo_item.dart';
import '../../chat/widget/chat_vendor_icon.dart';
import '../cubit/todo_cubit.dart';
import '../cubit/todo_state.dart';
import 'todo_confirm_sheet.dart';
import 'todo_edit_sheet.dart';
import 'todo_tile.dart';

/// 일정 화면 곳곳(월 · 일 · 목록 보기 · 할 일 추가 시트)의 할 일 동작 — 넣기 · 고치기 · 지우기 · 체크 ·
/// 완료 비우기. 결과는 스낵바 · 시트 · 다이얼로그로 알린다.
///
/// [context] 는 [TodoCubit] 아래여야 한다. 기다린 뒤에는 `context.mounted` 를 본다.
extension type const TodoActions(BuildContext context) {
  TodoCubit get _cubit => context.read<TodoCubit>();

  AppLocalizations get _l10n => AppLocalizations.of(context);

  /// 적은 글을 넣는다(AI 로 나누면 확인 시트). 넣었으면 true — 입력을 비운다.
  Future<bool> submit(String text, {DateTime? due}) async {
    var outcome = await _cubit.submit(text, due: due);
    if (outcome case TodoSubmitConsent(:final vendor)) {
      if (!context.mounted) return false;
      final ok = await _askConsent(vendor);
      if (!context.mounted) return false;
      await (ok ? _cubit.consent(vendor) : _cubit.decline());
      outcome = await _cubit.submit(text, due: due);
    }
    if (!context.mounted) return false;
    switch (outcome) {
      case null || TodoSubmitConsent():
        return false;
      case TodoSubmitAdded():
        return true;
      case TodoSubmitFallback():
        AppSnackBar.info(context, message: _l10n.walkTodoAiFailed);
        return true;
      case TodoSubmitSaveFailed():
        AppSnackBar.error(context, message: _l10n.walkTodoSaveFailed);
        return false;
      case TodoSubmitDrafts(:final drafts):
        final picked = await showTodoConfirmSheet(context, drafts);
        if (picked == null || !context.mounted) return false;
        final added = await _cubit.addDrafts(picked);
        if (!context.mounted) return added != null;
        if (added == null) {
          AppSnackBar.error(context, message: _l10n.walkTodoSaveFailed);
          return false;
        }
        return true;
    }
  }

  Future<bool> _askConsent(ChatVendor vendor) => AppConfirmDialog.show(
    context,
    title: _l10n.walkAiFillConsentTitle,
    content: _l10n.walkAiFillConsentNotice(chatVendorName(_l10n, vendor)),
    confirmLabel: _l10n.walkAiFillConsentAccept,
    cancelLabel: _l10n.walkAiFillConsentDecline,
    isDestructive: false,
    scrollable: true,
  );

  /// 편집 시트를 열어 고치거나 지운다.
  Future<void> open(TodoItem item) async {
    final result = await showTodoEditSheet(context, item);
    if (!context.mounted) return;
    switch (result) {
      case null:
        return;
      case TodoEditSaved(:final item):
        if (!await _cubit.update(item) && context.mounted) {
          AppSnackBar.error(context, message: _l10n.walkTodoSaveFailed);
        }
      case TodoEditDeleted():
        await delete(item);
    }
  }

  /// 지우고 되돌리기 스낵바.
  Future<void> delete(TodoItem item) async {
    final removed = await _cubit.delete(item.id);
    if (!context.mounted) return;
    if (removed == null) {
      AppSnackBar.error(context, message: _l10n.walkTodoSaveFailed);
      return;
    }
    AppSnackBar.show(
      context,
      message: _l10n.walkTodoDeleted,
      type: AppSnackBarType.success,
      actionLabel: _l10n.walkTodoUndo,
      onAction: () => unawaited(_cubit.restore(removed)),
      duration: const Duration(seconds: 5),
      persist: false,
    );
  }

  Future<void> toggle(TodoItem item, bool done) async {
    if (!await _cubit.setDone(item.id, done) && context.mounted) {
      AppSnackBar.error(context, message: _l10n.walkTodoSaveFailed);
    }
  }

  /// 확인 뒤 끝낸 할 일 [count] 개를 영구히 지운다.
  Future<void> clearDone(int count) async {
    final ok = await AppConfirmDialog.show(
      context,
      title: _l10n.walkTodoClearDoneTitle(count),
      content: _l10n.walkTodoClearDoneBody,
      confirmLabel: _l10n.commonDelete,
    );
    if (!ok || !context.mounted) return;
    if (await _cubit.clearDone() == null && context.mounted) {
      AppSnackBar.error(context, message: _l10n.walkTodoSaveFailed);
    }
  }

  /// 체크 · 누르기 · 밀어 지우기가 이어진 한 줄.
  Widget tile(
    TodoState state,
    TodoItem t, {
    int? dragIndex,
    bool showDue = true,
  }) => TodoTile(
    key: ValueKey(t.id),
    item: t,
    today: state.today,
    dragIndex: dragIndex,
    showDue: showDue,
    onToggle: (done) => unawaited(toggle(t, done)),
    onOpen: () => unawaited(open(t)),
    onDelete: () => unawaited(delete(t)),
  );
}
