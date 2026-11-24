import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_exception.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/repository/schedule_preferences.dart';
import 'package:walk/domain/schedule/usecase/schedule_use_case.dart';
import 'package:walk/presentation/schedule/cubit/event_detail_cubit.dart';
import 'package:walk/presentation/schedule/page/event_detail_page.dart';
import 'package:walk/presentation/schedule/page/schedule_search_page.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/schedule_fakes.dart';
import '../schedule_test_app.dart';

void main() {
  late FakeScheduleRepository repo;

  setUp(() {
    repo = FakeScheduleRepository();
    final clock = MutableClock(DateTime(2026, 11, 25, 10));
    final useCase = scheduleUseCase(repo, clock: clock);
    getIt
      ..registerSingleton<Clock>(clock)
      ..registerSingleton<ScheduleUseCase>(useCase)
      ..registerSingleton<SchedulePreferences>(FakeSchedulePreferences())
      ..registerFactory(() => EventDetailCubit(useCase));
  });
  tearDown(() async {
    await repo.close();
    await getIt.reset();
  });

  void add(
    String title, {
    String id = 'e',
    DateTime? start,
    String place = '',
    String note = '',
    String categoryId = 'default',
    Recurrence? rule,
    DateTime? deletedAt,
  }) => repo.stored.add(
    scheduleEvent(
      eventContent(
        title: title,
        place: place,
        categoryId: categoryId,
        start: start ?? DateTime(2026, 12, 1, 9),
      ).copyWith(note: note),
      id: id,
      rule: rule,
      deletedAt: deletedAt,
    ),
  );

  Future<void> open(
    WidgetTester tester, {
    Locale locale = const Locale('ko'),
    bool dark = false,
    double textScale = 1,
  }) async {
    await pumpScheduleApp(
      tester,
      Builder(
        builder: (context) => AppButton.primary(
          label: '열기',
          onPressed: () => unawaited(ScheduleSearchPage.open(context)),
        ),
      ),
      locale: locale,
      dark: dark,
      textScale: textScale,
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
  }

  /// 결과 행의 글(입력칸의 글과 겹치지 않게).
  Finder row(String t) =>
      find.descendant(of: find.byType(AppListTile), matching: find.text(t));

  Future<void> search(WidgetTester tester, String q) async {
    await tester.enterText(find.byType(TextField), q);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  }

  testWidgets('처음에는 안내 · 입력칸에 초점', (tester) async {
    add('치과');
    await open(tester);
    expect(find.text('찾을 말을 입력해 보세요'), findsOneWidget);
    expect(find.text('제목 · 메모 · 장소로 찾기'), findsOneWidget);
    expect(row('치과'), findsNothing);
  });

  testWidgets('공백만 넣어도 안내', (tester) async {
    add('치과');
    await open(tester);
    await search(tester, '   ');
    expect(find.text('찾을 말을 입력해 보세요'), findsOneWidget);
  });

  testWidgets('결과 행 — 제목 · 날짜 시각 · 장소, 반복은 ⟳', (tester) async {
    add('치과', place: '강남', start: DateTime(2026, 12, 1, 9));
    add(
      '운동',
      id: 'run',
      start: DateTime(2026, 11, 1, 18),
      rule: const Recurrence(freq: RecurFreq.daily),
    );
    await open(tester);
    await search(tester, '강남');
    expect(row('치과'), findsOneWidget);
    expect(find.text('12월 1일 (화) 09:00–10:00 · 강남'), findsOneWidget);
    expect(find.byIcon(Icons.repeat), findsNothing);

    await search(tester, '운동');
    expect(row('치과'), findsNothing);
    expect(row('운동'), findsOneWidget);
    expect(find.text('오늘 18:00–19:00'), findsOneWidget);
    expect(find.byIcon(Icons.repeat), findsOneWidget);
  });

  testWidgets('결과가 없으면 안내', (tester) async {
    add('치과');
    await open(tester);
    await search(tester, '없는말');
    expect(find.text('찾는 일정이 없어요'), findsOneWidget);
  });

  testWidgets('휴지통은 못 찾고 숨긴 분류는 찾는다', (tester) async {
    repo.storedCategories = [
      defaultCategory,
      eventCategory('secret', visible: false),
    ];
    add('치과 숨김', id: 'hidden', categoryId: 'secret');
    add('치과 휴지통', id: 'trashed', deletedAt: DateTime(2026, 11, 20));
    await open(tester);
    await search(tester, '치과');
    expect(row('치과 숨김'), findsOneWidget);
    expect(row('치과 휴지통'), findsNothing);
  });

  testWidgets('결과를 누르면 그 회차의 상세 — 옮긴 회차는 원래 날짜로', (tester) async {
    add(
      '운동',
      start: DateTime(2026, 11, 1, 9),
      rule: const Recurrence(freq: RecurFreq.daily),
    );
    repo.storedExceptions['e'] = [
      EventException(
        eventId: 'e',
        occurrenceDay: DateTime(2026, 12, 5),
        cancelled: false,
        overrideContent: eventContent(
          title: '병원 검진',
          start: DateTime(2026, 12, 8, 15),
        ),
        updatedAt: DateTime(2026),
      ),
    ];
    await open(tester);
    await search(tester, '검진');
    await tester.tap(row('병원 검진'));
    await tester.pumpAndSettle();
    expect(find.byType(EventDetailPage), findsOneWidget);
    expect(
      tester
          .widget<EventDetailPage>(find.byType(EventDetailPage))
          .occurrenceDay,
      DateTime(2026, 12, 5),
    );
    expect(find.text('병원 검진'), findsWidgets);
  });

  testWidgets('상세에서 지우고 돌아오면 결과에서 빠진다', (tester) async {
    add('치과');
    await open(tester);
    await search(tester, '치과');
    await tester.tap(row('치과'));
    await tester.pumpAndSettle();
    await repo.trash('e');
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(EventDetailPage))).pop();
    await tester.pumpAndSettle();
    expect(row('치과'), findsNothing);
    expect(find.text('찾는 일정이 없어요'), findsOneWidget);
  });

  testWidgets('읽기에 실패하면 안내와 다시 시도', (tester) async {
    add('치과');
    await open(tester);
    repo.failure = StateError('x');
    await search(tester, '치과');
    expect(find.text('일정을 불러오지 못했어요'), findsOneWidget);
    repo.failure = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(row('치과'), findsOneWidget);
  });

  testWidgets('읽는 동안 느리면 로딩', (tester) async {
    add('치과');
    await open(tester);
    final gate = Completer<void>();
    repo.eventsGate = gate;
    await tester.enterText(find.byType(TextField), '치과');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(AppLoading), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(AppLoading), findsNothing);
    expect(row('치과'), findsOneWidget);
  });

  for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
    for (final dark in [false, true]) {
      testWidgets('360dp · 1.3배에서 넘치지 않는다($locale, dark: $dark)', (
        tester,
      ) async {
        for (var i = 0; i < 4; i++) {
          add(
            '아주아주 긴 일정 제목입니다 very long title $i',
            id: 'e$i',
            place: '아주 긴 장소 이름 very long place name',
            rule: i.isEven ? const Recurrence(freq: RecurFreq.daily) : null,
          );
        }
        await open(tester, locale: locale, dark: dark, textScale: 1.3);
        expect(tester.takeException(), isNull);
        await search(tester, '아주');
        expect(tester.takeException(), isNull);
        await search(tester, '없는말');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
