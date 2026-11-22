import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/event/entity/event_attendee.dart';
import '../../domain/event/entity/event_draft.dart';
import '../../domain/event/entity/modak_event.dart';
import '../../domain/event/repository/event_repository.dart';
import '../common/keyset_cursor.dart';
import '../common/modak_error_handler.dart';
import '../common/row_reader.dart';
import 'supabase_event_gateway.dart';

/// [EventRepository] 의 Supabase 구현 — 읽기는 보기, 쓰기는 RPC(events plan).
/// "다가오는 · 지난" 의 기준 시각은 [Clock] 으로 읽는다(서버 판정과 몇 초 어긋날 수 있다).
@LazySingleton(as: EventRepository)
class SupabaseEventRepository
    with ModakErrorHandler
    implements EventRepository {
  SupabaseEventRepository(this._gateway, this._clock);

  final SupabaseEventGateway _gateway;
  final Clock _clock;

  static const _notFound = Failure.notFound(
    message: '불을 찾을 수 없습니다',
    failureCode: FailureCode.targetNotFound,
  );

  @override
  Future<Result<ModakEvent>> fetch(String eventId) => guard(() async {
    final row = await _gateway.fetchEvent(eventId);
    if (row == null) throw _notFound;
    return _toEvent(row);
  });

  @override
  Future<Result<List<ModakEvent>>> upcoming(String groupId) => guard(() async {
    final rows = await _gateway.fetchUpcoming(
      groupId: groupId,
      now: _clock.now(),
    );
    return rows.map(_toEvent).toList();
  });

  @override
  Future<Result<CursorPage<ModakEvent>>> past(
    String groupId, {
    String? cursor,
    int limit = 20,
  }) => guard(() async {
    final rows = await _gateway.fetchPast(
      groupId: groupId,
      now: _clock.now(),
      limit: limit + 1,
      before: KeysetCursor.decode(cursor),
    );
    return KeysetCursor.page(
      rows,
      limit: limit,
      map: _toEvent,
      cursorOf: (event) => KeysetCursor(at: event.startsAt, id: event.id),
    );
  });

  @override
  Future<Result<String>> create(String groupId, EventDraft draft) =>
      guard(() async {
        final id = await _gateway.rpc('modak_create_event', {
          'p_group_id': groupId,
          'p_title': draft.title,
          'p_description': draft.description,
          'p_starts_at': draft.startsAt.toUtc().toIso8601String(),
          'p_place': draft.place,
          'p_capacity': draft.capacity,
        });
        return id as String;
      });

  @override
  Future<Result<void>> attend(String eventId) =>
      guard(() => _gateway.rpc('modak_attend_event', {'p_event_id': eventId}));

  @override
  Future<Result<void>> leave(String eventId) =>
      guard(() => _gateway.rpc('modak_leave_event', {'p_event_id': eventId}));

  @override
  Future<Result<void>> cancel(String eventId) =>
      guard(() => _gateway.rpc('modak_cancel_event', {'p_event_id': eventId}));

  @override
  Future<Result<List<EventAttendee>>> attendees(String eventId) =>
      guard(() async {
        final rows = await _gateway.fetchAttendees(eventId);
        return [
          for (final row in rows)
            EventAttendee(
              userId: row.str('user_id'),
              nickname:
                  (row['profiles'] as Map<String, dynamic>?)?.strOrNull(
                    'nickname',
                  ) ??
                  '',
              avatarUrl: (row['profiles'] as Map<String, dynamic>?)?.strOrNull(
                'avatar_url',
              ),
              joinedAt: row.time('joined_at'),
            ),
        ];
      });

  static ModakEvent _toEvent(Map<String, dynamic> row) => ModakEvent(
    id: row.str('id'),
    groupId: row.str('group_id'),
    title: row.str('title'),
    description: row.strOrNull('description'),
    startsAt: row.time('starts_at'),
    place: row.str('place'),
    capacity: row.intOrNull('capacity'),
    attendeeCount: row.intOrNull('attendee_count') ?? 0,
    attendingByMe: row.flag('attending_by_me'),
    hostId: row.strOrNull('host_id'),
    hostNickname: row.strOrNull('host_nickname'),
    isCanceled: row['canceled_at'] != null,
  );
}
