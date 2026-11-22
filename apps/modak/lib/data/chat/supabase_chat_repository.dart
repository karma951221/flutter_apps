import 'dart:async';

import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/chat/entity/chat_message.dart';
import '../../domain/chat/repository/chat_repository.dart';
import '../common/keyset_cursor.dart';
import '../common/modak_error_handler.dart';
import '../common/modak_error_mapper.dart';
import '../common/row_reader.dart';
import 'supabase_chat_gateway.dart';

/// [ChatRepository] 의 Supabase 구현. 보내기는 RLS 아래 직접 insert, 지우기 · 읽음은 RPC,
/// 실시간은 insert 이벤트의 id 로 보기에서 한 행을 다시 읽는다(chat 결정 3 · 4).
@LazySingleton(as: ChatRepository)
class SupabaseChatRepository with ModakErrorHandler implements ChatRepository {
  SupabaseChatRepository(this._gateway);

  final SupabaseChatGateway _gateway;

  static const _notFound = Failure.notFound(
    message: '메시지를 찾을 수 없습니다',
    failureCode: FailureCode.targetNotFound,
  );

  @override
  Future<Result<CursorPage<ChatMessage>>> history(
    String groupId, {
    String? cursor,
    int limit = 30,
  }) => guard(() async {
    final before = KeysetCursor.decode(
      cursor,
      invalidCode: FailureCode.messageCursorInvalid,
    );
    final rows = await _gateway.fetchMessages(
      groupId: groupId,
      limit: limit + 1,
      before: before,
    );
    final me = _gateway.currentUserId;
    return KeysetCursor.page(
      rows,
      limit: limit,
      map: (row) => _toMessage(row, me),
      cursorOf: (message) =>
          KeysetCursor(at: message.createdAt, id: message.id),
    );
  });

  @override
  Future<Result<ChatMessage>> send(String groupId, String body) =>
      guard(() async {
        final id = await _gateway.insertMessage(groupId: groupId, body: body);
        final row = await _gateway.fetchMessage(id);
        if (row == null) throw _notFound;
        return _toMessage(row, _gateway.currentUserId);
      });

  @override
  Future<Result<void>> delete(String messageId) => guard(
    () => _gateway.rpc('modak_delete_message', {'p_message_id': messageId}),
  );

  @override
  Future<Result<void>> markRead(String groupId) =>
      guard(() => _gateway.rpc('modak_mark_read', {'p_group_id': groupId}));

  /// 보기에서 빠진 행(차단한 사람 · 이미 지운 메시지)은 흘리지 않는다. 다시 읽기 · 구독이
  /// 실패하면 그 오류를 [Failure] 로 바꿔 흘리고 구독은 이어 간다 — 끊을지는 듣는 쪽이 정한다.
  /// 순서는 들어온 순서 그대로다(`asyncMap` 은 한 건씩 기다린다).
  @override
  Stream<ChatMessage> watch(String groupId) {
    final me = _gateway.currentUserId;
    return _gateway
        .insertedMessageIds(groupId)
        .asyncMap((id) => _gateway.fetchMessage(id).timeout(deadline))
        .where((row) => row != null)
        .map((row) => _toMessage(row!, me))
        .transform(
          StreamTransformer.fromHandlers(
            handleError: (error, stackTrace, sink) =>
                sink.addError(ModakErrorMapper.map(error), stackTrace),
          ),
        );
  }

  static ChatMessage _toMessage(Map<String, dynamic> row, String? me) {
    final senderId = row.strOrNull('sender_id');
    return ChatMessage(
      id: row.str('id'),
      groupId: row.str('group_id'),
      senderId: senderId,
      kind: MessageKind.fromWire(row.strOrNull('kind')),
      body: row.str('body'),
      createdAt: row.time('created_at'),
      senderNickname: row.strOrNull('sender_nickname'),
      senderAvatarUrl: row.strOrNull('sender_avatar_url'),
      isMine: senderId != null && senderId == me,
    );
  }
}
