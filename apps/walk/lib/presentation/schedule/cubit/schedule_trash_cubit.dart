import 'dart:async';
import 'dart:developer';

import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/schedule/entity/schedule_trash.dart';
import '../../../domain/schedule/usecase/schedule_use_case.dart';
import 'schedule_trash_state.dart';

/// 일정 휴지통. 쓰기는 성공 여부를 돌려주고, 목록은 [ScheduleUseCase.changes] 를 따라간다.
@injectable
class ScheduleTrashCubit extends Cubit<ScheduleTrashState> {
  ScheduleTrashCubit(this._useCase, this._clock)
    : super(const ScheduleTrashState()) {
    _changes = _useCase.changes.listen((_) => unawaited(load()));
  }

  final ScheduleUseCase _useCase;
  final Clock _clock;
  late final StreamSubscription<void> _changes;

  /// 마지막으로 시작한 읽기의 번호. 그보다 앞선 답은 버린다.
  int _sequence = 0;

  Future<void> load() async {
    final sequence = ++_sequence;
    try {
      final events = await _useCase.trashed();
      final categories = await _useCase.categories();
      if (isClosed || sequence != _sequence) return;
      final now = _clock.now();
      emit(
        ScheduleTrashState(
          items: [
            for (final e in events)
              (event: e, daysLeft: trashDaysLeft(e.deletedAt!, now)),
          ],
          categories: {for (final c in categories) c.id: c},
          loading: false,
        ),
      );
    } on Object catch (e, s) {
      log('trash failed', name: 'schedule', error: e, stackTrace: s);
      if (isClosed || sequence != _sequence) return;
      emit(state.copyWith(loading: false, failed: true));
    }
  }

  Future<bool> restore(String id) => _write(() => _useCase.restoreEvent(id));

  Future<bool> deletePermanently(String id) =>
      _write(() => _useCase.deletePermanently(id));

  Future<bool> _write(Future<void> Function() write) async {
    try {
      await write();
      return true;
    } on Object catch (e, s) {
      log('trash write failed', name: 'schedule', error: e, stackTrace: s);
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
