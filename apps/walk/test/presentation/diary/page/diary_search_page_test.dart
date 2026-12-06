import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/data/diary/prefs_diary_preferences.dart';
import 'package:walk/data/lock/prefs_lock_repository.dart';
import 'package:walk/domain/diary/entity/diary_entry.dart';
import 'package:walk/domain/diary/entity/entry_filter.dart';
import 'package:walk/domain/diary/entity/named_count.dart';
import 'package:walk/domain/diary/entity/story.dart';
import 'package:walk/domain/diary/media/media_store.dart';
import 'package:walk/domain/diary/repository/diary_preferences.dart';
import 'package:walk/domain/diary/repository/diary_repository.dart';
import 'package:walk/domain/diary/usecase/diary_use_case.dart';
import 'package:walk/presentation/diary/page/diary_search_page.dart';
import 'package:walk/presentation/diary/page/filtered_entries_page.dart';
import 'package:walk/presentation/diary/page/story_page.dart';
import 'package:walk/presentation/diary/viewer/story_viewer_page.dart';
import 'package:walk/presentation/diary/widget/highlighted_text.dart';
import 'package:walk/presentation/lock/cubit/diary_lock_cubit.dart';
import 'package:walk/presentation/lock/media_pick_guard.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/fake_device_auth.dart';

class _MockRepo extends Mock implements DiaryRepository {}

class _MockUseCase extends Mock implements DiaryUseCase {}

class _MockStore extends Mock implements MediaStore {}

DiaryEntry _entry(String id, String body) => DiaryEntry(
  id: id,
  storyId: Story.dailyId,
  body: body,
  occurredAt: diaryT0,
  createdAt: diaryT0,
  updatedAt: diaryT0,
  media: const [],
  tags: const ['제주'],
);

Story _story(String id, String title) => Story(
  id: id,
  title: title,
  status: StoryStatus.open,
  startedAt: diaryT0,
  createdAt: diaryT0,
);

NamedCount _count(String name, int count) =>
    NamedCount(name: name, count: count, lastUsedAt: diaryT0);

