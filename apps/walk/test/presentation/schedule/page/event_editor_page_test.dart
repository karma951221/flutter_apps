import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/transit/entity/transit_point.dart';
import 'package:walk/domain/transit/usecase/transit_point_suggestions.dart';
import 'package:walk/presentation/alarm/widget/alarm_time_wheel.dart';
import 'package:walk/presentation/schedule/cubit/event_editor_cubit.dart';
import 'package:walk/presentation/schedule/page/event_editor_page.dart';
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
  bool? result;
  var closed = false;

  final clock = MutableClock(DateTime(2026, 11, 25, 10));

  setUp(() {
    result = null;
    closed = false;
    repo = FakeScheduleRepository();
    final picker = _MockPicker();
    when(() => picker.state).thenReturn(const PointPickerState());
    when(picker.load).thenAnswer((_) async {});
    final useCase = scheduleUseCase(repo);
    getIt
      ..registerSingleton<Clock>(clock)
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
    expect(result, isTrue);
    final saved = repo.stored.single.content;
    expect((saved.title, saved.note), ('회의', '자료'));
    expect(saved.reminders, [10]);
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
      expect(result, isTrue);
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
      expect(result, isTrue);
      expect(repo.saves, 1);
    });
  });

  group('반복 일정', () {
    const locked = '반복 일정의 날짜와 시각은 아직 바꿀 수 없어요';

    for (final (name, rule, rawRule) in [
      ('rule', const Recurrence(freq: RecurFreq.weekly), null),
      ('rawRule', null, 'FREQ=HOURLY'),
    ]) {
      testWidgets('날짜 · 시각 · 종일을 잠그고 까닭을 말한다($name)', (tester) async {
        final content = eventContent(title: '회의', start: at(14));
        repo.stored.add(scheduleEvent(content, rule: rule, rawRule: rawRule));
        await open(tester, eventId: 'e');
        expect(find.widgetWithText(AppFootnote, locked), findsOneWidget);

        for (final k in [
          'event-start-date',
          'event-start-time',
          'event-end-date',
          'event-end-time',
        ]) {
          expect(tester.widget<AppButton>(key(k)).onPressed, isNull, reason: k);
          await tester.tap(key(k), warnIfMissed: false);
          await tester.pumpAndSettle();
          expect(find.byType(DatePickerDialog), findsNothing);
          expect(find.byType(AlarmTimeWheel), findsNothing);
        }
        await tester.tap(find.text('종일'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);

        await tester.enterText(key('event-title'), '새 제목');
        await tester.enterText(key('event-place'), '회사');
        await tester.enterText(key('event-note'), '자료');
        await tester.pump();
        await save(tester);
        expect(result, isTrue);
        expect(
          repo.stored.single.content,
          content.copyWith(title: '새 제목', place: '회사', note: '자료'),
        );
      });
    }

    testWidgets('홑 일정 · 새 일정은 잠그지 않는다', (tester) async {
      repo.stored.add(scheduleEvent(eventContent(start: at(14))));
      await open(tester, eventId: 'e');
      expect(find.text(locked), findsNothing);
      expect(
        tester.widget<AppButton>(key('event-start-date')).onPressed,
        isNotNull,
      );
    });

    for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
      testWidgets('360dp · 글자 1.3배 · 다크에서 넘치지 않는다($locale)', (tester) async {
        repo.stored.add(
          scheduleEvent(eventContent(start: at(14)), rawRule: 'FREQ=HOURLY'),
        );
        await open(
          tester,
          eventId: 'e',
          locale: locale,
          dark: true,
          size: const Size(360, 640),
          textScale: 1.3,
        );
        expect(find.byType(AppFootnote), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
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
