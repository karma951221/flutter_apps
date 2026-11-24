import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/schedule/entity/event_exception.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/usecase/schedule_use_case.dart';
import 'package:walk/domain/transit/entity/transit_point.dart';
import 'package:walk/domain/transit/usecase/transit_point_suggestions.dart';
import 'package:walk/presentation/alarm/widget/alarm_time_wheel.dart';
import 'package:walk/presentation/schedule/cubit/event_editor_cubit.dart';
import 'package:walk/presentation/schedule/cubit/event_editor_state.dart';
import 'package:walk/presentation/schedule/page/event_editor_page.dart';
import 'package:walk/presentation/schedule/widget/edit_scope_dialog.dart';
import 'package:walk/presentation/schedule/widget/event_editor_form.dart';
import 'package:walk/presentation/transit/cubit/point_picker_cubit.dart';
import 'package:walk/presentation/transit/cubit/point_picker_state.dart';
import 'package:walk/presentation/transit/page/point_picker_page.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/schedule_fakes.dart';
import '../schedule_test_app.dart';

class _MockPicker extends MockCubit<PointPickerState>
    implements PointPickerCubit {}

class _MockSuggestions extends Mock implements TransitPointSuggestions {}

void main() {
  late FakeScheduleRepository repo;
  late FakeEventReminderScheduler reminders;
  SavedEvent? result;
  var closed = false;

  final clock = MutableClock(DateTime(2026, 11, 25, 10));

  setUp(() {
    result = null;
    closed = false;
    repo = FakeScheduleRepository();
    final picker = _MockPicker();
    when(() => picker.state).thenReturn(const PointPickerState());
    when(picker.load).thenAnswer((_) async {});
    reminders = FakeEventReminderScheduler();
    final useCase = scheduleUseCase(repo, reminders: reminders);
    getIt
      ..registerSingleton<Clock>(clock)
      ..registerSingleton<ScheduleUseCase>(useCase)
      ..registerFactory(
        () => EventEditorCubit(
          useCase,
          FakeSchedulePreferences(),
          clock,
          SeqIds(),
          fakeAlarmPermissions(),
        ),
      )
      ..registerFactory<PointPickerCubit>(() => picker)
      ..registerSingleton<TransitPointSuggestions>(_MockSuggestions());
  });
  tearDown(() async {
    await repo.close();
    await getIt.reset();
  });

  Future<void> open(
    WidgetTester tester, {
    String? eventId,
    DateTime? day,
    EventContent? initial,
    Locale locale = const Locale('ko'),
    bool dark = false,
    Size size = const Size(400, 900),
    double textScale = 1,
  }) async {
    await pumpScheduleApp(
      tester,
      Builder(
        builder: (context) => AppButton.primary(
          label: '열기',
          onPressed: () async {
            result = await EventEditorPage.open(
              context,
              eventId: eventId,
              occurrenceDay: day,
              initial: initial,
            );
            closed = true;
          },
        ),
      ),
      locale: locale,
      dark: dark,
      size: size,
      textScale: textScale,
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
  }

  DateTime at(int h, [int m = 0]) => DateTime(2026, 11, 25, h, m);
  Finder key(String k) => find.byKey(Key(k));
  String label(WidgetTester tester, String k) =>
      tester.widget<AppButton>(key(k)).label;
  AppButton saveButton(WidgetTester tester) =>
      tester.widget<AppButton>(key('event-save'));
  Future<void> save(WidgetTester tester) async {
    await tester.tap(key('event-save'));
    await tester.pumpAndSettle();
  }

  /// 달력에서 [day] 일을 고른다.
  Future<void> pickDate(WidgetTester tester, String k, int day) async {
    await tester.tap(key(k));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.text('$day'),
      ),
    );
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
  }

  /// 휠을 돌린 것처럼 [time] 을 고른다.
  Future<void> pickTime(WidgetTester tester, String k, TimeOfDay time) async {
    await tester.tap(key(k));
    await tester.pumpAndSettle();
    tester.widget<AlarmTimeWheel>(find.byType(AlarmTimeWheel)).onChanged(time);
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
  }

  testWidgets('새 일정 — 기본 시각, 저장하면 닫히며 true', (tester) async {
    await open(tester);
    expect(find.text('새 일정'), findsOneWidget);
    expect(label(tester, 'event-start-date'), '11월 25일 (수)');
    expect(label(tester, 'event-start-time'), '11:00');
    expect(label(tester, 'event-end-time'), '12:00');

    await tester.enterText(key('event-title'), '회의');
    await tester.enterText(key('event-note'), '자료');
    await tester.pump();
    await save(tester);
    expect(closed, isTrue);
    expect(result, isNotNull);
    final saved = repo.stored.single.content;
    expect((saved.title, saved.note), ('회의', '자료'));
    expect(saved.reminders, [10]);
  });

  testWidgets('알림 걸기가 멈춰 있어도 저장하면 닫힌다', (tester) async {
    reminders.gate = Completer<void>();
    await open(tester);
    await tester.enterText(key('event-title'), '회의');
    await tester.pump();
    await save(tester);
    expect(closed, isTrue);
    expect(repo.stored.single.content.title, '회의');
  });

  Future<void> reveal(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
  }

  testWidgets('알림 — 기본 알림이 있고, 더하고 빼서 저장한다', (tester) async {
    await open(tester);
    expect(find.text('10분 전'), findsOneWidget);
    await reveal(tester, key('event-reminder-add'));
    await tester.tap(key('event-reminder-add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1시간 전'));
    await tester.pumpAndSettle();
    await reveal(tester, find.byTooltip('알림 빼기: 10분 전'));
    await tester.tap(find.byTooltip('알림 빼기: 10분 전'));
    await tester.pumpAndSettle();
    await save(tester);
    expect(repo.stored.single.content.reminders, [60]);
  });

  testWidgets('알림 — 종일을 켜면 날 단위 알림만 고른다', (tester) async {
    await open(tester);
    await tester.tap(find.text('종일'));
    await tester.pumpAndSettle();
    expect(find.text('당일'), findsOneWidget);
    await reveal(tester, key('event-reminder-add'));
    await tester.tap(key('event-reminder-add'));
    await tester.pumpAndSettle();
    expect(find.text('1시간 전'), findsNothing);
    expect(find.text('직접 입력'), findsNothing);
    await tester.tap(find.text('1주 전'));
    await tester.pumpAndSettle();
    await save(tester);
    expect(repo.stored.single.content.reminders, [0, 7 * 1440]);
  });

  testWidgets('알림 — 반복 일정도 고칠 수 있다', (tester) async {
    repo.stored.add(
      scheduleEvent(
        eventContent(start: at(14)).copyWith(reminders: [10]),
        rule: const Recurrence(freq: RecurFreq.daily),
      ),
    );
    await open(tester, eventId: 'e');
    await reveal(tester, find.byTooltip('알림 빼기: 10분 전'));
    await tester.tap(find.byTooltip('알림 빼기: 10분 전'));
    await tester.pumpAndSettle();
    await save(tester);
    await tester.tap(find.text('모두'));
    await tester.pumpAndSettle();
    expect(repo.stored.single.content.reminders, isEmpty);
  });

  testWidgets('제목을 비우면 (제목 없음)', (tester) async {
    await open(tester);
    await save(tester);
    expect(repo.stored.single.content.title, '(제목 없음)');
  });

  testWidgets('시작 날짜 · 시각을 옮기면 끝이 따라간다', (tester) async {
    await open(tester, initial: eventContent(start: at(14)));
    await pickDate(tester, 'event-start-date', 27);
    expect(label(tester, 'event-start-date'), '11월 27일 (금)');
    expect(label(tester, 'event-end-date'), '11월 27일 (금)');

    await pickTime(
      tester,
      'event-start-time',
      const TimeOfDay(hour: 23, minute: 30),
    );
    expect(label(tester, 'event-start-time'), '23:30');
    expect(label(tester, 'event-end-date'), '11월 28일 (토)');
    expect(label(tester, 'event-end-time'), '00:30');
  });

  testWidgets('끝 < 시작이면 끝 칸에 알리고 저장을 막는다', (tester) async {
    await open(tester, initial: eventContent(start: at(14)));
    expect(find.text('끝이 시작보다 앞이에요'), findsNothing);
    await pickTime(
      tester,
      'event-end-time',
      const TimeOfDay(hour: 13, minute: 0),
    );
    expect(find.text('끝이 시작보다 앞이에요'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNull);

    await pickTime(
      tester,
      'event-end-time',
      const TimeOfDay(hour: 14, minute: 0),
    );
    expect(find.text('끝이 시작보다 앞이에요'), findsNothing);
    expect(saveButton(tester).onPressed, isNotNull);
  });

  testWidgets('종일을 켜면 시각이 숨고 날짜만 저장한다', (tester) async {
    await open(tester, initial: eventContent(start: at(14)));
    await tester.tap(find.text('종일'));
    await tester.pumpAndSettle();
    expect(key('event-start-time'), findsNothing);
    expect(key('event-end-time'), findsNothing);
    expect(key('event-start-date'), findsOneWidget);
    await save(tester);
    final saved = repo.stored.single.content;
    expect(saved.allDay, isTrue);
    expect(saved.start, DateTime(2026, 11, 25));
    expect(saved.end, DateTime(2026, 11, 25));
  });

  testWidgets('달력 밖의 날짜(옛 · 먼 훗날)여도 날짜 고르기가 열린다', (tester) async {
    await open(
      tester,
      initial: eventContent(
        allDay: true,
        start: DateTime(1950, 5, 5),
        end: DateTime(2150, 5, 5),
      ),
    );
    for (final k in ['event-start-date', 'event-end-date']) {
      await tester.tap(key(k));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
    }
  });

  group('나가기', () {
    testWidgets('바꾼 것이 없으면 묻지 않는다', (tester) async {
      await open(tester, initial: eventContent(start: at(14)));
      await tester.tap(find.byTooltip('닫기'));
      await tester.pumpAndSettle();
      expect(closed, isTrue);
      expect(result, isNull);
    });

    testWidgets('바꿨으면 묻고, 취소하면 쓴 것이 남는다', (tester) async {
      await open(tester, initial: eventContent(start: at(14)));
      await tester.enterText(key('event-title'), '쓴 것');
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('작성을 그만둘까요?'), findsOneWidget);
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
      expect(closed, isFalse);
      expect(find.text('쓴 것'), findsOneWidget);

      await tester.tap(find.byTooltip('닫기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('그만두기'));
      await tester.pumpAndSettle();
      expect(closed, isTrue);
      expect(result, isNull);
      expect(repo.stored, isEmpty);
    });
  });

  testWidgets('겹치는 일정은 띠로 알리고 막지 않는다', (tester) async {
    repo.stored.addAll([
      scheduleEvent(
        eventContent(title: '팀 회의', start: at(14)),
        id: 'a',
      ),
      scheduleEvent(
        eventContent(title: '저녁', start: at(14, 30)),
        id: 'b',
      ),
    ]);
    await open(tester, initial: eventContent(start: at(14)));
    expect(
      find.widgetWithText(AppBanner, '같은 시간에 다른 일정이 있어요: 팀 회의 외 1개'),
      findsOneWidget,
    );
    await pickTime(
      tester,
      'event-start-time',
      const TimeOfDay(hour: 15, minute: 0),
    );
    expect(
      find.widgetWithText(AppBanner, '같은 시간에 다른 일정이 있어요: 저녁'),
      findsOneWidget,
    );
    await save(tester);
    expect(repo.stored, hasLength(3));
  });

  testWidgets('분류를 고른다', (tester) async {
    repo.storedCategories = [defaultCategory, eventCategory('work')];
    await open(tester, initial: eventContent(start: at(14)));
    await tester.tap(find.text('내 일정'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('업무'));
    await tester.pumpAndSettle();
    expect(find.text('업무'), findsOneWidget);
    await save(tester);
    expect(repo.stored.single.content.categoryId, 'work');
  });

  group('숨긴 분류', () {
    const saved = '숨긴 분류에 저장했어요. 일정 화면에는 보이지 않아요';
    final hiddenWork = eventCategory('work', visible: false);
    Finder snackBar(String text) =>
        find.descendant(of: find.byType(SnackBar), matching: find.text(text));

    testWidgets('분류 칸과 고르기에 숨김이라고 적는다', (tester) async {
      repo.storedCategories = [defaultCategory, hiddenWork];
      await open(tester, initial: eventContent(start: at(14)));
      expect(find.textContaining('숨김'), findsNothing);
      await tester.tap(find.text('내 일정'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.widgetWithText(AppSelectTile, '업무'),
          matching: find.text('숨김'),
        ),
        findsOneWidget,
      );
      expect(find.text('숨김'), findsOneWidget);
      await tester.tap(find.text('업무'));
      await tester.pumpAndSettle();
      expect(find.text('업무 · 숨김'), findsOneWidget);
    });

    testWidgets('기본 분류가 숨겨져 있으면 새 일정을 저장할 때 알린다', (tester) async {
      repo.storedCategories = [defaultCategory.copyWith(visible: false)];
      await open(tester);
      expect(find.text('내 일정 · 숨김'), findsOneWidget);
      await save(tester);
      expect(closed, isTrue);
      expect(snackBar(saved), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.byIcon(Icons.info_outline),
        ),
        findsOneWidget,
      );
    });

    testWidgets('보이는 분류면 알리지 않는다', (tester) async {
      repo.storedCategories = [defaultCategory, hiddenWork];
      await open(tester);
      await save(tester);
      expect(closed, isTrue);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('바꾼 것 없이 저장을 누르면 알리지 않는다', (tester) async {
      repo
        ..storedCategories = [defaultCategory, hiddenWork]
        ..stored.add(
          scheduleEvent(eventContent(start: at(14), categoryId: 'work')),
        );
      await open(tester, eventId: 'e');
      await save(tester);
      expect(closed, isTrue);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('홑 일정을 숨긴 분류로 옮기면 알린다', (tester) async {
      repo
        ..storedCategories = [defaultCategory, hiddenWork]
        ..stored.add(scheduleEvent(eventContent(start: at(14))));
      await open(tester, eventId: 'e');
      await tester.tap(find.text('내 일정'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('업무'));
      await tester.pumpAndSettle();
      await save(tester);
      expect(snackBar(saved), findsOneWidget);
    });

    Future<void> editSeries(WidgetTester tester) async {
      repo
        ..storedCategories = [defaultCategory, hiddenWork]
        ..stored.add(
          scheduleEvent(
            eventContent(
              title: '회의',
              start: DateTime(2026, 11, 4, 14),
              categoryId: 'work',
            ),
            rule: const Recurrence(
              freq: RecurFreq.weekly,
              weekdays: {DateTime.wednesday},
            ),
          ),
        );
      await open(tester, eventId: 'e', day: DateTime(2026, 11, 25));
      await tester.enterText(key('event-title'), '새 제목');
      await tester.pump();
      await save(tester);
    }

    testWidgets('이 일정만 — 되돌리기 스낵바에 함께 말한다', (tester) async {
      await editSeries(tester);
      await tester.tap(find.text('이 일정만'));
      await tester.pumpAndSettle();
      expect(snackBar('일정을 고쳤어요\n$saved'), findsOneWidget);
      expect(find.text('되돌리기'), findsOneWidget);
    });

    testWidgets('모두 — 알린다', (tester) async {
      await editSeries(tester);
      await tester.tap(find.text('모두'));
      await tester.pumpAndSettle();
      expect(snackBar(saved), findsOneWidget);
    });
  });

  group('장소 찾기', () {
    Future<void> pick(WidgetTester tester, String label) async {
      await tester.ensureVisible(find.text('장소 찾기'));
      await tester.tap(find.text('장소 찾기'));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byType(PointPickerView))).pop(
        TransitPoint(
          lat: 37.5,
          lng: 127,
          label: label,
          source: TransitPointSource.address,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('고르면 글자와 좌표, 글자를 고치면 좌표를 버린다', (tester) async {
      await open(tester, initial: eventContent(start: at(14)));
      await pick(tester, '강남역');
      expect(find.text('강남역'), findsOneWidget);
      await save(tester);
      final saved = repo.stored.single.content;
      expect((saved.place, saved.lat, saved.lng), ('강남역', 37.5, 127.0));

      await open(tester, eventId: repo.stored.single.id);
      await tester.enterText(key('event-place'), '강남역 2번 출구');
      await tester.pump();
      await save(tester);
      final edited = repo.stored.single.content;
      expect((edited.place, edited.lat, edited.lng), ('강남역 2번 출구', null, null));
    });

    testWidgets('긴 이름은 50자까지, 이름이 없으면 현재 위치', (tester) async {
      await open(tester, initial: eventContent(start: at(14)));
      await pick(tester, '가' * 60);
      expect(find.text('가' * 50), findsOneWidget);
      await pick(tester, '');
      expect(find.text('현재 위치'), findsOneWidget);
    });

    testWidgets('그냥 닫으면 그대로', (tester) async {
      await open(
        tester,
        initial: eventContent(start: at(14), place: '회사'),
      );
      await tester.ensureVisible(find.text('장소 찾기'));
      await tester.tap(find.text('장소 찾기'));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byType(PointPickerView))).pop();
      await tester.pumpAndSettle();
      expect(find.text('회사'), findsOneWidget);
    });
  });

  testWidgets('글자 제한 60 · 50 · 1,000', (tester) async {
    await open(tester);
    int? max(String k) => tester.widget<TextField>(key(k)).maxLength;
    expect(max('event-title'), 60);
    expect(max('event-place'), 50);
    expect(max('event-note'), 1000);
  });

  group('저장', () {
    testWidgets('실패하면 머물고 알린다 — 쓴 것은 남는다', (tester) async {
      await open(tester);
      await tester.enterText(key('event-title'), '쓴 것');
      await tester.pump();
      repo.writeFailure = Exception('disk');
      await save(tester);
      expect(closed, isFalse);
      expect(find.text('일정을 저장하지 못했어요'), findsOneWidget);
      expect(find.text('쓴 것'), findsOneWidget);

      repo.writeFailure = null;
      await save(tester);
      expect(result, isNotNull);
      expect(repo.stored, hasLength(1));
    });

    testWidgets('고치는 사이 지워졌으면 되살리지 않고 알린다', (tester) async {
      repo.stored.add(scheduleEvent(eventContent(title: '회의', start: at(14))));
      await open(tester, eventId: 'e');
      await tester.enterText(key('event-title'), '쓴 것');
      await tester.pump();
      await repo.trash('e');
      await save(tester);
      expect(closed, isFalse);
      expect(find.text('지워진 일정이에요'), findsOneWidget);
      expect(find.text('쓴 것'), findsOneWidget);
      expect(repo.stored.single.deletedAt, isNotNull);
    });

    testWidgets('연달아 눌러도 한 번만, 저장하는 동안은 나가거나 고칠 수 없다', (tester) async {
      await open(tester);
      final gate = repo.saveGate = Completer<void>();
      await tester.tap(key('event-save'));
      await tester.tap(key('event-save'));
      await tester.pump();
      expect(saveButton(tester).onPressed, isNull);
      await tester.tap(key('event-start-date'), warnIfMissed: false);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsNothing);
      expect(closed, isFalse);
      gate.complete();
      await tester.pumpAndSettle();
      expect(closed, isTrue);
      expect(result, isNotNull);
      expect(repo.saves, 1);
    });
  });

  group('반복', () {
    // 매주 수요일, 11월 4일부터. 연 회차는 11월 25일.
    const weekly = Recurrence(
      freq: RecurFreq.weekly,
      weekdays: {DateTime.wednesday},
    );
    final series = scheduleEvent(
      eventContent(title: '회의', start: DateTime(2026, 11, 4, 14)),
      rule: weekly,
    );
    final day = DateTime(2026, 11, 25);
    EventException exception(DateTime on, [EventContent? c]) => EventException(
      eventId: 'e',
      occurrenceDay: on,
      cancelled: c == null,
      overrideContent: c,
      updatedAt: day,
    );
    String repeat(WidgetTester tester) =>
        ((tester.widget<AppListTile>(key('event-repeat')).subtitle! as Text)
            .data)!;
    Future<void> openSeries(
      WidgetTester tester, {
      ScheduleEvent? event,
      DateTime? on,
    }) async {
      repo.stored.add(event ?? series);
      await open(tester, eventId: 'e', day: on ?? day);
    }

    Future<void> pickRule(WidgetTester tester, String choice) async {
      await reveal(tester, key('event-repeat'));
      await tester.tap(key('event-repeat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(choice));
      await tester.pumpAndSettle();
    }

    Future<void> retitle(WidgetTester tester, [String title = '새 제목']) async {
      await tester.enterText(key('event-title'), title);
      await tester.pump();
    }

    testWidgets('새 일정 — 고르면 반복 말이 보이고 규칙이 저장된다', (tester) async {
      await open(tester, initial: eventContent(start: at(14)));
      expect(repeat(tester), '안 함');
      await pickRule(tester, '매주 수');
      expect(repeat(tester), '매주 수');
      await save(tester);
      expect(repo.stored.single.rule, weekly);
      expect(result, (eventId: 'id-1', day: day));
    });

    testWidgets('시작이 규칙에 안 맞으면 옮길 날을 저장 전에 말한다', (tester) async {
      await open(tester, initial: eventContent(start: at(14)));
      await pickRule(tester, '매주 수');
      expect(find.textContaining('옮겨 저장해요'), findsNothing);
      await reveal(tester, key('event-start-date'));
      await pickDate(tester, 'event-start-date', 27);
      expect(find.text('반복에 맞춰 12월 2일 (수)로 옮겨 저장해요'), findsOneWidget);
      await save(tester);
      expect(repo.stored.single.content.start, DateTime(2026, 12, 2, 14));
    });

    testWidgets('첫 일정이 끝나는 날 뒤면 알리고 저장을 막는다', (tester) async {
      await open(tester, initial: eventContent(start: at(14)));
      final context = tester.element(find.byType(EventEditorForm));
      context.read<EventEditorCubit>().setRule(
        weekly.copyWith(until: DateTime(2026, 11, 26)),
      );
      await tester.pumpAndSettle();
      expect(saveButton(tester).onPressed, isNotNull);
      await pickDate(tester, 'event-start-date', 27);
      expect(
        find.widgetWithText(AppBanner, '반복이 끝나는 날이 첫 일정보다 앞이에요'),
        findsOneWidget,
      );
      expect(saveButton(tester).onPressed, isNull);
    });

    testWidgets('연 회차의 날짜 · 시각을 보이고 잠그지 않는다', (tester) async {
      await openSeries(tester);
      expect(label(tester, 'event-start-date'), '11월 25일 (수)');
      expect(repeat(tester), '매주 수');
      for (final k in ['event-start-date', 'event-end-time']) {
        expect(tester.widget<AppButton>(key(k)).onPressed, isNotNull);
      }
    });

    testWidgets('바꾼 것이 없으면 묻지 않고 닫힌다', (tester) async {
      await openSeries(tester);
      await save(tester);
      expect(find.byType(EditScopeDialog), findsNothing);
      expect(closed, isTrue);
      expect(repo.stored, [series]);
    });

    group('뒤 회차에서 반복을 바꿔 모두', () {
      // 매주 화요일, 11월 3일부터.
      const tuesdays = Recurrence(
        freq: RecurFreq.weekly,
        weekdays: {DateTime.tuesday},
      );
      final tuesday = scheduleEvent(
        eventContent(title: '회의', start: DateTime(2026, 11, 3, 14)),
        rule: tuesdays,
      );
      const two = Recurrence(freq: RecurFreq.weekly, interval: 2);

      Future<void> change(
        WidgetTester tester,
        DateTime on,
        Recurrence? rule,
      ) async {
        await openSeries(tester, event: tuesday, on: on);
        tester
            .element(find.byType(EventEditorForm))
            .read<EventEditorCubit>()
            .setRule(rule);
        await tester.pumpAndSettle();
      }

      for (final (name, on, rule, text, days) in [
        (
          '2주마다 월',
          DateTime(2026, 11, 10),
          two.copyWith(weekdays: {DateTime.monday}),
          '반복 전체가 바뀌어요. 11월 9일 (월)부터 2주마다 월.\n'
              '보고 있던 11월 10일에는 더 이상 없어요.',
          [(11, 9), (11, 23), (12, 7), (12, 21)],
        ),
        (
          '매년',
          DateTime(2026, 12, 8),
          const Recurrence(freq: RecurFreq.yearly),
          '반복 전체가 바뀌어요. 11월 3일 (화)부터 매년.\n'
              '보고 있던 12월 8일에는 더 이상 없어요.',
          [(11, 3)],
        ),
        (
          '안 함',
          DateTime(2026, 12, 8),
          null,
          '11월 3일 (화) 하루만 남아요.\n보고 있던 12월 8일에는 더 이상 없어요.',
          [(11, 3)],
        ),
        (
          '2주마다 화',
          DateTime(2026, 12, 8),
          two.copyWith(weekdays: {DateTime.tuesday}),
          '반복 전체가 바뀌어요. 11월 3일 (화)부터 2주마다 화.\n'
              '보고 있던 12월 8일에는 더 이상 없어요.',
          [(11, 3), (11, 17), (12, 1), (12, 15), (12, 29)],
        ),
        (
          '3회',
          DateTime(2026, 12, 8),
          tuesdays.copyWith(count: 3),
          '반복 전체가 바뀌어요. 11월 3일 (화)부터 매주 화 · 3회.\n'
              '보고 있던 12월 8일에는 더 이상 없어요.',
          [(11, 3), (11, 10), (11, 17)],
        ),
        (
          '남는 날',
          DateTime(2026, 12, 8),
          tuesdays.copyWith(weekdays: {DateTime.monday, DateTime.tuesday}),
          '반복 전체가 바뀌어요. 11월 3일 (화)부터 매주 월, 화.\n'
              '보고 있던 12월 8일에는 그대로 있어요.',
          null,
        ),
      ]) {
        testWidgets('$name — 실제 결과를 말하고 확인받으며 되돌릴 수 있다', (tester) async {
          await change(tester, on, rule);
          await save(tester);
          await tester.tap(find.text('모두'));
          await tester.pumpAndSettle();
          expect(find.text(text), findsOneWidget);
          final dialog = find.byType(AlertDialog);
          await tester.tap(
            find.descendant(of: dialog, matching: find.text('취소')),
          );
          await tester.pumpAndSettle();
          expect(closed, isFalse);
          expect(repo.stored, [tuesday]);

          await save(tester);
          await tester.tap(find.text('모두'));
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(of: dialog, matching: find.text('저장')),
          );
          await tester.pumpAndSettle();
          expect(closed, isTrue);
          if (days != null) {
            final all = await scheduleUseCase(
              repo,
            ).occurrences(DateTime(2026, 11), DateTime(2027));
            expect([
              for (final o in all) (o.content.start.month, o.content.start.day),
            ], days);
          }
          expect(find.text('일정을 고쳤어요'), findsOneWidget);
          await tester.tap(find.text('되돌리기'));
          await tester.pumpAndSettle();
          expect(repo.stored, [tuesday]);
        });
      }

      testWidgets('옮길 날은 이후 모두의 것이라고 말하고, 그 날짜에서 시작한다', (tester) async {
        await change(
          tester,
          DateTime(2026, 11, 10),
          two.copyWith(weekdays: {DateTime.monday}),
        );
        expect(find.textContaining('옮겨 저장해요'), findsNothing);
        expect(find.text('‘이후 모두’로 고치면 11월 16일 (월)부터예요'), findsOneWidget);
        await save(tester);
        expect(
          tester.getTopLeft(find.text('이후 모두')).dy,
          lessThan(tester.getTopLeft(find.text('모두')).dy),
        );
        await tester.tap(find.text('이후 모두'));
        await tester.pumpAndSettle();
        expect(closed, isTrue);
        expect(
          repo.stored.firstWhere((e) => e.id == 'id-1').content.start,
          DateTime(2026, 11, 16, 14),
        );
      });

      testWidgets('범위를 모르는 동안은 겹침을 말하지 않는다', (tester) async {
        repo.stored.add(
          scheduleEvent(
            eventContent(title: '겹침', start: DateTime(2026, 11, 16, 14)),
            id: 'm',
          ),
        );
        await change(
          tester,
          DateTime(2026, 11, 10),
          two.copyWith(weekdays: {DateTime.monday}),
        );
        expect(find.textContaining('겹침'), findsNothing);
      });

      testWidgets('사라질 회차도 함께 말한다', (tester) async {
        repo.storedExceptions['e'] = [exception(DateTime(2026, 11, 10))];
        await change(
          tester,
          DateTime(2026, 12, 8),
          const Recurrence(freq: RecurFreq.yearly),
        );
        await save(tester);
        await tester.tap(find.text('모두'));
        await tester.pumpAndSettle();
        expect(
          find.text(
            '반복 전체가 바뀌어요. 11월 3일 (화)부터 매년.\n'
            '보고 있던 12월 8일에는 더 이상 없어요.\n'
            '지운 날 1개가 사라져요.',
          ),
          findsOneWidget,
        );
      });

      testWidgets('첫 날이 지운 날이면 보이는 첫 날을 말한다', (tester) async {
        repo.storedExceptions['e'] = [exception(DateTime(2026, 11, 3))];
        await change(
          tester,
          DateTime(2026, 12, 8),
          tuesdays.copyWith(interval: 2),
        );
        await save(tester);
        await tester.tap(find.text('모두'));
        await tester.pumpAndSettle();
        expect(find.textContaining('11월 17일 (화)부터 2주마다 화'), findsOneWidget);
      });

      for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
        testWidgets('확인 — 360dp · 글자 1.3배 · 다크에서 넘치지 않는다($locale)', (
          tester,
        ) async {
          repo
            ..stored.add(tuesday)
            ..storedExceptions['e'] = [
              exception(DateTime(2026, 11, 10)),
              exception(
                DateTime(2026, 11, 17),
                eventContent(start: DateTime(2026, 11, 18, 9)),
              ),
            ];
          await open(
            tester,
            eventId: 'e',
            day: DateTime(2026, 12, 8),
            locale: locale,
            dark: true,
            size: const Size(360, 640),
            textScale: 1.3,
          );
          tester
              .element(find.byType(EventEditorForm))
              .read<EventEditorCubit>()
              .setRule(
                two.copyWith(
                  weekdays: {1, 3, 4, 5},
                  until: DateTime(2027, 12, 30),
                ),
              );
          await tester.pumpAndSettle();
          await save(tester);
          await tester.tap(find.byType(AppListTile).last);
          await tester.pumpAndSettle();
          final dialog = find.byType(AlertDialog);
          expect(dialog, findsOneWidget);
          expect(tester.takeException(), isNull);
          // 글이 다이얼로그 안에 다 보인다.
          final text = find.descendant(
            of: dialog,
            matching: find.textContaining('\n'),
          );
          final render = tester.renderObject<RenderParagraph>(text);
          expect(render.debugHasOverflowShader, isFalse);
          expect(
            render.getMaxIntrinsicHeight(render.size.width),
            lessThanOrEqualTo(render.size.height),
          );
        });
      }

      testWidgets('확인을 묻는 사이 결과가 달라지면 다시 묻는다', (tester) async {
        await change(
          tester,
          DateTime(2026, 12, 8),
          tuesdays.copyWith(interval: 2),
        );
        await save(tester);
        await tester.tap(find.text('모두'));
        await tester.pumpAndSettle();
        repo.stored[0] = tuesday.copyWith(
          content: eventContent(title: '회의', start: DateTime(2026, 11, 10, 14)),
        );
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('저장'),
          ),
        );
        await tester.pumpAndSettle();
        expect(closed, isFalse);
        expect(find.textContaining('11월 10일 (화)부터 2주마다 화'), findsOneWidget);
        expect(find.textContaining('그대로 있어요'), findsOneWidget);
      });
    });

    testWidgets('범위를 고르다 취소하면 쓴 것을 지닌 채 머문다', (tester) async {
      await openSeries(tester);
      await retitle(tester);
      await save(tester);
      expect(find.text('어디까지 고칠까요?'), findsOneWidget);
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
      expect(closed, isFalse);
      expect(find.text('새 제목'), findsOneWidget);
      expect(repo.stored, [series]);
      expect(saveButton(tester).onPressed, isNotNull);
    });

    testWidgets('이 일정만 — 스낵바 되돌리기로 원래 회차', (tester) async {
      await openSeries(tester);
      await retitle(tester);
      await save(tester);
      await tester.tap(find.text('이 일정만'));
      await tester.pumpAndSettle();
      expect(result, (eventId: 'e', day: day));
      expect(repo.storedExceptions['e']!.single.overrideContent!.title, '새 제목');
      expect(find.text('일정을 고쳤어요'), findsOneWidget);
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();
      expect(repo.storedExceptions['e'], isEmpty);
      expect(repo.stored, [series]);
    });

    testWidgets('되돌리기는 5초 뒤 사라진다', (tester) async {
      await openSeries(tester);
      await retitle(tester);
      await save(tester);
      await tester.tap(find.text('이후 모두'));
      await tester.pumpAndSettle();
      expect(find.text('되돌리기'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(find.text('되돌리기'), findsNothing);
    });

    testWidgets('그사이 바뀌었으면 되돌리지 않고 알린다', (tester) async {
      await openSeries(tester);
      await retitle(tester);
      await save(tester);
      await tester.tap(find.text('이후 모두'));
      await tester.pumpAndSettle();
      final i = repo.stored.indexWhere((e) => e.id == 'id-1');
      final later = repo.stored[i].copyWith(
        content: repo.stored[i].content.copyWith(title: '더 새 제목'),
      );
      repo.stored[i] = later;
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();
      expect(find.text('그사이 일정이 바뀌어 되돌리지 않았어요'), findsOneWidget);
      expect(repo.stored[i], later);
    });

    testWidgets('모두 — 되돌리기 스낵바가 없다', (tester) async {
      await openSeries(tester);
      await retitle(tester);
      await save(tester);
      await tester.tap(find.text('모두'));
      await tester.pumpAndSettle();
      expect(closed, isTrue);
      expect(repo.stored.single.content.title, '새 제목');
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('첫 회차에서 반복을 바꾸면 묻지 않되 모두라고 말한다', (tester) async {
      await openSeries(tester, on: DateTime(2026, 11, 4));
      await pickRule(tester, '매일');
      expect(find.text('바꾼 내용이 모든 반복에 저장돼요'), findsOneWidget);
      await save(tester);
      expect(find.byType(EditScopeDialog), findsNothing);
      expect(closed, isTrue);
      expect(find.text('모든 반복에 저장했어요'), findsOneWidget);
      expect(repo.stored.single.rule!.freq, RecurFreq.daily);
    });

    testWidgets('날짜를 옮기면 저장될 반복을 보이고, 이 일정만이면 그대로라고 말한다', (tester) async {
      await openSeries(tester);
      await pickDate(tester, 'event-start-date', 26);
      expect(repeat(tester), '매주 목');
      expect(find.textContaining('이 일정만 고치면 반복은 그대로예요'), findsOneWidget);
      await save(tester);
      await tester.tap(find.text('이 일정만'));
      await tester.pumpAndSettle();
      expect(repo.stored, [series]);
    });

    testWidgets('따로 고친 회차는 반복이 잠기고 까닭을 말한다', (tester) async {
      repo.storedExceptions['e'] = [
        exception(day, eventContent(title: '따로', start: at(9))),
      ];
      await openSeries(tester);
      expect(find.text('따로'), findsOneWidget);
      expect(tester.widget<AppListTile>(key('event-repeat')).enabled, isFalse);
      expect(find.text('따로 고친 일정이라 반복은 여기서 바꿀 수 없어요'), findsOneWidget);
      await pickDate(tester, 'event-start-date', 27);
      await save(tester);
      expect(find.byType(EditScopeDialog), findsNothing);
      expect(closed, isTrue);
      expect(find.text('모든 반복에 저장했어요'), findsNothing);
      expect(repo.stored, [series]);
    });

    testWidgets('사라질 날이 있으면 두 수를 말하고 확인받는다', (tester) async {
      repo.storedExceptions['e'] = [
        exception(DateTime(2026, 11, 11)),
        exception(
          DateTime(2026, 12, 2),
          eventContent(start: DateTime(2026, 12, 3, 9)),
        ),
      ];
      await openSeries(tester);
      await pickRule(tester, '매월 25일');
      await save(tester);
      expect(find.text('이 일정만'), findsNothing);
      await tester.tap(find.text('모두'));
      await tester.pumpAndSettle();
      final dialog = find.byType(AlertDialog);
      expect(
        find.textContaining('따로 고친 날 1개 · 지운 날 1개가 사라져요.'),
        findsOneWidget,
      );
      await tester.tap(find.descendant(of: dialog, matching: find.text('취소')));
      await tester.pumpAndSettle();
      expect(closed, isFalse);
      expect(repo.stored, [series]);

      await save(tester);
      await tester.tap(find.text('모두'));
      await tester.pumpAndSettle();
      // 확인을 묻는 사이 하나가 더 생기면 다시 묻는다.
      repo.storedExceptions['e']!.add(exception(DateTime(2026, 11, 18)));
      await tester.tap(find.descendant(of: dialog, matching: find.text('저장')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('따로 고친 날 1개 · 지운 날 2개가 사라져요.'),
        findsOneWidget,
      );
      expect(repo.stored, [series]);
      await tester.tap(find.descendant(of: dialog, matching: find.text('저장')));
      await tester.pumpAndSettle();
      expect(closed, isTrue);
      expect(repo.stored.single.rule!.freq, RecurFreq.monthly);
    });

    testWidgets('그사이 바뀌었으면 알리고 쓴 것을 지닌 채 머문다', (tester) async {
      await openSeries(tester);
      await retitle(tester, '쓴 것');
      await save(tester);
      repo.stored[0] = series.copyWith(
        content: eventContent(title: '회의', start: at(14)),
      );
      await tester.tap(find.text('이후 모두'));
      await tester.pumpAndSettle();
      expect(closed, isFalse);
      expect(find.text('그사이 일정이 바뀌었어요. 확인하고 다시 저장해 주세요'), findsOneWidget);
      expect(find.text('일정을 고쳤어요'), findsNothing);
      expect(find.text('쓴 것'), findsOneWidget);
    });

    testWidgets('그사이 홑 일정이 되었으면 손대지 않은 칸은 새 내용을 보인다', (tester) async {
      await openSeries(tester);
      await retitle(tester, '쓴 것');
      await save(tester);
      repo.stored[0] = series.copyWith(
        content: eventContent(title: '회의', place: '강남', start: at(9)),
        rule: null,
      );
      await tester.tap(find.text('이 일정만'));
      await tester.pumpAndSettle();
      expect(closed, isFalse);
      expect(find.text('쓴 것'), findsOneWidget);
      expect(find.text('강남'), findsOneWidget);
      expect(label(tester, 'event-start-time'), '09:00');
      await save(tester);
      expect(
        repo.stored.single.content,
        eventContent(title: '쓴 것', place: '강남', start: at(9)),
      );
    });

    testWidgets('범위를 고르는 사이 지워졌으면 지워진 일정이라고 한다', (tester) async {
      await openSeries(tester);
      await retitle(tester, '쓴 것');
      await save(tester);
      await repo.trash('e');
      await tester.tap(find.text('모두'));
      await tester.pumpAndSettle();
      expect(closed, isFalse);
      expect(find.text('지워진 일정이에요'), findsOneWidget);
      expect(find.text('쓴 것'), findsOneWidget);
    });

    testWidgets('읽을 수 없는 규칙 — 잠그고 까닭을 말하며 내용만 모두에', (tester) async {
      final raw = series.copyWith(rule: null, rawRule: 'FREQ=HOURLY');
      await openSeries(tester, event: raw, on: DateTime(2026, 11, 4));
      expect(
        find.widgetWithText(
          AppBanner,
          '반복 규칙을 읽을 수 없어 날짜와 시각, 반복은 바꿀 수 없어요. '
          '다른 내용은 반복 전체에 저장해요',
        ),
        findsOneWidget,
      );
      for (final k in [
        'event-start-date',
        'event-start-time',
        'event-end-date',
        'event-end-time',
      ]) {
        expect(tester.widget<AppButton>(key(k)).onPressed, isNull, reason: k);
      }
      expect(repeat(tester), '읽을 수 없는 반복');
      expect(tester.widget<AppListTile>(key('event-repeat')).enabled, isFalse);
      await tester.tap(find.text('종일'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
      await retitle(tester);
      await save(tester);
      expect(find.byType(EditScopeDialog), findsNothing);
      expect(find.text('모든 반복에 저장했어요'), findsOneWidget);
      expect(repo.stored.single.content, raw.content.copyWith(title: '새 제목'));
      expect(repo.stored.single.rawRule, 'FREQ=HOURLY');
    });

    testWidgets('홑 일정 · 새 일정은 잠그지 않는다', (tester) async {
      repo.stored.add(scheduleEvent(eventContent(start: at(14))));
      await open(tester, eventId: 'e');
      expect(
        tester.widget<AppButton>(key('event-start-date')).onPressed,
        isNotNull,
      );
      expect(tester.widget<AppListTile>(key('event-repeat')).enabled, isTrue);
    });

    for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
      for (final (name, event) in [
        (
          '규칙',
          series.copyWith(
            rule: weekly.copyWith(
              weekdays: {1, 2, 3, 4, 5},
              interval: 2,
              until: DateTime(2027, 12, 30),
            ),
          ),
        ),
        ('읽을 수 없는 규칙', series.copyWith(rule: null, rawRule: 'FREQ=HOURLY')),
      ]) {
        testWidgets('360dp · 글자 1.3배 · 다크에서 넘치지 않는다($locale · $name)', (
          tester,
        ) async {
          repo.stored.add(event);
          await open(
            tester,
            eventId: 'e',
            day: DateTime(2026, 11, 4),
            locale: locale,
            dark: true,
            size: const Size(360, 640),
            textScale: 1.3,
          );
          expect(tester.takeException(), isNull);
          await tester.scrollUntilVisible(
            key('event-repeat'),
            200,
            scrollable: find
                .descendant(
                  of: find.byType(ListView),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          if (event.rule == null) return;
          tester
              .element(find.byType(EventEditorForm))
              .read<EventEditorCubit>()
              .setTitle('새 제목');
          await tester.pumpAndSettle();
          await save(tester);
          expect(find.byType(EditScopeDialog), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  testWidgets('없는 일정을 고치려 하면 안내만', (tester) async {
    await open(tester, eventId: 'gone');
    expect(find.widgetWithText(AppPlaceholder, '지워진 일정이에요'), findsOneWidget);
    expect(key('event-save'), findsNothing);
  });

  testWidgets('못 읽으면 다시 시도', (tester) async {
    repo
      ..stored.add(scheduleEvent(eventContent(title: '회의', start: at(14))))
      ..failure = const FormatException('x');
    await open(tester, eventId: 'e');
    repo.failure = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.text('회의'), findsOneWidget);
  });

  for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
    testWidgets('360dp · 글자 1.3배 · 다크에서 넘치지 않는다($locale)', (tester) async {
      repo.stored.add(
        scheduleEvent(
          eventContent(
            title: '아주 긴 일정 제목 ' * 6,
            start: DateTime(2027, 9, 29, 9),
          ),
          id: 'a',
        ),
      );
      await open(
        tester,
        initial: EventContent(
          categoryId: 'default',
          title: '아주 긴 일정 제목 ' * 5,
          note: '메모 ' * 200,
          place: '아주 긴 장소 이름 ' * 4,
          allDay: false,
          start: DateTime(2027, 9, 29, 22, 30),
          end: DateTime(2027, 9, 29, 8),
          reminders: const [10],
        ),
        locale: locale,
        dark: true,
        size: const Size(360, 640),
        textScale: 1.3,
      );
      expect(find.byType(EventEditorPage), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, 3000));
      await tester.pumpAndSettle();
      await tester.tap(key('event-start-date'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
