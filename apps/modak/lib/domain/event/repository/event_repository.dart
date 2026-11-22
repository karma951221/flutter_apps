import 'package:core/core.dart';

import '../entity/event_attendee.dart';
import '../entity/event_draft.dart';
import '../entity/modak_event.dart';

/// 불 지피기 — 모닥 멤버만 본다. 서버 거부는 `FailureCode.event*` · `groupNotMember`.
abstract interface class EventRepository {
  /// 불 하나. 없거나 볼 수 없으면(멤버 아님) [FailureCode.targetNotFound].
  Future<Result<ModakEvent>> fetch(String eventId);

  /// 시작 전인 불(꺼진 불 포함), 가까운 순.
  Future<Result<List<ModakEvent>>> upcoming(String groupId);

  /// 시작한 불, 최근 순(`starts_at desc, id desc`). [cursor] 는 앞 페이지의 `nextCursor`.
  Future<Result<CursorPage<ModakEvent>>> past(
    String groupId, {
    String? cursor,
    int limit = 20,
  });

  /// 만든 불 id. 연 사람은 자동으로 참여한다.
  Future<Result<String>> create(String groupId, EventDraft draft);

  Future<Result<void>> attend(String eventId);

  Future<Result<void>> leave(String eventId);

  /// 불 끄기 — 연 사람 또는 모닥지기.
  Future<Result<void>> cancel(String eventId);

  /// 참여한 순.
  Future<Result<List<EventAttendee>>> attendees(String eventId);
}
