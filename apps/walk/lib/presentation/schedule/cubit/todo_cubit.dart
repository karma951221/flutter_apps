import 'dart:async';
import 'dart:developer';

import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/chat/chat_vendor.dart';
import '../../../domain/schedule/entity/todo_item.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import '../../../domain/ai_fill/ai_filler.dart';
import '../../../domain/chat/tool/todo_form_tools.dart';
import '../../../domain/schedule/usecase/todo_use_case.dart';
import 'todo_state.dart';

/// 일정 화면의 할 일(스펙 2026-12-06 · 달력에 합침 2026-12-19). 일정 화면이 만들고 [shown] 으로 읽는다. 다른 곳이 쓰면
/// ([TodoUseCase.changes]) 스스로 다시 읽는다.
@injectable
class TodoCubit extends Cubit<TodoState> {
  TodoCubit(this._useCase, this._filler, this._form, this._clock)
    : super(TodoState(today: dayOf(_clock.now()))) {
    _changes = _useCase.changes.listen((_) => unawaited(load()));
  }

  final TodoUseCase _useCase;
  final AiFiller _filler;
  final TodoFormTools _form;
  final Clock _clock;
  late final StreamSubscription<void> _changes;

  /// 마지막으로 시작한 읽기의 번호 — 앞선 읽기의 답은 버린다.
  int _sequence = 0;

  /// 보이게 되거나 앱이 돌아왔다 — 오늘을 다시 보고 읽는다.
  Future<void> shown() {
    emit(state.copyWith(today: dayOf(_clock.now())));
    return load();
  }

  Future<void> load() async {
    final sequence = ++_sequence;
    try {
      final items = await _useCase.todos();
      if (isClosed || sequence != _sequence) return;
      emit(state.copyWith(items: items, loaded: true, failed: false));
    } on Object catch (e, s) {
      log('todo load failed', name: 'schedule', error: e, stackTrace: s);
      if (isClosed || sequence != _sequence) return;
      emit(state.copyWith(failed: true));
    }
  }

  /// 보낸 글을 다룬다. 진행 중이거나 글이 비었으면 null(아무것도 하지 않는다).
  ///
  /// 공통 "AI로 채우기"([AiFiller] + [TodoFormTools])를 쓸 수 있으면 나눈 항목([TodoSubmitOutcome.drafts],
  /// 아직 쓰지 않음), 동의가 필요하면 [TodoSubmitOutcome.needsConsent], 아니면 적은 그대로 넣는다 — 입력 줄은
  /// 키가 없어도 할 일을 넣는 곳이라 `AiFillBar` 처럼 숨지 않는다.
  ///
  /// [due] 는 달력에서 고른 날 — 그대로 넣는 항목과 AI 가 마감을 정하지 않은 항목의 마감이 된다.
  Future<TodoSubmitOutcome?> submit(String text, {DateTime? due}) async {
    if (state.submitting || text.trim().isEmpty) return null;
    emit(state.copyWith(submitting: true));
    try {
      switch (await _filler.availability()) {
        case AiFillConsentNeeded(:final vendor):
          return TodoSubmitOutcome.needsConsent(vendor);
        case AiFillUnavailable():
          return await _addText(text, due, const TodoSubmitOutcome.added());
        case AiFillReady():
          switch (await _filler.fill(_form, text)) {
            case AiFillDone(:final draft):
              return TodoSubmitOutcome.drafts([
                for (final d in draft.items)
                  d.due == null && due != null ? d.copyWith(due: due) : d,
              ]);
            case AiFillFailed():
              return await _addText(
                text,
                due,
                const TodoSubmitOutcome.fallbackAdded(),
              );
          }
      }
    } finally {
      if (!isClosed) emit(state.copyWith(submitting: false));
    }
  }

  Future<TodoSubmitOutcome> _addText(
    String text,
    DateTime? due,
    TodoSubmitOutcome ok,
  ) async {
    try {
      await _useCase.addText(text, due: due);
      return ok;
    } on Object catch (e, s) {
      log('todo add failed', name: 'schedule', error: e, stackTrace: s);
      return const TodoSubmitOutcome.saveFailed();
    }
  }

  /// 첫 사용 동의(공통 AI로 채우기 동의).
  Future<void> consent(ChatVendor vendor) => _filler.consent(vendor);

  /// 첫 사용 동의 거절 — AI로 채우기를 끈다(물어보기 설정에서 다시 켠다).
  Future<void> decline() => _filler.decline();

  /// 확인 시트에서 고른 것을 넣는다. 넣은 수, 실패면 null.
  Future<int?> addDrafts(List<TodoDraft> drafts) =>
      _guard('add', () => _useCase.addDrafts(drafts));

  Future<bool> update(TodoItem t) async =>
      await _guard('update', () => _useCase.update(t).then((_) => true)) ??
      false;

  Future<bool> setDone(String id, bool done) async =>
      await _guard(
        'done',
        () => _useCase.setDone(id, done).then((_) => true),
      ) ??
      false;

  /// 지운 것(되돌리기용). 없거나 실패면 null.
  Future<TodoItem?> delete(String id) async {
    // 밀어 지운 행이 다시 읽기 전까지 남지 않게 먼저 뺀다.
    emit(state.copyWith(items: [...state.items.where((t) => t.id != id)]));
    final removed = await _guard('delete', () => _useCase.delete(id));
    if (removed == null) unawaited(load());
    return removed;
  }

  Future<bool> restore(TodoItem t) async =>
      await _guard('restore', () => _useCase.restore(t).then((_) => true)) ??
      false;

  /// 한 묶음 안에서 끌어 옮긴 뒤의 순서. 화면이 튀지 않게 먼저 바꿔 보인다.
  Future<void> reorder(List<String> ids) async {
    final byId = {for (final t in state.items) t.id: t};
    final moved = [for (final id in ids) ?byId[id]];
    final sorts = [for (final t in moved) t.sort]..sort();
    final next = {for (var i = 0; i < moved.length; i++) moved[i].id: sorts[i]};
    emit(
      state.copyWith(
        items: [
          for (final t in state.items)
            next.containsKey(t.id) ? t.copyWith(sort: next[t.id]!) : t,
        ]..sort((a, b) => a.sort.compareTo(b.sort)),
      ),
    );
    final ok = await _guard(
      'reorder',
      () => _useCase.reorder(ids).then((_) => true),
    );
    if (ok == null) unawaited(load());
  }

  /// 지운 수, 실패면 null.
  Future<int?> clearDone() => _guard('clear', _useCase.clearDone);

  void setDoneExpanded(bool v) => emit(state.copyWith(doneExpanded: v));

  Future<T?> _guard<T>(String what, Future<T> Function() run) async {
    try {
      return await run();
    } on Object catch (e, s) {
      log('todo $what failed', name: 'schedule', error: e, stackTrace: s);
      return null;
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
