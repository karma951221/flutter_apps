import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../common/keyset_cursor.dart';

/// 모닥 채팅의 Supabase 경계 — 실시간 구독도 여기 뒤에 숨긴다. [SupabaseChatRepository] 는
/// 이 계약만 알아 모의 객체로 바꿔 시험할 수 있다. Supabase 예외는 그대로 던진다.
abstract interface class SupabaseChatGateway {
  String? get currentUserId;

  /// `modak_messages_visible` 에서 한 모닥의 메시지를 `(created_at desc, id desc)` 로 [limit] 개.
  Future<List<Map<String, dynamic>>> fetchMessages({
    required String groupId,
    required int limit,
    KeysetCursor? before,
  });

  /// 보기에서 한 행. 지웠거나 차단한 사람의 메시지면 null.
  Future<Map<String, dynamic>?> fetchMessage(String messageId);

  /// `modak_messages` 에 `(group_id, body)` 만 넣고(열 GRANT) 새 id 를 돌려준다.
  Future<String> insertMessage({required String groupId, required String body});

  /// 채팅 RPC(`modak_delete_message` · `modak_mark_read`).
  Future<Object?> rpc(String function, Map<String, dynamic> params);

  /// 이 모닥에 새로 들어온 메시지 id(Postgres Changes insert). 구독을 끊으면 채널을 닫는다.
  Stream<String> insertedMessageIds(String groupId);
}

class SupabaseClientChatGateway implements SupabaseChatGateway {
  SupabaseClientChatGateway(this._client);

  final SupabaseClient _client;

  static const _view = 'modak_messages_visible';
  static const _table = 'modak_messages';

  static int _topicSeq = 0;

  /// 구독마다 다른 채널 이름. realtime_client 는 같은 topic 의 다른 채널을 join 때
  /// 떠나게 하고 removeChannel 도 topic 으로 leave 를 보내서, 같은 모닥을 두 곳에서
  /// 구독하면(목록 미리보기 + 채팅방 등) 서로를 끊는다 — 뒤에 순번을 붙여 피한다.
  @visibleForTesting
  static String topicFor(String groupId) =>
      'modak-chat-$groupId-${_topicSeq++}';

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  Future<List<Map<String, dynamic>>> fetchMessages({
    required String groupId,
    required int limit,
    KeysetCursor? before,
  }) {
    var request = _client.from(_view).select().eq('group_id', groupId);
    if (before != null) {
      request = request.or(before.olderThanFilter('created_at'));
    }
    return request
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .limit(limit)
        .retry(enabled: false);
  }

  @override
  Future<Map<String, dynamic>?> fetchMessage(String messageId) => _client
      .from(_view)
      .select()
      .eq('id', messageId)
      .maybeSingle()
      .retry(enabled: false);

  @override
  Future<String> insertMessage({
    required String groupId,
    required String body,
  }) async {
    final row = await _client
        .from(_table)
        .insert({'group_id': groupId, 'body': body})
        .select('id')
        .single();
    return row['id'] as String;
  }

  @override
  Future<Object?> rpc(String function, Map<String, dynamic> params) =>
      _client.rpc<Object?>(function, params: params);

  /// 구독마다 채널 하나. 이벤트 payload 에는 조인 열(닉네임)이 없고 차단 필터도 보기에 있어
  /// id 만 넘긴다 — 저장소가 보기에서 다시 읽는다(chat 결정 4).
  @override
  Stream<String> insertedMessageIds(String groupId) {
    RealtimeChannel? channel;
    late final StreamController<String> controller;
    controller = StreamController<String>(
      onListen: () {
        channel = _client
            .channel(topicFor(groupId))
            .onPostgresChanges(
              event: PostgresChangeEvent.insert,
              schema: 'public',
              table: _table,
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'group_id',
                value: groupId,
              ),
              callback: (payload) {
                final id = payload.newRecord['id'];
                if (id is String && !controller.isClosed) controller.add(id);
              },
            )
            .subscribe((status, error) {
              if (controller.isClosed) return;
              if (status == RealtimeSubscribeStatus.channelError ||
                  status == RealtimeSubscribeStatus.timedOut) {
                controller.addError(error ?? TimeoutException('채팅 구독에 실패했습니다'));
              }
            });
      },
      onCancel: () async {
        final current = channel;
        if (current != null) await _client.removeChannel(current);
      },
    );
    return controller.stream;
  }
}
