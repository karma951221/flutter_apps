import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_exception.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/repository/schedule_preferences.dart';
import 'package:walk/domain/schedule/usecase/schedule_use_case.dart';
import 'package:walk/presentation/schedule/cubit/event_detail_cubit.dart';
import 'package:walk/presentation/schedule/cubit/event_editor_cubit.dart';
import 'package:walk/presentation/schedule/page/event_detail_page.dart';
import 'package:walk/presentation/schedule/page/event_editor_page.dart';
import 'package:walk/presentation/schedule/widget/edit_scope_dialog.dart';
import 'package:walk/presentation/schedule/widget/event_editor_form.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/schedule_fakes.dart';
import '../schedule_test_app.dart';

void main() {
  late FakeScheduleRepository repo;
  final day = DateTime(2026, 11, 25);

  setUp(() {
    repo = FakeScheduleRepository();
    final useCase = scheduleUseCase(repo);
    final prefs = FakeSchedulePreferences();
    final clock = MutableClock(DateTime(2026, 11, 25, 10));
    getIt
      ..registerSingleton<Clock>(clock)
      ..registerSingleton<ScheduleUseCase>(useCase)
      ..registerSingleton<SchedulePreferences>(prefs)
      ..registerFactory(() => EventDetailCubit(useCase))
      ..registerFactory(
        () => EventEditorCubit(
          useCase,
          prefs,
          clock,
          SeqIds(),
          fakeAlarmPermissions(),
        ),
      );
  });
  tearDown(() async {
    await repo.close();
    await getIt.reset();
  });

  final full = eventContent(
    title: '팀 회의',
    place: '강남역',
    start: DateTime(2026, 11, 25, 14),
  ).copyWith(note: '자료 챙기기', reminders: [10, 60]);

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
          onPressed: () => unawaited(
            EventDetailPage.open(context, eventId: 'e', occurrenceDay: day),
          ),
        ),
      ),
      locale: locale,
      dark: dark,
      textScale: textScale,
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
  }

  Future<void> menu(WidgetTester tester, String item) async {
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text(item));
    await tester.pumpAndSettle();
  }

  testWidgets('제목 · 시각 · 알림 · 장소 · 메모 · 분류, 반복이 아니면 반복 줄이 없다', (tester) async {
    repo.stored.add(scheduleEvent(full));
    await open(tester);
    for (final text in [
      '팀 회의',
      '오늘 14:00–15:00',
      '10분 전, 1시간 전',
      '강남역',
      '자료 챙기기',
      '내 일정',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.byIcon(Icons.repeat), findsNothing);
  });

  testWidgets('빈 칸은 줄이 없다', (tester) async {
    repo.stored.add(scheduleEvent(eventContent(start: day, allDay: true)));
    await open(tester);
    expect(find.text('오늘 종일'), findsOneWidget);
    expect(find.byIcon(Icons.place_outlined), findsNothing);
    expect(find.byIcon(Icons.notes), findsNothing);
    expect(find.byIcon(Icons.notifications_outlined), findsNothing);
  });

  testWidgets('반복 말', (tester) async {
    repo.stored.add(
      scheduleEvent(
        full,
        rule: Recurrence(
          freq: RecurFreq.weekly,
          weekdays: const {DateTime.wednesday},
          until: DateTime(2026, 12, 30),
        ),
      ),
    );
    await open(tester);
    expect(find.text('매주 수 · 12월 30일까지'), findsOneWidget);
  });

  testWidgets('읽을 수 없는 규칙은 안내', (tester) async {
    repo.stored.add(scheduleEvent(full, rawRule: 'FREQ=HOURLY'));
    await open(tester);
    expect(
      find.widgetWithText(AppBanner, '반복 규칙을 읽을 수 없어 첫 일정만 보여요'),
      findsOneWidget,
    );
  });

  testWidgets('없는 일정은 안내만 — 고치기 · ⋮ 가 없다', (tester) async {
    await open(tester);
    expect(find.widgetWithText(AppPlaceholder, '지워진 일정이에요'), findsOneWidget);
    expect(find.text('고치기'), findsNothing);
    expect(find.byIcon(Icons.more_vert), findsNothing);
  });

  testWidgets('못 읽으면 다시 시도', (tester) async {
    repo
      ..stored.add(scheduleEvent(full))
      ..failure = const FormatException('x');
    await open(tester);
    repo.failure = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.text('팀 회의'), findsOneWidget);
  });

  testWidgets('고치기 — 저장하면 상세가 바뀐다', (tester) async {
    repo.stored.add(scheduleEvent(full));
    await open(tester);
    await tester.tap(find.text('고치기'));
    await tester.pumpAndSettle();
    expect(find.text('일정 고치기'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('event-title')), '새 회의');
    await tester.pump();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    expect(find.byType(EventEditorPage), findsNothing);
    expect(find.text('새 회의'), findsOneWidget);
    expect(repo.stored, hasLength(1));
  });

  testWidgets('복제 — 같은 내용의 새 일정', (tester) async {
    repo.stored.add(
      scheduleEvent(full, rule: const Recurrence(freq: RecurFreq.daily)),
    );
    await open(tester);
    await menu(tester, '복제');
    expect(find.text('새 일정'), findsOneWidget);
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    expect(repo.stored, hasLength(2));
    final copy = repo.stored.last;
    expect(copy.id, isNot('e'));
    expect(copy.content, full);
    expect(copy.rule, isNull);
  });

  testWidgets('지우기 — 확인하면 닫히고, 되돌리기로 살아난다', (tester) async {
    repo.stored.add(scheduleEvent(full));
    await open(tester);
    await menu(tester, '지우기');
    expect(find.text('휴지통으로 옮겨요. 30일 뒤에 완전히 지워져요.'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, '지우기'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    // 닫히는 동안 '지워진 일정' 안내가 번쩍이지 않는다.
    expect(find.text('지워진 일정이에요'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(EventDetailPage), findsNothing);
    expect(repo.stored.single.deletedAt, isNotNull);

    expect(find.text('일정을 휴지통으로 옮겼어요'), findsOneWidget);
    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(repo.stored.single.deletedAt, isNull);
  });

  testWidgets('되돌리기 스낵바는 5초 뒤 사라진다', (tester) async {
    repo.stored.add(scheduleEvent(full));
    await open(tester);
    await menu(tester, '지우기');
    await tester.tap(find.widgetWithText(TextButton, '지우기'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('되돌리기'), findsNothing);
  });

  testWidgets('되돌리기에 실패하면 알린다', (tester) async {
    repo.stored.add(scheduleEvent(full));
    await open(tester);
    await menu(tester, '지우기');
    await tester.tap(find.widgetWithText(TextButton, '지우기'));
    await tester.pumpAndSettle();
    repo.writeFailure = Exception('disk');
    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(find.text('되돌리지 못했어요'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('지우기를 취소하거나 실패하면 머문다', (tester) async {
    repo.stored.add(scheduleEvent(full));
    await open(tester);
    await menu(tester, '지우기');
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(repo.stored.single.deletedAt, isNull);
    expect(find.byType(EventDetailPage), findsOneWidget);

    repo.writeFailure = Exception('disk');
    await menu(tester, '지우기');
    await tester.tap(find.widgetWithText(TextButton, '지우기'));
    await tester.pumpAndSettle();
    expect(find.byType(EventDetailPage), findsOneWidget);
    expect(find.text('팀 회의'), findsOneWidget);
    expect(find.textContaining('휴지통으로 옮기지 못했어요'), findsOneWidget);
  });

  testWidgets('반복 일정의 모두 지우기 — 전체가 휴지통으로 간다고 말한다', (tester) async {
    repo.stored.add(
      scheduleEvent(full, rule: const Recurrence(freq: RecurFreq.daily)),
    );
    await open(tester);
    await menu(tester, '지우기');
    await tester.tap(find.text('모두'));
    await tester.pumpAndSettle();
    expect(find.textContaining('반복 전체를 휴지통으로'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, '지우기'));
    await tester.pumpAndSettle();
    final trashed = repo.stored.single;
    expect(trashed.deletedAt, isNotNull);
    expect(trashed.rule, const Recurrence(freq: RecurFreq.daily));
  });

  group('반복 일정', () {
    final series = scheduleEvent(
      shiftDays(full, -5),
      rule: const Recurrence(freq: RecurFreq.daily),
    );

    testWidgets('이 일정만 지우면 닫히고 되돌릴 수 있다', (tester) async {
      repo.stored.add(series);
      await open(tester);
      await menu(tester, '지우기');
      await tester.tap(find.text('이 일정만'));
      await tester.pumpAndSettle();
      expect(find.byType(EventDetailPage), findsNothing);
      expect(repo.storedExceptions['e'], hasLength(1));
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();
      expect(repo.storedExceptions['e'], isEmpty);
    });

    testWidgets('범위를 고르다 취소하면 머문다', (tester) async {
      repo.stored.add(series);
      await open(tester);
      await menu(tester, '지우기');
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
      expect(find.byType(EventDetailPage), findsOneWidget);
      expect(find.text('팀 회의'), findsOneWidget);
    });

    Future<void> edit(
      WidgetTester tester,
      String scope, {
      DateTime? start,
    }) async {
      await tester.tap(find.text('고치기'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('event-title')), '새 회의');
      if (start != null) {
        tester
            .element(find.byType(EventEditorForm))
            .read<EventEditorCubit>()
            .setStart(start);
      }
      await tester.pump();
      await tester.tap(find.text('저장'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(scope));
      await tester.pumpAndSettle();
      expect(find.byType(EventEditorPage), findsNothing);
    }

    for (final scope in ['이 일정만', '이후 모두']) {
      testWidgets('$scope 고치면 그 회차를 이어 보이고, 되돌리면 원래대로', (tester) async {
        repo.stored.add(series);
        await open(tester);
        await edit(tester, scope);
        expect(find.text('새 회의'), findsOneWidget);
        expect(find.text('오늘 14:00–15:00'), findsOneWidget);
        await tester.tap(find.text('되돌리기'));
        await tester.pumpAndSettle();
        expect(find.text('팀 회의'), findsOneWidget);
        expect(repo.stored, [series]);
      });
    }

    testWidgets('지우기를 연달아 눌러도 대화상자는 하나, 보던 것이 그대로', (tester) async {
      repo.stored.add(series);
      await open(tester);
      final gate = repo.eventGate = Completer<void>();
      await menu(tester, '지우기');
      await menu(tester, '지우기');
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(EditScopeDialog), findsOneWidget);
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
      expect(find.byType(EditScopeDialog), findsNothing);
      expect(find.text('팀 회의'), findsOneWidget);
    });

    for (final (name, rule) in [
      ('2주마다', const Recurrence(freq: RecurFreq.daily, interval: 2)),
      ('안 함', null),
    ]) {
      testWidgets('뒤 회차에서 모두 $name — 되돌리면 보던 회차로', (tester) async {
        repo.stored.add(series);
        await open(tester);
        await tester.tap(find.text('고치기'));
        await tester.pumpAndSettle();
        tester
            .element(find.byType(EventEditorForm))
            .read<EventEditorCubit>()
            .setRule(rule);
        await tester.pump();
        await tester.tap(find.text('저장'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('모두'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('저장'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(EventEditorPage), findsNothing);
        expect(find.text('오늘 14:00–15:00'), findsNothing);
        expect(find.text('팀 회의'), findsOneWidget);
        await tester.tap(find.text('되돌리기'));
        await tester.pump();
        for (var i = 0; i < 5; i++) {
          expect(find.text('지워진 일정이에요'), findsNothing);
          await tester.pump(const Duration(milliseconds: 20));
        }
        await tester.pumpAndSettle();
        expect(find.text('오늘 14:00–15:00'), findsOneWidget);
        expect(find.text('매일'), findsOneWidget);
      });
    }

    testWidgets('모두 날짜를 옮기면 옮긴 회차를 보인다', (tester) async {
      repo.stored.add(
        series.copyWith(
          content: shiftDays(full, -7),
          rule: const Recurrence(
            freq: RecurFreq.weekly,
            weekdays: {DateTime.wednesday},
          ),
        ),
      );
      await open(tester);
      await edit(tester, '모두', start: DateTime(2026, 11, 26, 14));
      expect(find.text('내일 14:00–15:00'), findsOneWidget);
      expect(find.text('매주 목'), findsOneWidget);
    });

    testWidgets('따로 고친 회차도 시리즈의 반복 말을 보인다', (tester) async {
      repo
        ..stored.add(
          series.copyWith(rule: const Recurrence(freq: RecurFreq.weekly)),
        )
        ..storedExceptions['e'] = [
          EventException(
            eventId: 'e',
            occurrenceDay: DateTime(2026, 11, 27),
            cancelled: false,
            overrideContent: shiftDays(full, 1),
            updatedAt: day,
          ),
        ];
      await pumpScheduleApp(
        tester,
        EventDetailPage(eventId: 'e', occurrenceDay: DateTime(2026, 11, 27)),
      );
      // 11월 20일(금)에 시작한 매주.
      expect(find.text('매주 금'), findsOneWidget);
    });
  });

  for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
    testWidgets('360dp · 글자 1.3배 · 다크에서 넘치지 않는다($locale)', (tester) async {
      final long = EventContent(
        categoryId: 'default',
        title: '아주 긴 일정 제목 ' * 6,
        note: '메모 ' * 200,
        place: '아주 긴 장소 이름 ' * 4,
        allDay: false,
        start: DateTime(2026, 11, 25, 22, 30),
        end: DateTime(2028, 10, 30, 23, 45),
        reminders: const [0, 5, 10, 30, 60],
      );
      repo.stored.add(scheduleEvent(long, rawRule: 'FREQ=HOURLY'));
      await open(tester, locale: locale, dark: true, textScale: 1.3);
      expect(find.byType(AppBanner), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
