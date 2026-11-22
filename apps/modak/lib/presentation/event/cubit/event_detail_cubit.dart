import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/auth/usecase/auth_use_case.dart';
import '../../../domain/event/entity/modak_event.dart';
import '../../../domain/event/usecase/event_use_case.dart';
import '../../../domain/group/entity/group.dart';
import '../../../domain/group/usecase/group_use_case.dart';
import 'event_detail_state.dart';

/// 불 상세 — 불 · 참여자 · (불 끄기 권한을 보려고) 모닥을 읽고, 참여 · 취소 · 불 끄기를 한다.
/// 참여 · 취소 뒤에는 인원 · 참여자를 다시 읽는다. 거부(정원 · 시작 · 꺼짐)여도 다시 읽어
/// 화면을 서버와 맞춘다.
@injectable
class EventDetailCubit extends Cubit<EventDetailState> {
  EventDetailCubit(
    this._events,
    this._groups,
    this._auth,
    this._clock,
    @factoryParam this.eventId,
  ) : super(const EventDetailState.loading());

  final EventUseCase _events;
  final GroupUseCase _groups;
  final AuthUseCase _auth;
  final Clock _clock;
  final String eventId;

  Future<void> load() async {
    emit(const EventDetailState.loading());
    final failure = await _read();
    if (failure != null && !isClosed) emit(EventDetailState.failed(failure));
  }

  Future<Failure?> attend() => _act(() => _events.attend(eventId));

  Future<Failure?> leave() => _act(() => _events.leave(eventId));

  /// 불 끄기. 성공하면 꺼진 불로 바꿔 둔다(화면이 닫거나 띠를 보인다).
  Future<Failure?> cancel() async {
    final current = state;
    if (current is! EventDetailLoaded || current.busy || !current.canCancel) {
      return null;
    }
    emit(current.copyWith(busy: true));
    final result = await _events.cancel(eventId);
    if (isClosed) return null;
    switch (result) {
      case Ok():
        emit(
          current.copyWith(
            event: current.event.copyWith(isCanceled: true),
            canCancel: false,
            busy: false,
          ),
        );
        return null;
      case Err(:final failure):
        emit(current.copyWith(busy: false));
        return failure;
    }
  }

  Future<Failure?> _act(Future<Result<void>> Function() action) async {
    final current = state;
    if (current is! EventDetailLoaded || current.busy) return null;
    emit(current.copyWith(busy: true));
    final result = await action();
    if (isClosed) return null;
    // 다시 읽기가 실패하면 지금 화면을 그대로 둔다.
    if (await _read() != null && !isClosed) {
      emit(current.copyWith(busy: false));
    }
    return switch (result) {
      Ok() => null,
      Err(:final failure) => failure,
    };
  }

  /// 불 → (참여자 · 모닥) 순으로 읽어 loaded 를 낸다. 실패면 그 실패를 돌려준다.
  Future<Failure?> _read() async {
    final fetched = await _events.fetch(eventId);
    if (isClosed) return null;
    final ModakEvent event;
    switch (fetched) {
      case Err(:final failure):
        return failure;
      case Ok(:final value):
        event = value;
    }
    final (attendees, group) = await (
      _events.attendees(eventId),
      _groups.fetch(event.groupId),
    ).wait;
    if (isClosed) return null;
    switch (attendees) {
      case Err(:final failure):
        return failure;
      case Ok(value: final list):
        final started = event.hasStarted(_clock.now());
        final isHost =
            event.hostId != null && event.hostId == _auth.currentUserId;
        final isOwner = switch (group) {
          Ok(value: Group(:final isOwner)) => isOwner,
          // 모닥을 못 읽으면 연 사람만 끌 수 있다고 본다(서버가 다시 판정한다).
          Err() => false,
        };
        emit(
          EventDetailState.loaded(
            event: event,
            attendees: list,
            hasStarted: started,
            canCancel: !event.isCanceled && !started && (isHost || isOwner),
          ),
        );
        return null;
    }
  }
}
