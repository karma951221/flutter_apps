import 'dart:async';
import 'dart:developer';

import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/usecase/schedule_use_case.dart';
import '../../theme/schedule_colors.dart';
import 'categories_state.dart';

/// 분류 관리. 쓰기는 성공 여부를 돌려주고, 목록은 [ScheduleUseCase.changes] 를 따라간다.
@injectable
class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(this._useCase, this._ids) : super(const CategoriesState()) {
    _changes = _useCase.changes.listen((_) => unawaited(load()));
  }

  final ScheduleUseCase _useCase;
  final IdGenerator _ids;
  late final StreamSubscription<void> _changes;

  /// 마지막으로 시작한 읽기의 번호. 그보다 앞선 답은 버린다.
  int _sequence = 0;

  Future<void> load() async {
    final sequence = ++_sequence;
    try {
      final categories = await _useCase.categories();
      if (isClosed || sequence != _sequence) return;
      emit(CategoriesState(categories: categories, loading: false));
    } on Object catch (e, s) {
      log('categories failed', name: 'schedule', error: e, stackTrace: s);
      if (isClosed || sequence != _sequence) return;
      emit(state.copyWith(loading: false, failed: true));
    }
  }

  /// 새 분류의 처음 색 — 아직 쓰지 않은 첫 색, 다 썼으면 0.
  int get suggestedColor {
    final used = {for (final c in state.categories) c.color};
    for (var i = 0; i < ScheduleColors.count; i++) {
      if (!used.contains(i)) return i;
    }
    return 0;
  }

  /// 맨 뒤에 새 분류를 만든다.
  Future<bool> add({required String name, required int color}) {
    final last = state.categories.lastOrNull;
    return _write(
      () => _useCase.saveCategory(
        EventCategory(
          id: _ids.newId(),
          name: name.trim(),
          color: color,
          visible: true,
          sort: last == null ? 0 : last.sort + 1,
          isDefault: false,
        ),
      ),
    );
  }

  Future<bool> edit(
    EventCategory category, {
    required String name,
    required int color,
  }) => _write(
    () => _useCase.saveCategory(
      category.copyWith(name: name.trim(), color: color),
    ),
  );

  Future<bool> setVisible(EventCategory category, bool visible) =>
      _write(() => _useCase.saveCategory(category.copyWith(visible: visible)));

  /// 지우고 그 일정은 기본 분류로 옮긴다.
  Future<bool> delete(String id) => _write(() => _useCase.deleteCategory(id));

  Future<bool> _write(Future<void> Function() write) async {
    try {
      await write();
      return true;
    } on Object catch (e, s) {
      log('category write failed', name: 'schedule', error: e, stackTrace: s);
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
