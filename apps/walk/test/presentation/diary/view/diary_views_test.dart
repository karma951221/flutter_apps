import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/diary/entity/diary_entry.dart';
import 'package:walk/domain/diary/entity/story.dart';
import 'package:walk/presentation/diary/view/diary_calendar_view.dart';
import 'package:walk/presentation/diary/view/diary_folder_view.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/life_facts_fixtures.dart';

final _now = DateTime(2026, 12, 19, 21);

final _entries = <DiaryEntry>[
  lifeEntry('a', DateTime(2026, 12, 19, 9), body: '오늘 아침', place: '회사'),
  lifeEntry('b', DateTime(2026, 12, 19, 20), body: '오늘 저녁'),
  lifeEntry('c', DateTime(2026, 12, 3, 8), body: '이달 초', place: '회사'),
  lifeEntry('d', DateTime(2026, 11, 20, 8), body: '지난달'),
];

final _stories = <String, Story>{
  Story.dailyId: Story(
    id: Story.dailyId,
    title: '',
    status: StoryStatus.open,
    startedAt: DateTime(2026),
    createdAt: DateTime(2026),
  ),
};

void main() {
  setUp(() => getIt.registerSingleton<Clock>(MutableClock(_now)));
  tearDown(() => getIt.reset());

  Future<void> pump(WidgetTester tester, Widget child, {Size? size}) async {
    if (size != null) {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: size ?? const Size(800, 600),
          textScaler: size == null
              ? TextScaler.noScaling
              : const TextScaler.linear(1.6),
          disableAnimations: true,
        ),
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('달력', () {
    testWidgets('이번 달, 오늘 기록이 아래에 · 날을 누르면 그날 기록', (tester) async {
      await pump(
        tester,
        DiaryCalendarView(entries: _entries, stories: _stories),
      );
      expect(find.text('2026년 12월'), findsOneWidget);
      expect(find.text('기록 2개'), findsOneWidget);
      expect(find.text('오늘 아침'), findsOneWidget);
      expect(find.text('이달 초'), findsNothing);

      await tester.tap(find.byKey(const Key('diary-day-3')));
      await tester.pumpAndSettle();
      expect(find.text('이달 초'), findsOneWidget);
      expect(find.text('오늘 아침'), findsNothing);

      await tester.tap(find.byKey(const Key('diary-day-4')));
      await tester.pumpAndSettle();
      expect(find.text('이 날 쓴 기록이 없어요'), findsOneWidget);
      expect(find.byKey(const Key('diary-calendar-write')), findsOneWidget);
    });

    testWidgets('이전 달로 가면 오늘 버튼, 누르면 돌아온다', (tester) async {
      await pump(
        tester,
        DiaryCalendarView(entries: _entries, stories: _stories),
      );
      await tester.tap(find.byKey(const Key('diary-calendar-prev')));
      await tester.pumpAndSettle();
      expect(find.text('2026년 11월'), findsOneWidget);
      await tester.tap(find.byKey(const Key('diary-day-20')));
      await tester.pumpAndSettle();
      expect(find.text('지난달'), findsOneWidget);

      await tester.tap(find.byKey(const Key('diary-calendar-today')));
      await tester.pumpAndSettle();
      expect(find.text('2026년 12월'), findsOneWidget);
      expect(find.byKey(const Key('diary-calendar-today')), findsNothing);
    });

    testWidgets('일요일 시작이면 12월 1일(화)은 셋째 칸', (tester) async {
      await pump(
        tester,
        DiaryCalendarView(entries: _entries, stories: _stories),
      );
      final first = tester.getTopLeft(find.byKey(const Key('diary-day-1')));
      final sixth = tester.getTopLeft(find.byKey(const Key('diary-day-6')));
      // 6일(일)은 다음 줄 첫 칸.
      expect(sixth.dy, greaterThan(first.dy));
      expect(sixth.dx, lessThan(first.dx));
    });

    testWidgets('360dp · 글자 1.6배에서 넘치지 않는다', (tester) async {
      await pump(
        tester,
        DiaryCalendarView(entries: _entries, stories: _stories),
        size: const Size(360, 640),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('폴더', () {
    testWidgets('달 폴더는 해 머리 아래, 기준을 바꾸면 장소 폴더', (tester) async {
      await pump(
        tester,
        DiaryFolderView(entries: _entries, stories: _stories),
      );
      expect(find.text('2026년'), findsOneWidget);
      expect(find.text('12월'), findsOneWidget);
      expect(find.text('11월'), findsOneWidget);
      expect(find.textContaining('기록 3개'), findsOneWidget);

      await tester.tap(find.byKey(const Key('diary-folder-group-place')));
      await tester.pumpAndSettle();
      expect(find.text('회사'), findsOneWidget);
      expect(find.textContaining('기록 2개'), findsOneWidget);

      await tester.tap(find.byKey(const Key('diary-folder-group-tag')));
      await tester.pumpAndSettle();
      expect(find.text('이 기준으로 묶을 기록이 없어요'), findsOneWidget);
    });

    testWidgets('360dp · 글자 1.6배에서 넘치지 않는다', (tester) async {
      await pump(
        tester,
        DiaryFolderView(entries: _entries, stories: _stories),
        size: const Size(360, 640),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
