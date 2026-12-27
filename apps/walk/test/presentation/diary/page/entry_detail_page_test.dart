import 'dart:async';
import 'dart:io';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/data/lock/prefs_lock_repository.dart';
import 'package:walk/domain/diary/entity/diary_entry.dart';
import 'package:walk/domain/diary/entity/entry_filter.dart';
import 'package:walk/domain/diary/entity/entry_location.dart';
import 'package:walk/domain/diary/entity/story.dart';
import 'package:walk/domain/diary/location/place_source.dart';
import 'package:walk/domain/diary/media/media_store.dart';
import 'package:walk/domain/diary/repository/diary_repository.dart';
import 'package:walk/domain/diary/usecase/diary_use_case.dart';
import 'package:walk/presentation/diary/media_picker.dart';
import 'package:walk/presentation/diary/page/entry_detail_page.dart';
import 'package:walk/presentation/diary/page/entry_editor_page.dart';
import 'package:walk/presentation/diary/page/filtered_entries_page.dart';
import 'package:walk/presentation/diary/viewer/story_viewer_page.dart';
import 'package:walk/presentation/diary/widget/entry_media_view.dart';
import 'package:walk/presentation/diary/widget/story_picker_sheet.dart';
import 'package:walk/presentation/lock/cubit/diary_lock_cubit.dart';
import 'package:walk/presentation/lock/media_pick_guard.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/fake_device_auth.dart';

class _MockRepo extends Mock implements DiaryRepository {}

class _MockUseCase extends Mock implements DiaryUseCase {}

class _MockStore extends Mock implements MediaStore {}

class _MockPlaces extends Mock implements PlaceSource {}

class _MockPicker extends Mock implements MediaPicker {}

Story _story(String id, String title, {bool open = true}) => Story(
  id: id,
  title: title,
  status: open ? StoryStatus.open : StoryStatus.closed,
  startedAt: diaryT0,
  endedAt: open ? null : diaryT0,
  createdAt: diaryT0,
);

