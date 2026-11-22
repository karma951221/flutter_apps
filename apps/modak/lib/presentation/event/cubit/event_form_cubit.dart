import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/event/entity/event_draft.dart';
import '../../../domain/event/policy/event_input_policy.dart';
import '../../../domain/event/usecase/event_use_case.dart';
import 'event_form_state.dart';

/// 불 지피기 — [EventInputPolicy](시작은 지금부터 10분 뒤 이후)로 먼저 확인한 뒤 만든다.
@injectable
class EventFormCubit extends Cubit<EventFormState> {
  EventFormCubit(this._events, this._clock, @factoryParam this.groupId)
    : super(const EventFormState());

  final EventUseCase _events;
  final Clock _clock;
  final String groupId;

  /// 날짜 고르기의 첫 값 · 범위에 쓰는 지금.
  DateTime get now => _clock.now();

  void setDay(DateTime day) {
    if (state.status != EventFormStatus.editing) return;
    emit(
      state.copyWith(
        day: DateTime(day.year, day.month, day.day),
        failure: _dropField(state.failure, 'startsAt'),
      ),
    );
  }

  void setTimeOfDay(int hour, int minute) {
    if (state.status != EventFormStatus.editing) return;
    emit(
      state.copyWith(
        timeOfDay: Duration(hours: hour, minutes: minute),
        failure: _dropField(state.failure, 'startsAt'),
      ),
    );
  }

  /// 입력을 고치면 지난 실패를 지운다.
  void clearFailure() {
    if (state.failure != null && state.status == EventFormStatus.editing) {
      emit(state.copyWith(failure: null));
    }
  }

  /// [capacity] 는 숫자만 받는 입력칸의 글자. 비었으면 정원 없음.
  Future<void> submit({
    required String title,
    required String description,
    required String place,
    required String capacity,
  }) async {
    final startsAt = state.startsAt;
    if (!state.canSubmit || startsAt == null) return;
    final trimmedCapacity = capacity.trim();
    final draft = EventDraft(
      title: title,
      description: description,
      startsAt: startsAt,
      place: place,
      // 숫자가 아니면 0 으로 넘겨 정원 규칙이 거부하게 한다.
      capacity: trimmedCapacity.isEmpty
          ? null
          : int.tryParse(trimmedCapacity) ?? 0,
    );
    final checked = EventInputPolicy(_clock).normalize(draft);
    if (checked case Err(:final failure)) {
      emit(state.copyWith(failure: failure));
      return;
    }
    emit(state.copyWith(status: EventFormStatus.saving, failure: null));
    final result = await _events.create(groupId, draft);
    if (isClosed) return;
    emit(switch (result) {
      Ok(value: final id) => state.copyWith(
        status: EventFormStatus.saved,
        createdId: id,
      ),
      Err(:final failure) => state.copyWith(
        status: EventFormStatus.editing,
        failure: failure,
      ),
    });
  }

  static Failure? _dropField(Failure? failure, String field) =>
      switch (failure) {
        ValidationFailure(field: final f) when f == field => null,
        _ => failure,
      };
}
