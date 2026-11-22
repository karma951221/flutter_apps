import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/chat/entity/chat_message.dart';
import 'package:modak/domain/group/entity/group.dart';
import 'package:modak/presentation/chat/cubit/chat_cubit.dart';
import 'package:modak/presentation/chat/cubit/chat_state.dart';

import '../../../support/mocks.dart';

ChatMessage msg(
  String id, {
  int minute = 0,
  String? sender = 'u2',
  bool mine = false,
  MessageKind kind = MessageKind.text,
}) => ChatMessage(
  id: id,
  groupId: 'g1',
  senderId: sender,
  kind: kind,
  body: '본문 $id',
  createdAt: DateTime(2026, 11, 22, 12, minute),
  senderNickname: sender == null ? null : '닉$sender',
  isMine: mine,
);

Group groupOf({bool closed = false}) => Group(
  id: 'g1',
  name: '마포 러닝',
  interestSlug: 'running',
  interestLabel: '러닝',
  region: '마포',
  memberLimit: 10,
  memberCount: 3,
  isMember: true,
  isClosed: closed,
  createdAt: DateTime(2026, 11, 1),
);

void main() {
  late MockChatUseCase chat;
  late MockGroupUseCase groups;
  late MockSafetyUseCase safety;
  late StreamController<ChatMessage> live;
  const network = Failure.network(failureCode: FailureCode.networkUnavailable);

  final m1 = msg('m1', minute: 1);
  final m2 = msg('m2', minute: 2, sender: 'u3');
  final m3 = msg('m3', minute: 3);

  ChatCubit build() => ChatCubit(chat, groups, safety, 'g1');

  void stubHistory(List<ChatMessage> items, {String? next, String? cursor}) =>
      when(
        () => chat.history('g1', cursor: cursor),
      ).thenAnswer((_) async => Ok(CursorPage(items: items, nextCursor: next)));

  setUp(() {
    chat = MockChatUseCase();
    groups = MockGroupUseCase();
    safety = MockSafetyUseCase();
    live = StreamController<ChatMessage>();
    when(() => chat.watch('g1')).thenAnswer((_) => live.stream);
    when(() => chat.markRead('g1')).thenAnswer((_) async => const Ok(null));
    when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(groupOf()));
  });
  tearDown(() => unawaited(live.close()));

  group('처음 읽기', () {
    blocTest<ChatCubit, ChatState>(
      '최신 페이지를 최신이 앞이 되게 싣고 읽음을 남긴다',
      setUp: () => stubHistory([m2, m1], next: 'c1'),
      build: build,
      act: (cubit) => cubit.start(),
      expect: () => [
        const ChatState(),
        const ChatState(groupName: '마포 러닝'),
        ChatState(
          status: ChatStatus.loaded,
          messages: [m2, m1],
          nextCursor: 'c1',
          groupName: '마포 러닝',
        ),
      ],
      verify: (_) => verify(() => chat.markRead('g1')).called(1),
    );

    blocTest<ChatCubit, ChatState>(
      '읽기 실패면 failed',
      setUp: () => when(
        () => chat.history('g1'),
      ).thenAnswer((_) async => const Err(network)),
      build: build,
      act: (cubit) => cubit.start(),
      expect: () => [
        const ChatState(),
        const ChatState(groupName: '마포 러닝'),
        const ChatState(
          status: ChatStatus.failed,
          failure: network,
          groupName: '마포 러닝',
        ),
      ],
    );

    blocTest<ChatCubit, ChatState>(
      '꺼진 모닥이면 isGroupClosed',
      setUp: () {
        stubHistory([m1]);
        when(
          () => groups.fetch('g1'),
        ).thenAnswer((_) async => Ok(groupOf(closed: true)));
      },
      build: build,
      act: (cubit) => cubit.start(),
      verify: (cubit) {
        expect(cubit.state.isGroupClosed, isTrue);
        expect(cubit.state.messages, [m1]);
      },
    );

    blocTest<ChatCubit, ChatState>(
      '모닥을 못 읽으면 제목 없이(화면은 기본 제목) 대화만 보인다',
      setUp: () {
        stubHistory([m1]);
        when(
          () => groups.fetch('g1'),
        ).thenAnswer((_) async => const Err(network));
      },
      build: build,
      act: (cubit) => cubit.start(),
      verify: (cubit) {
        expect(cubit.state.groupName, isNull);
        expect(cubit.state.messages, [m1]);
      },
    );
  });

  group('이전 대화', () {
    blocTest<ChatCubit, ChatState>(
      '커서로 더 읽어 뒤에 붙이고 커서를 바꾼다',
      setUp: () => stubHistory([m1], cursor: 'c1'),
      build: build,
      seed: () => ChatState(
        status: ChatStatus.loaded,
        messages: [m3, m2],
        nextCursor: 'c1',
      ),
      act: (cubit) => cubit.loadMore(),
      expect: () => [
        ChatState(
          status: ChatStatus.loaded,
          messages: [m3, m2],
          nextCursor: 'c1',
          isLoadingMore: true,
        ),
        ChatState(status: ChatStatus.loaded, messages: [m3, m2, m1]),
      ],
    );

    blocTest<ChatCubit, ChatState>(
      '커서가 없으면 묻지 않는다',
      build: build,
      seed: () => ChatState(status: ChatStatus.loaded, messages: [m1]),
      act: (cubit) => cubit.loadMore(),
      expect: () => const <ChatState>[],
      verify: (_) =>
          verifyNever(() => chat.history(any(), cursor: any(named: 'cursor'))),
    );
  });

  group('실시간', () {
    test('새 메시지를 앞에 붙이고, 같은 id 는 한 번만', () async {
      stubHistory([m1]);
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.start();

      live.add(m2);
      await pumpEventQueue();
      live.add(m2);
      await pumpEventQueue();

      expect(cubit.state.messages, [m2, m1]);
      // 처음 읽기 + 남의 새 메시지 한 번.
      verify(() => chat.markRead('g1')).called(2);
    });

    test('내가 보낸 메시지가 실시간으로 다시 와도 겹치지 않는다', () async {
      stubHistory([m1]);
      final mine = msg('m9', minute: 9, sender: 'me', mine: true);
      when(() => chat.send('g1', '안녕')).thenAnswer((_) async => Ok(mine));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.start();

      expect(await cubit.send('안녕'), isNull);
      live.add(mine);
      await pumpEventQueue();

      expect(cubit.state.messages, [mine, m1]);
      expect(cubit.state.isSending, isFalse);
    });

    test('닫으면 구독을 끊는다', () async {
      stubHistory([]);
      final cubit = build();
      await cubit.start();
      expect(live.hasListener, isTrue);

      await cubit.close();

      expect(live.hasListener, isFalse);
    });
  });

  group('보내기', () {
    blocTest<ChatCubit, ChatState>(
      '실패하면 실패를 돌려주고 목록은 그대로',
      setUp: () => when(
        () => chat.send('g1', '안녕'),
      ).thenAnswer((_) async => const Err(network)),
      build: build,
      seed: () => ChatState(status: ChatStatus.loaded, messages: [m1]),
      act: (cubit) async => expect(await cubit.send('안녕'), network),
      expect: () => [
        ChatState(status: ChatStatus.loaded, messages: [m1], isSending: true),
        ChatState(status: ChatStatus.loaded, messages: [m1]),
      ],
    );

    blocTest<ChatCubit, ChatState>(
      'group_closed 로 거부되면 꺼진 모닥으로 바꾼다',
      setUp: () => when(() => chat.send('g1', '안녕')).thenAnswer(
        (_) async =>
            const Err(Failure.validation(failureCode: FailureCode.groupClosed)),
      ),
      build: build,
      seed: () => ChatState(status: ChatStatus.loaded, messages: [m1]),
      act: (cubit) => cubit.send('안녕'),
      verify: (cubit) => expect(cubit.state.isGroupClosed, isTrue),
    );
  });

  blocTest<ChatCubit, ChatState>(
    '지우기 — 성공하면 목록에서 뺀다',
    setUp: () =>
        when(() => chat.delete('m2')).thenAnswer((_) async => const Ok(null)),
    build: build,
    seed: () => ChatState(status: ChatStatus.loaded, messages: [m2, m1]),
    act: (cubit) => cubit.delete('m2'),
    expect: () => [
      ChatState(status: ChatStatus.loaded, messages: [m1]),
    ],
  );

  test('차단 — 그 사람의 메시지를 숨기고, 실시간으로 와도 숨긴다', () async {
    stubHistory([m3, m2, m1]);
    when(() => safety.block('u2')).thenAnswer((_) async => const Ok(null));
    final cubit = build();
    addTearDown(cubit.close);
    await cubit.start();

    expect(await cubit.block('u2'), isNull);
    expect(cubit.state.messages, [m2]);
    expect(cubit.state.hiddenSenderIds, {'u2'});

    live.add(msg('m4', minute: 4));
    await pumpEventQueue();
    expect(cubit.state.messages, [m2]);
  });

  test('새로고침 — 지워진 메시지는 빠지고, 읽는 사이 온 메시지는 남는다', () async {
    stubHistory([m2, m1]);
    final cubit = build();
    addTearDown(cubit.close);
    await cubit.start();

    // 서버에서 m2 가 지워졌다. 다시 읽는 사이 m4 가 실시간으로 온다.
    final pending = Completer<Result<CursorPage<ChatMessage>>>();
    when(() => chat.history('g1')).thenAnswer((_) => pending.future);
    final refreshing = cubit.refresh();
    final m4 = msg('m4', minute: 4);
    live.add(m4);
    await pumpEventQueue();
    pending.complete(Ok(CursorPage(items: [m3, m1], nextCursor: 'c9')));
    await refreshing;

    expect(cubit.state.messages, [m4, m3, m1]);
    expect(cubit.state.nextCursor, 'c9');
  });
}
