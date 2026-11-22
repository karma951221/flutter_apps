import 'package:core/core.dart';

import '../../entity/chat_message.dart';
import '../../policy/message_policy.dart';
import '../../repository/chat_repository.dart';

/// 메시지 보내기 — [MessagePolicy] 로 다듬은 뒤 보낸다. 빈 글은 서버에 묻지 않는다.
class SendMessageScenario {
  const SendMessageScenario(this._chat);

  final ChatRepository _chat;

  Future<Result<ChatMessage>> call(String groupId, String body) async =>
      switch (MessagePolicy.normalize(body)) {
        Ok(:final value) => await _chat.send(groupId, value),
        Err(:final failure) => Err(failure),
      };
}
