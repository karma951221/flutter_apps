import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/usecase/schedule_use_case.dart';
import 'event_detail_state.dart';
import 'event_editor_state.dart';

/// 일정 한 회차의 상세. 고치거나 지우면([ScheduleUseCase.changes]) 다시 읽는다.
@injectable
class EventDetailCubit extends Cubit<EventDetailState> {
  EventDetailCubit(this._useCase) : super(const EventDetailState.loading());

  final ScheduleUseCase _useCase;

  /// 보여 줄 회차. 앞의 것이 없으면 다음 것 — "이후 모두"를 되돌리면 새 시리즈가 사라진다.
  List<SavedEvent> _targets = const [];
  StreamSubscription<void>? _changes;

  /// 마지막으로 시작한 읽기의 번호. 그보다 앞선 답은 버린다.
  int _sequence = 0;

  /// 한 번만 부른다.
  Future<void> start(String eventId, DateTime occurrenceDay) {
    _targets = [(eventId: eventId, day: occurrenceDay)];
    _changes = _useCase.changes.listen((_) => unawaited(load()));
    return load();
  }

  /// 고쳐서 [saved] 회차가 된 것을 보인다.
  Future<void> follow(SavedEvent saved) {
    _targets = [
      saved,
      if (saved.eventId != _targets.first.eventId) ..._targets,
    ];
    return load();
  }

  Future<void> load() async {
    final sequence = ++_sequence;
    EventDetailState next;
    try {
      next = await _read();
    } on Object catch (e, s) {
      log('detail failed', name: 'schedule', error: e, stackTrace: s);
      next = const EventDetailState.failed();
    }
    if (isClosed || sequence != _sequence) return;
    emit(next);
  }

  Future<EventDetailState> _read() async {
    for (final (:eventId, :day) in _targets) {
      final event = await _useCase.event(eventId);
      final occurrence = await _useCase.occurrence(eventId, day);
      if (event == null || occurrence == null) continue;
      final categories = {for (final c in await _useCase.categories()) c.id: c};
      return EventDetailState.loaded(
        event: event,
        occurrence: occurrence,
        category: categories.of(occurrence.content.categoryId),
      );
    }
    return const EventDetailState.gone();
  }

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
