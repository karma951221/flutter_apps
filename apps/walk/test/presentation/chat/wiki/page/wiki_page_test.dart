import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/chat/entity/wiki_note.dart';
import 'package:walk/domain/chat/memory/auto_memory.dart';
import 'package:walk/domain/chat/memory/memory_notices.dart';
import 'package:intl/intl.dart';
import 'package:walk/domain/chat/chat_history_settings.dart';
import 'package:walk/domain/lock/lock_config.dart';
import 'package:walk/presentation/chat/wiki/open_wiki.dart';
import 'package:walk/presentation/chat/wiki/page/wiki_note_edit_page.dart';
import 'package:walk/presentation/chat/wiki/page/wiki_note_page.dart';
import 'package:walk/presentation/chat/wiki/page/wiki_page.dart';
import 'package:walk/presentation/lock/widget/lock_secret_input.dart';

import '../../../../support/fake_wiki_repository.dart';
import '../wiki_harness.dart';

class _MockAutoMemory extends Mock implements AutoMemory {}

void main() {
  late WikiHarness h;

  setUp(() => h = WikiHarness());
  tearDown(() => h.tearDown());

  Finder row(int id) => find.byKey(Key('wiki-note-$id'));
  final appBarMenu = find.descendant(
    of: find.byType(AppBar),
    matching: find.byIcon(Icons.more_vert),
  );

  testWidgets('최근 순 행 — 제목 · 요약', (tester) async {
    await h.setUp(
      notes: [
        wikiNote(2, title: '출근 알람', summary: '평일 07:00 기상'),
        wikiNote(1, title: '수면 패턴', summary: '주말은 늦게'),
      ],
    );
    await h.pump(tester, openWikiPage);

    expect(find.widgetWithText(AppBar, '위키'), findsOneWidget);
    expect(
      tester.getTopLeft(row(2)).dy,
      lessThan(tester.getTopLeft(row(1)).dy),
    );
    final date = DateFormat.yMMMd('ko').format(wikiNote(2).updatedAt);
    expect(
      find.descendant(of: row(2), matching: find.text('출근 알람')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row(2), matching: find.text('평일 07:00 기상\n$date 수정')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('wiki-not-indexed')), findsNothing);
    expect(find.byIcon(Icons.visibility_off_outlined), findsNothing);
  });

  testWidgets('빈 상태 문구', (tester) async {
    await h.setUp();
    await h.pump(tester, openWikiPage);

    expect(
      find.widgetWithText(
        AppPlaceholder,
        '대화에서 [위키로 정리]를 누르면 남길 내용을 골라 저장할 수 있어요',
      ),
      findsOneWidget,
    );
  });

  testWidgets('벤더 이름이 든 안내', (tester) async {
    await h.setUp(notes: [wikiNote(1)]);
    await h.pump(tester, openWikiPage);

    expect(
      find.text(
        '위키 색인(제목 · 요약)은 질문할 때마다, 본문은 모델이 필요할 때 Claude로 보내져요. '
        '임시 대화에는 보내지 않아요.',
      ),
      findsOneWidget,
    );
  });

  testWidgets("색인 밖 메모가 있으면 'n개' 행과 행 표시", (tester) async {
    await h.setUp(
      notes: [for (var id = 51; id >= 1; id--) wikiNote(id)],
      size: WikiIndexSize.small,
    );
    await h.pump(tester, openWikiPage);

    expect(
      find.descendant(
        of: find.byKey(const Key('wiki-not-indexed')),
        matching: find.text('색인에 안 실린 메모 1개 · 색인 크기 바꾸기'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: row(51),
        matching: find.byIcon(Icons.visibility_off_outlined),
      ),
      findsNothing,
    );
    await tester.scrollUntilVisible(row(1), 200);
    final hidden = find.descendant(
      of: row(1),
      matching: find.byIcon(Icons.visibility_off_outlined),
    );
    expect(hidden, findsOneWidget);
    expect(tester.widget<Icon>(hidden).semanticLabel, '색인에 안 실림');
  });

  testWidgets("'색인에 안 실린 메모' 행을 누르면 크기 시트, '크게'를 고르면 행이 사라진다", (tester) async {
    await h.setUp(
      notes: [for (var id = 51; id >= 1; id--) wikiNote(id)],
      size: WikiIndexSize.small,
    );
    await h.pump(tester, openWikiPage);

    await tester.tap(find.byKey(const Key('wiki-not-indexed')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wiki-size-large')), findsOneWidget);
    expect(find.textContaining('지금 위키 51개'), findsOneWidget);

    await tester.tap(find.byKey(const Key('wiki-size-large')));
    await tester.pumpAndSettle();

    expect(h.settings.wikiIndexSize, WikiIndexSize.large);
    expect(find.byKey(const Key('wiki-not-indexed')), findsNothing);
    expect(find.byIcon(Icons.visibility_off_outlined), findsNothing);
  });

  testWidgets('행을 누르면 그 메모 화면', (tester) async {
    await h.setUp(
      notes: [wikiNote(1, title: '수면 패턴', summary: '주말은 늦게')],
    );
    await h.pump(tester, openWikiPage);

    await tester.tap(row(1));
    await tester.pumpAndSettle();
    expect(find.byType(WikiNotePage), findsOneWidget);
    expect(find.widgetWithText(AppBar, '수면 패턴'), findsOneWidget);
  });

  testWidgets('모두 지우기는 확인 뒤에만, 취소면 그대로', (tester) async {
    await h.setUp(notes: [wikiNote(2), wikiNote(1)]);
    await h.pump(tester, openWikiPage);

    await tester.tap(appBarMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('위키 모두 지우기'));
    await tester.pumpAndSettle();
    expect(find.text('위키를 모두 지울까요?'), findsOneWidget);
    expect(find.text('메모 2개를 지워요. 대화와 사용량 기록은 남아요.'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, '취소'));
    await tester.pumpAndSettle();
    expect(h.wiki.deleteAllCalls, 0);
    expect(row(2), findsOneWidget);

    await tester.tap(appBarMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('위키 모두 지우기'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, '모두 지우기'));
    await tester.pumpAndSettle();

    expect(h.wiki.deleteAllCalls, 1);
    expect(row(2), findsNothing);
    expect(row(1), findsNothing);
  });

  testWidgets('모두 지우기가 실패하면 스낵바, 목록은 그대로', (tester) async {
    await h.setUp(notes: [wikiNote(1)]);
    h.wiki.failWrites = true;
    await h.pump(tester, openWikiPage);

    await tester.tap(appBarMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('위키 모두 지우기'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, '모두 지우기'));
    await tester.pumpAndSettle();

    expect(find.text('메모를 지우지 못했어요'), findsOneWidget);
    expect(row(1), findsOneWidget);
  });

  testWidgets('메모가 없으면 ⋮ 항목 없음', (tester) async {
    await h.setUp();
    await h.pump(tester, openWikiPage);

    expect(appBarMenu, findsNothing);
  });

  testWidgets('목록을 읽지 못하면 오류 안내', (tester) async {
    await h.setUp(notes: [wikiNote(1)]);
    h.wiki.failList = true;
    await h.pump(tester, openWikiPage);

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      find.widgetWithText(AppPlaceholder, '위키를 불러오지 못했어요'),
      findsOneWidget,
    );
  });

  testWidgets('잠겨 있으면 목록이 트리에 없다', (tester) async {
    await h.setUp(notes: [wikiNote(1)]);
    await h.lockRepo.setSecret(LockMethod.pin, '1234');
    await h.lockRepo.saveConfig(const LockConfig(enabled: true));
    h.lock.start();
    await h.pump(tester, openWikiPage);

    expect(find.byType(LockSecretInput), findsOneWidget);
    expect(find.byType(WikiPage), findsNothing);
    expect(row(1), findsNothing);

    await h.lock.submit('1234');
    await tester.pumpAndSettle();
    expect(row(1), findsOneWidget);
  });

  testWidgets('[추가] → 빈 새 메모 편집, 저장하면 목록에 보인다', (tester) async {
    await h.setUp(notes: [wikiNote(1)]);
    await h.pump(tester, openWikiPage);

    await tester.tap(find.byKey(const Key('wiki-add')));
    await tester.pumpAndSettle();
    expect(find.byType(WikiNoteEditPage), findsOneWidget);
    expect(find.text('새 메모'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('wiki-edit-title')), '새 제목');
    await tester.enterText(find.byKey(const Key('wiki-edit-summary')), '새 요약');
    await tester.tap(find.byKey(const Key('wiki-edit-save')));
    await tester.pumpAndSettle();

    expect(find.byType(WikiNoteEditPage), findsNothing);
    expect(row(2), findsOneWidget);
    expect(h.wiki.created.single.sourceConversationId, isNull);
  });

  group('검색', () {
    final searchField = find.byKey(const Key('wiki-search-field'));

    Future<void> search(WidgetTester tester, String text) async {
      await tester.enterText(searchField, text);
      // 디바운스(300ms) 뒤 구독.
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
    }

    testWidgets('앱바 검색 아이콘 → 검색칸, 제목 · 본문에 든 메모만', (tester) async {
      await h.setUp(
        notes: [
          wikiNote(3, title: '출근 알람'),
          wikiNote(2, title: '수면', body: '알람 없이 일어나기'),
          wikiNote(1, title: '산책'),
        ],
      );
      await h.pump(tester, openWikiPage);
      expect(searchField, findsNothing);

      await tester.tap(find.byKey(const Key('wiki-search')));
      await tester.pumpAndSettle();
      expect(searchField, findsOneWidget);
      expect(find.text('제목 · 요약 · 본문에서 찾기'), findsOneWidget);

      await search(tester, '알람');

      expect(row(3), findsOneWidget);
      expect(row(2), findsOneWidget);
      expect(row(1), findsNothing);
    });

    testWidgets('맞는 메모가 없으면 안내, 닫으면 전체 목록', (tester) async {
      await h.setUp(notes: [wikiNote(1, title: '산책')]);
      await h.pump(tester, openWikiPage);
      await tester.tap(find.byKey(const Key('wiki-search')));
      await tester.pumpAndSettle();

      await search(tester, '없는말');

      expect(
        find.widgetWithText(AppPlaceholder, "'없는말'에 맞는 메모가 없어요"),
        findsOneWidget,
      );
      expect(row(1), findsNothing);

      await tester.tap(find.byKey(const Key('wiki-search-close')));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(searchField, findsNothing);
      expect(row(1), findsOneWidget);
    });

    testWidgets('검색 중 뒤로가기는 검색만 닫는다', (tester) async {
      await h.setUp(notes: [wikiNote(1, title: '산책')]);
      await h.pump(tester, openWikiPage);
      await tester.tap(find.byKey(const Key('wiki-search')));
      await tester.pumpAndSettle();
      await search(tester, '없는말');

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      await navigator.maybePop();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.byType(WikiPage), findsOneWidget);
      expect(searchField, findsNothing);
      expect(row(1), findsOneWidget);
    });
  });

  testWidgets('끝까지 스크롤하면 다음 쪽을 읽고, 다 읽으면 끝 표시', (tester) async {
    await h.setUp(notes: [for (var id = 45; id >= 1; id--) wikiNote(id)]);
    await h.pump(tester, openWikiPage);

    // 첫 쪽은 30개 — 31번째(id 15)는 아직 없다.
    expect(h.wiki.watchNotesCalls, contains(('', 31)));
    expect(find.text('모두 확인했습니다'), findsNothing);

    await tester.scrollUntilVisible(row(1), 300);
    await tester.pumpAndSettle();

    expect(row(1), findsOneWidget);
    expect(h.wiki.watchNotesCalls, contains(('', 61)));
    await tester.scrollUntilVisible(find.text('모두 확인했습니다'), 300);
    expect(find.text('모두 확인했습니다'), findsOneWidget);
  });

  group('지금 정리 · 고정 메모(2026-12-16)', () {
    late _MockAutoMemory auto;
    late Completer<MemorizeNowResult> pending;

    Future<void> setUpAuto() async {
      await h.setUp(notes: [wikiNote(1, title: '수면 패턴')]);
      auto = _MockAutoMemory();
      pending = Completer();
      when(
        () => auto.memorizeNow(canRun: any(named: 'canRun')),
      ).thenAnswer((_) => pending.future);
      getIt.registerSingleton<AutoMemory>(auto);
    }

    Future<void> tapMemorizeNow(WidgetTester tester) async {
      await tester.tap(appBarMenu);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('wiki-memorize-now')));
      await tester.pump();
    }

    testWidgets('⋮ [지금 정리] — 도는 동안 안내 띠, 끝나면 남긴 수 스낵바', (tester) async {
      await setUpAuto();
      await h.pump(tester, openWikiPage);

      await tapMemorizeNow(tester);
      expect(find.byKey(const Key('wiki-memorizing')), findsOneWidget);
      final canRun =
          verify(
                () => auto.memorizeNow(canRun: captureAny(named: 'canRun')),
              ).captured.single
              as bool Function();
      expect(canRun(), isTrue);

      pending.complete(
        const MemorizeNowResult.done(MemorizeOutcome(created: 1, updated: 1)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wiki-memorizing')), findsNothing);
      expect(find.text('위키에 2개 기억했어요'), findsOneWidget);
    });

    testWidgets('새로 기억할 것이 없거나 · AI 연결이 없으면 그 안내', (tester) async {
      await setUpAuto();
      await h.pump(tester, openWikiPage);

      await tapMemorizeNow(tester);
      pending.complete(const MemorizeNowResult.done(MemorizeOutcome.none));
      await tester.pumpAndSettle();
      expect(find.text('새로 기억할 내용이 없어요'), findsOneWidget);

      when(
        () => auto.memorizeNow(canRun: any(named: 'canRun')),
      ).thenAnswer((_) async => const MemorizeNowResult.unavailable());
      await tapMemorizeNow(tester);
      await tester.pumpAndSettle();
      expect(
        find.text('물어보기 설정에서 AI를 연결하고 보내기에 동의하면 정리할 수 있어요'),
        findsOneWidget,
      );
    });

    testWidgets('내 취향 메모는 맨 위에 고정 표시로', (tester) async {
      await h.setUp(
        notes: [
          WikiNote(
            id: 9,
            title: '내 취향',
            summary: '라떼와 러닝',
            body: '',
            createdAt: DateTime(2026, 10, 1),
            updatedAt: DateTime(2026, 10, 1),
            autoMemory: true,
            kind: WikiNoteKind.tasteProfile,
          ),
          wikiNote(1, title: '수면 패턴'),
        ],
      );
      await h.pump(tester, openWikiPage);

      final date = DateFormat.yMMMd('ko').format(DateTime(2026, 10, 1));
      expect(
        find.descendant(of: row(9), matching: find.text('라떼와 러닝\n고정 · $date 수정')),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(row(9)).dy,
        lessThan(tester.getTopLeft(row(1)).dy),
      );
    });
  });
}