void main() {
  late _MockRepo repo;
  late _MockUseCase useCase;
  late DiaryLockCubit lock;
  late DiaryEntry entry;
  late StreamController<List<DiaryEntry>> all;

  setUpAll(() => registerFallbackValue(const EntryFilter.all()));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final clock = MutableClock(diaryT0.add(const Duration(hours: 1)));
    entry = DiaryEntry(
      id: 'e1',
      storyId: 'jeju',
      body: List.filled(30, '바다가 예뻤다.').join('\n'),
      location: const EntryLocation(placeName: '애월읍', lat: 33.4, lng: 126.3),
      occurredAt: diaryT0,
      createdAt: diaryT0,
      updatedAt: diaryT0,
      media: [photoMedia('p1'), photoMedia('p2')],
      tags: const ['바다', '여행'],
    );
    repo = _MockRepo();
    all = StreamController.broadcast();
    when(() => repo.watchEntries(any())).thenAnswer((_) async* {
      yield [entry];
      yield* all.stream;
    });
    when(() => repo.entry('e1')).thenAnswer((_) async => Ok(entry));
    when(repo.watchStories).thenAnswer(
      (_) => Stream.value([
        _story('jeju', '제주 여행'),
        _story(Story.dailyId, ''),
        _story('busan', '부산', open: false),
      ]),
    );
    when(
      () => repo.watchTagCounts(query: any(named: 'query')),
    ).thenAnswer((_) => Stream.value(const []));
    when(
      () => repo.watchPlaceCounts(query: any(named: 'query')),
    ).thenAnswer((_) => Stream.value(const []));
    when(
      () => repo.moveEntries(any(), any()),
    ).thenAnswer((_) async => const Ok(null));
    useCase = _MockUseCase();
    when(() => useCase.trash('e1')).thenAnswer((_) async {
      all.add(const []);
      return const Ok(null);
    });
    when(() => useCase.restore('e1')).thenAnswer((_) async => Ok(entry));
    when(() => useCase.cancelDraft(any())).thenAnswer((_) async {});
    final store = _MockStore();
    when(
      () => store.resolve(any()),
    ).thenAnswer((inv) => File('/fake/${inv.positionalArguments.single}'));
    final places = _MockPlaces();
    when(
      () => places.current(ask: any(named: 'ask')),
    ).thenAnswer((_) async => null);
    getIt
      ..registerSingleton<DiaryRepository>(repo)
      ..registerSingleton<DiaryUseCase>(useCase)
      ..registerSingleton<MediaStore>(store)
      ..registerSingleton<PlaceSource>(places)
      ..registerSingleton<MediaPicker>(_MockPicker())
      ..registerSingleton<Clock>(clock);
    lock = DiaryLockCubit(
      PrefsLockRepository(prefs),
      FakeDeviceAuth(),
      clock,
      MediaPickGuard(),
    )..start();
  });

  tearDown(() async {
    await all.close();
    await lock.close();
    await getIt.reset();
  });

  /// 바탕 화면에서 상세를 연다.
  Future<void> open(WidgetTester tester) async {
    // 사진 아래 글 · 태그까지 한 화면에 그려지게 긴 화면으로 본다.
    await tester.binding.setSurfaceSize(const Size(400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        navigatorObservers: [appRouteObserver],
        home: BlocProvider.value(
          value: lock,
          child: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => openEntryDetail(context, 'e1'),
                child: const Text('열기'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
  }

  testWidgets('글 전체 · 해시태그 · 장소 · 스토리를 보인다', (tester) async {
    await open(tester);

    expect(tester.widget<Text>(find.text(entry.body)).maxLines, isNull);
    expect(find.text('더 보기'), findsNothing);
    expect(find.text('#바다', skipOffstage: false), findsOneWidget);
    expect(find.text('#여행', skipOffstage: false), findsOneWidget);
    expect(find.text('애월읍'), findsOneWidget);
    expect(find.text('제주 여행'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
  });

  testWidgets('앱바 수정 버튼은 고치기 화면', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('수정'));
    await tester.pumpAndSettle();
    expect(find.byType(EntryEditorPage), findsOneWidget);
  });

  testWidgets('해시태그를 누르면 그 태그 모아보기', (tester) async {
    await open(tester);
    await tester.ensureVisible(find.text('#바다', skipOffstage: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('#바다'));
    await tester.pumpAndSettle();
    expect(find.byType(FilteredEntriesPage), findsOneWidget);
  });

  testWidgets('사진을 누르면 그 기록만 전체 화면 뷰어', (tester) async {
    await open(tester);
    await tester.tap(find.byType(MediaPager));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final viewer = tester.widget<StoryViewerPage>(find.byType(StoryViewerPage));
    expect(viewer.source, const ViewerSource.entries(['e1'], '제주 여행'));
    expect(viewer.autoAdvance, isFalse);
    // 뷰어의 타이머를 걷는다.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('⋮ 로 스토리 옮기기, 휴지통으로 보내면 닫힌다', (tester) async {
    await open(tester);
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('스토리 옮기기'));
    await tester.pumpAndSettle();
    expect(find.byType(StoryPickerSheet), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('휴지통으로'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();
    verify(() => useCase.trash('e1')).called(1);
    expect(find.byType(EntryDetailPage), findsNothing);
  });

  testWidgets('고치면 바로 따라 바뀌고, 기록이 사라지면 닫힌다', (tester) async {
    await open(tester);
    all.add([entry.copyWith(body: '고친 글')]);
    await tester.pumpAndSettle();
    expect(find.text('고친 글'), findsOneWidget);

    all.add(const []);
    await tester.pumpAndSettle();
    expect(find.byType(EntryDetailPage), findsNothing);
    expect(find.text('열기'), findsOneWidget);
  });
}
