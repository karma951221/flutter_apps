import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/data/chat/supabase_chat_repository.dart';
import 'package:modak/data/common/keyset_cursor.dart';
import 'package:modak/domain/chat/entity/chat_message.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/fakes.dart';
import '../../support/mocks.dart';

Map<String, dynamic> _row(
  String id, {
  String? senderId = 'u1',
  String kind = 'text',
  String createdAt = '2026-11-22T09:00:00+00:00',
}) => {
  'id': id,
  'group_id': 'g1',
  'sender_id': senderId,
  'kind': kind,
  'body': '안녕 $id',
  'created_at': createdAt,
  'sender_nickname': senderId == null ? null : '모닥이',
  'sender_avatar_url': null,
};

void main() {
  late MockChatGateway gateway;
  late SupabaseChatRepository repository;

  setUpAll(
    () => registerFallbackValue(KeysetCursor(at: DateTime(2026), id: '')),
  );

  setUp(() {
    gateway = MockChatGateway();
    repository = SupabaseChatRepository(gateway);
    when(() => gateway.currentUserId).thenReturn('me');
    when(() => gateway.rpc(any(), any())).thenAnswer((_) async => null);
  });

  group('history', () {
    test('행을 옮기고 내 메시지를 표시한다 — 시스템 메시지는 보낸 이 없음', () async {
      when(
        () => gateway.fetchMessages(groupId: 'g1', limit: 31, before: null),
      ).thenAnswer(
        (_) async => [
          _row('m2', senderId: 'me'),
          _row('m1', senderId: null, kind: 'system'),
        ],
      );

      final page = valueOf(await repository.history('g1'));

      expect(page.items, [
        ChatMessage(
          id: 'm2',
          groupId: 'g1',
          senderId: 'me',
          kind: MessageKind.text,
          body: '안녕 m2',
          createdAt: DateTime.utc(2026, 11, 22, 9).toLocal(),
          senderNickname: '모닥이',
          isMine: true,
        ),
        ChatMessage(
          id: 'm1',
          groupId: 'g1',
          kind: MessageKind.system,
          body: '안녕 m1',
          createdAt: DateTime.utc(2026, 11, 22, 9).toLocal(),
        ),
      ]);
      expect(page.nextCursor, isNull);
    });

    test('깨진 커서는 messageCursorInvalid', () async {
      expect(
        codeOf(await repository.history('g1', cursor: '%%')),
        FailureCode.messageCursorInvalid,
      );
    });

    test('비멤버(42501)는 forbiddenOrDeleted', () async {
      when(
        () => gateway.fetchMessages(
          groupId: any(named: 'groupId'),
          limit: any(named: 'limit'),
          before: any(named: 'before'),
        ),
      ).thenThrow(const PostgrestException(message: 'denied', code: '42501'));

      expect(
        codeOf(await repository.history('g1')),
        FailureCode.forbiddenOrDeleted,
      );
    });
  });

  group('send', () {
    test('넣은 뒤 보기에서 다시 읽어 돌려준다', () async {
      when(
        () => gateway.insertMessage(groupId: 'g1', body: '안녕'),
      ).thenAnswer((_) async => 'm9');
      when(
        () => gateway.fetchMessage('m9'),
      ).thenAnswer((_) async => _row('m9', senderId: 'me'));

      final message = valueOf(await repository.send('g1', '안녕'));

      expect(message.id, 'm9');
      expect(message.isMine, isTrue);
    });

    test('닫힌 모닥 · 비멤버의 insert 는 RLS 거부(42501)', () async {
      when(
        () => gateway.insertMessage(
          groupId: any(named: 'groupId'),
          body: any(named: 'body'),
        ),
      ).thenThrow(const PostgrestException(message: 'rls', code: '42501'));

      expect(
        codeOf(await repository.send('g1', '안녕')),
        FailureCode.forbiddenOrDeleted,
      );
    });
  });

  test('delete · markRead RPC 파라미터', () async {
    await repository.delete('m1');
    await repository.markRead('g1');

    verifyInOrder([
      () => gateway.rpc('modak_delete_message', {'p_message_id': 'm1'}),
      () => gateway.rpc('modak_mark_read', {'p_group_id': 'g1'}),
    ]);
  });

  group('watch', () {
    test('insert id 로 보기를 다시 읽어 흘리고, 보기에서 빠진 행은 건너뛴다', () async {
      when(
        () => gateway.insertedMessageIds('g1'),
      ).thenAnswer((_) => Stream.fromIterable(['m1', 'blocked', 'm2']));
      when(
        () => gateway.fetchMessage('m1'),
      ).thenAnswer((_) async => _row('m1'));
      when(() => gateway.fetchMessage('blocked')).thenAnswer((_) async => null);
      when(
        () => gateway.fetchMessage('m2'),
      ).thenAnswer((_) async => _row('m2', senderId: 'me'));

      final messages = await repository.watch('g1').toList();

      expect(messages.map((m) => m.id), ['m1', 'm2']);
      expect(messages.map((m) => m.isMine), [false, true]);
    });

    test('다시 읽기가 실패하면 Failure 오류를 흘리고 이어 간다', () async {
      when(
        () => gateway.insertedMessageIds('g1'),
      ).thenAnswer((_) => Stream.fromIterable(['m1', 'm2']));
      when(() => gateway.fetchMessage('m1')).thenThrow(TimeoutException('t'));
      when(
        () => gateway.fetchMessage('m2'),
      ).thenAnswer((_) async => _row('m2'));

      final events = <Object>[];
      final done = Completer<void>();
      // asFuture 는 첫 오류에서 구독을 끊으므로 onDone 으로 끝을 기다린다.
      repository
          .watch('g1')
          .listen(events.add, onError: events.add, onDone: done.complete);
      await done.future;

      expect(events, hasLength(2));
      expect(
        events.first,
        isA<Failure>().having(
          (f) => f.failureCode,
          'code',
          FailureCode.networkUnavailable,
        ),
      );
      expect((events.last as ChatMessage).id, 'm2');
    });

    test('구독을 끊으면 게이트웨이 스트림도 끊긴다', () async {
      var cancelled = false;
      final source = StreamController<String>(onCancel: () => cancelled = true);
      when(
        () => gateway.insertedMessageIds('g1'),
      ).thenAnswer((_) => source.stream);

      final subscription = repository.watch('g1').listen((_) {});
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(cancelled, isTrue);
    });
  });
}
