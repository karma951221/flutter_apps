import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../entity/chat_message.dart';
import '../repository/chat_repository.dart';
import 'scenario/send_message_scenario.dart';

/// M3 chat facade(아키텍처 규칙 ③).
abstract interface class ChatUseCase {
  /// [cursor] 는 앞 페이지의 `nextCursor`.
  Future<Result<CursorPage<ChatMessage>>> history(
    String groupId, {
    String? cursor,
  });

  Future<Result<ChatMessage>> send(String groupId, String body);

  Future<Result<void>> delete(String messageId);

  Future<Result<void>> markRead(String groupId);

  Stream<ChatMessage> watch(String groupId);
}

@LazySingleton(as: ChatUseCase)
class DefaultChatUseCase implements ChatUseCase {
  DefaultChatUseCase(this._chat);

  final ChatRepository _chat;

  /// 이전 대화 한 페이지(chat 결정 5).
  static const pageSize = 30;

  @override
  Future<Result<CursorPage<ChatMessage>>> history(
    String groupId, {
    String? cursor,
  }) => _chat.history(groupId, cursor: cursor, limit: pageSize);

  @override
  Future<Result<ChatMessage>> send(String groupId, String body) =>
      SendMessageScenario(_chat)(groupId, body);

  @override
  Future<Result<void>> delete(String messageId) => _chat.delete(messageId);

  @override
  Future<Result<void>> markRead(String groupId) => _chat.markRead(groupId);

  @override
  Stream<ChatMessage> watch(String groupId) => _chat.watch(groupId);
}
