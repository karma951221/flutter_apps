import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/chat/entity/chat_message.dart';
import 'package:modak/domain/chat/usecase/chat_use_case.dart';

import '../../../support/fakes.dart';
import '../../../support/mocks.dart';

void main() {
  late MockChatRepository chat;
  late DefaultChatUseCase useCase;

  setUp(() {
    chat = MockChatRepository();
    useCase = DefaultChatUseCase(chat);
  });

  test('send 는 공백을 지워 보내고, 빈 글은 서버에 묻지 않는다', () async {
    final message = ChatMessage(
      id: 'm1',
      groupId: 'g1',
      kind: MessageKind.text,
      body: '안녕',
      createdAt: DateTime(2026),
    );
    when(() => chat.send(any(), any())).thenAnswer((_) async => Ok(message));

    expect(
      codeOf(await useCase.send('g1', '   ')),
      FailureCode.messageContentRequired,
    );
    verifyNever(() => chat.send(any(), any()));

    expect(valueOf(await useCase.send('g1', ' 안녕 ')), message);
    verify(() => chat.send('g1', '안녕')).called(1);
  });

  test('history 는 한 페이지 30개', () async {
    when(
      () => chat.history(
        any(),
        cursor: any(named: 'cursor'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const Ok(CursorPage(items: [])));

    await useCase.history('g1');

    verify(() => chat.history('g1', cursor: null, limit: 30)).called(1);
  });
}
