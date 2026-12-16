import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/memory/auto_memory.dart';
import 'package:walk/domain/chat/memory/chat_memorizer.dart';
import 'package:walk/domain/chat/memory/diary_memorizer.dart';
import 'package:walk/domain/chat/memory/memory_notices.dart';
import 'package:walk/domain/chat/memory/taste_profiler.dart';

import '../../../support/fake_chat_settings.dart';

class _Chat extends Mock implements ChatMemorizer {}

class _Diary extends Mock implements DiaryMemorizer {}

class _Taste extends Mock implements TasteProfiler {}

void main() {
  late _Chat chat;
  late _Diary diary;
  late _Taste taste;
  late MemoryNotices notices;
  late FakeChatSettings settings;
  late AutoMemory auto;
  final calls = <String>[];

  bool unlocked() => true;

  setUp(() {
    calls.clear();
    chat = _Chat();
    diary = _Diary();
    taste = _Taste();
    notices = MemoryNotices();
    settings = FakeChatSettings('sk-ant-test')
      ..consentedVendor = ChatVendor.anthropic;
    auto = AutoMemory(chat, diary, taste, notices, settings);
    when(
      () => chat.run(
        canRun: any(named: 'canRun'),
        force: any(named: 'force'),
      ),
    ).thenAnswer((_) async {
      calls.add('chat');
      notices.report(const MemorizeOutcome(created: 1));
    });
    when(
      () => diary.run(
        canRun: any(named: 'canRun'),
        force: any(named: 'force'),
      ),
    ).thenAnswer((_) async {
      calls.add('diary');
      notices.report(const MemorizeOutcome(updated: 2));
    });
    when(
      () => taste.run(
        canRun: any(named: 'canRun'),
        force: any(named: 'force'),
      ),
    ).thenAnswer((_) async => calls.add('taste'));
  });

  test('앱이 앞에 오면 일기 자동 기억 다음 취향 프로필(하루 · 주 규칙은 각자)', () async {
    await auto.onAppActive(canRun: unlocked);

    expect(calls, ['diary', 'taste']);
    verify(() => diary.run(canRun: unlocked)).called(1);
    verify(() => taste.run(canRun: unlocked)).called(1);
    verifyNever(
      () => chat.run(
        canRun: any(named: 'canRun'),
        force: any(named: 'force'),
      ),
    );
  });

  test('돌고 있는 동안 다시 불러도 한 번만 돈다', () async {
    await Future.wait([
      auto.onAppActive(canRun: unlocked),
      auto.onAppActive(canRun: unlocked),
    ]);

    expect(calls, ['diary', 'taste']);
  });

  test('지금 정리는 대화(force) · 일기(force)를 돌리고 모인 결과를 꺼낸다', () async {
    final result = await auto.memorizeNow(canRun: unlocked);

    expect(
      result,
      const MemorizeNowResult.done(MemorizeOutcome(created: 1, updated: 2)),
    );
    expect(calls, ['chat', 'diary']);
    verify(() => chat.run(canRun: unlocked, force: true)).called(1);
    verify(() => diary.run(canRun: unlocked, force: true)).called(1);
    // 꺼냈으니 셸은 같은 결과를 다시 알리지 않는다.
    expect(notices.pending.isEmpty, isTrue);
  });

  test('키 · 동의가 없으면 지금 정리는 돌지 않는다', () async {
    settings.consentedVendor = null;

    final result = await auto.memorizeNow(canRun: unlocked);

    expect(result, const MemorizeNowResult.unavailable());
    expect(calls, isEmpty);
  });

  group('MemoryNotices', () {
    test('결과를 더해 두고 take 가 꺼내며 비운다, 빈 결과는 알리지 않는다', () async {
      final changes = <void>[];
      final sub = notices.changes.listen(changes.add);

      notices
        ..report(MemorizeOutcome.none)
        ..report(const MemorizeOutcome(created: 1))
        ..report(const MemorizeOutcome(created: 2, updated: 1));
      await Future<void>.delayed(Duration.zero);

      expect(changes, hasLength(2));
      expect(notices.pending.total, 4);
      expect(notices.take(), const MemorizeOutcome(created: 3, updated: 1));
      expect(notices.take(), MemorizeOutcome.none);
      await sub.cancel();
    });
  });
}
