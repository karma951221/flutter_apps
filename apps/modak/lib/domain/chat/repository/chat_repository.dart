import 'package:core/core.dart';

import '../entity/chat_message.dart';

/// 모닥 채팅 — `group_id` 가 곧 방이다(chat 결정 1).
abstract interface class ChatRepository {
  /// 최신부터 거꾸로(`created_at desc, id desc`) 한 페이지. [cursor] 는 앞 페이지의
  /// [CursorPage.nextCursor]. 차단한 사람 · 지운 메시지는 빠진다.
  Future<Result<CursorPage<ChatMessage>>> history(
    String groupId, {
    String? cursor,
    int limit = 30,
  });

  /// 보낸 메시지(보기에서 다시 읽은 것).
  Future<Result<ChatMessage>> send(String groupId, String body);

  /// 내 메시지 지우기(소프트 삭제).
  Future<Result<void>> delete(String messageId);

  /// 내 멤버 행의 `last_read_at` 을 지금으로.
  Future<Result<void>> markRead(String groupId);

  /// 새 메시지(실시간). 차단한 사람의 메시지는 오지 않는다. 구독을 끊으면 채널도 닫힌다.
  /// 오류는 `Failure` 로 흘린다.
  Stream<ChatMessage> watch(String groupId);
}
