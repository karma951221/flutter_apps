import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/presentation/schedule/cubit/schedule_trash_cubit.dart';
import 'package:walk/presentation/schedule/page/schedule_trash_page.dart';
import 'package:walk/presentation/schedule/widget/category_dot.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/schedule_fakes.dart';
import '../schedule_test_app.dart';

void main() {
  late FakeScheduleRepository repo;
  late SpyScheduleUseCase useCase;

  setUp(() {
    repo = FakeScheduleRepository();
    final clock = MutableClock(DateTime(2026, 11, 25, 10));
    useCase = SpyScheduleUseCase(repo, clock);
    getIt
      ..registerSingleton<Clock>(clock)
      ..registerFactory(() => ScheduleTrashCubit(useCase, clock));
  });
  tearDown(() async {
    await repo.close();
    await getIt.reset();
  });

  ScheduleEvent trash(
    String title, {
    DateTime? at,
    Recurrence? rule,
    String? rawRule,
    String categoryId = kDefaultCategoryId,
  }) {
    final event = scheduleEvent(
      eventContent(
        title: title,
        categoryId: categoryId,
        start: DateTime(2026, 11, 3, 9),
      ),
      id: title,
      deletedAt: at ?? DateTime(2026, 11, 20, 10),
      rule: rule,
      rawRule: rawRule,
    );
    repo.stored.add(event);
    return event;
  }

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
          onPressed: () => unawaited(ScheduleTrashPage.open(context)),
        ),
      ),
      locale: locale,
      dark: dark,
      textScale: textScale,
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('비어 있으면 안내', (tester) async {
    await open(tester);
    expect(find.text('휴지통이 비어 있어요'), findsOneWidget);
    expect(find.widgetWithText(AppBar, '휴지통'), findsOneWidget);
  });

  testWidgets('행 — 제목 · 때 · 남은 날, 최근에 지운 것부터', (tester) async {
    trash('회의');
    trash('오늘 지운 것', at: DateTime(2026, 11, 25, 9));
    trash('다 된 것', at: DateTime(2026, 10, 1));
    await open(tester);
    expect(find.text('11월 3일 (화) 09:00–10:00 · 25일 남음'), findsOneWidget);
    expect(find.textContaining('30일 남음'), findsOneWidget);
    expect(find.textContaining('오늘 지워져요'), findsOneWidget);
    double top(String t) => tester.getTopLeft(find.text(t)).dy;
    expect(top('오늘 지운 것'), lessThan(top('회의')));
    expect(top('회의'), lessThan(top('다 된 것')));
  });

  testWidgets('반복 일정은 시리즈 한 행에 반복 표시(읽을 수 없는 규칙도)', (tester) async {
    trash('매일', rule: const Recurrence(freq: RecurFreq.daily));
    trash('모름', rawRule: 'FREQ=SECONDLY');
    trash('한 번');
    await open(tester);
    expect(find.text('매일'), findsOneWidget);
    expect(find.byIcon(Icons.repeat), findsNWidgets(2));
  });

  testWidgets('되살리기 — 행을 누르면 동작 시트, 휴지통에서 빠진다', (tester) async {
    trash('회의');
    await open(tester);
    await tap(tester, find.text('회의'));
    await tap(tester, find.text('되살리기'));
    expect(repo.stored.single.deletedAt, isNull);
    expect(find.text('일정을 되살렸어요'), findsOneWidget);
    expect(find.text('휴지통이 비어 있어요'), findsOneWidget);
  });

  testWidgets('영구 삭제 — 길게 눌러도 되고, 확인한 뒤에만', (tester) async {
    trash('회의');
    await open(tester);
    await tester.longPress(find.text('회의'));
    await tester.pumpAndSettle();
    await tap(tester, find.text('완전히 지우기'));
    expect(find.text('완전히 지울까요?'), findsOneWidget);
    expect(find.text('되돌릴 수 없어요.'), findsOneWidget);
    final confirm = tester.widget<TextButton>(
      find.widgetWithText(TextButton, '완전히 지우기'),
    );
    expect(
      confirm.style?.foregroundColor?.resolve({}),
      Theme.of(tester.element(find.byType(AlertDialog))).colorScheme.error,
    );
    await tap(tester, find.text('취소'));
    expect(repo.stored, hasLength(1));

    await tap(tester, find.text('회의'));
    await tap(tester, find.text('완전히 지우기'));
    await tap(tester, find.widgetWithText(TextButton, '완전히 지우기'));
    expect(repo.stored, isEmpty);
    expect(find.text('일정을 완전히 지웠어요'), findsOneWidget);
  });

  testWidgets('반복 일정의 영구 삭제는 반복 전체라고 말한다', (tester) async {
    trash('매일', rule: const Recurrence(freq: RecurFreq.daily));
    await open(tester);
    await tap(tester, find.text('매일'));
    await tap(tester, find.text('완전히 지우기'));
    expect(find.textContaining('반복 전체'), findsOneWidget);
  });

  testWidgets('실패하면 오류 스낵바, 행은 남는다', (tester) async {
    trash('회의');
    await open(tester);
    repo.writeFailure = Exception('io');
    await tap(tester, find.text('회의'));
    await tap(tester, find.text('되살리기'));
    expect(find.text('되살리지 못했어요. 다시 시도해 주세요'), findsOneWidget);
    await tap(tester, find.text('회의'));
    await tap(tester, find.text('완전히 지우기'));
    await tap(tester, find.widgetWithText(TextButton, '완전히 지우기'));
    expect(find.text('지우지 못했어요. 다시 시도해 주세요'), findsOneWidget);
    expect(find.text('회의'), findsOneWidget);
  });

  testWidgets('분류가 지워진 일정은 기본 분류로 보인다', (tester) async {
    repo.storedCategories = [defaultCategory, eventCategory('work')];
    trash('회의', categoryId: 'work');
    await useCase.deleteCategory('work');
    trash('떠돌이', categoryId: 'gone');
    await open(tester);
    for (final dot in tester.widgetList<CategoryDot>(
      find.byType(CategoryDot),
    )) {
      expect(dot.category, defaultCategory);
    }
    await tap(tester, find.text('회의'));
    await tap(tester, find.text('되살리기'));
    final restored = repo.stored.firstWhere((e) => e.id == '회의');
    expect(restored.content.categoryId, kDefaultCategoryId);
  });

  testWidgets('못 읽으면 안내 · 다시 시도', (tester) async {
    trash('회의');
    repo.failure = Exception('io');
    await open(tester);
    expect(find.text('일정을 불러오지 못했어요'), findsOneWidget);
    repo.failure = null;
    await tap(tester, find.text('다시 시도'));
    expect(find.text('회의'), findsOneWidget);
  });

  for (final locale in const ['ko', 'en', 'ja']) {
    for (final dark in [false, true]) {
      testWidgets('360dp · 1.3배에서 넘치지 않는다($locale, dark: $dark)', (
        tester,
      ) async {
        trash('가' * 60, rule: const Recurrence(freq: RecurFreq.daily));
        await open(tester, locale: Locale(locale), dark: dark, textScale: 1.3);
        expect(tester.takeException(), isNull);
        await tap(tester, find.text('가' * 60));
        expect(tester.takeException(), isNull);
        expect(find.byIcon(Icons.delete_forever_outlined), findsOneWidget);
      });
    }
  }
}
