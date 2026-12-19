import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/chat/chat_usage_log.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/entity/chat_usage_summary.dart';
import 'package:walk/domain/chat/repository/chat_usage_repository.dart';
import 'package:walk/presentation/settings/page/chat_usage_page.dart';
import 'package:walk/presentation/theme/walk_theme.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/fake_chat_history.dart';

ChatUsageDailyRow _row(
  DateTime date, {
  ChatVendor vendor = ChatVendor.anthropic,
  String model = 'claude-sonnet-5-5',
  ChatUsagePurpose purpose = ChatUsagePurpose.chat,
  int requests = 1,
  int input = 1000000,
  int output = 0,
}) => ChatUsageDailyRow(
  date: date,
  vendor: vendor,
  model: model,
  purpose: purpose,
  fastMode: false,
  requests: requests,
  inputTokens: input,
  outputTokens: output,
  cacheReadTokens: 0,
  cacheWriteTokens: 0,
);

void main() {
  late FakeChatUsageRepository usage;

  setUp(() {
    usage = FakeChatUsageRepository([
      // 이번 달 $3 = 오늘 물어보기 $2 + 12-14 일기 초안 $1.
      _row(DateTime(2026, 12, 17), requests: 3),
      _row(
        DateTime(2026, 12, 14),
        purpose: ChatUsagePurpose.diaryDraft,
        input: 500000,
      ),
      // 지난달 $2.
      _row(DateTime(2026, 11, 3), input: 400000, output: 120000),
    ]);
    getIt
      ..registerSingleton<Clock>(MutableClock(DateTime(2026, 12, 17, 9)))
      ..registerSingleton<ChatUsageRepository>(usage);
  });
  tearDown(() => getIt.reset());

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(800, 2400),
    double textScale = 1,
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: WalkTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const ChatUsagePage(),
      ),
    );
    await tester.pumpAndSettle();
  }

  String textOf(WidgetTester tester, String key) =>
      tester.widget<Text>(find.byKey(Key(key))).data!;

  String trailingOf(WidgetTester tester, String key) {
    final tile = tester.widget<AppListTile>(find.byKey(Key(key)));
    return (tile.trailing! as Text).data!;
  }

  int barCount(WidgetTester tester) => tester
      .widgetList(
        find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('usage-cost-bar-'),
        ),
      )
      .length;

  testWidgets('처음은 월 — 이번 달 추정 비용 · 지난달 · 차이 · 막대 13개', (tester) async {
    await pump(tester);

    expect(find.text('이번 달 추정 비용'), findsOneWidget);
    expect(textOf(tester, 'usage-cost-headline'), r'$3.00');
    expect(textOf(tester, 'usage-cost-previous'), r'지난달 $2.00');
    expect(textOf(tester, 'usage-cost-diff'), r'+$1.00');
    expect(barCount(tester), 13);
    expect(textOf(tester, 'usage-cost-selected-label'), '2026년 12월');
    expect(textOf(tester, 'usage-cost-chart-max'), r'$3.00');
  });

  testWidgets('고른 기간의 벤더별 · 기능별 · 모델별 줄', (tester) async {
    await pump(tester);

    expect(find.text('벤더별'), findsOneWidget);
    expect(find.text('기능별'), findsOneWidget);
    expect(find.text('모델별'), findsOneWidget);
    expect(trailingOf(tester, 'usage-cost-vendor-anthropic'), r'$3.00');
    expect(trailingOf(tester, 'usage-cost-feature-chat'), r'$2.00');
    expect(trailingOf(tester, 'usage-cost-feature-diary'), r'$1.00');
    expect(find.text('물어보기'), findsOneWidget);
    expect(find.text('일기 자동 생성'), findsOneWidget);
    expect(trailingOf(tester, 'usage-cost-model-claude-sonnet-5-5'), r'$3.00');
    expect(find.text('요청 4 · 입력 1,500,000 · 출력 0'), findsNWidgets(2));
  });

  testWidgets('일 · 주로 바꾸면 이번 기간 이름과 막대 수가 바뀐다', (tester) async {
    await pump(tester);

    await tester.tap(find.text('주'));
    await tester.pumpAndSettle();
    expect(find.text('이번 주 추정 비용'), findsOneWidget);
    expect(textOf(tester, 'usage-cost-headline'), r'$3.00');
    expect(textOf(tester, 'usage-cost-previous'), r'지난주 $0.00');
    expect(barCount(tester), 12);
    expect(textOf(tester, 'usage-cost-selected-label'), '12월 14일 – 12월 20일');

    await tester.tap(find.text('일'));
    await tester.pumpAndSettle();
    expect(find.text('오늘 추정 비용'), findsOneWidget);
    expect(textOf(tester, 'usage-cost-headline'), r'$2.00');
    expect(barCount(tester), 30);
  });

  testWidgets('막대를 누르면 그 기간 상세', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('usage-cost-bar-11')));
    await tester.pumpAndSettle();

    expect(textOf(tester, 'usage-cost-selected-label'), '2026년 11월');
    expect(textOf(tester, 'usage-cost-selected-total'), r'$2.00');
    expect(find.byKey(const Key('usage-cost-feature-diary')), findsNothing);
    // 맨 위 합계는 이번 달 그대로.
    expect(textOf(tester, 'usage-cost-headline'), r'$3.00');
  });

  testWidgets('빈 기간을 누르면 빈 안내', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('usage-cost-bar-0')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('usage-cost-empty-bucket')), findsOneWidget);
    expect(find.text('벤더별'), findsNothing);
  });

  testWidgets('가격을 모르는 모델은 — 와 각주', (tester) async {
    usage.rows.add(
      _row(
        DateTime(2026, 12, 16),
        vendor: ChatVendor.openai,
        model: 'gpt-5.6-sol',
        requests: 4,
      ),
    );
    await pump(tester);

    expect(trailingOf(tester, 'usage-cost-model-gpt-5.6-sol'), '—');
    expect(trailingOf(tester, 'usage-cost-vendor-openai'), '—');
    expect(textOf(tester, 'usage-cost-headline'), r'$3.00');
    expect(find.text('가격을 모르는 모델의 요청 4건은 금액에 넣지 않았어요(—로 표시).'), findsOneWidget);
  });

  testWidgets('단가를 모두 아는 기간에는 가격 모름 각주가 없다', (tester) async {
    await pump(tester);
    expect(find.byKey(const Key('usage-cost-unpriced-note')), findsNothing);
  });

  testWidgets('추정치 안내와 가격 기준일', (tester) async {
    await pump(tester);

    final note = find.byKey(const Key('usage-cost-estimate-note'));
    expect(note, findsOneWidget);
    expect(
      find.textContaining(
        '추정치예요. 실제 청구 금액은 각 벤더 콘솔에서 확인하세요. 가격 기준일 2026년 11월 3일',
      ),
      findsOneWidget,
    );
  });

  testWidgets('그래프 요약 · 막대마다 스크린 리더 글', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);

    expect(
      find.bySemanticsLabel(
        RegExp(r'^추정 비용 막대그래프, 기간 13개, 합계 \$5\.00, 가장 큰 기간 2026년 12월 \$3\.00$'),
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(r'2026년 11월, $2.00'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('기록이 없으면 빈 안내', (tester) async {
    usage.rows.clear();
    await pump(tester);

    expect(find.text('아직 사용 기록이 없어요'), findsOneWidget);
    expect(find.byKey(const Key('usage-cost-period')), findsOneWidget);
    expect(find.byKey(const Key('usage-cost-headline')), findsNothing);
  });

  testWidgets('읽기 실패면 오류 안내', (tester) async {
    usage.failDaily = true;
    await pump(tester);

    expect(find.text('사용량을 불러오지 못했어요'), findsOneWidget);
  });

  testWidgets('360dp · 글자 1.6배에서도 넘치지 않는다', (tester) async {
    usage.rows.add(
      _row(
        DateTime(2026, 12, 16),
        vendor: ChatVendor.openai,
        model: 'gpt-5.6-sol-2026-12-01',
        requests: 12345,
        input: 123456789,
      ),
    );
    await pump(tester, size: const Size(360, 3200), textScale: 1.6);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('일'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('오늘 추정 비용'), findsOneWidget);
  });

  testWidgets('사용량 기록 지우기는 확인 뒤에만', (tester) async {
    await pump(tester);

    Future<void> openClear() async {
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('사용량 기록 지우기'));
      await tester.pumpAndSettle();
    }

    await openClear();
    expect(find.text('사용량 기록을 모두 지울까요?'), findsOneWidget);
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(usage.deleteAllCalls, 0);

    await openClear();
    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: find.text('삭제')),
    );
    await tester.pumpAndSettle();
    expect(usage.deleteAllCalls, 1);
    expect(find.text('아직 사용 기록이 없어요'), findsOneWidget);
  });

  testWidgets('지우기가 실패하면 오류 스낵바', (tester) async {
    usage.failDeleteAll = true;
    await pump(tester);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('사용량 기록 지우기'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: find.text('삭제')),
    );
    await tester.pumpAndSettle();

    expect(find.text('사용량 기록을 지우지 못했어요'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets("위키 절은 고른 기간 기준 — 평균 색인 · 'n / m'", (tester) async {
    usage.wiki = const ChatUsageWikiStats(
      questions: 12,
      avgIndexNotes: 23.5,
      avgIndexChars: 1234,
      questionsWithReadWiki: 5,
    );
    await pump(tester);

    expect(find.text('위키'), findsOneWidget);
    expect(trailingOf(tester, 'chat-usage-wiki-index'), '23.5개 · 1,234자');
    expect(trailingOf(tester, 'chat-usage-wiki-read'), '5 / 12');
  });

  testWidgets('위키 질문이 없으면 위키 절이 없다', (tester) async {
    await pump(tester);
    expect(find.text('위키'), findsNothing);
  });
}
