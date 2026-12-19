import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/ai_fill/ai_filler.dart';
import 'package:walk/domain/alarm/holiday/holiday_calendar.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/schedule/entity/todo_item.dart';
import 'package:walk/domain/schedule/repository/schedule_preferences.dart';
import 'package:walk/domain/walk/entity/health_access.dart';
import 'package:walk/domain/walk/usecase/walk_use_case.dart';
import 'package:walk/presentation/schedule/cubit/schedule_cubit.dart';
import 'package:walk/presentation/schedule/page/schedule_page.dart';
import 'package:walk/presentation/schedule/widget/month_cell.dart';
import 'package:walk/presentation/schedule/widget/time_grid_header.dart';
import 'package:walk/presentation/settings/cubit/settings_permissions_cubit.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/schedule_fakes.dart';
import '../../../support/todo_fakes.dart';
import '../schedule_test_app.dart';

class _MockWalk extends Mock implements WalkUseCase {}

/// 할 일을 달력에 합친 일정 화면(2026-12-19) — 월 · 일 · 목록 보기의 할 일과 할 일 추가 시트.
void main() {
  late FakeScheduleRepository repo;
  late FakeSchedulePreferences prefs;
  late MutableClock clock;
  late ScheduleCubit cubit;
  late SettingsPermissionsCubit permissions;
  late FakeTodoFiller filler;
  late FakeTodoRepository todos;

  /// 2026-12-06(일) 9시.
  final today = DateTime(2026, 12, 6);

  setUp(() {
    final walk = _MockWalk();
    when(walk.access).thenAnswer((_) async => HealthAccess.granted);
    permissions = SettingsPermissionsCubit(
      fakeAlarmPermissions(FakePermissionSource()),
      walk,
    );
    repo = FakeScheduleRepository();
    prefs = FakeSchedulePreferences();
    clock = MutableClock(DateTime(2026, 12, 6, 9));
    filler = FakeTodoFiller();
    getIt
      ..registerSingleton<Clock>(clock)
      ..registerSingleton<HolidayCalendar>(FakeHolidayCalendar());
    todos = registerFakeTodos(clock, filler: filler);
  });

  tearDown(() async {
    await cubit.close();
    await permissions.close();
    await repo.close();
    await todos.close();
    await getIt.reset();
  });

  void addEvent(String title, DateTime start) => repo.stored.add(
    scheduleEvent(
      eventContent(title: title, start: start),
      id: title,
    ),
  );

  Future<void> pump(WidgetTester tester, ScheduleView view) async {
    prefs.lastView = view;
    cubit = ScheduleCubit(SpyScheduleUseCase(repo), prefs, clock);
    await pumpScheduleApp(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: cubit),
          BlocProvider.value(value: permissions),
        ],
        child: const SchedulePage(active: true),
      ),
      size: const Size(400, 900),
    );
  }

  Finder input() => find.byKey(const Key('todo-input'));
  Finder send() => find.byKey(const Key('todo-send'));

  Future<void> openAdd(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('schedule-add-todo')));
    await tester.pumpAndSettle();
  }

  Future<void> typeAndSend(WidgetTester tester, String text) async {
    await tester.enterText(input(), text);
    await tester.pump();
    await tester.tap(send());
    await tester.pumpAndSettle();
  }

  group('목록 보기', () {
    testWidgets('맨 위 지난 마감 · 날짜 없음, 날짜마다 남은 할 일이 일정 앞에', (tester) async {
      todos.stored['a'] = todoItem(
        'a',
        title: '보고서',
        due: DateTime(2026, 12, 5),
      );
      todos.stored['b'] = todoItem('b', title: '우유', sort: 1);
      todos.stored['c'] = todoItem(
        'c',
        title: '발표 준비',
        due: DateTime(2026, 12, 8),
      );
      addEvent('회의', DateTime(2026, 12, 8, 14));
      await pump(tester, ScheduleView.list);

      expect(find.text('지난 마감'), findsOneWidget);
      expect(find.text('날짜 없음'), findsOneWidget);
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('보고서'), lessThan(top('우유')));
      expect(top('우유'), lessThan(top('발표 준비')));
      expect(top('발표 준비'), lessThan(top('회의')));
    });

    testWidgets('일정이 하나도 없어도 할 일이 있으면 목록을 그린다', (tester) async {
      todos.stored['b'] = todoItem('b', title: '우유');
      await pump(tester, ScheduleView.list);
      expect(find.text('우유'), findsOneWidget);
    });

    testWidgets('체크하면 완료 묶음(접힘)으로, 펼치면 보인다', (tester) async {
      todos.stored['a'] = todoItem('a', title: '보고서');
      await pump(tester, ScheduleView.list);
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      expect(find.text('완료 1'), findsOneWidget);
      expect(find.text('보고서'), findsNothing);

      await tester.tap(find.byKey(const Key('todo-done-header')));
      await tester.pumpAndSettle();
      expect(find.text('보고서'), findsOneWidget);
      expect(todos.stored['a']!.done, isTrue);
    });

    testWidgets('완료 비우기는 확인 뒤 끝낸 것만 지운다', (tester) async {
      todos.stored['a'] = todoItem('a', title: '남김');
      todos.stored['b'] = todoItem(
        'b',
        title: '끝냄',
        doneAt: DateTime(2026, 12, 5),
      );
      await pump(tester, ScheduleView.list);
      await tester.tap(find.byKey(const Key('todo-done-header')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('todo-clear-done')));
      await tester.pumpAndSettle();
      expect(find.text('완료한 할 일 1개를 지울까요?'), findsOneWidget);
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();
      expect(todos.stored.keys, ['a']);
    });

    testWidgets('누르면 편집 시트 — 제목 · 마감 지우기를 저장한다', (tester) async {
      todos.stored['a'] = todoItem(
        'a',
        title: '보고서',
        due: DateTime(2026, 12, 9),
      );
      await pump(tester, ScheduleView.list);
      await tester.tap(find.text('보고서'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('todo-edit-title')),
        '보고서 쓰기',
      );
      await tester.tap(find.byTooltip('마감 지우기'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('todo-edit-save')));
      await tester.pumpAndSettle();
      expect(todos.stored['a']!.title, '보고서 쓰기');
      expect(todos.stored['a']!.due, isNull);
    });

    testWidgets('편집 시트에서 지우면 되돌리기 스낵바', (tester) async {
      todos.stored['a'] = todoItem('a', title: '보고서');
      await pump(tester, ScheduleView.list);
      await tester.tap(find.text('보고서'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('todo-edit-delete')));
      await tester.pumpAndSettle();
      expect(todos.stored, isEmpty);
      expect(find.text('할 일을 지웠어요'), findsOneWidget);
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();
      expect(todos.stored.keys, ['a']);
    });
  });

  group('월 보기', () {
    testWidgets('칸에 남은 할 일 수, 고른 날 아래에 할 일과 일정', (tester) async {
      todos.stored['a'] = todoItem(
        'a',
        title: '발표 준비',
        due: DateTime(2026, 12, 8),
      );
      todos.stored['b'] = todoItem(
        'b',
        title: '끝낸 일',
        due: DateTime(2026, 12, 8),
        doneAt: DateTime(2026, 12, 6),
      );
      addEvent('회의', DateTime(2026, 12, 8, 14));
      await pump(tester, ScheduleView.month);

      final cell = find.byWidgetPredicate(
        (w) => w is MonthCell && w.day == DateTime(2026, 12, 8) && w.inMonth,
      );
      expect(tester.widget<MonthCell>(cell).todos, 1);
      expect(
        find.descendant(
          of: cell,
          matching: find.byKey(const Key('month-cell-todos')),
        ),
        findsOneWidget,
      );
      expect(find.text('발표 준비'), findsNothing);

      await tester.tap(cell);
      await tester.pumpAndSettle();
      expect(find.text('발표 준비'), findsOneWidget);
      expect(find.text('끝낸 일'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('발표 준비')).dy,
        lessThan(tester.getTopLeft(find.text('회의').last).dy),
      );
    });

    testWidgets('오늘을 고르면 지난 마감도 함께, 일정이 없어도 빈 안내 대신 할 일', (tester) async {
      todos.stored['a'] = todoItem(
        'a',
        title: '보고서',
        due: DateTime(2026, 12, 3),
      );
      await pump(tester, ScheduleView.month);
      expect(cubit.state.selectedDay, today);
      expect(find.text('보고서'), findsOneWidget);
      expect(find.text('이 날은 일정이 없어요'), findsNothing);
    });
  });

  group('주 보기', () {
    Finder header(DateTime day) =>
        find.byWidgetPredicate((w) => w is TimeGridHeaderCell && w.day == day);
    Finder todoLine(DateTime day) => find.descendant(
      of: header(day),
      matching: find.byKey(const Key('time-grid-header-todos')),
    );

    testWidgets('날짜 머리에 그날 남은 할 일 수 — 끝낸 것은 세지 않는다', (tester) async {
      todos.stored['a'] = todoItem(
        'a',
        title: '발표 준비',
        due: DateTime(2026, 12, 8),
      );
      todos.stored['b'] = todoItem(
        'b',
        title: '자료',
        due: DateTime(2026, 12, 8),
      );
      todos.stored['c'] = todoItem(
        'c',
        title: '끝낸 일',
        due: DateTime(2026, 12, 9),
        doneAt: DateTime(2026, 12, 6),
      );
      await pump(tester, ScheduleView.week);

      expect(
        tester.widget<TimeGridHeaderCell>(header(DateTime(2026, 12, 8))).todos,
        2,
      );
      expect(todoLine(DateTime(2026, 12, 8)), findsOneWidget);
      expect(
        find.descendant(
          of: todoLine(DateTime(2026, 12, 8)),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
      expect(todoLine(DateTime(2026, 12, 9)), findsNothing);
      expect(find.byKey(const Key('day-todo-strip')), findsNothing);
      expect(
        tester.getSemantics(header(DateTime(2026, 12, 8))).label,
        contains('할 일 2개'),
      );
    });

    testWidgets('체크하면 수가 바로 줄고, 그 주에 남은 할 일이 없으면 줄도 거둔다', (tester) async {
      todos.stored['a'] = todoItem(
        'a',
        title: '우유',
        due: DateTime(2026, 12, 8),
      );
      await pump(tester, ScheduleView.week);
      final withTodos = tester.getSize(header(DateTime(2026, 12, 8))).height;

      await todos.save(
        todos.stored['a']!.copyWith(doneAt: DateTime(2026, 12, 6, 9)),
      );
      await tester.pumpAndSettle();
      expect(todoLine(DateTime(2026, 12, 8)), findsNothing);
      expect(
        tester.getSize(header(DateTime(2026, 12, 8))).height,
        lessThan(withTodos),
      );
    });

    testWidgets('일 보기 머리에는 수를 쓰지 않는다(위 띠가 있다)', (tester) async {
      todos.stored['a'] = todoItem('a', title: '우유', due: today);
      await pump(tester, ScheduleView.day);
      expect(todoLine(today), findsNothing);
      expect(find.byKey(const Key('day-todo-strip')), findsOneWidget);
    });

    for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
      testWidgets('360dp · 1.3배 · 공휴일과 함께여도 넘치지 않는다($locale)', (tester) async {
        getIt.unregister<HolidayCalendar>();
        getIt.registerSingleton<HolidayCalendar>(
          FakeHolidayCalendar({DateTime(2026, 12, 8): '아주 긴 공휴일 이름'}),
        );
        for (var d = 6; d <= 12; d++) {
          for (var i = 0; i < 12; i++) {
            todos.stored['$d-$i'] = todoItem(
              '$d-$i',
              due: DateTime(2026, 12, d),
            );
          }
        }
        prefs.lastView = ScheduleView.week;
        cubit = ScheduleCubit(SpyScheduleUseCase(repo), prefs, clock);
        await pumpScheduleApp(
          tester,
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: cubit),
              BlocProvider.value(value: permissions),
            ],
            child: const SchedulePage(active: true),
          ),
          locale: locale,
          size: const Size(360, 640),
          textScale: 1.3,
        );
        expect(tester.takeException(), isNull);
        expect(todoLine(DateTime(2026, 12, 12)), findsOneWidget);
      });
    }
  });

  group('일 보기', () {
    testWidgets('눈금 위 띠에 고른 날 할 일 — 체크하면 끝낸다', (tester) async {
      todos.stored['a'] = todoItem('a', title: '우유 사기', due: today);
      todos.stored['b'] = todoItem(
        'b',
        title: '모레 일',
        due: DateTime(2026, 12, 8),
      );
      await pump(tester, ScheduleView.day);
      expect(find.byKey(const Key('day-todo-strip')), findsOneWidget);
      expect(find.text('우유 사기'), findsOneWidget);
      expect(find.text('모레 일'), findsNothing);

      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      expect(todos.stored['a']!.done, isTrue);
    });

    testWidgets('할 일이 없으면 띠를 그리지 않는다', (tester) async {
      await pump(tester, ScheduleView.day);
      expect(find.byKey(const Key('day-todo-strip')), findsNothing);
    });
  });

  group('할 일 추가 시트', () {
    testWidgets('월 보기에서 열면 고른 날이 마감 — AI 없이 그대로 넣고 닫는다', (tester) async {
      await pump(tester, ScheduleView.month);
      await openAdd(tester);
      expect(find.text('할 일 추가'), findsWidgets);
      expect(find.text('오늘'), findsWidgets);
      await typeAndSend(tester, '우유 사기');

      final saved = todos.stored.values.single;
      expect(saved.title, '우유 사기');
      expect(saved.due, today);
      expect(input(), findsNothing);
    });

    testWidgets('목록 보기에서 열면 마감 없음', (tester) async {
      await pump(tester, ScheduleView.list);
      await openAdd(tester);
      expect(find.text('마감 없음'), findsOneWidget);
      await typeAndSend(tester, '계란');
      expect(todos.stored.values.single.due, isNull);
    });

    testWidgets('마감을 지우고 넣을 수 있다', (tester) async {
      await pump(tester, ScheduleView.day);
      await openAdd(tester);
      await tester.tap(find.byTooltip('마감 지우기'));
      await tester.pump();
      await typeAndSend(tester, '계란');
      expect(todos.stored.values.single.due, isNull);
    });

    testWidgets('공백만 적으면 보내기를 막는다', (tester) async {
      await pump(tester, ScheduleView.month);
      await openAdd(tester);
      await tester.enterText(input(), '   ');
      await tester.pump();
      expect(tester.widget<IconButton>(send()).onPressed, isNull);
    });

    testWidgets('AI 가 나누면 확인 시트 — 마감 없는 항목은 고른 날, 고른 것만 넣는다', (tester) async {
      filler
        ..available = const AiFillAvailability.ready(ChatVendor.anthropic)
        ..items = ([
          TodoDraft(title: '보고서 쓰기', due: DateTime(2026, 12, 7)),
          const TodoDraft(title: '우유 사기'),
          const TodoDraft(title: '계란 사기'),
        ]);
      await pump(tester, ScheduleView.month);
      await openAdd(tester);
      await typeAndSend(tester, '내일까지 보고서, 장보기 우유 계란');

      expect(find.text('할 일 확인'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('todo-confirm-check-2')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('todo-confirm-add')));
      await tester.pumpAndSettle();

      final byTitle = {for (final t in todos.stored.values) t.title: t.due};
      expect(byTitle, {'보고서 쓰기': DateTime(2026, 12, 7), '우유 사기': today});
      expect(input(), findsNothing);
    });

    testWidgets('확인 시트를 닫으면 쓰지 않고 입력이 남는다', (tester) async {
      filler
        ..available = const AiFillAvailability.ready(ChatVendor.anthropic)
        ..items = ([const TodoDraft(title: '우유 사기')]);
      await pump(tester, ScheduleView.list);
      await openAdd(tester);
      await typeAndSend(tester, '우유');
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();

      expect(todos.stored, isEmpty);
      expect(tester.widget<TextField>(input()).controller!.text, '우유');
    });

    testWidgets('AI 정리가 실패하면 그대로 넣고 안내한다', (tester) async {
      filler.available = const AiFillAvailability.ready(ChatVendor.anthropic);
      await pump(tester, ScheduleView.list);
      await openAdd(tester);
      await typeAndSend(tester, '보고서');
      expect(find.text('AI 정리를 못 해 적은 그대로 넣었어요'), findsOneWidget);
      expect(todos.stored.values.single.title, '보고서');
    });

    testWidgets('공통 AI로 채우기 동의를 물어 켜면 정리한다', (tester) async {
      filler
        ..available = const AiFillAvailability.needsConsent(
          ChatVendor.anthropic,
        )
        ..items = ([const TodoDraft(title: '우유 사기')]);
      await pump(tester, ScheduleView.list);
      await openAdd(tester);
      await typeAndSend(tester, '우유');
      expect(find.text('AI로 채우기'), findsOneWidget);
      await tester.tap(find.text('켜기'));
      await tester.pumpAndSettle();
      expect(filler.consented, ChatVendor.anthropic);
      expect(find.text('할 일 확인'), findsOneWidget);
    });

    testWidgets('동의에서 안 함이면 끄고 그대로 넣는다', (tester) async {
      filler.available = const AiFillAvailability.needsConsent(
        ChatVendor.openai,
      );
      await pump(tester, ScheduleView.list);
      await openAdd(tester);
      await typeAndSend(tester, '우유');
      await tester.tap(find.text('안 함'));
      await tester.pumpAndSettle();
      expect(filler.declined, isTrue);
      expect(todos.stored.values.single.title, '우유');
    });

    testWidgets('정리하는 동안 보내기 대신 진행 표시', (tester) async {
      filler
        ..available = const AiFillAvailability.ready(ChatVendor.anthropic)
        ..gate = Completer<void>();
      await pump(tester, ScheduleView.list);
      await openAdd(tester);
      await tester.enterText(input(), '보고서');
      await tester.pump();
      await tester.tap(send());
      await tester.pump();
      expect(send(), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      filler.gate!.complete();
      await tester.pumpAndSettle();
    });
  });
}