void main() {
  late _MockRepo repo;
  late DiaryLockCubit lock;
  late Map<EntryFilter, List<DiaryEntry>> entries;

  setUpAll(() => registerFallbackValue(const EntryFilter.all()));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    entries = {};
    repo = _MockRepo();
    when(repo.watchStories).thenAnswer(
      (_) => Stream.value([_story(Story.dailyId, ''), _story('jeju', '제주 여행')]),
    );
    when(() => repo.watchEntries(any())).thenAnswer(
      (inv) => Stream.value(
        entries[inv.positionalArguments.single as EntryFilter] ?? const [],
      ),
    );
    when(
      () => repo.watchTagCounts(query: any(named: 'query')),
    ).thenAnswer((_) => Stream.value([_count('제주', 3), _count('바다', 1)]));
    when(
      () => repo.watchPlaceCounts(query: any(named: 'query')),
    ).thenAnswer((_) => Stream.value([_count('애월읍', 2)]));
    when(
      () => repo.watchStoryMatches(any(), dailyTitle: any(named: 'dailyTitle')),
    ).thenAnswer(
      (_) => Stream.value([(story: _story('jeju', '제주 여행'), count: 4)]),
    );
    final clock = MutableClock(diaryT0);
    lock = DiaryLockCubit(
      PrefsLockRepository(prefs),
      FakeDeviceAuth(),
      clock,
      MediaPickGuard(),
    );
    getIt
      ..registerSingleton<DiaryRepository>(repo)
      ..registerSingleton<DiaryUseCase>(_MockUseCase())
      ..registerSingleton<MediaStore>(_MockStore())
      ..registerSingleton<DiaryPreferences>(PrefsDiaryPreferences(prefs))
      ..registerSingleton<Clock>(clock);
  });

  tearDown(() async {
    await lock.close();
    await getIt.reset();
  });

  /// 검색 화면을 띄우는 바탕.
  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('ko'),
    double textScale = 1,
  }) async {
    lock.start();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: locale,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(
          value: lock,
          child: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => unawaited(openDiarySearch(context)),
                child: const Text('열기'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  }

  /// 글자가 [label] 인 칩(이름 + 개수가 한 rich text).
  Finder chip(String label) => find.ancestor(
    of: find.text(label, findRichText: true),
    matching: find.byType(ActionChip),
  );

  /// 검색 결과가 아무것도 없게.
  void noMatches() {
    when(
      () => repo.watchTagCounts(query: any(named: 'query')),
    ).thenAnswer((_) => Stream.value(const []));
    when(
      () => repo.watchPlaceCounts(query: any(named: 'query')),
    ).thenAnswer((_) => Stream.value(const []));
    when(
      () => repo.watchStoryMatches(any(), dailyTitle: any(named: 'dailyTitle')),
    ).thenAnswer((_) => Stream.value(const []));
  }

  /// 아이콘 중심이 본문(앱바 아래 ~ 키보드 위)의 정중앙인지.
  void expectCentered(WidgetTester tester, IconData icon) {
    final body = tester.getRect(
      find.descendant(
        of: find.byType(DiarySearchPage),
        matching: find.byType(CenteredPlaceholder),
      ),
    );
    final placeholder = tester.getRect(find.byType(AppPlaceholder));
    expect(placeholder.center.dx, moreOrLessEquals(body.center.dx, epsilon: 1));
    expect(placeholder.center.dy, moreOrLessEquals(body.center.dy, epsilon: 1));
    expect(find.byIcon(icon), findsOneWidget);
  }

  testWidgets('탭 없이, 처음엔 화면 정중앙에서 입력을 안내하고 조회하지 않는다', (tester) async {
    await pump(tester);

    expect(find.byType(TabBar), findsNothing);
    expect(
      find.widgetWithText(AppPlaceholder, '글 · 스토리 · 해시태그 · 장소에서 찾아요'),
      findsOneWidget,
    );
    expectCentered(tester, Icons.search);
    verifyNever(() => repo.watchEntries(any()));
    verifyNever(() => repo.watchTagCounts(query: any(named: 'query')));
  });

  testWidgets('키보드가 올라와도 안내는 키보드 위 영역의 정중앙', (tester) async {
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.resetViewInsets);
    await pump(tester);

    final body = tester.getRect(find.byType(CenteredPlaceholder));
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(body.bottom, lessThan(screen.height - 200));
    expectCentered(tester, Icons.search);
  });

  testWidgets('한 번 입력에 네 묶음이 머리 · 개수와 함께 한 화면에', (tester) async {
    entries[const EntryFilter.body('제주')] = [_entry('a', '제주 바다')];
    await pump(tester);

    await type(tester, '제주');

    for (final header in ['해시태그 2', '장소 1', '스토리 1', '글 1']) {
      expect(find.widgetWithText(AppSectionHeader, header), findsOneWidget);
    }
    expect(chip('#제주 3'), findsOneWidget);
    expect(chip('애월읍 2'), findsOneWidget);
    expect(find.text('제주 여행'), findsOneWidget);
    expect(find.byKey(const ValueKey('diary-search-entry-a')), findsOneWidget);
    // 순서: 해시태그 → 장소 → 스토리 → 글.
    final ys = [
      for (final h in ['해시태그 2', '장소 1', '스토리 1', '글 1'])
        tester.getTopLeft(find.widgetWithText(AppSectionHeader, h)).dy,
    ];
    expect(ys, [...ys]..sort());
  });

  testWidgets('결과가 없는 묶음은 머리째 숨긴다', (tester) async {
    noMatches();
    entries[const EntryFilter.body('바다')] = [_entry('a', '바다')];
    await pump(tester);

    await type(tester, '바다');

    expect(find.byType(AppSectionHeader), findsOneWidget);
    expect(find.widgetWithText(AppSectionHeader, '글 1'), findsOneWidget);
  });

  testWidgets('글 결과는 카드로, 일치한 부분을 굵게 그린다', (tester) async {
    entries[const EntryFilter.body('바다')] = [_entry('a', '아침 바다와 저녁 바다')];
    await pump(tester);

    await type(tester, ' 바다 ');

    final card = find.byKey(const ValueKey('diary-search-entry-a'));
    expect(tester.widget(card), isA<Card>());
    final text = tester.widget<Text>(
      find.descendant(
        of: find.descendant(of: card, matching: find.byType(HighlightedText)),
        matching: find.byType(Text),
      ),
    );
    final bold = <String>[];
    text.textSpan!.visitChildren((span) {
      if (span is TextSpan && span.style?.fontWeight == FontWeight.bold) {
        bold.add(span.text!);
      }
      return true;
    });
    expect(bold, ['바다', '바다']);
  });

  testWidgets('스토리가 3개보다 많으면 더 보기로 그 자리에서 펼친다', (tester) async {
    noMatches();
    when(
      () => repo.watchStoryMatches(any(), dailyTitle: any(named: 'dailyTitle')),
    ).thenAnswer(
      (_) => Stream.value([
        for (var i = 1; i <= 5; i++) (story: _story('s$i', '여행 $i'), count: i),
      ]),
    );
    await pump(tester);

    await type(tester, '여행');
    expect(find.widgetWithText(AppSectionHeader, '스토리 5'), findsOneWidget);
    expect(find.text('여행 3'), findsOneWidget);
    expect(find.text('여행 4'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('diary-search-more-story')));
    await tester.pumpAndSettle();
    expect(find.text('여행 5'), findsOneWidget);
    expect(find.byKey(const ValueKey('diary-search-more-story')), findsNothing);
  });

  testWidgets('결과가 없으면 화면 정중앙에 없다고 안내한다', (tester) async {
    noMatches();
    await pump(tester);

    await type(tester, '없는 말');

    expect(find.widgetWithText(AppPlaceholder, '찾는 결과가 없어요'), findsOneWidget);
    expectCentered(tester, Icons.search_off);
  });

  testWidgets('지우기 버튼은 입력을 비우고 안내로 돌아간다', (tester) async {
    await pump(tester);
    expect(find.byKey(const ValueKey('diary-search-clear')), findsNothing);

    await type(tester, '제주');
    await tester.tap(find.byKey(const ValueKey('diary-search-clear')));
    await tester.pumpAndSettle();

    expect(find.byType(AppSectionHeader), findsNothing);
    expect(
      find.widgetWithText(AppPlaceholder, '글 · 스토리 · 해시태그 · 장소에서 찾아요'),
      findsOneWidget,
    );
  });

  testWidgets('글 결과 카드 → 그 기록부터 뷰어', (tester) async {
    final a = _entry('a', '아침 바다');
    entries[const EntryFilter.body('바다')] = [a];
    // 뷰어가 전체 기록을 읽는다.
    entries[const EntryFilter.all()] = [a];
    await pump(tester);

    await type(tester, '바다');
    await tester.tap(find.byKey(const ValueKey('diary-search-entry-a')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final viewer = tester.widget<StoryViewerPage>(find.byType(StoryViewerPage));
    expect(viewer.source, const ViewerSource.stories([Story.dailyId]));
    expect(viewer.entryId, 'a');
  });

  testWidgets('스토리 결과 → 스토리 페이지', (tester) async {
    await pump(tester);

    await type(tester, '제주');
    expect(find.textContaining('기록 4개'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppListTile, '제주 여행'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.widget<StoryPage>(find.byType(StoryPage)).storyId, 'jeju');
  });

  testWidgets('해시태그 칩을 누르면 그 태그 모아보기가 열린다', (tester) async {
    entries[const EntryFilter.tag('제주')] = [_entry('a', '한라산')];
    await pump(tester);

    await type(tester, '제주');
    await tester.tap(chip('#제주 3'));
    await tester.pumpAndSettle();

    expect(find.byType(FilteredEntriesPage), findsOneWidget);
    expect(find.text('한라산'), findsOneWidget);
  });

  testWidgets('장소 칩을 누르면 그 장소 모아보기가 열린다', (tester) async {
    entries[const EntryFilter.place('애월읍')] = [_entry('a', '노을')];
    await pump(tester);

    await type(tester, '애월');
    await tester.tap(chip('애월읍 2'));
    await tester.pumpAndSettle();

    expect(find.byType(FilteredEntriesPage), findsOneWidget);
    expect(find.text('노을'), findsOneWidget);
  });

  testWidgets('조회에 실패하면 정중앙에 오류 안내', (tester) async {
    when(
      () => repo.watchTagCounts(query: any(named: 'query')),
    ).thenAnswer((_) => Stream.error(Exception('db')));
    await pump(tester);

    await type(tester, '제주');

    expect(
      find.widgetWithText(AppPlaceholder, '기록을 불러오지 못했어요'),
      findsOneWidget,
    );
    expectCentered(tester, Icons.error_outline);
  });

  group('360dp · 글자 1.3배 · ko/en/ja 에서 넘치지 않는다', () {
    const longBody =
        '아주 긴 본문 Lorem ipsum dolor sit amet 바다 consectetur adipiscing '
        'elit sed do eiusmod tempor incididunt ut labore et dolore magna 바다';

    for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
      testWidgets('${locale.languageCode}: 안내 · 결과 · 결과 없음', (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        when(() => repo.watchTagCounts(query: any(named: 'query'))).thenAnswer(
          (_) => Stream.value([
            _count('바다아주아주긴해시태그이름이라칩이넘칠수도있는것', 120),
            for (var i = 0; i < 10; i++) _count('바다$i', i),
          ]),
        );
        when(
          () => repo.watchStoryMatches(
            any(),
            dailyTitle: any(named: 'dailyTitle'),
          ),
        ).thenAnswer(
          (_) => Stream.value([
            for (var i = 0; i < 5; i++)
              (story: _story('s$i', '바다 여행 아주 긴 스토리 이름 $i'), count: 10),
          ]),
        );
        entries[const EntryFilter.body('바다')] = [
          for (var i = 0; i < 3; i++) _entry('e$i', longBody),
        ];
        await pump(tester, locale: locale, textScale: 1.3);
        expect(tester.takeException(), isNull);

        await type(tester, '바다');
        expect(tester.takeException(), isNull);
        expect(find.byType(AppSectionHeader), findsWidgets);

        await tester.tap(find.byKey(const ValueKey('diary-search-more-tag')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        noMatches();
        await type(tester, '없음');
        expect(tester.takeException(), isNull);
        expect(find.byIcon(Icons.search_off), findsOneWidget);
      });
    }
  });
}
