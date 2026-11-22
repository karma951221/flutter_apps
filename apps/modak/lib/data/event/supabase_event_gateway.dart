import 'package:supabase_flutter/supabase_flutter.dart';

import '../common/keyset_cursor.dart';

/// 불 지피기의 Supabase 경계. Supabase 예외는 그대로 던진다.
abstract interface class SupabaseEventGateway {
  /// `modak_events_with_stats` 의 한 행. 없거나 RLS 로 가려지면 null.
  Future<Map<String, dynamic>?> fetchEvent(String eventId);

  /// `modak_events_with_stats` 에서 [now] 이후에 시작하는 불(꺼진 불 포함), 가까운 순.
  Future<List<Map<String, dynamic>>> fetchUpcoming({
    required String groupId,
    required DateTime now,
  });

  /// [now] 이전에 시작한 불을 `(starts_at desc, id desc)` 로 [limit] 개.
  Future<List<Map<String, dynamic>>> fetchPast({
    required String groupId,
    required DateTime now,
    required int limit,
    KeysetCursor? before,
  });

  /// 참여자 — `modak_event_attendees` 에 `profiles(nickname, avatar_url)` 를 붙여, 참여한 순.
  Future<List<Map<String, dynamic>>> fetchAttendees(String eventId);

  /// 불 지피기 RPC(`modak_*_event`).
  Future<Object?> rpc(String function, Map<String, dynamic> params);
}

class SupabaseClientEventGateway implements SupabaseEventGateway {
  SupabaseClientEventGateway(this._client);

  final SupabaseClient _client;

  static const _view = 'modak_events_with_stats';

  @override
  Future<Map<String, dynamic>?> fetchEvent(String eventId) => _client
      .from(_view)
      .select()
      .eq('id', eventId)
      .maybeSingle()
      .retry(enabled: false);

  @override
  Future<List<Map<String, dynamic>>> fetchUpcoming({
    required String groupId,
    required DateTime now,
  }) => _client
      .from(_view)
      .select()
      .eq('group_id', groupId)
      .gt('starts_at', now.toUtc().toIso8601String())
      .order('starts_at')
      .order('id')
      .retry(enabled: false);

  @override
  Future<List<Map<String, dynamic>>> fetchPast({
    required String groupId,
    required DateTime now,
    required int limit,
    KeysetCursor? before,
  }) {
    var request = _client
        .from(_view)
        .select()
        .eq('group_id', groupId)
        .lte('starts_at', now.toUtc().toIso8601String());
    if (before != null) {
      request = request.or(before.olderThanFilter('starts_at'));
    }
    return request
        .order('starts_at', ascending: false)
        .order('id', ascending: false)
        .limit(limit)
        .retry(enabled: false);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchAttendees(String eventId) => _client
      .from('modak_event_attendees')
      .select('user_id, joined_at, profiles(nickname, avatar_url)')
      .eq('event_id', eventId)
      .order('joined_at')
      .retry(enabled: false);

  @override
  Future<Object?> rpc(String function, Map<String, dynamic> params) =>
      _client.rpc<Object?>(function, params: params);
}
