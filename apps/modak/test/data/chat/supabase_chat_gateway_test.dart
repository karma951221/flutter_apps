import 'package:flutter_test/flutter_test.dart';
import 'package:modak/data/chat/supabase_chat_gateway.dart';

void main() {
  test('같은 모닥을 두 번 구독해도 채널 topic 이 겹치지 않는다', () {
    final first = SupabaseClientChatGateway.topicFor('g1');
    final second = SupabaseClientChatGateway.topicFor('g1');

    expect(first, startsWith('modak-chat-g1-'));
    expect(second, startsWith('modak-chat-g1-'));
    expect(first, isNot(second));
  });
}
