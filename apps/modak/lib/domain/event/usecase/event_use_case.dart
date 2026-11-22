import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../entity/event_attendee.dart';
import '../entity/event_draft.dart';
import '../entity/modak_event.dart';
import '../policy/event_input_policy.dart';
import '../repository/event_repository.dart';
import 'scenario/create_event_scenario.dart';

/// M4 events(불 지피기) facade(아키텍처 규칙 ③).
abstract interface class EventUseCase {
  Future<Result<ModakEvent>> fetch(String eventId);

  Future<Result<List<ModakEvent>>> upcoming(String groupId);

  /// [cursor] 는 앞 페이지의 `nextCursor`.
  Future<Result<CursorPage<ModakEvent>>> past(String groupId, {String? cursor});

  Future<Result<String>> create(String groupId, EventDraft draft);

  Future<Result<void>> attend(String eventId);

  Future<Result<void>> leave(String eventId);

  Future<Result<void>> cancel(String eventId);

  Future<Result<List<EventAttendee>>> attendees(String eventId);
}

@LazySingleton(as: EventUseCase)
class DefaultEventUseCase implements EventUseCase {
  DefaultEventUseCase(this._events, this._clock);

  final EventRepository _events;
  final Clock _clock;

  static const pageSize = 20;

  @override
  Future<Result<ModakEvent>> fetch(String eventId) => _events.fetch(eventId);

  @override
  Future<Result<List<ModakEvent>>> upcoming(String groupId) =>
      _events.upcoming(groupId);

  @override
  Future<Result<CursorPage<ModakEvent>>> past(
    String groupId, {
    String? cursor,
  }) => _events.past(groupId, cursor: cursor, limit: pageSize);

  @override
  Future<Result<String>> create(String groupId, EventDraft draft) =>
      CreateEventScenario(_events, EventInputPolicy(_clock))(groupId, draft);

  @override
  Future<Result<void>> attend(String eventId) => _events.attend(eventId);

  @override
  Future<Result<void>> leave(String eventId) => _events.leave(eventId);

  @override
  Future<Result<void>> cancel(String eventId) => _events.cancel(eventId);

  @override
  Future<Result<List<EventAttendee>>> attendees(String eventId) =>
      _events.attendees(eventId);
}
