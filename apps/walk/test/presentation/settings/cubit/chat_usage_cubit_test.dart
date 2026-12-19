import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/chat_usage_log.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/entity/chat_usage_summary.dart';
import 'package:walk/domain/chat/usage_cost/chat_usage_period.dart';
import 'package:walk/presentation/settings/cubit/chat_usage_cubit.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/fake_chat_history.dart';

/// claude-sonnet-5-5 입력 100만 토큰 = $2.
ChatUsageDailyRow _row(DateTime date, {int input = 1000000}) =>
    ChatUsageDailyRow(
      date: date,
      vendor: ChatVendor.anthropic,
      model: 'claude-sonnet-5-5',
      purpose: ChatUsagePurpose.chat,
      fastMode: false,
      requests: 1,
      inputTokens: input,
      outputTokens: 0,
      cacheReadTokens: 0,
      cacheWriteTokens: 0,
    );

void main() {
  late MutableClock clock;
  late FakeChatUsageRepository usage;
  late ChatUsageCubit cubit;

  setUp(() {
    clock = MutableClock(DateTime(2026, 12, 17, 9)); // 목요일.
    usage = FakeChatUsageRepository([
      _row(DateTime(2026, 12, 17)),
      _row(DateTime(2026, 12, 14), input: 500000),
      _row(DateTime(2026, 11, 3)),
      _row(DateTime(2025, 12, 1)),
    ]);
    cubit = ChatUsageCubit(usage, clock);
  });
  tearDown(() => cubit.close());

  test('처음은 월 13개, 이번 달을 고른다 · 세 단위를 덮는 범위를 한 번 읽는다', () async {
    await cubit.load();

    final s = cubit.state;
    expect(s.loading, isFalse);
    expect(s.period, ChatUsagePeriod.month);
    expect(s.buckets, hasLength(13));
    expect(s.selected, 12);
    expect(s.current!.total.knownUsd, closeTo(3, 1e-9));
    expect(s.previous!.total.knownUsd, closeTo(2, 1e-9));
    expect(s.buckets.first.total.knownUsd, closeTo(2, 1e-9));
    expect(usage.reads, [(DateTime(2025, 12), DateTime(2026, 12, 18))]);
    expect(usage.wikiReads.last, (DateTime(2026, 12), DateTime(2027)));
  });

  test('단위를 바꾸면 다시 읽지 않고 막대만 새로 묶는다', () async {
    await cubit.load();
    cubit.setPeriod(ChatUsagePeriod.week);

    expect(cubit.state.period, ChatUsagePeriod.week);
    expect(cubit.state.buckets, hasLength(12));
    expect(cubit.state.selected, 11);
    expect(cubit.state.current!.start, DateTime(2026, 12, 14));
    expect(cubit.state.current!.total.knownUsd, closeTo(3, 1e-9));
    expect(usage.reads, hasLength(1));

    cubit.setPeriod(ChatUsagePeriod.day);
    expect(cubit.state.buckets, hasLength(30));
    expect(cubit.state.current!.total.knownUsd, closeTo(2, 1e-9));
    expect(cubit.state.previous!.total.knownUsd, 0);
  });

  test('select 는 막대를 고르고 그 기간 위키를 읽는다', () async {
    usage.wiki = const ChatUsageWikiStats(
      questions: 2,
      avgIndexNotes: 1,
      avgIndexChars: 10,
      questionsWithReadWiki: 1,
    );
    await cubit.load();
    cubit.select(11);
    await pumpEventQueue();

    expect(cubit.state.selected, 11);
    expect(cubit.state.selectedBucket!.start, DateTime(2026, 11));
    expect(usage.wikiReads.last, (DateTime(2026, 11), DateTime(2026, 12)));
    expect(cubit.state.wiki.questions, 2);
  });

  test('범위 밖 select 는 무시한다', () async {
    await cubit.load();
    cubit.select(99);
    cubit.select(-1);
    expect(cubit.state.selected, 12);
  });

  test('단위를 바꾸면 고른 막대는 이번 기간으로 돌아간다', () async {
    await cubit.load();
    cubit.select(3);
    cubit.setPeriod(ChatUsagePeriod.week);
    expect(cubit.state.selected, 11);
  });

  test('읽기 실패는 failed · 빈 막대', () async {
    usage.failDaily = true;
    await cubit.load();

    expect(cubit.state.failed, isTrue);
    expect(cubit.state.loading, isFalse);
    expect(cubit.state.buckets, isEmpty);
  });

  test('clear 는 지우고 다시 읽는다', () async {
    await cubit.load();
    await cubit.clear();

    expect(usage.deleteAllCalls, 1);
    expect(usage.reads, hasLength(2));
    expect(cubit.state.hasUsage, isFalse);
  });
}
