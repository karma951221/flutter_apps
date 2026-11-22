import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/chat/entity/chat_message.dart';
import 'package:modak/domain/chat/policy/message_policy.dart';
import 'package:modak/domain/group/entity/group.dart';
import 'package:modak/presentation/chat/cubit/chat_cubit.dart';
import 'package:modak/presentation/chat/page/chat_page.dart';

import '../../../support/mocks.dart';
import '../../../support/pump_app.dart';

ChatMessage msg(
  String id, {
  String? sender = 'u2',
  bool mine = false,
  MessageKind kind = MessageKind.text,
  String? body,
}) => ChatMessage(
  id: id,
  groupId: 'g1',
  senderId: sender,
  kind: kind,
  body: body ?? '본문 $id',
  createdAt: DateTime(2026, 11, 22, 12),
  senderNickname: sender == null ? null : '가람',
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
  late List<String> openedUsers;

  setUp(() {
    chat = MockChatUseCase();
    groups = MockGroupUseCase();
    safety = MockSafetyUseCase();
    live = StreamController<ChatMessage>();
    openedUsers = [];
    when(() => chat.watch('g1')).thenAnswer((_) => live.stream);
    when(() => chat.markRead('g1')).thenAnswer((_) async => const Ok(null));
    when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(groupOf()));
    when(() => chat.history('g1')).thenAnswer(
      (_) async => Ok(
        CursorPage(
          items: [
            msg('m3', sender: 'me', mine: true, body: '내 메시지'),
            msg('m2', body: '남의 메시지'),
            msg(
              'm1',
              sender: null,
              kind: MessageKind.system,
              body: '가람님이 곁에 앉았어요',
            ),
          ],
        ),
      ),
    );
    getIt.registerFactoryParam<ChatCubit, String, dynamic>(
      (id, _) => ChatCubit(chat, groups, safety, id),
    );
  });
  tearDown(() async {
    await getIt.reset();
    unawaited(live.close());
  });

  Future<void> pump(WidgetTester tester) =>
      pumpApp(tester, ChatPage(groupId: 'g1', onOpenUser: openedUsers.add));

  AppButton sendButton(WidgetTester tester) =>
      tester.widget<AppButton>(find.byKey(const Key('chat-send')));

  testWidgets('내 · 남의 · 시스템 메시지를 그린다', (tester) async {
    await pump(tester);

    expect(find.text('내 메시지'), findsOneWidget);
    expect(find.text('남의 메시지'), findsOneWidget);
    expect(find.text('가람님이 곁에 앉았어요'), findsOneWidget);

    await tester.tap(find.byKey(const Key('message-avatar-m2')));
    expect(openedUsers, ['u2']);
  });

  testWidgets('보내기는 비었거나 공백뿐이거나 1000자를 넘으면 막힌다', (tester) async {
    await pump(tester);
    expect(sendButton(tester).onPressed, isNull);

    await tester.enterText(find.byKey(const Key('chat-input')), '   ');
    await tester.pump();
    expect(sendButton(tester).onPressed, isNull);

    await tester.enterText(find.byKey(const Key('chat-input')), '안녕');
    await tester.pump();
    expect(sendButton(tester).onPressed, isNotNull);

    await tester.enterText(
      find.byKey(const Key('chat-input')),
      'a' * (MessagePolicy.maxLength + 1),
    );
    await tester.pump();
    expect(sendButton(tester).onPressed, isNull);
  });

  testWidgets('보내면 입력을 비우고, 실패하면 글을 남긴 채 알린다', (tester) async {
    when(() => chat.send('g1', '안녕')).thenAnswer(
      (_) async => Ok(msg('m9', sender: 'me', mine: true, body: '안녕')),
    );
    when(() => chat.send('g1', '실패')).thenAnswer(
      (_) async => const Err(
        Failure.network(failureCode: FailureCode.networkUnavailable),
      ),
    );
    await pump(tester);

    await tester.enterText(find.byKey(const Key('chat-input')), '안녕');
    await tester.pump();
    await tester.tap(find.byKey(const Key('chat-send')));
    await tester.pumpAndSettle();
    expect(find.text('안녕'), findsOneWidget); // 목록에만
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('chat-input')))
          .controller!
          .text,
      isEmpty,
    );

    await tester.enterText(find.byKey(const Key('chat-input')), '실패');
    await tester.pump();
    await tester.tap(find.byKey(const Key('chat-send')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('chat-input')))
          .controller!
          .text,
      '실패',
    );
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('꺼진 모닥은 입력창 대신 안내 띠', (tester) async {
    when(
      () => groups.fetch('g1'),
    ).thenAnswer((_) async => Ok(groupOf(closed: true)));
    await pump(tester);

    expect(find.byKey(const Key('chat-closed-banner')), findsOneWidget);
    expect(find.byKey(const Key('chat-input')), findsNothing);
  });

  testWidgets('내 메시지를 길게 누르면 확인 뒤 지운다', (tester) async {
    when(() => chat.delete('m3')).thenAnswer((_) async => const Ok(null));
    await pump(tester);

    await tester.longPress(find.text('내 메시지'));
    await tester.pumpAndSettle();
    expect(find.text('메시지를 지울까요?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, '지우기'));
    await tester.pumpAndSettle();

    verify(() => chat.delete('m3')).called(1);
    expect(find.text('내 메시지'), findsNothing);
  });

  testWidgets('남의 메시지를 길게 누르면 신고 · 차단, 차단하면 그 사람 메시지를 숨긴다', (tester) async {
    when(() => safety.block('u2')).thenAnswer((_) async => const Ok(null));
    await pump(tester);

    await tester.longPress(find.text('남의 메시지'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('message-report')), findsOneWidget);
    await tester.tap(find.byKey(const Key('message-block')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '차단하기'));
    await tester.pumpAndSettle();

    verify(() => safety.block('u2')).called(1);
    expect(find.text('남의 메시지'), findsNothing);
    expect(find.text('차단했어요'), findsOneWidget);
  });
}
