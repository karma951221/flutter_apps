import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/chat/entity/conversation.dart';
import 'package:walk/domain/chat/repository/chat_history_repository.dart';
import 'package:walk/presentation/chat/cubit/chat_resume_cubit.dart';

import '../../../support/diary_fixtures.dart';

class _MockHistory extends Mock implements ChatHistoryRepository {}

final _t0 = DateTime(2026, 12, 16, 9);

Conversation _updated(String id, DateTime at) => Conversation(
  id: id,
  title: '대화 $id',
  titleEdited: false,
  createdAt: at,
  updatedAt: at,
  turnCount: 1,
);

void main() {
  late _MockHistory history;
  late StreamController<Conversation?> latest;
  late MutableClock clock;

  setUp(() {
    history = _MockHistory();
    latest = StreamController<Conversation?>.broadcast();
    clock = MutableClock(_t0);
    when(history.latest).thenAnswer((_) => latest.stream);
  });

  tearDown(() => latest.close());

  test('1시간 안의 최근 대화만 낸다 — 경계(딱 1시간)는 내지 않는다', () async {
    final cubit = ChatResumeCubit(history, clock);
    addTearDown(cubit.close);
    expect(cubit.state, isNull);

    final recent = _updated('a', _t0.subtract(const Duration(minutes: 59)));
    latest.add(recent);
    await pumpEventQueue();
    expect(cubit.state, recent);

    latest.add(_updated('b', _t0.subtract(const Duration(hours: 1))));
    await pumpEventQueue();
    expect(cubit.state, isNull);

    latest.add(null);
    await pumpEventQueue();
    expect(cubit.state, isNull);
  });

  test('권하는 동안 1시간이 지나면 저절로 거둔다', () {
    fakeAsync((async) {
      final cubit = ChatResumeCubit(history, clock);
      latest.add(_updated('a', _t0.subtract(const Duration(minutes: 50))));
      async.flushMicrotasks();
      expect(cubit.state, isNotNull);

      clock.advance(const Duration(minutes: 9));
      async.elapse(const Duration(minutes: 9));
      expect(cubit.state, isNotNull);

      clock.advance(const Duration(minutes: 1));
      async.elapse(const Duration(minutes: 1));
      expect(cubit.state, isNull);

      unawaited(cubit.close());
      async.flushMicrotasks();
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('목록을 읽지 못하면 카드를 띄우지 않는다', () async {
    when(history.latest).thenAnswer((_) => Stream.error(StateError('db')));
    final cubit = ChatResumeCubit(history, clock);
    addTearDown(cubit.close);
    await pumpEventQueue();
    expect(cubit.state, isNull);
  });
}
