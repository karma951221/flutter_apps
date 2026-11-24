import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/usecase/schedule_use_case.dart';
import 'event_detail_state.dart';

/// 일정 한 회차의 상세. 고치거나 지우면([ScheduleUseCase.changes]) 다시 읽는다.
@injectable
class EventDetailCubit extends Cubit<EventDetailState> {
  EventDetailCubit(this._useCase) : super(const EventDetailState.loading());

  final ScheduleUseCase _useCase;
  late final String _eventId;
  late final DateTime _occurrenceDay;
  StreamSubscription<void>? _changes;

  /// 마지막으로 시작한 읽기의 번호. 그보다 앞선 답은 버린다.
  int _sequence = 0;

  /// 한 번만 부른다.
  Future<void> start(String eventId, DateTime occurrenceDay) {
    _eventId = eventId;
    _occurrenceDay = occurrenceDay;
    _changes = _useCase.changes.listen((_) => unawaited(load()));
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
    final event = await _useCase.event(_eventId);
    final occurrence = await _useCase.occurrence(_eventId, _occurrenceDay);
    if (event == null || occurrence == null) {
      return const EventDetailState.gone();
    }
    final categories = {for (final c in await _useCase.categories()) c.id: c};
    return EventDetailState.loaded(
      event: event,
      occurrence: occurrence,
      category: categories.of(occurrence.content.categoryId),
    );
  }

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
